// orchestrator.go — the Bug World .bughub Orchestrator, Go bootstrap.
//
// Why this file exists (Love's ruling, 2026-12-27): the canonical
// Orchestrator is JavaScript (.bughub/src/main.js, Node >= 22.5,
// node:sqlite bugbase.db) and is always materialised. But a brand-new
// user in the IPO (Initial Probationary Onboarding) phase may not have
// Node installed yet, just as they may not have Python for the node
// servers. So during IPO this small Go program stands in for the
// Orchestrator on the SAME SPAS (standard port allocation schema) year
// port — 2026 in Bug World 2026 — speaking the same health and
// heartbeat contracts. The lesson is the same one level up: services
// bind the port SPAS gives them, whoever is running them.
//
// Later, when the user installs the Node toolchain, they stop this Go
// bootstrap, import its journal into bugbase.db
// (runtime/import-journal.js), and start the JavaScript Orchestrator on
// the same port. Exactly one Orchestrator binds the year port at a time.
//
// Source-first: this file is meant to be read. It uses only the Go
// standard library, so it builds offline with nothing to fetch:
//
//	go build -o orchestrator orchestrator.go
//
// Go's standard library has no SQLite driver, so instead of bugbase.db
// this bootstrap keeps its state in a versioned JSON journal
// (.bughub/runtime/orchestrator-journal.json), written atomically
// (write a temp file, then rename over the old one, so a crash cannot
// leave a half-written journal). The journal is NOT a second leasing
// authority: port allocation beyond the canonical SPAS ports stays with
// the JavaScript Orchestrator, and this bootstrap says so in plain
// words if asked (fail closed, never guess).
//
// Configuration comes from the same file the JavaScript Orchestrator
// reads: .bughub/config/bughub.json (control.listen_host,
// control.listen_port, control.api_prefix, machine_name,
// orchestrator.year_port). The .bughub root is taken from --bughub-root
// or the BUGHUB_ROOT environment variable, exactly as src/config.js
// does. For sandbox tests only, BUGHUB_BOOTSTRAP_PORT may override the
// listen port (the SPAS year port is still reported in /health).
package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"sort"
	"strconv"
	"sync"
	"syscall"
	"time"
)

// journalVersion is the on-disk journal format version. The importer
// refuses a journal whose version it does not understand.
const journalVersion = 1

// heartbeat timing, matching the JavaScript Orchestrator: nodes beat
// every 15s, stale after 45s, offline after 60s.
const (
	heartbeatIntervalSeconds = 15
	staleAfterSeconds        = 45
	offlineAfterSeconds      = 60
)

// ---- configuration (.bughub/config/bughub.json, shared with the JS) ----

type machineConfig struct {
	SchemaVersion int    `json:"schema_version"`
	MachineName   string `json:"machine_name"`
	Orchestrator  struct {
		YearPort int `json:"year_port"`
	} `json:"orchestrator"`
	Control struct {
		ListenHost string `json:"listen_host"`
		ListenPort int    `json:"listen_port"`
		APIPrefix  string `json:"api_prefix"`
	} `json:"control"`
	PortDoctrine struct {
		BugworldYear int    `json:"bugworld_year"`
		Scenario     string `json:"scenario"`
		ForkMode     string `json:"fork_mode"`
	} `json:"port_doctrine"`
}

type config struct {
	bughubRoot string
	journal    string
	ownerFile  string
	machine    machineConfig
	listenHost string
	listenPort int // actual port bound (SPAS year port, or sandbox override)
	yearPort   int // SPAS year port from config, always reported
	apiPrefix  string
	startedAt  time.Time
}

// ---- journal state (versioned JSON, atomic writes) ----

// heartbeatRow mirrors one mcp_server_heartbeats row in bugbase.db, so
// the importer can copy it across field for field.
type heartbeatRow struct {
	ServerKey        string `json:"server_key"`
	Service          string `json:"service"`
	Node             string `json:"node"`
	Elevation        string `json:"elevation"`
	Port             int    `json:"port"`
	CanonicalPort    int    `json:"canonical_port"`
	PortEnding       int    `json:"port_ending"`
	InstanceID       string `json:"instance_id"`
	GUIDBA           string `json:"guid_ba"`
	GUIDCA           string `json:"guid_ca"`
	ProcessID        int    `json:"process_id"`
	Status           string `json:"status"`
	Health           string `json:"health"`
	Event            string `json:"event"`
	StartedAt        string `json:"started_at"`
	FirstSeenAt      string `json:"first_seen_at"`
	LastSeenAt       string `json:"last_seen_at"`
	LastStatusChange string `json:"last_status_change"`
	HeartbeatCount   int    `json:"heartbeat_count"`
}

