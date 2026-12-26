// Package terminal is the guided in-app terminal for the Android
// BUGWORLD app (stage B of the learning path, Douglas 2026-12-26:
// "let's do it within our own application").
//
// It is NOT a shell. There is no exec of arbitrary binaries, no
// network, and no access outside the app-private Bugworld sandbox
// root. Only the allowlisted commands below run, each implemented
// in Go against the sandbox filesystem. Path traversal (.., absolute
// paths outside the virtual /Bugworld root, symlinks escaping the
// sandbox) is rejected. Shell metacharacters are rejected: one
// friendly command at a time.
//
// Honest limit: this terminal alone cannot install Python or
// TypeScript dependencies. That needs embedded runtimes / a
// userland, which is a later stage; see
// docs/terminal-options-2026-12-26.md.
package terminal

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"

	"bugworld/installers/internal/materialise"
	"bugworld/installers/internal/servers"
)

const (
	maxCatBytes  = 32 * 1024
	maxLsEntries = 200
	maxTreeDepth = 4
	maxTreeItems = 300
)

// Info is the live app state the terminal reports on.
type Info struct {
	Username       string
	ENV            string
	ServersRunning bool
}

// Session is one guided-terminal session rooted at the sandbox.
type Session struct {
	Root string
	Info func() Info
	cwd  string // slash-separated path relative to Root; "" is the root
}

// New returns a session rooted at root (the app-private Bugworld dir).
func New(root string, info func() Info) *Session {
	if info == nil {
		info = func() Info { return Info{Username: "x", ENV: "0"} }
	}
	return &Session{Root: root, Info: info}
}

// Prompt is the virtual prompt, e.g. "bugworld:/Bugworld$ ".
func (s *Session) Prompt() string {
	return "bugworld:" + s.virtual(s.cwd) + "$ "
}

func (s *Session) virtual(rel string) string {
	if rel == "" {
		return "/Bugworld"
	}
	return "/Bugworld/" + rel
}

// Commands lists the allowlisted command names.
func Commands() []string {
	return []string{"help", "ls", "pwd", "cd", "cat", "tree",
		"ports", "status", "manifest", "echo", "clear", "whoami",
		"lessons"}
}

const helpText = `Guided terminal — safe commands only, inside your Bugworld.
  help            this list (help <command> for one command)
  ls [path]       list a folder
  pwd             where am I?
  cd [path]       move to a folder (cd .. goes up, cd alone = home)
  cat <file>      show a text file
  tree [path]     show the folder tree
  ports           the six localhost servers and their ports
  status          servers + username/ENV summary
  manifest        your install manifest (username, ENV, instances)
  whoami          your username and ENV
  echo <words>    print words back
  lessons         the first lessons to try
  clear           clear the terminal
One command at a time. Nothing here can leave your Bugworld
sandbox, run other programs, or use the network.
Bugs are free !!!`

var commandHelp = map[string]string{
	"help":     "help [command] — list commands, or explain one.",
	"ls":       "ls [path] — list a folder. Folders end with /. Try: ls, ls bugworld_project_0",
	"pwd":      "pwd — print the folder you are in.",
	"cd":       "cd [path] — change folder. cd .. goes up one, cd alone goes home (/Bugworld).",
	"cat":      "cat <file> — show a text file (first 32 KB). Try: cat bugworld_project_0/.bughub/config/services_manifest.json",
	"tree":     "tree [path] — show folders and files as a tree, a few levels deep.",
	"ports":    "ports — the six localhost servers (Orchestrator, UBI, UCI for each instance).",
	"status":   "status — are the servers running? Plus your username and ENV.",
	"manifest": "manifest — the install manifest recorded at Materialise.",
	"whoami":   "whoami — your username and ENV answers.",
	"echo":     "echo <words> — print words back. Try: echo Bugs are free !!!",
	"lessons":  "lessons — the first five lessons to try in order.",
	"clear":    "clear — clear the terminal output.",
}

const lessonsText = `First lessons — type each command, or tap an example:
  1. ls                     see your Bugworld folders
  2. tree bugworld_project_0   explore the dominant instance
  3. manifest               your username, ENV and planned ports
  4. ports                  the six localhost servers
  5. cd bugworld_project_0  then pwd, ls, cd .. to come back
Then try: cat bugworld_project_0/dbug/workspace/dashboard.html
and: echo Bugs are free !!!`

