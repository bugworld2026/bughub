package main

import (
	"bufio"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strconv"
	"strings"

	"bugworld/installers/internal/materialise"
	"bugworld/installers/internal/run20scripts"
)

const version = "1.0.0.12"

func dashboardURLs(offset int) string {
	var b strings.Builder
	for i, base := range []int{5026, 5126} {
		for j, svc := range []string{"Orchestrator", "UBI", "UCI"} {
			port := base - []int{0, 21, 22}[j] + offset
			fmt.Fprintf(&b, "  bugworld_project_%d %s http://127.0.0.1:%d/\n", i, svc, port)
		}
	}
	return b.String()
}

func portOffset(args []string) int {
	for i, a := range args {
		if a == "--port-offset" && i+1 < len(args) {
			if n, err := strconv.Atoi(args[i+1]); err == nil {
				return n
			}
		}
		if strings.HasPrefix(a, "--port-offset=") {
			if n, err := strconv.Atoi(strings.TrimPrefix(a, "--port-offset=")); err == nil {
				return n
			}
		}
	}
	return 0
}

func usage() {
	fmt.Printf(`BUGWORLD version %s
Usage: BUGWORLD-Setup [--install|--delete] [script arguments...]
  --install          run embedded initialize_ipo_regime.v2.2-draft2.sh (proven RUN20)
  --delete           run embedded delete_ipo_regime.v2.2-draft2.sh (proven RUN20)
  --materialise-only materialise scenario-two structure only, no scripts, no servers
  --version          print version and embedded script hashes
Extra arguments are forwarded to the script, e.g.
  BUGWORLD-Setup --install --non-root --location "$HOME" --instances 2
  BUGWORLD-Setup --delete --project "$HOME/bugworld_project_0"
With no mode, an interactive menu is shown.
The installer asks username and ENV (environment, usual value 0).
ENV suggestion: the FSC62++ BUGWORLD Alphabet (a-z, 0-9, A-Z,
dash 63rd, underscore 64th), any length. Note: on desktop ENV is
part of paths, so the proven RUN20 script enforces FSC62++;
Android stores ENV in the manifest only, so there it is fully
open to any characters.
Note: the guided terminal added in v1.0.0.12 is an Android
learning feature; on macOS you already have a real Terminal.

Scenario two, six localhost servers (dashboards):
%sLocalhost only. They keep running in the background after install.
To stop and delete, run: BUGWORLD-Setup --delete
Bugs are free !!!
`, version, dashboardURLs(0))
}

func main() {
	args := os.Args[1:]
	mode := ""
	var forward []string
	for i, a := range args {
		switch a {
		case "--install":
			mode = "install"
			forward = args[i+1:]
		case "--delete":
			mode = "delete"
			forward = args[i+1:]
		case "--materialise-only":
			mode = "materialise"
			forward = args[i+1:]
		case "--version":
			ih := sha256.Sum256(run20scripts.Initialize)
			dh := sha256.Sum256(run20scripts.Delete)
			fmt.Printf("BUGWORLD version %s (%s/%s)\nembedded %s %d bytes sha256 %s\nembedded %s %d bytes sha256 %s\nBugs are free !!!\n",
				version, runtime.GOOS, runtime.GOARCH,
				run20scripts.InitializeName, len(run20scripts.Initialize), hex.EncodeToString(ih[:]),
				run20scripts.DeleteName, len(run20scripts.Delete), hex.EncodeToString(dh[:]))
			return
		case "--help", "-h":
			usage()
			return
		default:
			// Unknown leading args are forwarded to the initialize script.
			if mode == "" {
				mode = "install"
				forward = args[i:]
			}
		}
		if mode != "" {
			break
		}
	}
	if mode == "" {
		fmt.Printf("BUGWORLD\nVersion %s\n  [1] Install BUGWORLD (initialize, proven RUN20 script)\n  [2] Delete BUGWORLD project (proven RUN20 script)\n  [Q] Quit\nChoice: ", version)
		line, _ := bufio.NewReader(os.Stdin).ReadString('\n')
		switch strings.TrimSpace(line) {
		case "2":
			mode = "delete"
		case "1", "":
			mode = "install"
		default:
			fmt.Println("Quit, nothing done.")
			return
		}
	}
	if mode == "materialise" {
		root := ""
		for i, a := range forward {
			if a == "--location" && i+1 < len(forward) {
				root = forward[i+1]
			}
		}
		if root == "" {
			home, err := os.UserHomeDir()
			if err != nil {
				fmt.Fprintln(os.Stderr, err)
				os.Exit(1)
			}
			root = filepath.Join(home, "Bugworld")
		}
		if _, err := materialise.Install(root); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		fmt.Printf("BUGWORLD structure materialised in %s (materialise-only, servers NOT started)\nPlanned localhost dashboards:\n%sBugs are free !!!\n", root, dashboardURLs(0))
		return
	}
	// Extract both embedded scripts to a private per-run temp dir (0700),
	// mirroring the proven RUN20 Linux wrapper, then run with bash.
	dir, err := os.MkdirTemp("", "bugworld-setup-")
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	defer os.RemoveAll(dir)
	if err := os.Chmod(dir, 0o700); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	initPath := filepath.Join(dir, run20scripts.InitializeName)
	delPath := filepath.Join(dir, run20scripts.DeleteName)
	if err := os.WriteFile(initPath, run20scripts.Initialize, 0o700); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	if err := os.WriteFile(delPath, run20scripts.Delete, 0o700); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	script := initPath
	if mode == "delete" {
		script = delPath
	}
	cmd := exec.Command("bash", append([]string{script}, forward...)...)
	cmd.Stdin = os.Stdin
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	if err := cmd.Run(); err != nil {
		if ee, ok := err.(*exec.ExitError); ok {
			os.Exit(ee.ExitCode())
		}
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	if mode == "install" {
		fmt.Printf("\nBUGWORLD installed. Six localhost servers running in the background:\n%sLocalhost only. They keep running in the background; open a dashboard above in your browser.\nTo stop the servers and delete the structure, run: BUGWORLD-Setup --delete\nBugs are free !!!\n", dashboardURLs(portOffset(forward)))
	} else if mode == "delete" {
		fmt.Println("\nBUGWORLD servers stopped and marked structure deleted. Bugs are free !!!")
	}
}