// instanceRow mirrors the bugworld_instances fields the IPO phase needs.
type instanceRow struct {
	InstanceID      string `json:"instance_id"`
	InstanceName    string `json:"instance_name"`
	RootPath        string `json:"root_path"`
	WorkspaceRoot   string `json:"workspace_root"`
	GUIDBA          string `json:"guid_ba"`
	GUIDCA          string `json:"guid_ca"`
	Env             string `json:"env"`
	Scenario        string `json:"scenario"`
	BugworldYear    int    `json:"bugworld_year"`
	ProtocolVersion string `json:"protocol_version"`
	IsPrimary       bool   `json:"is_primary"`
	Status          string `json:"status"`
	Health          string `json:"health"`
	RegisteredAt    string `json:"registered_at"`
	LastHeartbeatAt string `json:"last_heartbeat_at"`
	UpdatedAt       string `json:"updated_at"`
}

type journal struct {
	Version    int                      `json:"journal_version"`
	Handler    string                   `json:"handler"`
	BughubRoot string                   `json:"bughub_root"`
	YearPort   int                      `json:"year_port"`
	Instance   *instanceRow             `json:"instance"`
	Heartbeats map[string]*heartbeatRow `json:"heartbeats"`
	UpdatedAt  string                   `json:"updated_at"`
}

// store guards the journal: every change is saved to disk before the
// HTTP reply is sent, so a reply never claims more than the disk knows.
type store struct {
	mu   sync.Mutex
	cfg  *config
	data *journal
}

func nowISO() string {
	return time.Now().UTC().Format("2006-01-02T15:04:05.000Z")
}

func loadJournal(cfg *config) (*journal, error) {
	raw, err := os.ReadFile(cfg.journal)
	if os.IsNotExist(err) {
		return &journal{
			Version: journalVersion, Handler: "go-bootstrap",
			BughubRoot: cfg.bughubRoot, YearPort: cfg.yearPort,
			Heartbeats: map[string]*heartbeatRow{},
		}, nil
	}
	if err != nil {
		return nil, err
	}
	var j journal
	if err := json.Unmarshal(raw, &j); err != nil {
		return nil, fmt.Errorf("the Orchestrator journal %s is damaged and cannot be read (%v). Nothing has been changed; ask for help before deleting it", cfg.journal, err)
	}
	if j.Version != journalVersion {
		return nil, fmt.Errorf("the Orchestrator journal %s is version %d and this bootstrap understands version %d. Nothing has been changed", cfg.journal, j.Version, journalVersion)
	}
	// Identity lock: a journal written for a different .bughub root must
	// never be adopted silently — that would be the wrong Bug World.
	if j.BughubRoot != "" && j.BughubRoot != cfg.bughubRoot {
		return nil, fmt.Errorf("the Orchestrator journal belongs to a different Bug World root (%s), not this one (%s). Refusing to start; nothing has been changed", j.BughubRoot, cfg.bughubRoot)
	}
	if j.Heartbeats == nil {
		j.Heartbeats = map[string]*heartbeatRow{}
	}
	return &j, nil
}

// save writes the journal atomically: temp file in the same folder,
// fsync, then rename over the old journal.
func (s *store) save() error {
	s.data.UpdatedAt = nowISO()
	raw, err := json.MarshalIndent(s.data, "", "  ")
	if err != nil {
		return err
	}
	dir := filepath.Dir(s.cfg.journal)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".orchestrator-journal-*.tmp")
	if err != nil {
		return err
	}
	tmpName := tmp.Name()
	if _, err := tmp.Write(append(raw, '\n')); err != nil {
		tmp.Close()
		os.Remove(tmpName)
		return err
	}
	if err := tmp.Sync(); err != nil {
		tmp.Close()
		os.Remove(tmpName)
		return err
	}
	if err := tmp.Close(); err != nil {
		os.Remove(tmpName)
		return err
	}
	return os.Rename(tmpName, s.cfg.journal)
}

// ---- small helpers ----