// Exec runs one command line. It returns the output to append
// (without the echoed command line) and whether to clear first.
func (s *Session) Exec(line string) (string, bool) {
	line = strings.TrimSpace(line)
	if line == "" {
		return "", false
	}
	args, err := tokenize(line)
	if err != nil {
		return err.Error(), false
	}
	if len(args) == 0 {
		return "", false
	}
	cmd, rest := args[0], args[1:]
	switch cmd {
	case "help":
		if len(rest) == 0 {
			return helpText, false
		}
		if h, ok := commandHelp[rest[0]]; ok {
			return h, false
		}
		return unknown(rest[0]), false
	case "clear":
		return "", true
	case "pwd":
		return s.virtual(s.cwd), false
	case "echo":
		return strings.Join(rest, " "), false
	case "whoami":
		in := s.Info()
		return fmt.Sprintf("username: %s\nENV: %s", in.Username, displayENV(in.ENV)), false
	case "lessons":
		return lessonsText, false
	case "ls":
		return s.ls(rest), false
	case "cd":
		return s.cd(rest), false
	case "cat":
		return s.cat(rest), false
	case "tree":
		return s.tree(rest), false
	case "ports":
		return s.ports(), false
	case "status":
		return s.status(), false
	case "manifest":
		return s.manifest(), false
	default:
		return unknown(cmd), false
	}
}

func unknown(cmd string) string {
	return fmt.Sprintf("Sorry, %q is not a guided-terminal command (yet).\n"+
		"Allowed: %s.\nType help for what each one does. "+
		"Nothing was run.", cmd, strings.Join(Commands(), ", "))
}

// tokenize splits a command line, honouring single/double quotes.
// Unquoted shell metacharacters are rejected: this is not a shell.
func tokenize(line string) ([]string, error) {
	var args []string
	var cur strings.Builder
	var quote rune
	inToken := false
	for _, r := range line {
		switch {
		case quote != 0:
			if r == quote {
				quote = 0
			} else {
				cur.WriteRune(r)
			}
		case r == '\'' || r == '"':
			quote = r
			inToken = true
		case r == ' ' || r == '\t':
			if inToken {
				args = append(args, cur.String())
				cur.Reset()
				inToken = false
			}
		case strings.ContainsRune(";|&<>`$\\", r):
			return nil, fmt.Errorf("Sorry, %q is shell punctuation and this guided terminal runs one safe command at a time. Nothing was run — type help.", string(r))
		default:
			cur.WriteRune(r)
			inToken = true
		}
	}
	if quote != 0 {
		return nil, fmt.Errorf("That quote is not closed. Nothing was run — type help.")
	}
	if inToken {
		args = append(args, cur.String())
	}
	return args, nil
}

// resolve maps a user path to (absolute fs path, clean rel path)
// inside the sandbox, or returns an error message. Absolute paths
// are only accepted in virtual form (/Bugworld/...).
func (s *Session) resolve(arg string) (string, string, error) {
	rel := s.cwd
	if arg != "" {
		switch {
		case arg == "/Bugworld" || arg == "/":
			rel = ""
		case strings.HasPrefix(arg, "/Bugworld/"):
			rel = strings.TrimPrefix(arg, "/Bugworld/")
		case strings.HasPrefix(arg, "/"):
			return "", "", fmt.Errorf("Sorry, %s is outside your Bugworld sandbox. Paths here start at /Bugworld — try ls.", arg)
		case filepath.IsAbs(arg):
			return "", "", fmt.Errorf("Sorry, that path is outside your Bugworld sandbox — try ls.")
		default:
			if rel == "" {
				rel = arg
			} else {
				rel = rel + "/" + arg
			}
		}
	}
	// Walk segments so ".." above the sandbox root is rejected
	// outright rather than silently clamped.
	var segs []string
	for _, seg := range strings.Split(rel, "/") {
		switch seg {
		case "", ".":
		case "..":
			if len(segs) == 0 {
				return "", "", fmt.Errorf("Sorry, that path goes above /Bugworld, outside your sandbox. Try ls.")
			}
			segs = segs[:len(segs)-1]
		default:
			segs = append(segs, seg)
		}
	}
	rel = strings.Join(segs, "/")
	abs := filepath.Join(s.Root, filepath.FromSlash(rel))
	// Symlink escape check for paths that exist.
	if real, err := filepath.EvalSymlinks(abs); err == nil {
		rootReal, err := filepath.EvalSymlinks(s.Root)
		if err != nil {
			rootReal = s.Root
		}
		if real != rootReal && !strings.HasPrefix(real, rootReal+string(filepath.Separator)) {
			return "", "", fmt.Errorf("Sorry, that path leads outside your Bugworld sandbox. Nothing was read.")
		}
	}
	return abs, rel, nil
}

