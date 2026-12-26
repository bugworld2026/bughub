package materialise

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"time"
)

const Marker = ".bugworld-installer-marker.json"

type Instance struct {
	Name  string `json:"name"`
	Role  string `json:"role"`
	Ports struct {
		Orchestrator int `json:"orchestrator"`
		UBI          int `json:"ubi_unelevated"`
		UCI          int `json:"uci_unelevated"`
	} `json:"planned_ports"`
	ServersStarted bool `json:"servers_started"`
}

type Manifest struct {
	Product   string `json:"product"`
	Version   string `json:"version"`
	CreatedAt string `json:"created_at"`
	Scenario  string `json:"scenario"`
	// Username and ENV are the new user's answers, stored verbatim.
	// Douglas's ruling 2026-12-26: ENV as open as possible — any
	// characters (62++ suggested, not a constraint; ?, =, % etc
	// welcome) and any length within reason (may look like a long
	// API key). No validation is applied here.
	Username  string     `json:"username"`
	ENV       string     `json:"env"`
	Note      string     `json:"note"`
	Instances []Instance `json:"instances"`
}

func manifest(username, env string) Manifest {
	m := Manifest{Product: "BUGWORLD", Version: "macos-android-first-instance-2026-12-26",
		CreatedAt: time.Now().UTC().Format(time.RFC3339), Scenario: "scenario_two_two_instances",
		Username: username, ENV: env,
		Note: "Structure materialised only; six servers NOT started by this installer. Bugs are free !!!"}
	for i, role := range []string{"dominant", "subsidiary"} {
		var in Instance
		in.Name = fmt.Sprintf("bugworld_project_%d", i)
		in.Role = role
		in.Ports.Orchestrator = 5026 + i*100
		in.Ports.UBI = 5005 + i*100
		in.Ports.UCI = 5004 + i*100
		m.Instances = append(m.Instances, in)
	}
	return m
}

// Install materialises with the desktop-proof defaults (username
// "x", ENV "0"). InstallWithIdentity stores the given answers
// verbatim, with no character or length validation.
func Install(root string) (string, error) {
	return InstallWithIdentity(root, "x", "0")
}

func InstallWithIdentity(root, username, env string) (string, error) {
	m := manifest(username, env)
	data, _ := json.MarshalIndent(m, "", "  ")
	for _, in := range m.Instances {
		for _, sub := range []string{".bughub/config", ".bughub/db", "dbug/team", "dbug/group", "dbug/forum", "dbug/space", "dbug/cassette", "dbug/channel", "dbug/workspace/docs"} {
			if err := os.MkdirAll(filepath.Join(root, in.Name, sub), 0o755); err != nil {
				return "", err
			}
		}
		if err := os.WriteFile(filepath.Join(root, in.Name, ".bughub/config/services_manifest.json"), data, 0o644); err != nil {
			return "", err
		}
		dash := fmt.Sprintf("<!doctype html><title>Bugworld %s</title><h1>Bugworld %s (%s)</h1><p>Planned ports: Orchestrator %d, UBI %d, UCI %d. Servers not started by this installer.</p><p>Bugs are free !!!</p>\n", in.Name, in.Name, in.Role, in.Ports.Orchestrator, in.Ports.UBI, in.Ports.UCI)
		if err := os.WriteFile(filepath.Join(root, in.Name, "dbug/workspace/dashboard.html"), []byte(dash), 0o644); err != nil {
			return "", err
		}
	}
	if err := os.WriteFile(filepath.Join(root, Marker), data, 0o644); err != nil {
		return "", err
	}
	return root, nil
}

func Delete(root string) error {
	if _, err := os.Stat(filepath.Join(root, Marker)); err != nil {
		return fmt.Errorf("refusing to delete %s: no %s marker", root, Marker)
	}
	for _, name := range []string{"bugworld_project_0", "bugworld_project_1", Marker} {
		if err := os.RemoveAll(filepath.Join(root, name)); err != nil {
			return err
		}
	}
	return nil
}