func writeJSON(w http.ResponseWriter, status int, body interface{}) {
	raw, _ := json.Marshal(body)
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	w.Write(raw)
}

func plainError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]interface{}{"error": message})
}

func readBody(r *http.Request) (map[string]interface{}, error) {
	raw, err := io.ReadAll(io.LimitReader(r.Body, 1<<20))
	if err != nil {
		return nil, err
	}
	if len(raw) == 0 {
		return map[string]interface{}{}, nil
	}
	var body map[string]interface{}
	if err := json.Unmarshal(raw, &body); err != nil {
		return nil, err
	}
	return body, nil
}

func str(body map[string]interface{}, key string) string {
	if v, ok := body[key].(string); ok {
		return v
	}
	return ""
}

func num(body map[string]interface{}, key string) int {
	if v, ok := body[key].(float64); ok {
		return int(v)
	}
	return 0
}

// effectiveStatus matches the JavaScript registry: online <=45s,
// stale <=60s, offline after that.
func effectiveStatus(lastSeenAt string, now time.Time) string {
	seen, err := time.Parse("2006-01-02T15:04:05.000Z", lastSeenAt)
	if err != nil {
		return "offline"
	}
	age := now.Sub(seen).Seconds()
	if age <= staleAfterSeconds {
		return "online"
	}
	if age <= offlineAfterSeconds {
		return "stale"
	}
	return "offline"
}

// ---- HTTP handlers (same contracts as the JavaScript Orchestrator) ----

type server struct {
	cfg   *config
	store *store
}

func (s *server) health(w http.ResponseWriter, r *http.Request) {
	s.store.mu.Lock()
	inst := s.store.data.Instance
	heartbeats := len(s.store.data.Heartbeats)
	s.store.mu.Unlock()
	var instance interface{}
	if inst != nil {
		instance = map[string]interface{}{
			"instance_id": inst.InstanceID, "instance_name": inst.InstanceName,
			"guid_ba": inst.GUIDBA, "env": inst.Env, "scenario": inst.Scenario,
			"root_path": inst.RootPath,
		}
	}
	// Same fields as src/routes/healthRoutes.js, plus honest disclosure
	// of who is standing in: handler, year/port, instance (dbugm's
	// condition), so nobody mistakes the bootstrap for the canonical JS.
	writeJSON(w, 200, map[string]interface{}{
		"status":          "ok",
		"service":         "bughub-orchestrator",
		"handler":         "go-bootstrap",
		"scope":           "machine",
		"machine_name":    s.cfg.machine.MachineName,
		"bughub_root":     s.cfg.bughubRoot,
		"schema_version":  1,
		"listen_host":     s.cfg.listenHost,
		"listen_port":     s.cfg.listenPort,
		"year_port":       s.cfg.yearPort,
		"bugworld_year":   s.cfg.machine.PortDoctrine.BugworldYear,
		"instance":        instance,
		"heartbeats":      heartbeats,
		"journal_version": journalVersion,
		"ipo_precedence":  "go-bootstrap",
		"uptime":          int(time.Since(s.cfg.startedAt).Seconds()),
		"timestamp":       nowISO(),
	})
}

func (s *server) machine(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, 200, map[string]interface{}{
		"machine_name":    s.cfg.machine.MachineName,
		"bughub_root":     s.cfg.bughubRoot,
		"database_path":   filepath.Join(s.cfg.bughubRoot, "db", "bugbase.db"),
		"database_driver": "json-journal (go-bootstrap; bugbase.db arrives with the JavaScript Orchestrator)",
		"listen_host":     s.cfg.listenHost,
		"listen_port":     s.cfg.listenPort,
		"api_prefix":      s.cfg.apiPrefix,
		"handler":         "go-bootstrap",
		"schema_version":  1,
	})
}