func (s *Session) notMaterialised() (string, bool) {
	if _, err := os.Stat(s.Root); err != nil {
		return "Your Bugworld is not materialised yet. Tap Materialise Bugworld above, then try ls again.", true
	}
	return "", false
}

func (s *Session) ls(args []string) string {
	arg := ""
	for _, a := range args {
		if a == "-a" || a == "-l" || a == "-la" || a == "-al" {
			continue // accepted, listing already shows dotfiles
		}
		if strings.HasPrefix(a, "-") {
			return fmt.Sprintf("ls: unknown option %s. Try ls, or ls <folder>.", a)
		}
		if arg != "" {
			return "ls takes one folder at a time. Try: ls bugworld_project_0"
		}
		arg = a
	}
	if msg, no := s.notMaterialised(); no {
		return msg
	}
	abs, rel, err := s.resolve(arg)
	if err != nil {
		return err.Error()
	}
	info, err := os.Stat(abs)
	if err != nil {
		return fmt.Sprintf("ls: no such folder here: %s. Try ls to see what is here.", s.virtual(rel))
	}
	if !info.IsDir() {
		return info.Name() + "  (a file — try cat " + arg + ")"
	}
	entries, err := os.ReadDir(abs)
	if err != nil {
		return "ls: cannot read that folder."
	}
	sort.Slice(entries, func(i, j int) bool {
		if entries[i].IsDir() != entries[j].IsDir() {
			return entries[i].IsDir()
		}
		return entries[i].Name() < entries[j].Name()
	})
	if len(entries) == 0 {
		return s.virtual(rel) + " is empty."
	}
	var b strings.Builder
	for i, e := range entries {
		if i >= maxLsEntries {
			fmt.Fprintf(&b, "… and %d more (listing capped)\n", len(entries)-maxLsEntries)
			break
		}
		name := e.Name()
		if e.IsDir() {
			name += "/"
		}
		b.WriteString(name + "\n")
	}
	return strings.TrimRight(b.String(), "\n")
}

func (s *Session) cd(args []string) string {
	if len(args) > 1 {
		return "cd takes one folder at a time. Try: cd bugworld_project_0"
	}
	arg := ""
	if len(args) == 1 {
		arg = args[0]
	}
	if msg, no := s.notMaterialised(); no {
		return msg
	}
	abs, rel, err := s.resolve(arg)
	if err != nil {
		return err.Error()
	}
	info, err := os.Stat(abs)
	if err != nil {
		return fmt.Sprintf("cd: no such folder here: %s. Try ls first.", s.virtual(rel))
	}
	if !info.IsDir() {
		return fmt.Sprintf("cd: %s is a file, not a folder. Try cat %s", s.virtual(rel), arg)
	}
	s.cwd = rel
	return s.virtual(s.cwd)
}

func (s *Session) cat(args []string) string {
	if len(args) != 1 {
		return "cat needs one file. Try: cat bugworld_project_0/dbug/workspace/dashboard.html"
	}
	if msg, no := s.notMaterialised(); no {
		return msg
	}
	abs, rel, err := s.resolve(args[0])
	if err != nil {
		return err.Error()
	}
	info, err := os.Stat(abs)
	if err != nil {
		return fmt.Sprintf("cat: no such file here: %s. Try ls, or tree.", s.virtual(rel))
	}
	if info.IsDir() {
		return fmt.Sprintf("cat: %s is a folder. Try ls %s", s.virtual(rel), args[0])
	}
	f, err := os.Open(abs)
	if err != nil {
		return "cat: cannot read that file."
	}
	defer f.Close()
	buf := make([]byte, maxCatBytes+1)
	n, _ := f.Read(buf)
	data := buf[:n]
	for _, c := range data {
		if c == 0 {
			return fmt.Sprintf("cat: %s looks like a binary file (%d bytes), so it is not shown as text.", s.virtual(rel), info.Size())
		}
	}
	out := strings.TrimRight(string(data), "\n")
	if info.Size() > maxCatBytes {
		out += fmt.Sprintf("\n… truncated: showing first %d of %d bytes.", maxCatBytes, info.Size())
	}
	return out
}

