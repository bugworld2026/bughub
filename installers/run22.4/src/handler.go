// handler.go — Bug World IPO regime Go handler (v2.3 draft1, 2026-12-27).
//
// Love's ruling 2026-12-27: in the IPO (Initial Probationary
// Onboarding) phase the service is NOT started with mcp/server.py,
// because a new user may not have Python installed. The sibling
// go/handler.go beside mcp/server.py is the server that runs in IPO.
// server.py is still materialised for conformity and for the later
// pre-foundation -> first foundation transition, when MCP precedence
// is expected to return on Windows/Linux/macOS (Android: Go always).
//
// Same contracts as server.py, standard library only, no modules to
// fetch: legacy framed TCP (4-byte big-endian length + JSON, one
// message per connection, FORCE_ATA_CLI -> ata_complete), HTTP
// GET /health and / identity, POST /mcp JSON-RPC initialize/ping,
// CORS/OPTIONS, boss registration ping + heartbeat to the
// Orchestrator POST /bughub/v1/mcp-servers/heartbeat. Role, ports and
// boss address come from the environment the installer sets
// (BUGWORLD_NODE_ROLE, BUGWORLD_UBI_PORT / BUGWORLD_UCI_PORT,
// BUGWORLD_ORCHESTRATOR_PORT / BUGWORLD_ORCHESTRATOR_URL,
// BUGWORLD_INSTANCE_ID, GUID_BA, GUID_CA, BUGWORLD_HEARTBEAT_SECONDS),
// falling back to the generic bootstrap ports by role ending
// (UBI 5005, UCI 5004, then 2020, 2010, 2000; canonical anchors
// 2005/2004 are never bound). Nothing installation-specific is baked
// in (PSP), so this file is byte-identical for UBI and UCI.
//
// Known draft limitation: unlike server.py this handler does not
// write mcp_activations rows in bugbase.db (Go standard library has
// no SQLite driver and no module may be fetched cold-start). The
// installer records Grade 0.2 after health verification and the boss
// heartbeat records liveness in the Orchestrator, as before.
package main

import (
	"bufio"
	"bytes"
	"encoding/binary"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"os/signal"
	"strconv"
	"strings"
	"syscall"
	"time"
)

var (
	role      = envOr("BUGWORLD_NODE_ROLE", "UBI")
	startedAt = time.Now().UTC().Format("2006-01-02T15:04:05.000Z")
	boundPort int
)