func (s *server) heartbeat(w http.ResponseWriter, r *http.Request) {
	body, err := readBody(r)
	if err != nil {
		plainError(w, 400, "the heartbeat was not readable JSON; nothing was recorded")
		return
	}
	node, port := str(body, "node"), num(body, "port")
	if node == "" || port == 0 {
		// Same refusal as the JavaScript Orchestrator.
		plainError(w, 400, "node and port are required")
		return
	}
	serverKey := str(body, "server_key")
	if serverKey == "" {
		serverKey = fmt.Sprintf("%s:%d", node, port)
	}
	now := nowISO()

	s.store.mu.Lock()
	defer s.store.mu.Unlock()
	// Identity check: once an instance is registered, a heartbeat naming
	// a different GUID_BA belongs to a different Bug World — refuse it
	// in plain words rather than mixing registries.
	if inst := s.store.data.Instance; inst != nil && inst.GUIDBA != "" {
		if g := str(body, "guid_ba"); g != "" && g != inst.GUIDBA {
			plainError(w, 409, "this heartbeat names a different Bug World instance (guid_ba) from the one registered with this Orchestrator. Refusing it; nothing was recorded")
			return
		}
	}
	row, existed := s.store.data.Heartbeats[serverKey]
	if !existed {
		row = &heartbeatRow{ServerKey: serverKey, FirstSeenAt: now, LastStatusChange: now}
		s.store.data.Heartbeats[serverKey] = row
	} else if row.Status != "online" {
		row.LastStatusChange = now
	}
	row.Service = str(body, "service")
	row.Node = node
	row.Elevation = str(body, "elevation")
	if row.Elevation == "" {
		row.Elevation = "unelevated"
	}
	row.Port = port
	row.CanonicalPort = num(body, "canonical_port")
	row.PortEnding = num(body, "port_ending")
	row.InstanceID = str(body, "instance_id")
	row.GUIDBA = str(body, "guid_ba")
	row.GUIDCA = str(body, "guid_ca")
	row.ProcessID = num(body, "pid")
	row.Status = "online"
	row.Health = str(body, "health")
	if row.Health == "" {
		row.Health = "ok"
	}
	row.Event = str(body, "event")
	if row.Event == "" {
		row.Event = "heartbeat"
	}
	row.StartedAt = str(body, "started_at")
	row.LastSeenAt = now
	row.HeartbeatCount++
	if inst := s.store.data.Instance; inst != nil && row.InstanceID != "" && row.InstanceID == inst.InstanceID {
		inst.LastHeartbeatAt = now
		inst.Health = "ok"
		inst.UpdatedAt = now
	}
	if err := s.store.save(); err != nil {
		plainError(w, 500, "the heartbeat could not be written to the journal: "+err.Error())
		return
	}
	// Same reply shape as the JavaScript Orchestrator, plus handler.
	writeJSON(w, 200, map[string]interface{}{
		"status": "ok", "boss": "bughub-orchestrator", "handler": "go-bootstrap",
		"server_key": serverKey, "last_seen_at": row.LastSeenAt,
		"heartbeat_count": row.HeartbeatCount,
	})
}

func (s *server) listServers(w http.ResponseWriter, r *http.Request) {
	s.store.mu.Lock()
	rows := make([]*heartbeatRow, 0, len(s.store.data.Heartbeats))
	for _, row := range s.store.data.Heartbeats {
		rows = append(rows, row)
	}
	s.store.mu.Unlock()
	sort.Slice(rows, func(i, j int) bool { return rows[i].Port < rows[j].Port })
	now := time.Now().UTC()
	out := make([]map[string]interface{}, 0, len(rows))
	for _, row := range rows {
		raw, _ := json.Marshal(row)
		var m map[string]interface{}
		json.Unmarshal(raw, &m)
		m["effective_status"] = effectiveStatus(row.LastSeenAt, now)
		seen, _ := time.Parse("2006-01-02T15:04:05.000Z", row.LastSeenAt)
		m["last_seen_age_seconds"] = int(now.Sub(seen).Seconds())
		out = append(out, m)
	}
	writeJSON(w, 200, map[string]interface{}{
		"status": "ok", "count": len(out), "handler": "go-bootstrap",
		"heartbeat_interval_seconds": heartbeatIntervalSeconds,
		"stale_after_seconds":        staleAfterSeconds,
		"offline_after_seconds":      offlineAfterSeconds,
		"mcp_servers":                out,
	})
}