func (s *Session) tree(args []string) string {
	if len(args) > 1 {
		return "tree takes one folder at a time. Try: tree bugworld_project_0"
	}
	arg := ""
	if len(args) == 1 {
		arg = args[0]
	}
	if msg, no := s.notMaterialised(); no {
		return msg
	}
	abs, rel, err := s.resolve(arg)
	if err != nil {
		return err.Error()
	}
	info, err := os.Stat(abs)
	if err != nil || !info.IsDir() {
		return fmt.Sprintf("tree: no such folder here: %s. Try ls.", s.virtual(rel))
	}
	var b strings.Builder
	b.WriteString(s.virtual(rel) + "\n")
	count := 0
	var walk func(dir, prefix string, depth int)
	walk = func(dir, prefix string, depth int) {
		if depth > maxTreeDepth || count >= maxTreeItems {
			return
		}
		entries, err := os.ReadDir(dir)
		if err != nil {
			return
		}
		sort.Slice(entries, func(i, j int) bool {
			if entries[i].IsDir() != entries[j].IsDir() {
				return entries[i].IsDir()
			}
			return entries[i].Name() < entries[j].Name()
		})
		for i, e := range entries {
			if count >= maxTreeItems {
				b.WriteString(prefix + "… (tree capped)\n")
				return
			}
			count++
			branch, next := "├── ", prefix+"│   "
			if i == len(entries)-1 {
				branch, next = "└── ", prefix+"    "
			}
			name := e.Name()
			if e.IsDir() {
				name += "/"
			}
			b.WriteString(prefix + branch + name + "\n")
			// Do not follow symlinks out of the sandbox.
			if e.IsDir() && e.Type()&os.ModeSymlink == 0 {
				walk(filepath.Join(dir, e.Name()), next, depth+1)
			}
		}
	}
	walk(abs, "", 1)
	return strings.TrimRight(b.String(), "\n")
}

func (s *Session) ports() string {
	in := s.Info()
	state := "not running — tap Start servers above"
	if in.ServersRunning {
		state = "running (localhost only)"
	}
	var b strings.Builder
	fmt.Fprintf(&b, "Six localhost servers, %s:\n", state)
	for _, ep := range servers.Endpoints(0) {
		fmt.Fprintf(&b, "  %s %s %s\n", ep.Instance, ep.Service, ep.URL())
	}
	return strings.TrimRight(b.String(), "\n")
}

func (s *Session) status() string {
	in := s.Info()
	state := "stopped"
	if in.ServersRunning {
		state = "running in the background (localhost only)"
	}
	return fmt.Sprintf("username: %s\nENV: %s\nservers: %s\nfolder: %s\n%s",
		in.Username, displayENV(in.ENV), state, s.virtual(s.cwd), s.ports())
}

func (s *Session) manifest() string {
	data, err := os.ReadFile(filepath.Join(s.Root, materialise.Marker))
	if err != nil {
		return "No manifest yet. Tap Materialise Bugworld above, then try manifest again."
	}
	var m materialise.Manifest
	if err := json.Unmarshal(data, &m); err != nil {
		return "The manifest could not be read."
	}
	var b strings.Builder
	fmt.Fprintf(&b, "product: %s\nversion: %s\ncreated: %s\nscenario: %s\nusername: %s\nENV: %s\n",
		m.Product, m.Version, m.CreatedAt, m.Scenario, m.Username, displayENV(m.ENV))
	for _, in := range m.Instances {
		fmt.Fprintf(&b, "%s (%s): Orchestrator %d, UBI %d, UCI %d\n",
			in.Name, in.Role, in.Ports.Orchestrator, in.Ports.UBI, in.Ports.UCI)
	}
	b.WriteString("Full manifest file: cat .bugworld-installer-marker.json")
	return b.String()
}

// displayENV truncates a very long ENV for display only; the full
// value stays in the manifest.
func displayENV(env string) string {
	r := []rune(env)
	if len(r) <= 60 {
		return env
	}
	return fmt.Sprintf("%s… (%d characters, stored in full in the manifest)", string(r[:60]), len(r))
}
