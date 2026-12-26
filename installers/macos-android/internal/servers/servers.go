// Package servers runs the six Bugworld scenario-two localhost servers
// inside the Android app: Orchestrator, UBI and UCI for each of
// bugworld_project_0 (dominant) and bugworld_project_1 (subsidiary).
//
// Stage two: an Android foreground service (BugworldService, started
// from the app screen) keeps the process, and therefore these
// goroutines, alive while the app is backgrounded or the screen is
// off. That background running is phone-tested stage by stage; do
// not claim it beyond the recorded proof.
package servers

import (
	"context"
	"encoding/json"
	"fmt"
	"net"
	"net/http"
	"sync"
	"time"
)

// Endpoint is one of the six localhost servers.
type Endpoint struct {
	Instance string `json:"instance"`
	Role     string `json:"role"`
	Service  string `json:"service"`
	Port     int    `json:"port"`
}

// URL returns the localhost URL for the endpoint.
func (e Endpoint) URL() string {
	return fmt.Sprintf("http://127.0.0.1:%d/", e.Port)
}

// Endpoints returns the six scenario-two endpoints, shifted by
// portOffset (0 for the real ports; tests use an offset).
func Endpoints(portOffset int) []Endpoint {
	var out []Endpoint
	instances := []struct {
		name string
		role string
		base int
	}{
		{"bugworld_project_0", "dominant", 0},
		{"bugworld_project_1", "subsidiary", 100},
	}
	services := []struct {
		name string
		port int
	}{
		{"Orchestrator", 5026},
		{"UBI", 5005},
		{"UCI", 5004},
	}
	for _, in := range instances {
		for _, svc := range services {
			out = append(out, Endpoint{
				Instance: in.name,
				Role:     in.role,
				Service:  svc.name,
				Port:     svc.port + in.base + portOffset,
			})
		}
	}
	return out
}

// Manager owns the six running HTTP servers.
type Manager struct {
	mu        sync.Mutex
	offset    int
	running   bool
	servers   []*http.Server
	endpoints []Endpoint
}

// NewManager returns a manager for the real ports plus portOffset.
func NewManager(portOffset int) *Manager {
	return &Manager{offset: portOffset, endpoints: Endpoints(portOffset)}
}

// Running reports whether the servers are up.
func (m *Manager) Running() bool {
	m.mu.Lock()
	defer m.mu.Unlock()
	return m.running
}

// Start binds all six localhost ports and serves in the background.
// If any port cannot be bound, everything started so far is closed
// and an error naming the port is returned.
func (m *Manager) Start() error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.running {
		return fmt.Errorf("servers already running")
	}
	var started []*http.Server
	for _, ep := range m.endpoints {
		ln, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", ep.Port))
		if err != nil {
			for _, s := range started {
				_ = s.Close()
			}
			return fmt.Errorf("%s %s port %d: %w", ep.Instance, ep.Service, ep.Port, err)
		}
		srv := &http.Server{
			Handler:           handler(ep),
			ReadHeaderTimeout: 5 * time.Second,
		}
		started = append(started, srv)
		go func() { _ = srv.Serve(ln) }()
	}
	m.servers = started
	m.running = true
	return nil
}

// Stop shuts all six servers down and frees their ports.
func (m *Manager) Stop() error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if !m.running {
		return fmt.Errorf("servers are not running")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	var firstErr error
	for _, s := range m.servers {
		if err := s.Shutdown(ctx); err != nil && firstErr == nil {
			firstErr = err
		}
	}
	m.servers = nil
	m.running = false
	return firstErr
}

// Status returns a human-readable summary for the app screen.
func (m *Manager) Status() string {
	m.mu.Lock()
	running := m.running
	m.mu.Unlock()
	if !running {
		return "Servers stopped. Tap Start servers after Materialise."
	}
	s := "Six localhost servers running inside the app:\n"
	for _, ep := range m.endpoints {
		s += fmt.Sprintf("%s %s %s\n", ep.Instance, ep.Service, ep.URL())
	}
	s += "Localhost only. They keep running in the background with " +
		"a BUGWORLD notification, even on the home screen or with the " +
		"screen off. Tap Stop servers to stop them. Bugs are free !!!"
	return s
}

func handler(ep Endpoint) http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(map[string]any{
			"status":   "ok",
			"app":      "BUGWORLD",
			"instance": ep.Instance,
			"role":     ep.Role,
			"service":  ep.Service,
			"port":     ep.Port,
			"motto":    "Bugs are free !!!",
		})
	})
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		fmt.Fprintf(w, "<!doctype html><title>BUGWORLD %s %s</title>"+
			"<h1>BUGWORLD</h1><p>%s (%s) %s server on localhost port %d.</p>"+
			"<p>Scenario two, stage two: servers inside the app, running in the background, "+
			"localhost only.</p><p>Bugs are free !!!</p>\n",
			ep.Instance, ep.Service, ep.Instance, ep.Role, ep.Service, ep.Port)
	})
	return mux
}
