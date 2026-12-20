// BUGWORLD Windows installer — Bugs are free !!!
// Embeds initialize_ipo_regime.ps1 + delete_ipo_regime.ps1 (sandbox
// muse-productions-sandbox-2026-12-18, bughub 54c2b54), extracts to %TEMP%
// and runs via Windows PowerShell. Untested on Windows until 2026-12-20
// BUGBASE PC1. Free software; built with Go (free).
package main

import (
	_ "embed"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

//go:embed initialize_ipo_regime.ps1
var initializePS1 []byte

//go:embed delete_ipo_regime.ps1
var deletePS1 []byte

// readLineRaw reads one line byte-by-byte, unbuffered (RUN4): a
// buffered reader can read ahead and swallow input meant for the
// PowerShell script's own prompts; the final Press Enter to
// close reads one fresh line.
// final=true: accept CR alone as Enter. After the PowerShell child
// exits, the Windows console can be left in a mode where Enter sends
// only '\r' with no '\n' (PC1 RUN5: prompt shown, Enter did nothing,
// Douglas had to click X). The initial menu read keeps waiting for
// '\n' so the paired LF is not left for PowerShell's first prompt.
func readLineRaw(final bool) string {
	var buf []byte
	one := make([]byte, 1)
	for {
		n, err := os.Stdin.Read(one)
		if n > 0 {
			if one[0] == '\n' || (final && one[0] == '\r') {
				break
			}
			if one[0] == '\r' {
				continue
			}
			buf = append(buf, one[0])
		}
		if err != nil {
			break
		}
	}
	return string(buf)
}

func stdinIsTerminal() bool {
	fi, err := os.Stdin.Stat()
	return err == nil && (fi.Mode()&os.ModeCharDevice) != 0
}

func main() {
	fmt.Println("BUGWORLD Installer — Bugs are free !!!")
	fmt.Println("Pre-foundation. Untested on Windows until Sunday 2026-12-20 (BUGBASE PC1).")
	fmt.Println()
	mode := ""
	var extra []string
	for _, a := range os.Args[1:] {
		switch a {
		case "--delete", "/delete":
			mode = "delete"
		case "--install", "/install":
			mode = "install"
		case "--help", "/help", "/?":
			fmt.Println("Usage: BUGWORLD-Setup.exe [--install|--delete] [PowerShell script arguments...]")
			fmt.Println("  --install   run initialize_ipo_regime.ps1 (default, prompts)")
			fmt.Println("  --delete    run delete_ipo_regime.ps1")
			fmt.Println("  Extra arguments are forwarded, e.g. -NonRoot -NoOpen -Instances 2")
			return
		default:
			extra = append(extra, a)
		}
	}
	if mode == "" {
		fmt.Print("  [1] Install BUGWORLD (initialize)\n  [2] Delete BUGWORLD project\n  [Q] Quit\nChoice: ")
		line := readLineRaw(false)
		switch strings.TrimSpace(line) {
		case "2":
			mode = "delete"
		case "1", "":
			mode = "install"
		default:
			fmt.Println("Quit.")
			return
		}
	}
	dir, err := os.MkdirTemp("", "bugworld-installer-*")
	if err != nil {
		fmt.Println("ERROR:", err)
		os.Exit(1)
	}
	initPath := filepath.Join(dir, "initialize_ipo_regime.ps1")
	delPath := filepath.Join(dir, "delete_ipo_regime.ps1")
	if err := os.WriteFile(initPath, initializePS1, 0o600); err != nil {
		fmt.Println("ERROR:", err)
		os.Exit(1)
	}
	if err := os.WriteFile(delPath, deletePS1, 0o600); err != nil {
		fmt.Println("ERROR:", err)
		os.Exit(1)
	}
	defer os.RemoveAll(dir)
	fmt.Println("Extracted scripts to private per-run directory", dir)
	script := initPath
	if mode == "delete" {
		script = delPath
	}
	args := append([]string{"-NoProfile", "-ExecutionPolicy", "Bypass", "-File", script}, extra...)
	fmt.Println("Running: powershell.exe", strings.Join(args, " "))
	fmt.Println()
	cmd := exec.Command("powershell.exe", args...)
	cmd.Stdin, cmd.Stdout, cmd.Stderr = os.Stdin, os.Stdout, os.Stderr
	err = cmd.Run()
	code := 0
	if err != nil {
		if ee, ok := err.(*exec.ExitError); ok {
			code = ee.ExitCode()
		} else {
			fmt.Println("ERROR: could not start Windows PowerShell:", err)
			code = 1
		}
	}
	fmt.Printf("\nBUGWORLD %s finished with exit code %d.\n", mode, code)
	if len(extra) == 0 && stdinIsTerminal() {
		// Douglas ruling 2026-12-20: Enter closes the terminal, as
		// it used to. Typing CLOSE then Enter also closes.
		fmt.Print("Press Enter to close...")
		readLineRaw(true)
	}
	os.RemoveAll(dir)
	os.Exit(code)
}
