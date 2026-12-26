package terminal

import (
	"os"
	"path/filepath"
	"strings"
	"testing"

	"bugworld/installers/internal/materialise"
)

func setup(t *testing.T) (*Session, string) {
	t.Helper()
	root := filepath.Join(t.TempDir(), "Bugworld")
	if _, err := materialise.InstallWithIdentity(root, "alice", "0"); err != nil {
		t.Fatal(err)
	}
	s := New(root, func() Info {
		return Info{Username: "alice", ENV: "0", ServersRunning: true}
	})
	return s, root
}

func TestHelpAndUnknown(t *testing.T) {
	s, _ := setup(t)
	out, _ := s.Exec("help")
	for _, c := range Commands() {
		if !strings.Contains(out, c) {
			t.Errorf("help missing %s", c)
		}
	}
	out, _ = s.Exec("rm -rf /")
	if !strings.Contains(out, "not a guided-terminal command") || !strings.Contains(out, "Nothing was run") {
		t.Errorf("rm not rejected: %s", out)
	}
	out, _ = s.Exec("python3 --version")
	if !strings.Contains(out, "Nothing was run") {
		t.Errorf("python3 not rejected: %s", out)
	}
}

func TestShellMetacharsRejected(t *testing.T) {
	s, _ := setup(t)
	for _, line := range []string{"ls; cat x", "ls | cat", "echo hi > file", "echo $(whoami)", "ls && pwd", "cat `x`"} {
		out, _ := s.Exec(line)
		if !strings.Contains(out, "Nothing was run") {
			t.Errorf("%q not rejected: %s", line, out)
		}
	}
	// Quoted punctuation in echo is fine.
	out, _ := s.Exec(`echo "Bugs are free !!!"`)
	if out != "Bugs are free !!!" {
		t.Errorf("echo quoted = %q", out)
	}
}

func TestLsCdPwdCatTree(t *testing.T) {
	s, _ := setup(t)
	out, _ := s.Exec("ls")
	if !strings.Contains(out, "bugworld_project_0/") || !strings.Contains(out, "bugworld_project_1/") {
		t.Errorf("ls root: %s", out)
	}
	out, _ = s.Exec("cd bugworld_project_0")
	if out != "/Bugworld/bugworld_project_0" {
		t.Errorf("cd = %s", out)
	}
	out, _ = s.Exec("pwd")
	if out != "/Bugworld/bugworld_project_0" {
		t.Errorf("pwd = %s", out)
	}
	out, _ = s.Exec("ls")
	if !strings.Contains(out, ".bughub/") || !strings.Contains(out, "dbug/") {
		t.Errorf("ls instance: %s", out)
	}
	out, _ = s.Exec("cat dbug/workspace/dashboard.html")
	if !strings.Contains(out, "Bugworld bugworld_project_0") {
		t.Errorf("cat dashboard: %s", out)
	}
	out, _ = s.Exec("cd ..")
	if out != "/Bugworld" {
		t.Errorf("cd .. = %s", out)
	}
	out, _ = s.Exec("tree bugworld_project_1")
	if !strings.Contains(out, "services_manifest.json") {
		t.Errorf("tree: %s", out)
	}
	out, _ = s.Exec("cd")
	if out != "/Bugworld" {
		t.Errorf("cd home = %s", out)
	}
}

func TestSandboxEscapesBlocked(t *testing.T) {
	s, root := setup(t)
	secret := filepath.Join(filepath.Dir(root), "secret.txt")
	if err := os.WriteFile(secret, []byte("top secret"), 0o644); err != nil {
		t.Fatal(err)
	}
	for _, line := range []string{
		"cat ../secret.txt",
		"cat ../../etc/passwd",
		"ls ..",
		"cd ..",
		"cd ../..",
		"cat /etc/passwd",
		"ls /data/data",
		"tree ..",
	} {
		out, _ := s.Exec(line)
		if strings.Contains(out, "top secret") || strings.Contains(out, "root:") {
			t.Errorf("%q leaked outside sandbox: %s", line, out)
		}
		if !strings.Contains(out, "outside") && !strings.Contains(out, "no such") {
			t.Errorf("%q not clearly rejected: %s", line, out)
		}
	}
	// Symlink escape.
	link := filepath.Join(root, "escape")
	if err := os.Symlink(filepath.Dir(root), link); err == nil {
		out, _ := s.Exec("cat escape/secret.txt")
		if strings.Contains(out, "top secret") || !strings.Contains(out, "outside") {
			t.Errorf("symlink escape not blocked: %s", out)
		}
		out, _ = s.Exec("ls escape")
		if strings.Contains(out, "secret.txt") {
			t.Errorf("symlink ls leaked: %s", out)
		}
	}
}

func TestCatCapsAndBinary(t *testing.T) {
	s, root := setup(t)
	big := filepath.Join(root, "big.txt")
	if err := os.WriteFile(big, []byte(strings.Repeat("a", maxCatBytes+5000)), 0o644); err != nil {
		t.Fatal(err)
	}
	out, _ := s.Exec("cat big.txt")
	if !strings.Contains(out, "truncated") || len(out) > maxCatBytes+200 {
		t.Errorf("cat cap failed, len=%d", len(out))
	}
	bin := filepath.Join(root, "bin.dat")
	if err := os.WriteFile(bin, []byte{0x7f, 'E', 'L', 'F', 0, 1, 2}, 0o644); err != nil {
		t.Fatal(err)
	}
	out, _ = s.Exec("cat bin.dat")
	if !strings.Contains(out, "binary") {
		t.Errorf("binary not detected: %s", out)
	}
}

func TestPortsStatusManifestWhoamiLessons(t *testing.T) {
	s, _ := setup(t)
	out, _ := s.Exec("ports")
	for _, want := range []string{"5026", "5005", "5004", "5126", "5105", "5104", "running"} {
		if !strings.Contains(out, want) {
			t.Errorf("ports missing %s: %s", want, out)
		}
	}
	out, _ = s.Exec("whoami")
	if !strings.Contains(out, "alice") {
		t.Errorf("whoami: %s", out)
	}
	out, _ = s.Exec("manifest")
	if !strings.Contains(out, "alice") || !strings.Contains(out, "bugworld_project_0") {
		t.Errorf("manifest: %s", out)
	}
	out, _ = s.Exec("status")
	if !strings.Contains(out, "running") {
		t.Errorf("status: %s", out)
	}
	out, _ = s.Exec("lessons")
	if !strings.Contains(out, "1.") || !strings.Contains(out, "ls") {
		t.Errorf("lessons: %s", out)
	}
	_, clear := s.Exec("clear")
	if !clear {
		t.Error("clear did not signal clear")
	}
}

func TestNotMaterialised(t *testing.T) {
	root := filepath.Join(t.TempDir(), "Bugworld")
	s := New(root, nil)
	out, _ := s.Exec("ls")
	if !strings.Contains(out, "Materialise") {
		t.Errorf("ls before materialise: %s", out)
	}
	out, _ = s.Exec("help")
	if !strings.Contains(out, "ls") {
		t.Errorf("help before materialise: %s", out)
	}
	out, _ = s.Exec("manifest")
	if !strings.Contains(out, "Materialise") {
		t.Errorf("manifest before materialise: %s", out)
	}
}
