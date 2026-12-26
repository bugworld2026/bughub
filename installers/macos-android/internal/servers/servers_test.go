package servers

import (
	"encoding/json"
	"net/http"
	"testing"
	"time"
)

func TestSixServersStartHealthStop(t *testing.T) {
	m := NewManager(20000)
	if err := m.Start(); err != nil {
		t.Fatalf("start: %v", err)
	}
	if !m.Running() {
		t.Fatal("manager should report running")
	}
	client := &http.Client{Timeout: 2 * time.Second}
	for _, ep := range Endpoints(20000) {
		resp, err := client.Get(ep.URL() + "health")
		if err != nil {
			t.Fatalf("%s %s health: %v", ep.Instance, ep.Service, err)
		}
		var body map[string]any
		err = json.NewDecoder(resp.Body).Decode(&body)
		resp.Body.Close()
		if err != nil {
			t.Fatalf("%s %s decode: %v", ep.Instance, ep.Service, err)
		}
		if body["status"] != "ok" || body["service"] != ep.Service {
			t.Fatalf("%s %s unexpected health body: %v", ep.Instance, ep.Service, body)
		}
	}
	if err := m.Stop(); err != nil {
		t.Fatalf("stop: %v", err)
	}
	if m.Running() {
		t.Fatal("manager should report stopped")
	}
	// Ports must be free again: a fresh manager on the same ports starts.
	m2 := NewManager(20000)
	if err := m2.Start(); err != nil {
		t.Fatalf("restart after stop (ports not freed?): %v", err)
	}
	if err := m2.Stop(); err != nil {
		t.Fatalf("second stop: %v", err)
	}
}