func (s *server) registerInstance(w http.ResponseWriter, r *http.Request) {
	body, err := readBody(r)
	if err != nil {
		plainError(w, 400, "the registration was not readable JSON; nothing was recorded")
		return
	}
	name, rootPath := str(body, "instance_name"), str(body, "root_path")
	if name == "" || rootPath == "" {
		plainError(w, 400, "instance_name and root_path are required")
		return
	}
	if primary, _ := body["is_primary"].(bool); primary {
		plainError(w, 403, "PRIMARY BUGWORLD instances are not eligible for .bughub port leasing")
		return
	}
	if _, err := os.Stat(rootPath); err != nil {
		plainError(w, 400, "root_path does not exist: "+rootPath)
		return
	}
	now := nowISO()
	s.store.mu.Lock()
	defer s.store.mu.Unlock()
	existing := s.store.data.Instance
	// Identity lock: one bootstrap, one Bug World instance. A second,
	// different instance (different root or GUID_BA) is refused, not
	// merged — the journal must never become a second authority.
	if existing != nil {
		sameRoot := existing.RootPath == rootPath
		sameGUID := existing.GUIDBA == "" || str(body, "guid_ba") == "" || existing.GUIDBA == str(body, "guid_ba")
		if !sameRoot || !sameGUID {
			plainError(w, 409, "a different Bug World instance is already registered with this Orchestrator. Refusing the new registration; nothing was recorded. Stop this Orchestrator and check which Bug World owns this port")
			return
		}
	}
	inst := existing
	reconciled := existing != nil
	if inst == nil {
		inst = &instanceRow{RegisteredAt: now}
		s.store.data.Instance = inst
	}
	if id := str(body, "instance_id"); id != "" {
		inst.InstanceID = id
	}
	if inst.InstanceID == "" {
		inst.InstanceID = fmt.Sprintf("go-bootstrap-%d", time.Now().Unix())
	}
	inst.InstanceName = name
	inst.RootPath = rootPath
	inst.WorkspaceRoot = str(body, "workspace_root")
	inst.GUIDBA = str(body, "guid_ba")
	inst.GUIDCA = str(body, "guid_ca")
	inst.Env = str(body, "env")
	inst.Scenario = str(body, "scenario")
	inst.BugworldYear = s.cfg.machine.PortDoctrine.BugworldYear
	inst.ProtocolVersion = str(body, "protocol_version")
	inst.Status = "registered"
	inst.Health = "unknown"
	inst.UpdatedAt = now
	if inst.LastHeartbeatAt == "" {
		inst.LastHeartbeatAt = now
	}
	if err := s.store.save(); err != nil {
		plainError(w, 500, "the registration could not be written to the journal: "+err.Error())
		return
	}
	status := 201
	if reconciled {
		status = 200
	}
	writeJSON(w, status, map[string]interface{}{
		"instance_id": inst.InstanceID, "instance_name": inst.InstanceName,
		"root_path": inst.RootPath, "workspace_root": inst.WorkspaceRoot,
		"guid_ba": inst.GUIDBA, "guid_ca": inst.GUIDCA,
		"protocol_version": inst.ProtocolVersion, "is_primary": false,
		"status": "registered", "health": "unknown",
		"registered_at": inst.RegisteredAt, "reconciled": reconciled,
		"handler": "go-bootstrap",
	})
}

func (s *server) instanceHeartbeat(w http.ResponseWriter, r *http.Request, instanceID string) {
	body, err := readBody(r)
	if err != nil {
		plainError(w, 400, "the heartbeat was not readable JSON; nothing was recorded")
		return
	}
	health := str(body, "health")
	if health == "" {
		health = "ok"
	}
	if health != "ok" && health != "degraded" && health != "unhealthy" {
		plainError(w, 400, "health must be one of: ok, degraded, unhealthy")
		return
	}
	s.store.mu.Lock()
	defer s.store.mu.Unlock()
	inst := s.store.data.Instance
	if inst == nil || inst.InstanceID != instanceID {
		plainError(w, 404, "BUGWORLD instance not found: "+instanceID)
		return
	}
	now := nowISO()
	inst.LastHeartbeatAt = now
	inst.Health = health
	inst.UpdatedAt = now
	if err := s.store.save(); err != nil {
		plainError(w, 500, "the heartbeat could not be written to the journal: "+err.Error())
		return
	}
	writeJSON(w, 200, map[string]interface{}{
		"status": "ok", "instance_id": instanceID, "health": health,
		"last_heartbeat_at": now, "handler": "go-bootstrap",
	})
}

// portLeasesFailClosed: allocation beyond the canonical SPAS ports is
// the JavaScript Orchestrator's authority. The bootstrap refuses in
// plain words instead of inventing leases (fail closed).
func (s *server) portLeasesFailClosed(w http.ResponseWriter, r *http.Request) {
	plainError(w, 501, "port leasing is not available from the Go bootstrap Orchestrator. In the IPO phase services use their canonical SPAS ports only; install the Node toolchain and hand over to the JavaScript Orchestrator for port leases. Nothing was allocated")
}