func envOr(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func bootstrapPorts() []int {
	override := os.Getenv("BUGWORLD_PORT")
	if override == "" {
		if role == "UCI" {
			override = os.Getenv("BUGWORLD_UCI_PORT")
		} else {
			override = os.Getenv("BUGWORLD_UBI_PORT")
		}
	}
	if override != "" {
		if p, err := strconv.Atoi(override); err == nil {
			return []int{p}
		}
	}
	if role == "UCI" {
		return []int{5004, 2020, 2010, 2000}
	}
	return []int{5005, 2020, 2010, 2000}
}

func identity() map[string]interface{} {
	canonical, ending := 2005, 5
	if role == "UCI" {
		canonical, ending = 2004, 4
	}
	return map[string]interface{}{
		"status": "ok", "service": "activate-" + strings.ToLower(role) + "-node",
		"node": role, "elevation": "unelevated", "mode": "activate",
		"phase": "pre-foundation", "host": "127.0.0.1", "port": boundPort,
		"canonical_port": canonical, "port_ending": ending,
		"port_ending_label": fmt.Sprintf("%02d", ending),
		"pid":               os.Getpid(), "started_at": startedAt,
		"instance_id": os.Getenv("BUGWORLD_INSTANCE_ID"),
		"guid_ba":     os.Getenv("GUID_BA"), "guid_ca": os.Getenv("GUID_CA"),
		"handler": "go", "ipo_precedence": "go",
		"mcp_server_py": "materialised_not_started_in_ipo",
	}
}

func bossURL() string {
	if u := os.Getenv("BUGWORLD_ORCHESTRATOR_URL"); u != "" {
		return strings.TrimRight(u, "/")
	}
	if p := os.Getenv("BUGWORLD_ORCHESTRATOR_PORT"); p != "" {
		return "http://127.0.0.1:" + p
	}
	return ""
}

func pingBoss(event string) {
	base := bossURL()
	if base == "" {
		return
	}
	payload := identity()
	payload["event"] = event
	payload["health"] = "ok"
	payload["server_key"] = fmt.Sprintf("%s:%d", role, boundPort)
	body, _ := json.Marshal(payload)
	client := &http.Client{Timeout: 3 * time.Second}
	resp, err := client.Post(base+"/bughub/v1/mcp-servers/heartbeat",
		"application/json", bytes.NewReader(body))
	if err != nil {
		fmt.Printf("boss %s failed: %v\n", event, err)
		return
	}
	io.Copy(io.Discard, resp.Body)
	resp.Body.Close()
	fmt.Printf("boss %s ok -> %s\n", event, base)
}

func bossLoop() {
	interval := 15.0
	if v, err := strconv.ParseFloat(os.Getenv("BUGWORLD_HEARTBEAT_SECONDS"), 64); err == nil && v > 0 {
		interval = v
	}
	pingBoss("register")
	for {
		time.Sleep(time.Duration(interval * float64(time.Second)))
		pingBoss("heartbeat")
	}
}

const corsHeaders = "Access-Control-Allow-Origin: *\r\n" +
	"Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n" +
	"Access-Control-Allow-Headers: Content-Type\r\n"

func sendHTTP(conn net.Conn, code int, obj interface{}) {
	body, _ := json.Marshal(obj)
	fmt.Fprintf(conn, "HTTP/1.1 %d OK\r\nContent-Type: application/json\r\n"+
		"Content-Length: %d\r\n%sConnection: close\r\n\r\n%s",
		code, len(body), corsHeaders, body)
}

func handleHTTP(conn net.Conn, reader *bufio.Reader) {
	line, err := reader.ReadString('\n')
	if err != nil {
		return
	}
	parts := strings.Fields(line)
	method, path := "", "/"
	if len(parts) > 0 {
		method = parts[0]
	}
	if len(parts) > 1 {
		path = strings.Split(parts[1], "?")[0]
	}
	length := 0
	for {
		h, err := reader.ReadString('\n')
		if err != nil || h == "\r\n" || h == "\n" {
			break
		}
		if strings.HasPrefix(strings.ToLower(h), "content-length:") {
			length, _ = strconv.Atoi(strings.TrimSpace(h[len("content-length:"):]))
		}
	}
	body := make([]byte, length)
	if length > 0 {
		io.ReadFull(reader, body)
	}
	switch {
	case method == "OPTIONS":
		fmt.Fprintf(conn, "HTTP/1.1 204 No Content\r\n%sContent-Length: 0\r\nConnection: close\r\n\r\n", corsHeaders)
	case (method == "GET" || method == "HEAD") && (path == "/health" || path == "/"):
		sendHTTP(conn, 200, identity())
	case method == "POST" && path == "/mcp":
		var msg map[string]interface{}
		json.Unmarshal(body, &msg)
		id := msg["id"]
		switch msg["method"] {
		case "initialize":
			sendHTTP(conn, 200, map[string]interface{}{
				"jsonrpc": "2.0", "id": id, "result": map[string]interface{}{
					"protocolVersion": "pre-foundation-stub",
					"serverInfo": map[string]interface{}{
						"name": "activate-" + strings.ToLower(role) + "-node", "version": "0.1.0"},
					"capabilities": map[string]interface{}{}, "bugworld": identity()}})
		case "ping":
			sendHTTP(conn, 200, map[string]interface{}{
				"jsonrpc": "2.0", "id": id, "result": identity()})
		default:
			sendHTTP(conn, 200, map[string]interface{}{
				"jsonrpc": "2.0", "id": id, "error": map[string]interface{}{
					"code": -32601, "message": "Method not found (pre-foundation stub)"}})
		}
	default:
		sendHTTP(conn, 404, map[string]interface{}{
			"status": "not_found", "service": "activate-" + strings.ToLower(role) + "-node", "path": path})
	}
}

func handleFramed(conn net.Conn, reader *bufio.Reader) {
	header := make([]byte, 4)
	if _, err := io.ReadFull(reader, header); err != nil {
		return
	}
	length := binary.BigEndian.Uint32(header)
	if length > 1048576 {
		return
	}
	body := make([]byte, length)
	if _, err := io.ReadFull(reader, body); err != nil {
		return
	}
	var request map[string]interface{}
	json.Unmarshal(body, &request)
	status := "ok"
	if request["action"] == "FORCE_ATA_CLI" {
		status = "ata_complete"
	}
	reply, _ := json.Marshal(map[string]interface{}{"status": status, "port": boundPort})
	var out bytes.Buffer
	binary.Write(&out, binary.BigEndian, uint32(len(reply)))
	out.Write(reply)
	conn.Write(out.Bytes())
}

func handle(conn net.Conn) {
	defer conn.Close()
	conn.SetDeadline(time.Now().Add(10 * time.Second))
	reader := bufio.NewReader(conn)
	peek, err := reader.Peek(4)
	if err != nil {
		return // empty connection: close, keep serving (server.py parity)
	}
	head := string(peek)
	if strings.HasPrefix(head, "GET ") || strings.HasPrefix(head, "POST") ||
		strings.HasPrefix(head, "OPTI") || strings.HasPrefix(head, "HEAD") {
		handleHTTP(conn, reader)
		return
	}
	handleFramed(conn, reader)
}

func main() {
	var listener net.Listener
	for _, port := range bootstrapPorts() {
		l, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", port))
		if err == nil {
			listener, boundPort = l, port
			break
		}
	}
	if listener == nil {
		fmt.Printf("UNELEVATED_%s could not bind any bootstrap port %v\n", role, bootstrapPorts())
		os.Exit(1)
	}
	go bossLoop()
	signals := make(chan os.Signal, 1)
	signal.Notify(signals, syscall.SIGTERM, syscall.SIGINT)
	go func() {
		<-signals
		fmt.Printf("UNELEVATED_%s Go handler stopping gracefully on port %d\n", role, boundPort)
		listener.Close()
		os.Exit(0)
	}()
	// The installer reads the bound port from this exact line.
	fmt.Printf("UNELEVATED_%s listening on 127.0.0.1:%d\n", role, boundPort)
	for {
		conn, err := listener.Accept()
		if err != nil {
			return
		}
		go handle(conn)
	}
}
