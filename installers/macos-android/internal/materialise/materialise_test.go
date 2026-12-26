package materialise

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestInstallWithIdentityStoresVerbatim(t *testing.T) {
	root := t.TempDir()
	// Long, API-key-like ENV with characters beyond 62++ (?, =, %):
	// Douglas's ruling is no character or length constraint.
	env := strings.Repeat("Ab3-_?=%", 40)
	if _, err := InstallWithIdentity(root, "Douglas-", env); err != nil {
		t.Fatal(err)
	}
	for _, p := range []string{
		filepath.Join(root, Marker),
		filepath.Join(root, "bugworld_project_0", ".bughub/config/services_manifest.json"),
		filepath.Join(root, "bugworld_project_1", ".bughub/config/services_manifest.json"),
	} {
		data, err := os.ReadFile(p)
		if err != nil {
			t.Fatal(err)
		}
		var m Manifest
		if err := json.Unmarshal(data, &m); err != nil {
			t.Fatal(err)
		}
		if m.Username != "Douglas-" || m.ENV != env {
			t.Fatalf("%s: username=%q env len=%d, want verbatim", p, m.Username, len(m.ENV))
		}
	}
}

func TestInstallDefaults(t *testing.T) {
	root := t.TempDir()
	if _, err := Install(root); err != nil {
		t.Fatal(err)
	}
	data, err := os.ReadFile(filepath.Join(root, Marker))
	if err != nil {
		t.Fatal(err)
	}
	var m Manifest
	if err := json.Unmarshal(data, &m); err != nil {
		t.Fatal(err)
	}
	if m.Username != "x" || m.ENV != "0" {
		t.Fatalf("defaults username=%q env=%q, want x/0", m.Username, m.ENV)
	}
}