func (s *server) routes() http.Handler {
	mux := http.NewServeMux()
	p := s.cfg.apiPrefix
	mux.HandleFunc("GET "+p+"/health", s.health)
	mux.HandleFunc("GET "+p+"/machine", s.machine)
	mux.HandleFunc("POST "+p+"/mcp-servers/heartbeat", s.heartbeat)
	mux.HandleFunc("GET "+p+"/mcp-servers", s.listServers)
	mux.HandleFunc("POST "+p+"/instances/register", s.registerInstance)
	mux.HandleFunc("POST "+p+"/instances/{id}/heartbeat", func(w http.ResponseWriter, r *http.Request) {
		s.instanceHeartbeat(w, r, r.PathValue("id"))
	})
	mux.HandleFunc(p+"/port-leases", s.portLeasesFailClosed)
	mux.HandleFunc(p+"/port-leases/", s.portLeasesFailClosed)
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		plainError(w, 404, "Endpoint not found")
	})
	// CORS, same as serviceFactory.js: the dashboard polls health from
	// the browser.
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type")
		if r.Method == http.MethodOptions {
			w.WriteHeader(204)
			return
		}
		mux.ServeHTTP(w, r)
	})
}

// ---- startup: config, foreign-holder refusal, ownership proof ----

func loadConfig(root string) (*config, error) {
	if root == "" {
		root = os.Getenv("BUGHUB_ROOT")
	}
	if root == "" {
		return nil, fmt.Errorf("no .bughub root given. Start me with --bughub-root /path/to/.bughub or set BUGHUB_ROOT, the same way the JavaScript Orchestrator is started")
	}
	abs, err := filepath.Abs(root)
	if err != nil {
		return nil, err
	}
	configPath := filepath.Join(abs, "config", "bughub.json")
	raw, err := os.ReadFile(configPath)
	if err != nil {
		return nil, fmt.Errorf("BUGHUB machine configuration not found: %s. Nothing has been started", configPath)
	}
	var machine machineConfig
	if err := json.Unmarshal(raw, &machine); err != nil {
		return nil, fmt.Errorf("the configuration %s is damaged and cannot be read (%v). Nothing has been started", configPath, err)
	}
	cfg := &config{
		bughubRoot: abs,
		journal:    filepath.Join(abs, "runtime", "orchestrator-journal.json"),
		ownerFile:  filepath.Join(abs, "runtime", "orchestrator-owner.json"),
		machine:    machine,
		listenHost: machine.Control.ListenHost,
		listenPort: machine.Control.ListenPort,
		yearPort:   machine.Orchestrator.YearPort,
		apiPrefix:  machine.Control.APIPrefix,
		startedAt:  time.Now(),
	}
	if cfg.listenHost == "" {
		cfg.listenHost = "127.0.0.1"
	}
	if cfg.apiPrefix == "" {
		cfg.apiPrefix = "/bughub/v1"
	}
	if cfg.yearPort == 0 {
		cfg.yearPort = cfg.listenPort
	}
	// Sandbox-only port override (tests run beside a live Bug World).
	// /health still reports the true SPAS year port.
	if v := os.Getenv("BUGHUB_BOOTSTRAP_PORT"); v != "" {
		port, err := strconv.Atoi(v)
		if err != nil || port < 1 || port > 65535 {
			return nil, fmt.Errorf("BUGHUB_BOOTSTRAP_PORT %q is not a valid port. Nothing has been started", v)
		}
		cfg.listenPort = port
	}
	return cfg, nil
}

// probeHolder asks whoever already holds our port who they are, so we
// can refuse a foreign holder (or a duplicate of ourselves) in plain
// words instead of crashing on bind. Returns nil if the port is free.
func probeHolder(cfg *config) error {
	addr := net.JoinHostPort(cfg.listenHost, strconv.Itoa(cfg.listenPort))
	conn, err := net.DialTimeout("tcp", addr, 400*time.Millisecond)
	if err != nil {
		return nil // nobody there: the port is ours to bind
	}
	conn.Close()
	client := &http.Client{Timeout: 2 * time.Second}
	resp, err := client.Get("http://" + addr + cfg.apiPrefix + "/health")
	if err != nil {
		return fmt.Errorf("port %d is already held by something that does not answer as a Bug World Orchestrator. Refusing to start; nothing has been changed. Stop whatever holds port %d, or check for another Bug World", cfg.listenPort, cfg.listenPort)
	}
	defer resp.Body.Close()
	var health map[string]interface{}
	json.NewDecoder(io.LimitReader(resp.Body, 1<<20)).Decode(&health)
	holderRoot, _ := health["bughub_root"].(string)
	holder, _ := health["handler"].(string)
	if holder == "" {
		holder = "js"
	}
	if holderRoot == cfg.bughubRoot {
		return fmt.Errorf("an Orchestrator for this Bug World is already running on port %d (handler=%s). Exactly one Orchestrator binds the year port, so this bootstrap will not start a second one", cfg.listenPort, holder)
	}
	return fmt.Errorf("port %d is already held by a different Bug World's Orchestrator (root %s, handler=%s). Refusing to start; nothing has been changed", cfg.listenPort, holderRoot, holder)
}

// writeOwnerFile records ownership proof for stop/delete scripts:
// who bound the year port, for which root, since when.
func writeOwnerFile(cfg *config) error {
	owner := map[string]interface{}{
		"handler": "go-bootstrap", "pid": os.Getpid(),
		"bughub_root": cfg.bughubRoot, "listen_host": cfg.listenHost,
		"listen_port": cfg.listenPort, "year_port": cfg.yearPort,
		"started_at": nowISO(),
	}
	raw, _ := json.MarshalIndent(owner, "", "  ")
	if err := os.MkdirAll(filepath.Dir(cfg.ownerFile), 0o755); err != nil {
		return err
	}
	return os.WriteFile(cfg.ownerFile, append(raw, '\n'), 0o644)
}

func logLine(message string, fields map[string]interface{}) {
	entry := map[string]interface{}{
		"timestamp": nowISO(), "level": "info", "message": message,
	}
	for k, v := range fields {
		entry[k] = v
	}
	raw, _ := json.Marshal(entry)
	fmt.Println(string(raw))
}

func main() {
	rootFlag := flag.String("bughub-root", "", "path to the .bughub folder (or set BUGHUB_ROOT)")
	flag.Parse()

	cfg, err := loadConfig(*rootFlag)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator cannot start:", err)
		os.Exit(1)
	}
	data, err := loadJournal(cfg)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator cannot start:", err)
		os.Exit(1)
	}
	if err := probeHolder(cfg); err != nil {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator cannot start:", err)
		os.Exit(1)
	}
	srv := &server{cfg: cfg, store: &store{cfg: cfg, data: data}}
	httpServer := &http.Server{
		Addr:    net.JoinHostPort(cfg.listenHost, strconv.Itoa(cfg.listenPort)),
		Handler: srv.routes(),
	}
	listener, err := net.Listen("tcp", httpServer.Addr)
	if err != nil {
		fmt.Fprintf(os.Stderr, "Go bootstrap Orchestrator cannot start: port %d could not be bound (%v). Nothing has been changed\n", cfg.listenPort, err)
		os.Exit(1)
	}
	if err := writeOwnerFile(cfg); err != nil {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator cannot write its ownership file:", err)
		os.Exit(1)
	}
	logLine("BUGHUB orchestrator listening (go-bootstrap)", map[string]interface{}{
		"listen_host": cfg.listenHost, "listen_port": cfg.listenPort,
		"year_port": cfg.yearPort, "bughub_root": cfg.bughubRoot,
		"health_path": cfg.apiPrefix + "/health",
	})

	// Graceful stop on SIGTERM/SIGINT: finish the journal, remove the
	// ownership file, free the year port for the JavaScript handover.
	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGTERM, syscall.SIGINT)
	go func() {
		<-stop
		logLine("BUGHUB orchestrator stopping (go-bootstrap)", map[string]interface{}{
			"listen_port": cfg.listenPort,
		})
		httpServer.Close()
	}()
	if err := httpServer.Serve(listener); err != nil && err != http.ErrServerClosed {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator stopped with an error:", err)
		os.Exit(1)
	}
	os.Remove(cfg.ownerFile)
	logLine("BUGHUB orchestrator stopped (go-bootstrap); year port free", map[string]interface{}{
		"listen_port": cfg.listenPort,
	})
}
