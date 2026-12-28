// bugworld-generator.go — the Bug World generation helper (RUN22.4,
// v2.5-draft5, Python generation gate).
//
// One inspectable, standard-library-only Go file. It is shipped the
// same way as handler.go / orchestrator.go: a verified prebuilt binary
// (bugworld-generator, extracted as bugworld-generator.bin by the
// wrapper) beside this source, so a new user can read exactly what
// will run before trusting it. The initialize/delete scripts keep the
// orchestration, prompts, templates and purge safety semantics; every
// embedded Python/Node helper block they used to run is a subcommand
// here with the same inputs, outputs and exit codes as closely as
// feasible, so a machine with no Python, no Node and no Go can still
// initialize IPO to Grade 0.2 (Love's ruling, 2026-12-27/28).
//
// Database timing is journal-first (Love's ruling, 2026-12-28):
// bugbase.db is created at the combined Python+Node toolchain
// handover, not required at Grade 0. Anything the old blocks wrote
// into a client/pair bugbase.db is recorded here as a versioned JSON
// journal entry (see journal-append) for the handover importer.
// Go's standard library has no SQLite driver, and none is vendored.
//
// Subcommands (arguments exactly as the old embedded blocks took
// them, unless a deviation is noted):
//
//	sha256 <file>                     hex digest on stdout
//	guid                              fresh 22-char FSC62 identifier
//	uuid                              fresh random UUID (v4)
//	json-escape <string>              JSON-escaped contents, no quotes
//	b64-decode <out-file>             base64 on stdin -> file
//	port-free <port>                  exit 0 iff 127.0.0.1:<port> binds
//	declared-port <bughub.json>       control.listen_port or nothing
//	declared-hierarchy <bughub.json>  "role rank=N dominant=ROOT" line
//	canonical-json <base> [ending]    canonical services map JSON
//	machine-scan [init|delete]        whole-machine hierarchy scan;
//	                                  env BUGWORLD_SCAN_* as before.
//	                                  init = initialize variant
//	                                  (cloud pruning + dominance/
//	                                  authority verdicts); delete =
//	                                  delete variant (empty wrapper
//	                                  reporting, no authority); no
//	                                  argument = superset of both
//	                                  (the .sh pair calls it bare)
//	find-runtime <workspace> [port]   runtime config path or nothing.
//	                                  Port omitted (delete shape):
//	                                  derive Orchestrator port from the
//	                                  pair's bughub.json. Port given
//	                                  (initialize shape, 0 = no
//	                                  preference): match that port.
//	existing-info <pair-dir> <year>   orch=/ubi=/uci=/ubi_pts=/...
//	journal-root <journal.json>       its bughub_root, or empty line
//	runtime-config <17 args>          write bugworld_runtime.json +
//	                                  bugworld-runtime.js mirror
//	render-tutorials <path> <index-href> <rel-config-dir>
//	write-index <index.html> <top-name> <href-style> <self-pair>
//	                                  instance lines on stdin:
//	                                  pair|role|rank|parent|ubi|orch|
//	                                  parent_root|uci
//	link-check <workspace> [index-href]
//	dashboard-config <dashboard.html> <index-href> <runtime-js-rel>
//	purge-listeners <timeout> <ports...>  port|address|pid lines;
//	                                  exit 2 + __PURGE_ERROR__ line
//	                                  when no probe can answer
//	listeners <port>                  address|pid lines
//	health-signature <port> <pid> <timeout-seconds>
//	descendants <pid> [all]           space-separated descendant PIDs.
//	                                  Default = purge shape (PID > 4,
//	                                  de-duplicated, ps fallback off
//	                                  Linux; both scripts call it
//	                                  bare); "all" = old delete shape
//	rollback-stop <project-root>      stop processes provably inside
//	binding <path> <pair> <ubi-req> <ubi> <orch-req> <orch>
//	        <uci-req> <uci>           write port-binding.json
//	manifest-entries hierarchy <dominant-root> <dominant-port>
//	        <top-role> <project-root> <top-name> <env>
//	manifest-entries supervisor <project-root> <top-name>
//	                                  (mode word optional: 6 bare
//	                                  args = hierarchy, 2 = supervisor)
//	                                  both read pair|role|rank|parent|
//	                                  ubi|orch|parent_root|uci lines
//	                                  on stdin (the two old blocks)
//	hierarchy-json <role> <rank> <dom-root> <dom-port> <par-root>
//	        <par-port> <project> <top> <total>
//	grade0 <journal> <mirror-journal|-> <instance-id> <UBI|UCI>
//	        <role> <base> <type> <pts> <grade> <evidence> <dbug-root>
//	                                  journal-first form of the old
//	                                  node:sqlite grade0_record: the
//	                                  first two args were client/pair
//	                                  bugbase.db paths; pass journal
//	                                  paths instead (a .db path is
//	                                  also accepted and its journal is
//	                                  written beside it). Same OK line.
//	alloc-year <portAllocator.js> <base-port>
//	package-has-deps <package.json>   exit 0 iff dependencies present
//	pts <dbug-root> <base-name> <env> <guid_ba>
//	                                  create + print the PTS server.py
//	                                  path (classification + OCCR)
//	records <manifest> <client-journal> <uci-port> <ubi-port>
//	        <orch-port> <uci-started> <quiet> <guid_ba> <guid_ca>
//	        [pair-index] [role] [project] [ubi-started]
//	        [orch-started] [ubi-grade] [uci-grade] [ubi-pts]
//	        [uci-pts]                 write services_manifest.json;
//	                                  the old client-DB rows become
//	                                  journal entries in arg 2 (a .db
//	                                  path journals beside it)
//	manifest-check <manifest> <client-journal-or-db>
//	empty-wrapper <dir>               exit 0 iff provably empty wrapper
//	project-ports <pair-dir...>       space-separated ports, de-duped
//	json-get <file> <key>             top-level value, Python-print
//	                                  style; empty line on any error
//	pair-ports <bughub.json> <runtime-config> [early]
//	manifest-delete <dbug-root>       mark running_servers stopped
//	heartbeat-delete <db-path> <before|after>
//	                                  journal/no-op success when the
//	                                  DB is absent (journal-first
//	                                  installs); a present legacy DB
//	                                  cannot be updated without
//	                                  SQLite, so the record is
//	                                  journalled beside it and that
//	                                  is reported plainly
//	http-health <url> [timeout-seconds]  exit 0 iff HTTP 2xx
//	ubi-probe <port>                  legacy framed-protocol probe
//	journal-append <journal> <kind> <config-json-file|->
//	                                  payload from file or stdin ("-");
//	                                  versioned generation journal,
//	                                  atomic write, same kind+identity
//	                                  entry replaced
//	journal-show <journal>            print the journal (or an empty
//	                                  one) as JSON
//
// Bugs are free !!!
package main

import (
	"bufio"
	"bytes"
	"container/heap"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"math/big"
	"net"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"runtime"
	"sort"
	"strconv"
	"strings"
	"syscall"
	"time"
	"unicode/utf16"
)

func main() {
	if len(os.Args) < 2 {
		usage()
		os.Exit(2)
	}
	args := os.Args[2:]
	var err error
	switch os.Args[1] {
	case "sha256":
		err = cmdSHA256(args)
	case "guid":
		err = cmdGUID()
	case "uuid":
		err = cmdUUID()
	case "json-escape":
		err = need(args, 1, "json-escape <string>")
		if err == nil {
			fmt.Println(jsonEscape(args[0]))
		}
	case "b64-decode":
		err = cmdB64Decode(args)
	case "port-free":
		os.Exit(cmdPortFree(args))
	case "declared-port":
		cmdDeclaredPort(args)
	case "declared-hierarchy":
		cmdDeclaredHierarchy(args)
	case "canonical-json":
		err = cmdCanonicalJSON(args)
	case "machine-scan":
		err = cmdMachineScan(args)
	case "find-runtime":
		err = cmdFindRuntime(args)
	case "existing-info":
		err = cmdExistingInfo(args)
	case "journal-root":
		cmdJournalRoot(args)
	case "runtime-config":
		err = cmdRuntimeConfig(args)
	case "render-tutorials":
		err = cmdRenderTutorials(args)
	case "write-index":
		err = cmdWriteIndex(args)
	case "link-check":
		os.Exit(cmdLinkCheck(args))
	case "dashboard-config":
		err = cmdDashboardConfig(args)
	case "purge-listeners":
		os.Exit(cmdPurgeListeners(args))
	case "listeners":
		err = cmdListeners(args)
	case "health-signature":
		os.Exit(cmdHealthSignature(args))
	case "descendants":
		err = cmdDescendants(args)
	case "rollback-stop":
		err = cmdRollbackStop(args)
	case "binding":
		err = cmdBinding(args)
	case "manifest-entries":
		err = cmdManifestEntries(args)
	case "hierarchy-json":
		err = cmdHierarchyJSON(args)
	case "grade0":
		err = cmdGrade0(args)
	case "alloc-year":
		err = cmdAllocYear(args)
	case "package-has-deps":
		os.Exit(cmdPackageHasDeps(args))
	case "pts":
		err = cmdPTS(args)
	case "records":
		err = cmdRecords(args)
	case "manifest-check":
		err = cmdManifestCheck(args)
	case "empty-wrapper":
		os.Exit(cmdEmptyWrapper(args))
	case "project-ports":
		err = cmdProjectPorts(args)
	case "json-get":
		cmdJSONGet(args)
	case "pair-ports":
		err = cmdPairPorts(args)
	case "manifest-delete":
		err = cmdManifestDelete(args)
	case "heartbeat-delete":
		err = cmdHeartbeatDelete(args)
	case "http-health":
		os.Exit(cmdHTTPHealth(args))
	case "ubi-probe":
		os.Exit(cmdUBIProbe(args))
	case "journal-append":
		err = cmdJournalAppend(args)
	case "journal-show":
		err = cmdJournalShow(args)
	case "-h", "--help", "help":
		usage()
	default:
		fmt.Fprintf(os.Stderr, "bugworld-generator: unknown subcommand %q\n", os.Args[1])
		usage()
		os.Exit(2)
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, err.Error())
		os.Exit(1)
	}
}

func usage() {
	fmt.Fprintln(os.Stderr, "usage: bugworld-generator <subcommand> [args...]  (see the header of bugworld-generator.go for the full list)")
}

func need(args []string, n int, what string) error {
	if len(args) < n {
		return fmt.Errorf("usage: bugworld-generator %s", what)
	}
	return nil
}

// ---------------------------------------------------------------------
// Ordered JSON values. Python dicts keep insertion order and the old
// blocks' output files are read by people and diffed by tests, so
// objects are kept as ordered pairs rather than Go maps. Numbers keep
// their literal text (json.Number) so a rewrite does not reformat
// ports or grades.
// ---------------------------------------------------------------------

type pair struct {
	key string
	val any
}
type obj []pair

func (o obj) get(key string) (any, bool) {
	for _, p := range o {
		if p.key == key {
			return p.val, true
		}
	}
	return nil, false
}

func (o *obj) set(key string, val any) {
	for i, p := range *o {
		if p.key == key {
			(*o)[i].val = val
			return
		}
	}
	*o = append(*o, pair{key, val})
}

// getObj returns the nested object at key, or an empty one.
func getObj(o obj, key string) obj {
	if v, ok := o.get(key); ok {
		if sub, ok := v.(obj); ok {
			return sub
		}
	}
	return obj{}
}

func getStr(o obj, key string) string {
	if v, ok := o.get(key); ok {
		if s, ok := v.(string); ok {
			return s
		}
	}
	return ""
}

// numInt mirrors Python int(value or 0) for JSON numbers/strings.
func numInt(v any) (int64, bool) {
	switch n := v.(type) {
	case json.Number:
		if i, err := n.Int64(); err == nil {
			return i, true
		}
		if f, err := n.Float64(); err == nil {
			return int64(f), true
		}
	case string:
		if i, err := strconv.ParseInt(strings.TrimSpace(n), 10, 64); err == nil {
			return i, true
		}
	case bool:
		if n {
			return 1, true
		}
		return 0, true
	}
	return 0, false
}

func truthy(v any) bool {
	switch t := v.(type) {
	case nil:
		return false
	case bool:
		return t
	case string:
		return t != ""
	case json.Number:
		f, err := t.Float64()
		return err == nil && f != 0
	case obj:
		return len(t) > 0
	case []any:
		return len(t) > 0
	}
	return true
}

// parseJSONFile reads a JSON file into ordered values.
func parseJSONFile(path string) (any, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	return parseJSON(data)
}

func parseJSON(data []byte) (any, error) {
	dec := json.NewDecoder(bytes.NewReader(data))
	dec.UseNumber()
	v, err := parseValue(dec)
	if err != nil {
		return nil, err
	}
	return v, nil
}

func parseValue(dec *json.Decoder) (any, error) {
	tok, err := dec.Token()
	if err != nil {
		return nil, err
	}
	switch t := tok.(type) {
	case json.Delim:
		switch t {
		case '{':
			o := obj{}
			for dec.More() {
				ktok, err := dec.Token()
				if err != nil {
					return nil, err
				}
				key, _ := ktok.(string)
				val, err := parseValue(dec)
				if err != nil {
					return nil, err
				}
				o = append(o, pair{key, val})
			}
			if _, err := dec.Token(); err != nil {
				return nil, err
			}
			return o, nil
		case '[':
			arr := []any{}
			for dec.More() {
				val, err := parseValue(dec)
				if err != nil {
					return nil, err
				}
				arr = append(arr, val)
			}
			if _, err := dec.Token(); err != nil {
				return nil, err
			}
			return arr, nil
		}
		return nil, fmt.Errorf("unexpected delimiter %q", string(t))
	default:
		return tok, nil
	}
}

// jsonEscape is Python json.dumps(s)[1:-1] with ensure_ascii=True:
// quotes, backslash and control characters escaped, non-ASCII as
// \uXXXX (surrogate pairs above the BMP).
func jsonEscape(s string) string {
	var b strings.Builder
	for _, r := range s {
		switch r {
		case '"':
			b.WriteString(`\"`)
		case '\\':
			b.WriteString(`\\`)
		case '\n':
			b.WriteString(`\n`)
		case '\r':
			b.WriteString(`\r`)
		case '\t':
			b.WriteString(`\t`)
		case '\b':
			b.WriteString(`\b`)
		case '\f':
			b.WriteString(`\f`)
		default:
			if r < 0x20 {
				fmt.Fprintf(&b, `\u%04x`, r)
			} else if r < 0x7f {
				b.WriteRune(r)
			} else if r <= 0xffff {
				fmt.Fprintf(&b, `\u%04x`, r)
			} else {
				r1, r2 := utf16.EncodeRune(r)
				fmt.Fprintf(&b, `\u%04x\u%04x`, r1, r2)
			}
		}
	}
	return b.String()
}

func jsonString(s string) string { return `"` + jsonEscape(s) + `"` }

// dumpJSON is Python json.dumps(value) (compact separators ", " and
// ": ") or, with indent >= 0, json.dumps(value, indent=indent).
func dumpJSON(v any, indent int) string {
	var b strings.Builder
	writeJSON(&b, v, indent, 0)
	return b.String()
}

func writeJSON(b *strings.Builder, v any, indent, depth int) {
	switch t := v.(type) {
	case nil:
		b.WriteString("null")
	case bool:
		if t {
			b.WriteString("true")
		} else {
			b.WriteString("false")
		}
	case string:
		b.WriteString(jsonString(t))
	case json.Number:
		b.WriteString(t.String())
	case int:
		b.WriteString(strconv.Itoa(t))
	case int64:
		b.WriteString(strconv.FormatInt(t, 10))
	case float64:
		b.WriteString(strconv.FormatFloat(t, 'g', -1, 64))
	case obj:
		if len(t) == 0 {
			b.WriteString("{}")
			return
		}
		b.WriteString("{")
		for i, p := range t {
			if i > 0 {
				b.WriteString(",")
			}
			if indent >= 0 {
				b.WriteString("\n" + strings.Repeat(" ", indent*(depth+1)))
			} else if i > 0 {
				b.WriteString(" ")
			}
			b.WriteString(jsonString(p.key))
			b.WriteString(": ")
			writeJSON(b, p.val, indent, depth+1)
		}
		if indent >= 0 {
			b.WriteString("\n" + strings.Repeat(" ", indent*depth))
		}
		b.WriteString("}")
	case []any:
		if len(t) == 0 {
			b.WriteString("[]")
			return
		}
		b.WriteString("[")
		for i, e := range t {
			if i > 0 {
				b.WriteString(",")
			}
			if indent >= 0 {
				b.WriteString("\n" + strings.Repeat(" ", indent*(depth+1)))
			} else if i > 0 {
				b.WriteString(" ")
			}
			writeJSON(b, e, indent, depth+1)
		}
		if indent >= 0 {
			b.WriteString("\n" + strings.Repeat(" ", indent*depth))
		}
		b.WriteString("]")
	default:
		b.WriteString(jsonString(fmt.Sprint(t)))
	}
}

// pyPrint renders a value the way Python print() would: strings bare,
// True/False/None, dicts/lists in repr form.
func pyPrint(v any) string {
	switch t := v.(type) {
	case nil:
		return "None"
	case bool:
		if t {
			return "True"
		}
		return "False"
	case string:
		return t
	case json.Number:
		return t.String()
	case obj, []any:
		return pyRepr(v)
	default:
		return fmt.Sprint(t)
	}
}

func pyRepr(v any) string {
	switch t := v.(type) {
	case string:
		return "'" + strings.ReplaceAll(strings.ReplaceAll(t, `\`, `\\`), `'`, `\'`) + "'"
	case obj:
		parts := make([]string, len(t))
		for i, p := range t {
			parts[i] = pyRepr(p.key) + ": " + pyRepr(p.val)
		}
		return "{" + strings.Join(parts, ", ") + "}"
	case []any:
		parts := make([]string, len(t))
		for i, e := range t {
			parts[i] = pyRepr(e)
		}
		return "[" + strings.Join(parts, ", ") + "]"
	default:
		return pyPrint(v)
	}
}

// writeFileAtomic writes via a temp file in the same directory +
// rename, so a journal/config is never seen half-written.
func writeFileAtomic(path string, data []byte, perm os.FileMode) error {
	dir := filepath.Dir(path)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".bugworld-generator-*")
	if err != nil {
		return err
	}
	tmpName := tmp.Name()
	if _, err := tmp.Write(data); err != nil {
		tmp.Close()
		os.Remove(tmpName)
		return err
	}
	if err := tmp.Chmod(perm); err != nil {
		tmp.Close()
		os.Remove(tmpName)
		return err
	}
	if err := tmp.Close(); err != nil {
		os.Remove(tmpName)
		return err
	}
	return os.Rename(tmpName, path)
}

func nowISO() string {
	// Python datetime.now(timezone.utc).isoformat():
	// 2026-12-28T14:17:24.123456+00:00 (microseconds omitted when 0).
	return time.Now().UTC().Format("2006-01-02T15:04:05.999999-07:00")
}

func nowJSISO() string {
	// JavaScript new Date().toISOString(): milliseconds, Z.
	return time.Now().UTC().Format("2006-01-02T15:04:05.000Z")
}

func isDirNoLink(path string) bool {
	fi, err := os.Lstat(path)
	return err == nil && fi.IsDir() && fi.Mode()&os.ModeSymlink == 0
}

func exists(path string) bool {
	_, err := os.Stat(path)
	return err == nil
}

func isFile(path string) bool {
	fi, err := os.Stat(path)
	return err == nil && !fi.IsDir()
}

// ---------------------------------------------------------------------
// Small helpers: sha256, GUID, UUID, base64, port probe, declared
// port/hierarchy, canonical services.
// ---------------------------------------------------------------------

func cmdSHA256(args []string) error {
	if err := need(args, 1, "sha256 <file>"); err != nil {
		return err
	}
	f, err := os.Open(args[0])
	if err != nil {
		return err
	}
	defer f.Close()
	h := sha256.New()
	if _, err := io.Copy(h, f); err != nil {
		return err
	}
	fmt.Println(hex.EncodeToString(h.Sum(nil)))
	return nil
}

// cmdGUID mints an FSC62 identifier exactly as EOF_GUIDGEN did:
// 16 crypto-random bytes read as an unsigned little-endian integer,
// converted to base 63 by repeated division, exactly 22 digits over
// the alphabet [a-z, 0-9, A-Z, -], least-significant digit first.
// No character-mix filter and no regeneration: classification happens
// after generation (nodeTypeForGUID), never conditioning the draw.
func cmdGUID() error {
	const alphabet = "abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-"
	raw := make([]byte, 16)
	if _, err := rand.Read(raw); err != nil {
		return err
	}
	// Little-endian: reverse into big-endian for math/big.
	for i, j := 0, len(raw)-1; i < j; i, j = i+1, j-1 {
		raw[i], raw[j] = raw[j], raw[i]
	}
	value := new(big.Int).SetBytes(raw)
	base := big.NewInt(63)
	rem := new(big.Int)
	digits := make([]byte, 0, 22)
	for i := 0; i < 22; i++ {
		value.QuoRem(value, base, rem)
		digits = append(digits, alphabet[rem.Int64()])
	}
	fmt.Println(string(digits))
	return nil
}

func newUUID() string {
	var b [16]byte
	if _, err := rand.Read(b[:]); err != nil {
		// crypto/rand failure is fatal everywhere else too; there is
		// no safe fallback for an identifier.
		panic(err)
	}
	b[6] = (b[6] & 0x0f) | 0x40 // version 4
	b[8] = (b[8] & 0x3f) | 0x80 // variant 10xx
	return fmt.Sprintf("%x-%x-%x-%x-%x", b[0:4], b[4:6], b[6:8], b[8:10], b[10:16])
}

func cmdUUID() error {
	fmt.Println(newUUID())
	return nil
}

// nodeTypeForGUID is the never-block character-mix classification
// (Dbug ruling 2026-12-19), identical in shell, the old embedded
// Python PTS builder and the .ps1: uppercase present => superid; all
// digits => id; lowercase/dash with a digit => openid; lowercase/
// dash only => alias. (agent is the PARAM/admin-side type, never
// produced from a GUID character mix.)
func nodeTypeForGUID(base string) string {
	hasUpper, hasDigit, allDigit := false, false, len(base) > 0
	for _, c := range base {
		switch {
		case c >= 'A' && c <= 'Z':
			hasUpper = true
			allDigit = false
		case c >= '0' && c <= '9':
			hasDigit = true
		default:
			allDigit = false
		}
	}
	switch {
	case hasUpper:
		return "superid"
	case allDigit:
		return "id"
	case hasDigit:
		return "openid"
	default:
		return "alias"
	}
}

func cmdB64Decode(args []string) error {
	if err := need(args, 1, "b64-decode <out-file>"); err != nil {
		return err
	}
	data, err := io.ReadAll(os.Stdin)
	if err != nil {
		return err
	}
	// Python base64.b64decode with validate=False discards characters
	// outside the alphabet (newlines included) before decoding.
	var clean []byte
	for _, c := range data {
		if c >= 'A' && c <= 'Z' || c >= 'a' && c <= 'z' || c >= '0' && c <= '9' ||
			c == '+' || c == '/' || c == '=' {
			clean = append(clean, c)
		}
	}
	decoded, err := base64.StdEncoding.DecodeString(string(clean))
	if err != nil {
		return err
	}
	if dir := filepath.Dir(args[0]); dir != "." && dir != "" {
		if err := os.MkdirAll(dir, 0o755); err != nil {
			return err
		}
	}
	return os.WriteFile(args[0], decoded, 0o644)
}

func cmdPortFree(args []string) int {
	if len(args) < 1 {
		return 1
	}
	port, err := strconv.Atoi(args[0])
	if err != nil || port < 0 || port > 65535 {
		return 1
	}
	ln, err := net.Listen("tcp4", net.JoinHostPort("127.0.0.1", strconv.Itoa(port)))
	if err != nil {
		return 1
	}
	ln.Close()
	return 0
}

// cmdDeclaredPort: print control.listen_port, or nothing on any error
// (the shell wrapped this in 2>/dev/null || true).
func cmdDeclaredPort(args []string) {
	if len(args) < 1 {
		return
	}
	v, err := parseJSONFile(args[0])
	if err != nil {
		return
	}
	root, ok := v.(obj)
	if !ok {
		return
	}
	if port, ok := getObj(root, "control").get("listen_port"); ok {
		fmt.Println(pyPrint(port))
	}
}

// cmdDeclaredHierarchy: "role rank=N dominant=ROOT", or the
// not-declared line on any error.
func cmdDeclaredHierarchy(args []string) {
	notDeclared := func() { fmt.Println("not declared (pre-hierarchy install)") }
	if len(args) < 1 {
		notDeclared()
		return
	}
	v, err := parseJSONFile(args[0])
	if err != nil {
		notDeclared()
		return
	}
	root, ok := v.(obj)
	if !ok {
		notDeclared()
		return
	}
	hv, _ := root.get("hierarchy")
	if !truthy(hv) {
		hv = obj{}
	}
	h, ok := hv.(obj)
	if !ok {
		notDeclared()
		return
	}
	get := func(key string) string {
		if val, ok := h.get(key); ok {
			return pyPrint(val)
		}
		return "?"
	}
	fmt.Printf("%s rank=%s dominant=%s\n", get("role"), get("seniority_rank"), get("dominant_bughub_root"))
}

// cmdCanonicalJSON: canonical services map for a hundred-block base.
// CANDIDATE names (Love's candidate list, RUN22.2 — flagged as
// candidates, not locked); no names invented or changed here.
func cmdCanonicalJSON(args []string) error {
	if err := need(args, 1, "canonical-json <base> [ending]"); err != nil {
		return err
	}
	base, err := strconv.Atoi(args[0])
	if err != nil {
		return err
	}
	ending := 26
	if len(args) > 1 && args[1] != "" {
		if ending, err = strconv.Atoi(args[1]); err != nil {
			return err
		}
	}
	type svc struct {
		offset    int
		name      string
		emergency bool
	}
	services := []svc{
		{0, "emergency-reserved", true}, {1, "tiangan-core", false},
		{2, "agent-dashboard", false}, {3, "alias-monitor", false},
		{4, "unelevated-uci", false}, {5, "unelevated-ubi", false},
		{6, "script-writer", false},
		{7, "peer-api", false}, {8, "bugswitch-control", false},
		{9, "first-foundation", false}, {10, "emergency-reserved", true},
		{11, "thea-blueprint", false}, {12, "gaia-machine", false},
		{13, "operations-report", false}, {14, "encoder-model", false},
		{15, "secret-moon", false}, {16, "bbc-book-editor", false},
		{17, "multiplayer-api", false}, {18, "bank-account-manager", false},
		{19, "second-foundation", false}, {20, "emergency-reserved", true},
		{21, "dsa_1", false}, {22, "dsa_2", false}, {23, "dsa_3", false},
		{24, "elevated-uci", false}, {25, "elevated-ubi", false},
		{ending, "bughub-orchestrator", false},
	}
	list := make([]any, len(services))
	for i, s := range services {
		list[i] = obj{
			{"offset", s.offset}, {"port", base + s.offset},
			{"name", s.name}, {"emergency_reserved", s.emergency},
		}
	}
	fmt.Println(dumpJSON(obj{
		{"base", base},
		{"span", []any{base, base + 40}},
		{"orchestrator_offset", ending},
		{"services", list},
	}, -1))
	return nil
}

func cmdJournalRoot(args []string) {
	if len(args) < 1 {
		fmt.Println()
		return
	}
	v, err := parseJSONFile(args[0])
	if err != nil {
		fmt.Println()
		return
	}
	if root, ok := v.(obj); ok {
		if val, ok := root.get("bughub_root"); ok {
			fmt.Println(pyPrint(val))
			return
		}
	}
	fmt.Println()
}

func cmdJSONGet(args []string) {
	if len(args) < 2 {
		fmt.Println()
		return
	}
	v, err := parseJSONFile(args[0])
	if err != nil {
		fmt.Println()
		return
	}
	if root, ok := v.(obj); ok {
		if val, ok := root.get(args[1]); ok {
			fmt.Println(pyPrint(val))
			return
		}
	}
	fmt.Println()
}

func cmdPackageHasDeps(args []string) int {
	if len(args) < 1 {
		return 1
	}
	v, err := parseJSONFile(args[0])
	if err != nil {
		return 1
	}
	root, ok := v.(obj)
	if !ok {
		return 1
	}
	deps, _ := root.get("dependencies")
	dev, _ := root.get("devDependencies")
	if truthy(deps) || truthy(dev) {
		return 0
	}
	return 1
}

func cmdAllocYear(args []string) error {
	if err := need(args, 2, "alloc-year <portAllocator.js> <base-port>"); err != nil {
		return err
	}
	data, err := os.ReadFile(args[0])
	if err != nil {
		return err
	}
	re := regexp.MustCompile(`const ORCHESTRATOR_BASE_PORT = \d+;( // derived:[^\n]*)?`)
	out := re.ReplaceAllString(string(data),
		"const ORCHESTRATOR_BASE_PORT = "+args[1]+"; // derived: 5000 + Bugworld year ending")
	return os.WriteFile(args[0], []byte(out), 0o644)
}

// cmdPTS builds (and creates the directories for) the deterministic
// PTS server.py path, exactly as EOF_PTS did: memory wall is always
// GUID_BA/ENV; code_name = base_name + "-" when odd length (OCCR),
// one directory per code_name character, then the derived pair (last
// two characters), then mcp/server.py.
func cmdPTS(args []string) error {
	if err := need(args, 4, "pts <dbug-root> <base-name> <env> <guid_ba>"); err != nil {
		return err
	}
	dbugRoot, baseName, env, wall := args[0], args[1], args[2], args[3]
	nodeType := nodeTypeForGUID(baseName)
	codeName := baseName
	if len([]rune(baseName))%2 == 1 {
		codeName += "-"
	}
	chars := strings.Split(codeName, "")
	parts := []string{dbugRoot, nodeType, wall, env}
	parts = append(parts, chars...)
	runes := []rune(codeName)
	parts = append(parts, string(runes[len(runes)-2:]), "mcp", "server.py")
	ptsPath := filepath.Join(parts...)
	if err := os.MkdirAll(filepath.Dir(ptsPath), 0o755); err != nil {
		return err
	}
	fmt.Println(ptsPath)
	return nil
}

func cmdEmptyWrapper(args []string) int {
	if len(args) < 1 || !isEmptyWrapper(args[0], 0) {
		return 1
	}
	return 0
}

func isProjectLeaf(name string) bool {
	return strings.HasPrefix(name, "bugworld_project_") &&
		len(name) == len("bugworld_project_")+1 &&
		name[len(name)-1] >= '0' && name[len(name)-1] <= '9'
}

// isEmptyWrapper: a bugworld_project_N folder whose entire contents
// are only empty bugworld_project_N subfolders (or nothing). Any
// file, symlink or other-named folder anywhere inside disqualifies
// it; errors fail closed.
func isEmptyWrapper(folder string, depth int) bool {
	if depth > 12 || !isProjectLeaf(filepath.Base(folder)) {
		return false
	}
	if !isDirNoLink(folder) {
		return false
	}
	entries, err := os.ReadDir(folder)
	if err != nil {
		return false
	}
	for _, entry := range entries {
		if entry.Type()&os.ModeSymlink != 0 || !entry.IsDir() {
			return false
		}
		if !isProjectLeaf(entry.Name()) {
			return false
		}
		if !isEmptyWrapper(filepath.Join(folder, entry.Name()), depth+1) {
			return false
		}
	}
	return true
}

// ---------------------------------------------------------------------
// Generation journal (journal-first DB timing). One versioned JSON
// document: {journal_version:1, kind:"bugworld-generation",
// entries:[{kind, recorded_at, payload}]}. Appends are atomic and
// idempotent-ish: an entry with the same kind and the same identity
// (ptsPath, or databasePath+port, or node, or phase — whichever the
// payload carries) replaces the old one instead of duplicating, so
// re-running initialize or the handover import converges. The
// toolchain-stage importer reads these entries into bugbase.db;
// nothing here creates a database.
// ---------------------------------------------------------------------

const journalKind = "bugworld-generation"

func emptyJournal() obj {
	return obj{
		{"journal_version", 1},
		{"kind", journalKind},
		{"entries", []any{}},
	}
}

func loadJournal(path string) (obj, error) {
	if !exists(path) {
		return emptyJournal(), nil
	}
	v, err := parseJSONFile(path)
	if err != nil {
		return nil, fmt.Errorf("generation journal at %s is unreadable (%v); refusing to overwrite it", path, err)
	}
	j, ok := v.(obj)
	if !ok {
		return nil, fmt.Errorf("generation journal at %s is not a JSON object; refusing to overwrite it", path)
	}
	if ver, ok := j.get("journal_version"); ok {
		if n, ok := numInt(ver); !ok || n != 1 {
			return nil, fmt.Errorf("generation journal at %s has journal_version %s, this generator writes version 1; refusing to overwrite it", path, pyPrint(ver))
		}
	}
	if _, ok := j.get("entries"); !ok {
		j.set("entries", []any{})
	}
	return j, nil
}

func journalEntries(j obj) []any {
	if v, ok := j.get("entries"); ok {
		if arr, ok := v.([]any); ok {
			return arr
		}
	}
	return []any{}
}

// entryIdentity is the replacement key for an entry: same kind plus
// the strongest identity the payload carries.
func entryIdentity(kind string, payload any) string {
	p, ok := payload.(obj)
	if !ok {
		return kind
	}
	for _, key := range []string{"ptsPath", "pts_path"} {
		if s := getStr(p, key); s != "" {
			return kind + "|" + key + "=" + s
		}
	}
	if db := getStr(p, "databasePath"); db != "" {
		if port, ok := p.get("port"); ok {
			return kind + "|databasePath=" + db + "|port=" + pyPrint(port)
		}
		return kind + "|databasePath=" + db
	}
	for _, key := range []string{"node", "phase", "service", "name"} {
		if s := getStr(p, key); s != "" {
			return kind + "|" + key + "=" + s
		}
	}
	return kind
}

func journalAppend(path, kind string, payload any) error {
	j, err := loadJournal(path)
	if err != nil {
		return err
	}
	entry := obj{
		{"kind", kind},
		{"recorded_at", nowISO()},
		{"payload", payload},
	}
	identity := entryIdentity(kind, payload)
	entries := journalEntries(j)
	replaced := false
	for i, e := range entries {
		eo, ok := e.(obj)
		if !ok {
			continue
		}
		if entryIdentity(getStr(eo, "kind"), mustGet(eo, "payload")) == identity {
			entries[i] = entry
			replaced = true
			break
		}
	}
	if !replaced {
		entries = append(entries, entry)
	}
	j.set("journal_version", 1)
	j.set("kind", journalKind)
	// Top-level identity lock: a generation journal lives at
	// <bughub>/runtime/bugworld-journal.json; record that root so
	// scripts/importer can refuse a foreign journal plainly.
	if filepath.Base(path) == "bugworld-journal.json" &&
		filepath.Base(filepath.Dir(path)) == "runtime" {
		if abs, err := filepath.Abs(filepath.Dir(filepath.Dir(path))); err == nil {
			j.set("bughub_root", abs)
		}
	}
	j.set("entries", entries)
	return writeFileAtomic(path, []byte(dumpJSON(j, 2)+"\n"), 0o600)
}

func mustGet(o obj, key string) any {
	v, _ := o.get(key)
	return v
}

// journalPathFor maps a database path argument to the journal beside
// it, so old call shapes that pass a .db path still journal-first.
// A path already naming a .json journal is used as-is.
func journalPathFor(path string) string {
	if strings.HasSuffix(path, ".db") {
		return filepath.Join(filepath.Dir(path), "bugworld-generation-journal.json")
	}
	return path
}

func cmdJournalAppend(args []string) error {
	if err := need(args, 3, "journal-append <journal> <kind> <config-json-file|->"); err != nil {
		return err
	}
	var data []byte
	var err error
	if args[2] == "-" {
		data, err = io.ReadAll(os.Stdin)
	} else {
		data, err = os.ReadFile(args[2])
	}
	if err != nil {
		return err
	}
	payload, err := parseJSON(data)
	if err != nil {
		return fmt.Errorf("journal-append: payload is not valid JSON: %v", err)
	}
	if err := journalAppend(args[0], args[1], payload); err != nil {
		return err
	}
	fmt.Printf("OK journal entry recorded: kind=%s journal=%s\n", args[1], args[0])
	return nil
}

func cmdJournalShow(args []string) error {
	if err := need(args, 1, "journal-show <journal>"); err != nil {
		return err
	}
	j, err := loadJournal(args[0])
	if err != nil {
		return err
	}
	fmt.Println(dumpJSON(j, 2))
	return nil
}

// ---------------------------------------------------------------------
// Runtime config discovery (Option B): sessions/<GUID_BA>/<ENV>/
// config/bugworld_runtime.json, newest Orchestrator-port match first,
// then newest; pre-rename bugworld-runtime.json and the pre-Option-B
// workspace/config location are read-only legacy fallbacks.
// ---------------------------------------------------------------------

type runtimeCand struct {
	path string
	data obj
}

func runtimeCandidates(ws string) []runtimeCand {
	var cands []runtimeCand
	for _, name := range []string{"bugworld_runtime.json", "bugworld-runtime.json"} {
		paths, _ := filepath.Glob(filepath.Join(ws, "sessions", "*", "*", "config", name))
		for _, path := range paths {
			v, err := parseJSONFile(path)
			if err != nil {
				continue
			}
			if data, ok := v.(obj); ok {
				cands = append(cands, runtimeCand{path, data})
			}
		}
	}
	// Oldest first (Python sorted by mtime; path breaks ties so the
	// choice is deterministic).
	sort.SliceStable(cands, func(i, j int) bool {
		mi, mj := mtime(cands[i].path), mtime(cands[j].path)
		if !mi.Equal(mj) {
			return mi.Before(mj)
		}
		return cands[i].path < cands[j].path
	})
	return cands
}

func mtime(path string) time.Time {
	if fi, err := os.Stat(path); err == nil {
		return fi.ModTime()
	}
	return time.Time{}
}

// pickRuntime: newest Orchestrator-port match wins, else newest.
func pickRuntime(cands []runtimeCand, orch int64) (string, bool) {
	if orch != 0 {
		for i := len(cands) - 1; i >= 0; i-- {
			port, _ := getObj(cands[i].data, "ports").get("orchestrator")
			if n, ok := numInt(port); ok && n == orch {
				return cands[i].path, true
			}
		}
	}
	if len(cands) > 0 {
		return cands[len(cands)-1].path, true
	}
	return "", false
}

func declaredOrchPort(pairDir string) int64 {
	v, err := parseJSONFile(filepath.Join(pairDir, ".bughub", "config", "bughub.json"))
	if err != nil {
		return 0
	}
	root, ok := v.(obj)
	if !ok {
		return 0
	}
	port, _ := getObj(root, "control").get("listen_port")
	n, _ := numInt(port)
	return n
}

func cmdFindRuntime(args []string) error {
	if err := need(args, 1, "find-runtime <workspace> [orchestrator-port]"); err != nil {
		return err
	}
	ws := args[0]
	var orch int64
	if len(args) > 1 {
		// Initialize shape: explicit port, 0 = no preference.
		orch, _ = strconv.ParseInt(args[1], 10, 64)
	} else {
		// Delete shape: derive from the pair's bughub.json.
		pair := filepath.Dir(filepath.Dir(ws))
		orch = declaredOrchPort(pair)
	}
	if path, ok := pickRuntime(runtimeCandidates(ws), orch); ok {
		fmt.Println(path)
		return nil
	}
	legacy := filepath.Join(ws, "config", "bugworld-runtime.json")
	if isFile(legacy) {
		fmt.Println(legacy)
	}
	return nil
}

func cmdExistingInfo(args []string) error {
	if err := need(args, 2, "existing-info <pair-dir> <year>"); err != nil {
		return err
	}
	root := args[0]
	year, _ := strconv.ParseInt(args[1], 10, 64)
	info := obj{
		{"orch", year}, {"ubi", int64(2005)}, {"uci", int64(2004)},
		{"ubi_pts", ""}, {"uci_pts", ""}, {"guid_ba", ""}, {"guid_ca", ""},
	}
	orchHint := declaredOrchPort(root)
	ws := filepath.Join(root, "dbug", "workspace")
	runtimePath, ok := pickRuntime(runtimeCandidates(ws), orchHint)
	if !ok {
		runtimePath = filepath.Join(root, "dbug", "workspace", "config", "bugworld-runtime.json")
	}
	if v, err := parseJSONFile(runtimePath); err == nil {
		if runtime, ok := v.(obj); ok {
			ports := getObj(runtime, "ports")
			for key, field := range map[string]string{
				"orchestrator": "orch", "unelevated_ubi": "ubi", "unelevated_uci": "uci",
			} {
				if raw, present := ports.get(key); present && truthy(raw) {
					if n, ok := numInt(raw); ok {
						info.set(field, n)
					}
				}
			}
			info.set("guid_ba", getStr(runtime, "guid_ba"))
			info.set("guid_ca", getStr(runtime, "guid_ca"))
			nodes := getObj(runtime, "nodes")
			for key, field := range map[string]string{
				"unelevated_ubi": "ubi_pts", "unelevated_uci": "uci_pts",
			} {
				if rel := getStr(getObj(nodes, key), "pts_relative"); rel != "" {
					info.set(field, filepath.Join(root, rel))
				}
			}
		}
	}
	if getStr(info, "ubi_pts") == "" || getStr(info, "uci_pts") == "" {
		// sessions/**/services_manifest.json, recursive.
		sessions := filepath.Join(root, "dbug", "workspace", "sessions")
		var manifests []string
		filepath.WalkDir(sessions, func(path string, d os.DirEntry, err error) error {
			if err == nil && !d.IsDir() && d.Name() == "services_manifest.json" {
				manifests = append(manifests, path)
			}
			return nil
		})
		sort.Strings(manifests)
		for _, mp := range manifests {
			v, err := parseJSONFile(mp)
			if err != nil {
				continue
			}
			manifest, ok := v.(obj)
			if !ok {
				continue
			}
			servers, _ := manifest.get("running_servers")
			arr, _ := servers.([]any)
			for _, s := range arr {
				srv, ok := s.(obj)
				if !ok {
					continue
				}
				node, pts := getStr(srv, "node"), getStr(srv, "pts_path")
				if pts == "" {
					continue
				}
				if !filepath.IsAbs(pts) {
					pts = filepath.Join(root, pts)
				}
				if node == "UBI" && getStr(info, "ubi_pts") == "" {
					info.set("ubi_pts", pts)
				}
				if node == "UCI" && getStr(info, "uci_pts") == "" {
					info.set("uci_pts", pts)
				}
			}
		}
	}
	for _, key := range []string{"orch", "ubi", "uci", "ubi_pts", "uci_pts", "guid_ba", "guid_ca"} {
		fmt.Printf("%s=%s\n", key, pyPrint(mustGet(info, key)))
	}
	return nil
}

// relPTS is the runtime-config relative PTS path (memory wall always
// GUID_BA/ENV; character breakup of the node's own base_name).
func relPTS(base, ntype, ba, env string) string {
	code := base
	if len([]rune(base))%2 == 1 {
		code += "-"
	}
	parts := []string{"dbug", ntype, ba, env}
	parts = append(parts, strings.Split(code, "")...)
	runes := []rune(code)
	parts = append(parts, string(runes[len(runes)-2:]), "mcp", "server.py")
	return strings.Join(parts, "/")
}

func cmdRuntimeConfig(args []string) error {
	if err := need(args, 17, "runtime-config <path> <name> <role> <sibling> <href> <guid_ba> <guid_ca> <env> <year> <ubi-type> <uci-type> <orch> <ubi> <uci> <dominant> <pair-index> <fork-mode>"); err != nil {
		return err
	}
	path, name, role, sibling, href := args[0], args[1], args[2], args[3], args[4]
	ba, ca, env, year := args[5], args[6], args[7], args[8]
	ubiType, uciType := args[9], args[10]
	orch, ubi, uci, dom := atoiOr(args[11], 0), atoiOr(args[12], 0), atoiOr(args[13], 0), atoiOr(args[14], 0)
	pairIndex, fork := args[15], args[16]
	yearInt := atoiOr(year, 0)
	var pairVal any
	if pairIndex != "" {
		pairVal = atoiOr(pairIndex, 0)
	}
	cfg := obj{
		{"schema_version", 1},
		{"psp", "Portable Services Principle of Bugworld: services/pages read " +
			"this runtime config or derive values by the PSP cascade; " +
			"nothing installation-specific is hard-coded in them."},
		{"name", name}, {"role", role},
		{"siblingName", sibling}, {"siblingHref", href},
		{"guid_ba", ba}, {"guid_ca", ca}, {"env", env},
		{"bugworld_year", yearInt},
		{"github_org", "bugworld" + year},
		{"fork_mode", fork}, {"pair_index", pairVal},
		{"ports", obj{
			{"orchestrator", orch}, {"unelevated_ubi", ubi},
			{"unelevated_uci", uci}, {"dominant_orchestrator", dom},
		}},
		{"orchestratorPort", orch}, {"ubiPort", ubi}, {"uciPort", uci},
		{"dominantOrchestratorPort", dom},
		{"nodes", obj{
			{"unelevated_ubi", obj{
				{"role", "UNELEVATED_UBI"}, {"base_name", ba},
				{"type", ubiType}, {"port", ubi},
				{"canonical_port", 2005}, {"port_ending", 5},
				{"pts_relative", relPTS(ba, ubiType, ba, env)},
			}},
			{"unelevated_uci", obj{
				{"role", "UNELEVATED_UCI"}, {"base_name", ca},
				{"type", uciType}, {"port", uci},
				{"canonical_port", 2004}, {"port_ending", 4},
				{"pts_relative", relPTS(ca, uciType, ba, env)},
			}},
		}},
		{"relative_paths", obj{
			{"workspace", "dbug/workspace"},
			{"config_dir", fmt.Sprintf("dbug/workspace/sessions/%s/%s/config", ba, env)},
			{"runtime_config", fmt.Sprintf("dbug/workspace/sessions/%s/%s/config/bugworld_runtime.json", ba, env)},
			{"secrets_file", "dbug/workspace/.secrets/bugworld_session_vault.json"},
			{"bugworld_session_config", fmt.Sprintf("dbug/workspace/sessions/%s/%s/config", ba, env)},
			{"client_session_config", fmt.Sprintf("dbug/workspace/sessions/%s/%s/config", ca, env)},
			{"client_ata_state", fmt.Sprintf("dbug/workspace/sessions/%s/%s/config/ata_state.json", ca, env)},
			{"tutorials_manifest", "dbug/workspace/tutorials/tutorials_manifest.json"},
		}},
	}
	// Preserve instances from this session's config, or from a
	// pre-Option-B workspace/config copy when migrating an old pair.
	preserveFrom := path
	if !exists(preserveFrom) {
		legacy := filepath.Join(filepath.Dir(filepath.Dir(filepath.Dir(filepath.Dir(path)))),
			"config", "bugworld-runtime.json")
		if exists(legacy) {
			preserveFrom = legacy
		}
	}
	if exists(preserveFrom) {
		if v, err := parseJSONFile(preserveFrom); err == nil {
			if old, ok := v.(obj); ok {
				if inst, ok := old.get("instances"); ok {
					if _, isList := inst.([]any); isList {
						cfg.set("instances", inst)
					}
				}
			}
		}
	}
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	if err := os.WriteFile(path, []byte(dumpJSON(cfg, 2)+"\n"), 0o644); err != nil {
		return err
	}
	// JS mirror keeps its hyphenated name (JSON snake_case, JS
	// hyphens) — mapped explicitly, never derived from the .json name.
	jsPath := filepath.Join(filepath.Dir(path), "bugworld-runtime.js")
	if err := os.WriteFile(jsPath, []byte("window.BUGWORLD_RUNTIME = "+dumpJSON(cfg, 2)+";\n"), 0o644); err != nil {
		return err
	}
	fmt.Println("OK PSP runtime config: " + path)
	return nil
}

func atoiOr(s string, fallback int) int {
	if n, err := strconv.Atoi(strings.TrimSpace(s)); err == nil {
		return n
	}
	return fallback
}

func cmdRenderTutorials(args []string) error {
	if err := need(args, 3, "render-tutorials <path> <index-href> <rel-config-dir>"); err != nil {
		return err
	}
	path, href, rel := args[0], args[1], args[2]
	data, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	s := string(data)
	if !strings.Contains(s, "__BUGWORLD_INDEX_HREF__") {
		return fmt.Errorf("tutorials index-href placeholder missing")
	}
	s = strings.ReplaceAll(s, "__BUGWORLD_RUNTIME_JSON__", rel+"/bugworld_runtime.json")
	s = strings.ReplaceAll(s, "__BUGWORLD_RUNTIME_JS__", rel+"/bugworld-runtime.js")
	s = strings.ReplaceAll(s, "__BUGWORLD_INDEX_HREF__", href)
	return os.WriteFile(path, []byte(s), 0o644)
}

// pairLine is one manifest-entries / write-index stdin line:
// pair|role|rank|parent|ubi|orch|parent_root|uci
type pairLine struct {
	pair       int
	role       string
	rank       int
	parent     string
	ubi, orch  int
	parentRoot string
	uci        int
}

func readPairLines() ([]pairLine, error) {
	var lines []pairLine
	scanner := bufio.NewScanner(os.Stdin)
	scanner.Buffer(make([]byte, 0, 64*1024), 1024*1024)
	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if line == "" {
			continue
		}
		f := strings.Split(line, "|")
		if len(f) != 8 {
			return nil, fmt.Errorf("pair line must have 8 |-separated fields: %q", line)
		}
		lines = append(lines, pairLine{
			pair: atoiOr(f[0], 0), role: f[1], rank: atoiOr(f[2], 0),
			parent: f[3], ubi: atoiOr(f[4], 0), orch: atoiOr(f[5], 0),
			parentRoot: f[6], uci: atoiOr(f[7], 0),
		})
	}
	return lines, scanner.Err()
}

const indexPageTemplate = `<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>BUGWORLD Index</title>
<style>
body{background:#0d1117;color:#e6edf3;font-family:system-ui,sans-serif;margin:2rem}
h1{border-bottom:2px solid #1f6feb;padding-bottom:.5rem}
.card{background:#161b22;border:1px solid #30363d;border-radius:10px;padding:1rem 1.25rem;margin:1rem 0}
.role{font-size:.7rem;background:#1f6feb;border-radius:999px;padding:.15rem .6rem;vertical-align:middle}
a{color:#58a6ff;font-weight:600}.online{color:#3fb950}.offline{color:#f85149}
footer{color:#8b949e;margin-top:2rem}
</style></head><body>
<h1>BUGWORLD Index</h1>
<p><span id="count">1</span> active dashboard page(s). Each dashboard shows only its own project&#8217;s three servers.</p>
<p><a href="dashboard.html">Open dashboard</a> &middot; <a href="tutorials.html">BUGWORLD Tutorials</a> &mdash; start the tutorial course here.</p>
<div id="cards"><section class="card"><h2>Dashboard</h2><p><a href="dashboard.html">Open dashboard</a></p></section></div>
<footer>BUGWORLD &middot; DBUG without the e &middot; Bugs are free !!!</footer>
<script src="__BUGWORLD_RUNTIME_JS__"></script>
<script>
// PSP + Option B: instances/ports come from __BUGWORLD_RUNTIME_JS__
// at runtime (sessions path baked in at install time); no values
// are embedded in this page.
const _rawInstances = (window.BUGWORLD_RUNTIME && window.BUGWORLD_RUNTIME.instances) || [];
const INSTANCES = Array.isArray(_rawInstances) ? _rawInstances : [_rawInstances];
function esc(s){return String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/"/g,"&quot;");}
if(INSTANCES.length){document.getElementById("count").textContent = INSTANCES.length;}
if(INSTANCES.length){document.getElementById("cards").innerHTML = INSTANCES.map(function(i){
  return "<section class=\"card\" data-orch=\""+i.orchestrator_port+"\" data-ubi=\""+i.ubi_port+"\" data-uci=\""+i.uci_port+"\">"
    +"<h2>"+esc(i.name)+" <span class=\"role\">"+esc(String(i.role).toUpperCase())+"</span></h2>"
    +"<p>Orchestrator "+i.orchestrator_port+" &middot; UBI "+i.ubi_port+" &middot; UCI "+i.uci_port+"</p>"
    +"<p class=\"status\">Checking servers&hellip;</p>"
    +"<p><a href=\""+esc(i.dashboard_href)+"\">Open dashboard</a></p></section>";
}).join("");}
async function probe(port, path){try{const r=await fetch("http://127.0.0.1:"+port+path);return r.ok;}catch(e){return false;}}
async function refresh(){
  for(const card of document.querySelectorAll(".card")){
    const checks=[[card.dataset.orch,"/bughub/v1/health"],[card.dataset.ubi,"/health"],[card.dataset.uci,"/health"]];
    let up=0; for(const [port,path] of checks){ if(await probe(port,path)) up++; }
    const el=card.querySelector(".status");
    el.textContent=up+" of 3 servers online";
    el.className="status "+(up===3?"online":"offline");
  }
}
refresh(); setInterval(refresh,5000);
</script></body></html>
`

func cmdWriteIndex(args []string) error {
	if err := need(args, 3, "write-index <index.html> <top-name> <href-style> [self-pair]"); err != nil {
		return err
	}
	indexPath, topName, hrefStyle := args[0], args[1], args[2]
	selfPair := 1
	if len(args) > 3 {
		selfPair = atoiOr(args[3], 1)
	}
	pairs, err := readPairLines()
	if err != nil {
		return err
	}
	instances := []any{}
	for _, p := range pairs {
		name := topName
		if p.pair != 1 {
			name = fmt.Sprintf("bugworld_project_%d", p.pair-1)
		}
		var href string
		if hrefStyle == "standalone" || hrefStyle == "workspace" {
			switch {
			case p.pair == selfPair:
				href = "dashboard.html"
			case selfPair == 1:
				href = fmt.Sprintf("../../bugworld_project_%d/dbug/workspace/dashboard.html", p.pair-1)
			case p.pair == 1:
				href = "../../../dbug/workspace/dashboard.html"
			default:
				href = fmt.Sprintf("../../../bugworld_project_%d/dbug/workspace/dashboard.html", p.pair-1)
			}
		} else if p.pair == 1 {
			href = "dbug/workspace/dashboard.html"
		} else {
			href = fmt.Sprintf("bugworld_project_%d/dbug/workspace/dashboard.html", p.pair-1)
		}
		instances = append(instances, obj{
			{"name", name}, {"role", p.role}, {"pair_index", p.pair},
			{"orchestrator_port", p.orch}, {"ubi_port", p.ubi},
			{"uci_port", p.uci}, {"dashboard_href", href},
		})
	}
	wsDir := filepath.Dir(indexPath)
	selfOrch := 0
	for _, p := range pairs {
		if p.pair == selfPair {
			selfOrch = p.orch
			break
		}
	}
	if selfOrch == 0 && len(pairs) > 0 {
		selfOrch = pairs[0].orch
	}
	cfgPath, found := pickRuntime(runtimeCandidates(wsDir), int64(selfOrch))
	if !found {
		legacy := filepath.Join(wsDir, "config", "bugworld-runtime.json")
		if isFile(legacy) {
			cfgPath, found = legacy, true
		}
	}
	if !found {
		return fmt.Errorf("Index page cannot be built: no runtime config found under %s/sessions/<GUID_BA>/<ENV>/config (Option B). The install remains in place; delete it and retry.", wsDir)
	}
	cfg := obj{}
	if v, err := parseJSONFile(cfgPath); err == nil {
		if parsed, ok := v.(obj); ok {
			cfg = parsed
		}
	}
	if strings.HasPrefix(cfgPath, filepath.Join(wsDir, "config")+string(os.PathSeparator)) {
		guidBA, _ := cfg.get("guid_ba")
		envVal, hasEnv := cfg.get("env")
		if !truthy(guidBA) || !hasEnv || envVal == nil {
			return fmt.Errorf("Index page cannot migrate the pre-Option-B runtime config at %s: it carries no guid_ba/env, so its sessions home is unknown. Nothing was changed by this step.", cfgPath)
		}
		cfgDir := filepath.Join(wsDir, "sessions", pyPrint(guidBA), pyPrint(envVal), "config")
		if err := os.MkdirAll(cfgDir, 0o755); err != nil {
			return err
		}
		cfgPath = filepath.Join(cfgDir, "bugworld_runtime.json")
		rel := fmt.Sprintf("dbug/workspace/sessions/%s/%s/config", pyPrint(guidBA), pyPrint(envVal))
		relPaths := getObj(cfg, "relative_paths")
		if _, ok := relPaths.get("config_dir"); !ok {
			relPaths.set("config_dir", rel)
		}
		relPaths.set("runtime_config", rel+"/bugworld_runtime.json")
		cfg.set("relative_paths", relPaths)
	}
	cfg.set("instances", instances)
	if err := os.WriteFile(cfgPath, []byte(dumpJSON(cfg, 2)+"\n"), 0o644); err != nil {
		return err
	}
	jsPath := filepath.Join(filepath.Dir(cfgPath), "bugworld-runtime.js")
	if err := os.WriteFile(jsPath, []byte("window.BUGWORLD_RUNTIME = "+dumpJSON(cfg, 2)+";\n"), 0o644); err != nil {
		return err
	}
	// Migrate a pre-Option-B workspace/config away (known files only).
	legacyDir := filepath.Join(wsDir, "config")
	if isDirNoLink(legacyDir) || exists(legacyDir) {
		for _, known := range []string{"bugworld-runtime.json", "bugworld_runtime.json",
			"bugworld-runtime.js", "psp_cascade.py", "psp-cascade.js"} {
			os.Remove(filepath.Join(legacyDir, known))
		}
		if err := os.Remove(legacyDir); err != nil {
			if entries, rerr := os.ReadDir(legacyDir); rerr == nil {
				names := make([]string, len(entries))
				for i, e := range entries {
					names[i] = e.Name()
				}
				sort.Strings(names)
				fmt.Println("WARNING Option B migration: legacy dbug/workspace/config still holds unknown file(s) and was left in place: " + strings.Join(names, ", "))
			}
		}
	}
	relCfg, err := filepath.Rel(wsDir, cfgPath)
	if err != nil {
		relCfg = cfgPath
	}
	runtimeRelJS := filepath.Join(filepath.Dir(relCfg), "bugworld-runtime.js")
	runtimeRelJS = strings.ReplaceAll(runtimeRelJS, string(os.PathSeparator), "/")
	page := strings.ReplaceAll(indexPageTemplate, "__BUGWORLD_RUNTIME_JS__", runtimeRelJS)
	if err := os.WriteFile(indexPath, []byte(page), 0o644); err != nil {
		return err
	}
	fmt.Printf("OK index page built: %s (%d dashboard(s) in runtime config %s; Option B path %s baked in)\n",
		indexPath, len(instances), cfgPath, runtimeRelJS)
	return nil
}

func cmdLinkCheck(args []string) int {
	if len(args) < 1 {
		fmt.Println("LINK CHECK FAILED: usage: link-check <workspace> [index-href]")
		return 1
	}
	ws := args[0]
	indexHref := "index.html"
	if len(args) > 1 && args[1] != "" {
		indexHref = args[1]
	}
	localIndex := indexHref == "index.html"
	pages := []string{}
	if localIndex {
		pages = append(pages, "index.html")
	}
	pages = append(pages, "dashboard.html", "tutorials.html")
	triangle := map[string][]string{
		"index.html":     {"dashboard.html", "tutorials.html"},
		"dashboard.html": {indexHref, "tutorials.html"},
		"tutorials.html": {indexHref, "dashboard.html"},
	}
	var failures []string
	driveRe := regexp.MustCompile(`^[A-Za-z]:[\\/]`)
	checkHref := func(where, href string) {
		if href == "" || strings.HasPrefix(href, "http://") || strings.HasPrefix(href, "https://") ||
			strings.HasPrefix(href, "mailto:") || strings.HasPrefix(href, "data:") ||
			strings.HasPrefix(href, "#") || strings.HasPrefix(href, "javascript:") {
			return
		}
		if strings.Contains(href, "'") || strings.Contains(href, "${") || strings.Contains(href, "{{") {
			return
		}
		if strings.HasPrefix(href, "/") || strings.HasPrefix(href, "file:") || driveRe.MatchString(href) {
			failures = append(failures, fmt.Sprintf("%s: absolute href %s (PSP: sibling pages are relative)", where, pyRepr(href)))
			return
		}
		rel := strings.Split(strings.Split(href, "#")[0], "?")[0]
		if rel == "" {
			return
		}
		target := filepath.Clean(filepath.Join(ws, rel))
		if !exists(target) {
			failures = append(failures, fmt.Sprintf("%s: link %s -> %s does not exist", where, pyRepr(href), target))
		}
	}
	scriptRe := regexp.MustCompile(`(?is)(<script\b[^>]*>).*?</script\s*>`)
	hrefRe := regexp.MustCompile(`(?:href|src)\s*=\s*"([^"]*)"|(?:href|src)\s*=\s*'([^']*)'`)
	for _, page := range pages {
		path := filepath.Join(ws, page)
		if !isFile(path) {
			failures = append(failures, fmt.Sprintf("%s: missing at %s", page, path))
			continue
		}
		data, err := os.ReadFile(path)
		if err != nil {
			failures = append(failures, fmt.Sprintf("%s: missing at %s", page, path))
			continue
		}
		static := scriptRe.ReplaceAllString(string(data), "$1")
		for _, need := range triangle[page] {
			if !strings.Contains(static, `href="`+need+`"`) && !strings.Contains(static, "href='"+need+"'") {
				failures = append(failures, fmt.Sprintf("%s: triangle link to %s missing", page, need))
			}
		}
		for _, m := range hrefRe.FindAllStringSubmatch(static, -1) {
			href := m[1]
			if href == "" {
				href = m[2]
			}
			checkHref(page, href)
		}
	}
	// Runtime-config hrefs must also resolve, in every workspace.
	var cfgCands []string
	for _, name := range []string{"bugworld_runtime.json", "bugworld-runtime.json"} {
		paths, _ := filepath.Glob(filepath.Join(ws, "sessions", "*", "*", "config", name))
		cfgCands = append(cfgCands, paths...)
	}
	cfgPath := filepath.Join(ws, "config", "bugworld-runtime.json")
	if len(cfgCands) > 0 {
		cfgPath = cfgCands[0]
		for _, c := range cfgCands[1:] {
			if mtime(c).After(mtime(cfgPath)) {
				cfgPath = c
			}
		}
	}
	if isFile(cfgPath) {
		v, err := parseJSONFile(cfgPath)
		if err != nil {
			failures = append(failures, fmt.Sprintf("runtime config unreadable: %v", err))
		} else if cfg, ok := v.(obj); ok {
			type namedHref struct{ where, href string }
			hrefs := []namedHref{{"config siblingHref", getStr(cfg, "siblingHref")}}
			if inst, ok := cfg.get("instances"); ok {
				if arr, ok := inst.([]any); ok {
					for _, e := range arr {
						if entry, ok := e.(obj); ok {
							hrefs = append(hrefs,
								namedHref{"config dashboard_href", getStr(entry, "dashboard_href")},
								namedHref{"config tutorials_href", getStr(entry, "tutorials_href")})
						}
					}
				}
			}
			for _, h := range hrefs {
				checkHref(h.where, h.href)
			}
		}
	}
	if len(failures) > 0 {
		for _, f := range failures {
			fmt.Println("LINK CHECK FAILED: " + f)
		}
		return 1
	}
	fmt.Printf("OK link check (static relative index/dashboard/tutorials triangle, index href %s): %s\n", indexHref, ws)
	return 0
}

func cmdDashboardConfig(args []string) error {
	if err := need(args, 3, "dashboard-config <dashboard.html> <index-href> <runtime-js-rel>"); err != nil {
		return err
	}
	path, indexHref, runtimeRelJS := args[0], args[1], args[2]
	data, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	html := string(data)
	runtimeCfg := "(function(){var r=window.BUGWORLD_RUNTIME||{};" +
		"return {name:r.name||'Bugworld',role:r.role||''," +
		"orchestratorPort:r.orchestratorPort||0,ubiPort:r.ubiPort||0," +
		"uciPort:r.uciPort||0," +
		"dominantOrchestratorPort:r.dominantOrchestratorPort||r.orchestratorPort||0," +
		"siblingName:r.siblingName||'',siblingHref:r.siblingHref||''};})()"
	markerRe := regexp.MustCompile(`(?s)/\*BUGWORLD_CONFIG_START\*/.*?/\*BUGWORLD_CONFIG_END\*/`)
	html2 := markerRe.ReplaceAllString(html, runtimeCfg)
	if html2 == html {
		return fmt.Errorf("dashboard config marker not found")
	}
	html2 = strings.ReplaceAll(html2, "config/bugworld-runtime.js", runtimeRelJS)
	if !strings.Contains(html2, runtimeRelJS) {
		html2 = strings.Replace(html2, "<script>\n'use strict';",
			`<script src="`+runtimeRelJS+`"></script>`+"\n<script>\n'use strict';", 1)
	}
	html2 = strings.ReplaceAll(html2,
		".bughub orchestrator, canonical (scenario two: 5026 dominant / 5126 subsidiary)",
		".bughub orchestrator, canonical year port (scenario two: 50<yy> dominant / 51<yy> subsidiary, yy = Bugworld year ending)")
	html2 = strings.ReplaceAll(html2,
		"Is the dominant Bughub Orchestrator running on port 5026?",
		"Is the dominant Bughub Orchestrator running on its runtime-config port?")
	if !strings.Contains(html2, "bugworld-triangle-nav") {
		html2 = strings.Replace(html2, "</body>",
			`<p id="bugworld-triangle-nav" style="margin:1rem 0"><a href="`+indexHref+`">BUGWORLD Index</a> &middot; <a href="dashboard.html">Dashboard</a> &middot; <a href="tutorials.html">BUGWORLD Tutorials</a></p></body>`, 1)
	}
	if !strings.Contains(html2, "grade0-panel") {
		panel := `<section id="grade0-panel" style="margin:1rem 0;padding:1rem;border:1px solid #30363d;border-radius:10px">` +
			`<h2>Grade 0 &mdash; unelevated nodes (pre-foundation, not admin_role)</h2>` +
			`<p>Grade 0 = registered in the client bugbase; Grade 0.1 = materialised ` +
			`(server.py written at its PTS) but not running; Grade 0.2 = registered + ` +
			`materialised + activated (server verified running). Grades 1/2/3 are ` +
			`admin_role only. Services are not graded.</p>` +
			`<p>UNELEVATED_UBI: <strong id="grade0-ubi">Grade 0.1 &mdash; not running (checking&hellip;)</strong></p>` +
			`<p>UNELEVATED_UCI: <strong id="grade0-uci">Grade 0.1 &mdash; not running (checking&hellip;)</strong></p>` +
			`<p>Orchestrator service (not graded): <strong id="grade0-orch">checking&hellip;</strong></p>` +
			`<p>If a server is not running (for example no Go toolchain or verified prebuilt handler was available yet), ` +
			`the node stays safely at Grade 0.1. See <a href="tutorials.html">BUGWORLD ` +
			`Tutorials</a> &mdash; Grade 0 / not running / opening a terminal &mdash; for ` +
			`copy-paste next steps.</p>` +
			`<script>(function(){` +
			`async function probe(port,path){if(!port)return false;try{var r=await fetch("http://127.0.0.1:"+port+path);return r.ok;}catch(e){try{await fetch("http://127.0.0.1:"+port+path,{mode:"no-cors"});return true;}catch(e2){return false;}}}` +
			`async function node(id,port){var el=document.getElementById(id);if(!el)return;` +
			"el.textContent=(await probe(port,\"/health\"))?\"Grade 0.2 \u2014 running (activated, health verified)\":\"Grade 0.1 \u2014 not running (materialised; see tutorials.html)\";}" +
			`async function svc(id,port){var el=document.getElementById(id);if(!el)return;` +
			`el.textContent=(await probe(port,"/bughub/v1/health"))?"running":"not running";}` +
			`var R=window.BUGWORLD_RUNTIME||{};` +
			`function refresh(){node("grade0-ubi",R.ubiPort||(R.ports&&R.ports.unelevated_ubi));node("grade0-uci",R.uciPort||(R.ports&&R.ports.unelevated_uci));svc("grade0-orch",R.orchestratorPort||(R.ports&&R.ports.orchestrator)||R.dominantOrchestratorPort||(R.instances&&R.instances[0]&&R.instances[0].orchestrator_port));}` +
			`refresh();setInterval(refresh,5000);})();</script></section>`
		html2 = strings.Replace(html2, "</body>", panel+"</body>", 1)
	}
	if err := os.WriteFile(path, []byte(html2), 0o644); err != nil {
		return err
	}
	fmt.Println("OK dashboard: ports/name/role from " + runtimeRelJS + " at runtime (Option B sessions path baked in)")
	return nil
}

// ---------------------------------------------------------------------
// Whole-machine scan. Before install AND before delete, scan for the
// top of the hierarchy / port-leasing authority:
//   1. a verified root pair (.bughub + dbug at the system root)
//      outranks everything;
//   2. then a verified home-root pair/project;
//   3. otherwise a verified scenario-two outer folder (ANY name)
//      whose contents prove it: .bughub + dbug pair markers AND a
//      child named exactly bugworld_project_1 holding its own
//      verified pair.
// Verification is by CONTENTS, never by the outer folder name. Secret
// vault contents are never read; .secrets is never descended into.
// Bounded scan with documented exclusions; if a bound truncates the
// scan that is reported plainly: "no top found" then means "none
// found within the bound", never proof of absence. Bounds are
// overridable for throwaway tests: BUGWORLD_SCAN_ROOTS
// (';'-separated on Windows, ':'-separated elsewhere;
// default every drive root / "/"), BUGWORLD_SCAN_MAX_SECONDS (30),
// BUGWORLD_SCAN_MAX_ENTRIES (200000), BUGWORLD_SCAN_MAX_DEPTH (12).
// Output: human lines plus SCAN_* machine lines for the caller,
// streamed as found (the scripts tee this live).
//
// The initialize and delete variants differ, so both are kept:
// "init" (default) prunes cloud-sync roots (counted; absence inside
// one is unknown_pruned, never a false "none") and finishes with the
// dominance/authority verdicts (existence is not dominance: healthy
// Orchestrator or explicit BUGWORLD_CONFIRM_EXISTING_TOP only).
// "delete" instead reports provably-empty leftover wrappers
// (SCAN_EMPTY_WRAPPER) and stops at SCAN_TOP_*.
// ---------------------------------------------------------------------

var scanExcludedAbs = map[string]bool{
	"/proc": true, "/sys": true, "/dev": true, "/run": true,
	"/usr": true, "/bin": true, "/sbin": true, "/lib": true,
	"/lib64": true, "/etc": true, "/snap": true, "/boot": true,
}

var scanExcludedNames = map[string]bool{
	"node_modules": true, ".git": true, "target": true, ".cache": true,
	"__pycache__": true, ".secrets": true, ".vscode": true, ".mozilla": true,
	".local/share/trash": true,
	".theia-ide":         true, ".theia": true, "site-packages": true,
	"dist-packages": true, "accountpictures": true, ".venv": true,
	"venv": true, ".nuget": true, ".m2": true, ".gradle": true, ".cargo": true,
	".rustup": true, ".npm": true, ".yarn": true, "globalstorage": true,
	"workspacestorage": true, "appdata": true, "user data": true,
	"code cache": true, "gpucache": true, "cache_storage": true,
	"service worker": true, "cacheddata": true, "crashpad": true,
	"windows": true, "program files": true,
	"program files (x86)": true, "programdata": true,
	"$recycle.bin": true, "system volume information": true,
	"recovery": true,
}

// Extra names the initialize variant prunes (RUN22.2 scan speed:
// cloud-sync roots can hydrate/stall on enumeration, plus known
// Windows cache/junction trees). Position checks and explicit paths
// are NEVER excluded, so a canonical/home/explicit install is still
// found.
var scanCloudNames = map[string]bool{
	"onedrive": true, "dropbox": true, "google drive": true,
	"icloud drive": true, ".dropbox": true,
}

var scanInitExtraExcluded = map[string]bool{
	"$windows.~bt": true, "$windows.~ws": true, "$winreagent": true,
	"config.msi": true, "msocache": true, "perflogs": true,
	"documents and settings": true, "application data": true,
	"local settings": true, "my documents": true, "nethood": true,
	"printhood": true, "sendto": true, "recent": true,
	"cookies": true, ".trash": true,
}

// Browser/editor cache trees eat the scan bound (RUN7). Blind crawl
// only: position checks and explicit paths are never excluded.
var scanExcludedFragments = []string{
	"/User Data/", "/.vscode/extensions/",
	"/.config/google-chrome/", "/.config/chromium/",
	"/.config/microsoft-edge/", "/.config/BraveSoftware/",
	"/.mozilla/", "/AppData/Local/Google/Chrome/",
	"/AppData/Local/Microsoft/Edge/", "/AppData/Roaming/Code/",
	"/Library/Application Support/Google/Chrome/",
	"/Library/Caches/", "/.local/share/Trash/",
}

// Fragment checks are string scans over the whole path; only run them
// when the entry name could complete a fragment (an ancestor matching
// a fragment was already excluded before being queued).
var scanFragmentTriggers = map[string]bool{
	"user data": true, "extensions": true, "google-chrome": true,
	"chromium": true, "microsoft-edge": true, "bravesoftware": true,
	".mozilla": true, "chrome": true, "edge": true, "code": true,
	"caches": true, "trash": true,
}

type scanCandidate struct{ kind, path string }

type scanner struct {
	deleteMode    bool
	initMode      bool
	roots         []string
	maxSeconds    float64
	maxEntries    int
	maxDepth      int
	systemRoot    string
	homeRoot      string
	start         time.Time
	deadline      time.Time
	visited       int
	permErrors    int
	excluded      int
	prunedCloud   int
	truncated     bool
	truncatedWhy  string
	scanError     string
	candidates    []scanCandidate
	emptyWrappers []string
	lastProgress  time.Time
}

func isCloudName(name string) bool {
	n := strings.ToLower(name)
	return scanCloudNames[n] || strings.HasPrefix(n, "onedrive -")
}

func (s *scanner) excludedName(name string) bool {
	n := strings.ToLower(name)
	if scanExcludedNames[n] || n == ".bughub" || n == "dbug" ||
		strings.HasPrefix(n, "python3") || strings.HasPrefix(n, "python-") ||
		strings.HasPrefix(n, ".python") {
		return true
	}
	if s.initMode {
		return scanInitExtraExcluded[n] || scanCloudNames[n] ||
			isCloudName(name) || strings.HasPrefix(n, "$windows.~")
	}
	return false
}

func (s *scanner) isExcluded(path, name string) bool {
	if scanExcludedAbs[path] || scanExcludedNames[strings.ToLower(name)] {
		return true
	}
	if s.initMode {
		if scanInitExtraExcluded[strings.ToLower(name)] || scanCloudNames[strings.ToLower(name)] || isCloudName(name) {
			return true
		}
		if !scanFragmentTriggers[strings.ToLower(name)] {
			return false
		}
	}
	probe := strings.ReplaceAll(path, string(os.PathSeparator), "/") + "/"
	for _, f := range scanExcludedFragments {
		if strings.Contains(probe, f) {
			return true
		}
	}
	return false
}

func scanPrio(name string) int {
	n := strings.ToLower(name)
	switch {
	case strings.HasPrefix(n, "bugworld"):
		return 0
	case strings.HasPrefix(n, "dbug"):
		return 1
	case n == "users" || n == "home" || n == "documents" || n == "desktop":
		return 2
	default:
		return 3
	}
}

var scanNodeTypes = []string{"agent", "alias", "id", "openid", "superid"}

func verifiedPair(folder string) bool {
	hub := filepath.Join(folder, ".bughub")
	ten := filepath.Join(folder, "dbug")
	if !isDirNoLink(hub) || !isDirNoLink(ten) {
		return false
	}
	hubOK := false
	for _, m := range []string{"config/bughub.json", "config.json", "db/bugbase.db", "src/main.js"} {
		if exists(filepath.Join(hub, m)) {
			hubOK = true
			break
		}
	}
	tenOK := isDirNoLink(filepath.Join(ten, "workspace"))
	if !tenOK {
		for _, t := range scanNodeTypes {
			if isDirNoLink(filepath.Join(ten, t)) {
				tenOK = true
				break
			}
		}
	}
	return hubOK && tenOK
}

func canonPath(p string) string {
	abs, err := filepath.Abs(p)
	if err != nil {
		abs = p
	}
	if runtime.GOOS == "windows" {
		return strings.ToLower(abs)
	}
	return abs
}

func (s *scanner) isSystemRoot(folder string) bool {
	return canonPath(folder) == canonPath(s.systemRoot)
}

func (s *scanner) isHomeCanonical(folder string) bool {
	return canonPath(folder) == canonPath(s.homeRoot) ||
		(canonPath(filepath.Dir(folder)) == canonPath(s.homeRoot) &&
			filepath.Base(folder) == "bugworld_project_0")
}

// classify returns the candidate kind for a folder, or "". Contents,
// not name; a nested/renamed scenario-two outer is never mislabelled
// root_pair merely for sitting at a scan root.
func (s *scanner) classify(folder string) string {
	if !verifiedPair(folder) {
		return ""
	}
	if s.isSystemRoot(folder) {
		return "root_pair"
	}
	if s.isHomeCanonical(folder) {
		return "home_root"
	}
	inner := filepath.Join(folder, "bugworld_project_1")
	if isDirNoLink(inner) && verifiedPair(inner) {
		return "scenario_two_outer"
	}
	return "legacy_single_pair"
}

func pairState(folder string) string {
	if verifiedPair(folder) {
		return "authentic"
	}
	if isDirNoLink(filepath.Join(folder, ".bughub")) || isDirNoLink(filepath.Join(folder, "dbug")) {
		return "incomplete"
	}
	return "absent"
}

func (s *scanner) recordPosition(posKind, posPath string, always bool) string {
	state := pairState(posPath)
	if always || state != "absent" {
		fmt.Printf("SCAN_POSITION=%s %s %s\n", posKind, posPath, state)
	}
	if state == "authentic" {
		kind := posKind
		if kind != "root_pair" && kind != "home_root" {
			kind = s.classify(posPath)
			if kind == "" {
				kind = "legacy_single_pair"
			}
		}
		known := false
		for _, c := range s.candidates {
			if canonPath(c.path) == canonPath(posPath) {
				known = true
			}
		}
		if !known {
			s.candidates = append(s.candidates, scanCandidate{kind, posPath})
			fmt.Printf("  position check: authentic Bug World pair at %s (%s) - found shallow, before deep scan.\n", posPath, kind)
		}
	} else if state == "incomplete" {
		fmt.Printf("SCAN_INCOMPLETE_POSITION=%s %s\n", posKind, posPath)
		fmt.Printf("  WARNING: incomplete Bug World pair at %s - not authentic, NOT given dominance.\n", posPath)
	}
	return state
}

func (s *scanner) recordEmptyWrapper(path string) {
	if !isEmptyWrapper(path, 0) {
		return
	}
	c := canonPath(path)
	for _, existing := range s.emptyWrappers {
		ec := canonPath(existing)
		if c == ec || strings.HasPrefix(c, ec+string(os.PathSeparator)) {
			return
		}
	}
	s.emptyWrappers = append(s.emptyWrappers, path)
	fmt.Printf("SCAN_EMPTY_WRAPPER=%s\n", path)
	fmt.Printf("  position check: empty leftover Bugworld wrapper at %s (only empty bugworld_project_N folders inside; no pair, no servers, no files) - not a top / port-leasing authority.\n", path)
}

// Priority queue for the breadth-first deep walk: shallow/nested
// projects first, bugworld-named children prioritised (RUN10: DFS let
// deep cache trees eat the whole bound before shallow candidates).
type scanItem struct {
	depth      int
	prio       int
	seq        int
	folder     string
	suppressed bool
}
type scanHeap []scanItem

func (h scanHeap) Len() int { return len(h) }
func (h scanHeap) Less(i, j int) bool {
	if h[i].depth != h[j].depth {
		return h[i].depth < h[j].depth
	}
	if h[i].prio != h[j].prio {
		return h[i].prio < h[j].prio
	}
	return h[i].seq < h[j].seq
}
func (h scanHeap) Swap(i, j int) { h[i], h[j] = h[j], h[i] }
func (h *scanHeap) Push(x any)   { *h = append(*h, x.(scanItem)) }
func (h *scanHeap) Pop() any {
	old := *h
	n := len(old)
	item := old[n-1]
	*h = old[:n-1]
	return item
}

func envFloat(name, fallback string) float64 {
	v := os.Getenv(name)
	if v == "" {
		v = fallback
	}
	f, err := strconv.ParseFloat(v, 64)
	if err != nil {
		f, _ = strconv.ParseFloat(fallback, 64)
	}
	return f
}

func envInt(name, fallback string) int {
	v := os.Getenv(name)
	if v == "" {
		v = fallback
	}
	n, err := strconv.Atoi(v)
	if err != nil {
		n, _ = strconv.Atoi(fallback)
	}
	return n
}

func formatBoundSeconds(f float64) string {
	// Python %s of a float: 30.0, not 30.
	if f == float64(int64(f)) {
		return strconv.FormatInt(int64(f), 10) + ".0"
	}
	return strconv.FormatFloat(f, 'g', -1, 64)
}

func cmdMachineScan(args []string) error {
	// No argument = superset for both scripts as wired (both call it
	// bare): initialize behaviour (cloud pruning + authority
	// verdicts) plus delete's empty-wrapper reporting, which the
	// initialize caller simply does not parse. Explicit init/delete
	// reproduce each old block exactly.
	mode := "both"
	if len(args) > 0 {
		mode = args[0]
	}
	if mode != "init" && mode != "delete" && mode != "both" {
		return fmt.Errorf("usage: bugworld-generator machine-scan [init|delete]")
	}
	// Scan roots: BUGWORLD_SCAN_ROOTS is ';'-separated on Windows
	// (drive roots contain ':') and ':'-separated elsewhere, matching
	// each script family's contract. Default: every existing drive
	// root on Windows, "/" elsewhere.
	rootsEnv := os.Getenv("BUGWORLD_SCAN_ROOTS")
	var roots []string
	if rootsEnv == "" {
		if runtime.GOOS == "windows" {
			for c := 'A'; c <= 'Z'; c++ {
				drive := string(c) + ":\\"
				if exists(drive) {
					roots = append(roots, drive)
				}
			}
		} else {
			roots = []string{"/"}
		}
	} else {
		sep := ":"
		if runtime.GOOS == "windows" {
			sep = ";"
		}
		for _, r := range strings.Split(rootsEnv, sep) {
			if r != "" {
				roots = append(roots, r)
			}
		}
	}
	systemRoot := os.Getenv("BUGWORLD_SYSTEM_ROOT")
	if systemRoot == "" {
		if runtime.GOOS == "windows" {
			drive := os.Getenv("SystemDrive")
			if drive == "" {
				drive = "C:"
			}
			systemRoot = drive + `\`
		} else {
			systemRoot = "/"
		}
	}
	if abs, err := filepath.Abs(systemRoot); err == nil {
		systemRoot = abs
	}
	homeRoot := os.Getenv("BUGWORLD_HOME_ROOT")
	if homeRoot == "" {
		homeRoot, _ = os.UserHomeDir()
	}
	if abs, err := filepath.Abs(homeRoot); err == nil {
		homeRoot = abs
	}
	s := &scanner{
		initMode:   mode == "init" || mode == "both",
		deleteMode: mode == "delete" || mode == "both",
		roots:      roots,
		maxSeconds: envFloat("BUGWORLD_SCAN_MAX_SECONDS", "30"),
		maxEntries: envInt("BUGWORLD_SCAN_MAX_ENTRIES", "200000"),
		maxDepth:   envInt("BUGWORLD_SCAN_MAX_DEPTH", "12"),
		systemRoot: systemRoot,
		homeRoot:   homeRoot,
		start:      time.Now(),
	}
	s.deadline = s.start.Add(time.Duration(s.maxSeconds * float64(time.Second)))
	s.lastProgress = s.start

	// Position + shallow checks FIRST, so a slow/truncated deep scan
	// can never hide a shallow install.
	s.recordPosition("root_pair", s.systemRoot, true)
	s.recordPosition("home_root", s.homeRoot, true)
	s.recordPosition("home_root", filepath.Join(s.homeRoot, "bugworld_project_0"), true)
	var shallowBases []string
	seenBase := map[string]bool{}
	baseList := []string{s.systemRoot, s.homeRoot}
	for _, r := range roots {
		if abs, err := filepath.Abs(r); err == nil {
			baseList = append(baseList, abs)
		} else {
			baseList = append(baseList, r)
		}
	}
	for _, b := range baseList {
		if !seenBase[canonPath(b)] {
			seenBase[canonPath(b)] = true
			shallowBases = append(shallowBases, b)
		}
	}
	shallowChecked := 0
	for _, base := range shallowBases {
		for i := 0; i < 10; i++ {
			proj := filepath.Join(base, fmt.Sprintf("bugworld_project_%d", i))
			shallowChecked++
			s.recordPosition("shallow_project", proj, false)
			if s.deleteMode {
				s.recordEmptyWrapper(proj)
			}
			nested := filepath.Join(proj, fmt.Sprintf("bugworld_project_%d", i))
			shallowChecked++
			s.recordPosition("shallow_nested", nested, false)
			if s.deleteMode {
				s.recordEmptyWrapper(nested)
			}
		}
	}
	fmt.Printf("SCAN_SHALLOW_CHECKED=%d bases=%s\n", shallowChecked, strings.Join(shallowBases, ","))
	fmt.Printf("Deep whole-machine scan now starting (bound %ss / %d entries / depth %d; progress every 20000 entries or 5s)...\n",
		formatBoundSeconds(s.maxSeconds), s.maxEntries, s.maxDepth)

	s.deepScan()
	s.report()
	return nil
}

func (s *scanner) deepScan() {
	defer func() {
		// Deep-scan failure must never hide shallow proof or show a
		// traceback. Shallow candidates stand; the deep remainder is
		// UNKNOWN (fail closed, honest reason).
		if r := recover(); r != nil {
			s.truncated = true
			if msg, ok := r.(string); ok {
				s.scanError = msg
			} else {
				s.scanError = fmt.Sprintf("%T: %v", r, r)
			}
			s.scanError = strings.ReplaceAll(s.scanError, "\n", " ")
			if s.truncatedWhy == "" {
				s.truncatedWhy = "scan_error"
			}
			fmt.Println("SCAN_DEEP_ERROR=" + s.scanError)
			fmt.Println("  WARNING: the deep scan stopped early (" + s.scanError + "). Installs already found by the shallow position checks above are still shown; anything beyond that is UNKNOWN, not 'none found'.")
		}
	}()
	if os.Getenv("BUGWORLD_SCAN_SIMULATE_ERROR") == "1" {
		panic("RuntimeError: simulated deep-scan failure 100% literal")
	}
	enumCheckEvery := 128
	if s.initMode {
		enumCheckEvery = 16
	}
	for _, root := range s.roots {
		if abs, err := filepath.Abs(root); err == nil {
			root = abs
		}
		rVisited, rExcluded, rPerm := s.visited, s.excluded, s.permErrors
		rTruncated, rStart, rReason := false, time.Now(), ""
		fmt.Printf("Machine scan root: %s (bound %ss / %d entries / depth %d; system dirs excluded, permission errors tolerated)\n",
			root, formatBoundSeconds(s.maxSeconds), s.maxEntries, s.maxDepth)
		stack := &scanHeap{{depth: 0, prio: 0, seq: 0, folder: root}}
		heap.Init(stack)
		seq := 1
		for stack.Len() > 0 {
			if s.visited >= s.maxEntries || !time.Now().Before(s.deadline) {
				s.truncated = true
				rTruncated = true
				switch {
				case s.visited >= s.maxEntries:
					rReason = "entry_bound"
				case s.visited == rVisited && canonPath(root) != canonPath(s.roots[0]):
					rReason = "global_deadline_exceeded_before_root"
				default:
					rReason = "deadline_exceeded"
				}
				if s.truncatedWhy == "" {
					s.truncatedWhy = rReason
				}
				break
			}
			item := heap.Pop(stack).(scanItem)
			s.visited++
			if s.visited%20000 == 0 || time.Since(s.lastProgress) >= 5*time.Second {
				s.lastProgress = time.Now()
				fmt.Printf("SCAN_PROGRESS=visited=%d elapsed_seconds=%.1f bound_seconds=%s bound_entries=%d current=%s\n",
					s.visited, time.Since(s.start).Seconds(), formatBoundSeconds(s.maxSeconds), s.maxEntries, item.folder)
			}
			kind := s.classify(item.folder)
			suppressed := item.suppressed
			if kind != "" && !suppressed {
				known := false
				for _, c := range s.candidates {
					if canonPath(c.path) == canonPath(item.folder) {
						known = true
					}
				}
				if !known {
					s.candidates = append(s.candidates, scanCandidate{kind, item.folder})
				}
				// Pair interiors (incl. any secret vault) are never
				// scanned (.bughub/dbug excluded below). Descendants
				// of a scenario-two outer are its subsidiary chain
				// (suppressed as separate tops); descendants of a
				// root pair are still candidates.
				if kind != "root_pair" {
					suppressed = true
				}
			}
			if item.depth >= s.maxDepth {
				continue
			}
			entries, err := os.ReadDir(item.folder)
			if err != nil {
				s.permErrors++
				continue
			}
			examined := 0
			for _, entry := range entries {
				examined++
				if examined%enumCheckEvery == 0 && time.Since(s.start).Seconds() > s.maxSeconds {
					s.truncated = true
					rTruncated = true
					rReason = "deadline_exceeded_during_enumeration"
					if s.truncatedWhy == "" {
						s.truncatedWhy = rReason
					}
					break
				}
				if s.excludedName(entry.Name()) {
					s.excluded++
					if s.initMode && isCloudName(entry.Name()) && entry.IsDir() &&
						entry.Type()&os.ModeSymlink == 0 {
						s.prunedCloud++
					}
					continue
				}
				if entry.Type()&os.ModeSymlink != 0 || !entry.IsDir() {
					continue
				}
				path := filepath.Join(item.folder, entry.Name())
				if s.isExcluded(path, entry.Name()) {
					s.excluded++
					continue
				}
				seq++
				heap.Push(stack, scanItem{
					depth: item.depth + 1, prio: scanPrio(entry.Name()),
					seq: seq, folder: path, suppressed: suppressed,
				})
			}
		}
		reason := rReason
		if reason == "" {
			reason = "none"
		}
		fmt.Printf("SCAN_ROOT_STATS=root=%s visited=%d permission_errors=%d excluded=%d truncated=%s truncated_reason=%s elapsed_seconds=%.2f\n",
			root, s.visited-rVisited, s.permErrors-rPerm, s.excluded-rExcluded,
			boolStr(rTruncated), reason, time.Since(rStart).Seconds())
	}
}

func boolStr(b bool) string {
	if b {
		return "true"
	}
	return "false"
}

func (s *scanner) report() {
	// De-duplicate, keep order; suppress a nested candidate inside an
	// authentic scenario-two/home outer (its subsidiary, not a
	// separate top); a root pair does NOT suppress a separate project.
	seen := map[string]bool{}
	var uniq []scanCandidate
	for _, c := range s.candidates {
		if !seen[c.path] {
			seen[c.path] = true
			uniq = append(uniq, c)
		}
	}
	var kept []scanCandidate
	for _, c := range uniq {
		nested := false
		for _, q := range uniq {
			if q.path != c.path && (q.kind == "scenario_two_outer" || q.kind == "home_root") &&
				strings.HasPrefix(canonPath(c.path), canonPath(q.path)+string(os.PathSeparator)) {
				nested = true
			}
		}
		if !nested {
			kept = append(kept, c)
		}
	}
	s.candidates = kept
	if s.initMode {
		sort.SliceStable(s.candidates, func(i, j int) bool {
			if canonPath(s.candidates[i].path) != canonPath(s.candidates[j].path) {
				return canonPath(s.candidates[i].path) < canonPath(s.candidates[j].path)
			}
			return s.candidates[i].kind < s.candidates[j].kind
		})
	}
	var rootsFound, homeFound, outers []string
	for _, c := range s.candidates {
		switch c.kind {
		case "root_pair":
			rootsFound = append(rootsFound, c.path)
		case "home_root":
			homeFound = append(homeFound, c.path)
		case "scenario_two_outer":
			outers = append(outers, c.path)
		}
	}
	for _, c := range s.candidates {
		fmt.Printf("SCAN_CANDIDATE=%s %s\n", c.kind, c.path)
		switch c.kind {
		case "root_pair":
			fmt.Printf("  scan found verified root pair at %s — top of the hierarchy, port-leasing authority (outranks any scenario-two outer).\n", c.path)
		case "scenario_two_outer":
			fmt.Printf("  scan found verified scenario-two outer at %s (contents verified; bugworld_project_1 marker present).\n", c.path)
		default:
			fmt.Printf("  scan found legacy single pair at %s (no bugworld_project_1 marker; pre-minimum-two install, not a scenario-two top).\n", c.path)
		}
	}
	topKind, topPath := "none", ""
	switch {
	case len(rootsFound) > 0:
		topKind, topPath = "root_pair", rootsFound[0]
	case len(homeFound) > 0:
		choice := homeFound
		if s.deleteMode {
			// Delete variant prefers the bugworld_project_0 outer
			// over a naked home pair here; the initialize variant
			// applies that preference in the authority verdict.
			var outer []string
			for _, p := range homeFound {
				if filepath.Base(p) == "bugworld_project_0" {
					outer = append(outer, p)
				}
			}
			if len(outer) > 0 {
				choice = outer
			}
		}
		topKind, topPath = "home_root", choice[0]
	case len(outers) == 1:
		topKind, topPath = "scenario_two_outer", outers[0]
	case len(outers) > 1:
		topKind = "ambiguous_multiple"
	case s.truncated:
		topKind = "unknown_truncated"
	case s.initMode && s.prunedCloud > 0:
		topKind = "unknown_pruned"
	}
	elapsed := time.Since(s.start).Seconds()
	why := s.truncatedWhy
	if why == "" {
		why = "none"
	}
	fmt.Printf("SCAN_STATS=visited=%d permission_errors=%d excluded=%d truncated=%s truncated_reason=%s elapsed_seconds=%.2f\n",
		s.visited, s.permErrors, s.excluded, boolStr(s.truncated), why, elapsed)
	fmt.Printf("SCAN_TRUNCATED=%s\n", boolStr(s.truncated))
	if s.initMode {
		fmt.Printf("SCAN_PRUNED_CLOUD_ROOTS=%d\n", s.prunedCloud)
		if s.prunedCloud > 0 {
			fmt.Printf("  NOTE: %d cloud-sync root(s) (OneDrive/Dropbox/Google Drive/iCloud) were pruned from the blind deep crawl for speed; position checks and explicit paths were not excluded. Absence inside a pruned cloud root is UNKNOWN, not 'none found'.\n", s.prunedCloud)
		}
	}
	scanErr := s.scanError
	if scanErr == "" {
		scanErr = "none"
	}
	fmt.Printf("SCAN_ERROR=%s\n", scanErr)
	if s.truncated && s.scanError == "" {
		fmt.Println("  WARNING: scan hit its bound and was truncated; the top beyond the bound is UNKNOWN (not 'none found'). Position checks above still stand on their stated basis.")
	}
	if topKind == "ambiguous_multiple" {
		fmt.Printf("  WARNING: %d unrelated scenario-two outers found and no root pair; port-leasing authority is ambiguous and needs a ruling.\n", len(outers))
	}
	fmt.Printf("SCAN_TOP_KIND=%s\n", topKind)
	fmt.Printf("SCAN_TOP_PATH=%s\n", topPath)
	if s.initMode {
		s.reportAuthority(rootsFound, homeFound)
	}
}

// reportAuthority: a folder found by scan is NOT dominant merely for
// existing (Douglas, 2026-12-20). An existing top is port-leasing
// authority only if its Orchestrator is running/healthy (health body
// bughub_root must match this candidate) or the user explicitly
// confirms it via BUGWORLD_CONFIRM_EXISTING_TOP. Otherwise it is a
// stale-folder warning and a new install stands as its own dominant.
func (s *scanner) reportAuthority(rootsFound, homeFound []string) {
	declaredPort := func(kind, path string) int {
		for _, rel := range []string{".bughub/config/bughub.json", ".bughub/config.json"} {
			v, err := parseJSONFile(filepath.Join(path, rel))
			if err != nil {
				continue
			}
			root, ok := v.(obj)
			if !ok {
				continue
			}
			port, _ := getObj(root, "control").get("listen_port")
			if !truthy(port) {
				port, _ = root.get("orchestrator_port")
			}
			if n, ok := numInt(port); ok && n != 0 {
				return int(n)
			}
		}
		yy := time.Now().Year() % 100
		if kind == "root_pair" {
			return 2000 + yy
		}
		return 5000 + yy
	}
	healthyCheck := func(kind, path string) (bool, int) {
		port := declaredPort(kind, path)
		client := &http.Client{Timeout: 2 * time.Second}
		resp, err := client.Get(fmt.Sprintf("http://127.0.0.1:%d/bughub/v1/health", port))
		if err != nil {
			return false, port
		}
		defer resp.Body.Close()
		body, err := io.ReadAll(io.LimitReader(resp.Body, 1<<20))
		if err != nil {
			return false, port
		}
		v, err := parseJSON(body)
		if err != nil {
			return false, port
		}
		doc, ok := v.(obj)
		if !ok {
			return false, port
		}
		want := canonPath(filepath.Join(path, ".bughub"))
		got := canonPath(getStr(doc, "bughub_root"))
		return getStr(doc, "status") == "ok" && got == want, port
	}
	var tops []scanCandidate
	for _, c := range s.candidates {
		if c.kind == "root_pair" || c.kind == "home_root" || c.kind == "scenario_two_outer" {
			tops = append(tops, c)
		}
	}
	var healthy []scanCandidate
	for _, c := range tops {
		ok, port := healthyCheck(c.kind, c.path)
		state := "not-running"
		if ok {
			state = "healthy"
			healthy = append(healthy, c)
		}
		fmt.Printf("SCAN_CANDIDATE_HEALTH=%s %s port=%d %s\n", c.kind, c.path, port, state)
		if !ok && c.kind != "root_pair" && c.kind != "home_root" {
			fmt.Printf("  WARNING: stale Bug World folder at %s - its Orchestrator is not running/healthy, so it is NOT given dominance.\n", c.path)
		}
	}
	confirm := strings.TrimSpace(os.Getenv("BUGWORLD_CONFIRM_EXISTING_TOP"))
	var confirmed *scanCandidate
	if confirm != "" {
		if confirm == "1" && len(tops) == 1 {
			confirmed = &tops[0]
		} else {
			for i, c := range tops {
				if canonPath(confirm) == canonPath(c.path) {
					confirmed = &tops[i]
				}
			}
		}
	}
	authorityKind, authorityPath, authorityReason := "none", "", "none"
	var healthyOuters []string
	for _, c := range healthy {
		if c.kind == "scenario_two_outer" {
			healthyOuters = append(healthyOuters, c.path)
		}
	}
	// Deterministic precedence: system-root position, then canonical
	// home-root position, then explicit user confirmation, then
	// exactly one healthy outer. Multiple healthy outers fail closed.
	switch {
	case len(rootsFound) > 0:
		authorityKind, authorityPath, authorityReason = "root_pair", rootsFound[0], "root-position"
	case len(homeFound) > 0:
		choice := homeFound
		var outer []string
		for _, p := range homeFound {
			if filepath.Base(p) == "bugworld_project_0" {
				outer = append(outer, p)
			}
		}
		if len(outer) > 0 {
			choice = outer
		}
		authorityKind, authorityPath, authorityReason = "home_root", choice[0], "home-root-position"
	case confirmed != nil:
		authorityKind, authorityPath, authorityReason = confirmed.kind, confirmed.path, "user-confirmed"
	case len(healthyOuters) == 1:
		authorityKind, authorityPath, authorityReason = "scenario_two_outer", healthyOuters[0], "healthy"
	case len(healthyOuters) > 1:
		authorityKind, authorityReason = "ambiguous_healthy", "ambiguous-healthy"
	case len(tops) > 0:
		authorityReason = "stale-only"
	}
	fmt.Printf("SCAN_AUTHORITY_KIND=%s\n", authorityKind)
	fmt.Printf("SCAN_AUTHORITY_PATH=%s\n", authorityPath)
	fmt.Printf("SCAN_AUTHORITY_REASON=%s\n", authorityReason)
	isHealthy := func(c scanCandidate) bool {
		for _, h := range healthy {
			if h == c {
				return true
			}
		}
		return false
	}
	for _, c := range tops {
		selected := authorityPath != "" && canonPath(c.path) == canonPath(authorityPath)
		why := ""
		switch {
		case selected:
			why = authorityReason
		case c.kind == "root_pair" || c.kind == "home_root":
			why = "position-outranked"
		case isHealthy(c):
			why = "healthy"
		default:
			why = "stale-not-running"
		}
		verdict := "rejected"
		if selected {
			verdict = "selected"
		}
		fmt.Printf("SCAN_CANDIDATE_DECISION=%s|%s|%s|%s\n", c.path, c.kind, verdict, why)
	}
	for _, c := range s.candidates {
		if (c.kind == "scenario_two_outer" || c.kind == "legacy_single_pair") && !isHealthy(c) {
			fmt.Printf("SCAN_STALE_CANDIDATE=%s|%s\n", c.kind, c.path)
		}
	}
}

// ---------------------------------------------------------------------
// Listener enumeration, health signature, process descendants.
// The old purge probe shelled out to ss/lsof/netstat from Python;
// here Linux reads /proc/net/tcp{,6} + inode->PID directly and macOS
// parses lsof, both bounded by the caller's timeout, with the same
// output lines and __PURGE_ERROR__ contract: an unknown port state
// must never read as "free".
// ---------------------------------------------------------------------

type listenerRow struct {
	port    string
	address string
	pid     string
}

// linuxListeners reads LISTEN sockets (state 0A) from /proc/net/tcp
// and tcp6, resolving socket inodes to PIDs via /proc/*/fd.
func linuxListeners(ports map[string]bool) ([]listenerRow, error) {
	type sock struct{ port, address, inode string }
	var socks []sock
	found := false
	for _, file := range []string{"/proc/net/tcp", "/proc/net/tcp6"} {
		data, err := os.ReadFile(file)
		if err != nil {
			continue
		}
		found = true
		lines := strings.Split(string(data), "\n")
		for _, line := range lines[1:] {
			f := strings.Fields(line)
			if len(f) < 10 || f[3] != "0A" { // 0A = LISTEN
				continue
			}
			local := f[1] // HEXADDR:HEXPORT
			idx := strings.LastIndex(local, ":")
			if idx < 0 {
				continue
			}
			portNum, err := strconv.ParseInt(local[idx+1:], 16, 32)
			if err != nil {
				continue
			}
			port := strconv.FormatInt(portNum, 10)
			if !ports[port] {
				continue
			}
			socks = append(socks, sock{port, decodeProcAddress(local[:idx], file) + ":" + port, f[9]})
		}
	}
	if !found {
		return nil, fmt.Errorf("/proc/net/tcp unreadable")
	}
	pidByInode := map[string]string{}
	if len(socks) > 0 {
		entries, _ := os.ReadDir("/proc")
		for _, e := range entries {
			if !isNumeric(e.Name()) {
				continue
			}
			fds, err := os.ReadDir(filepath.Join("/proc", e.Name(), "fd"))
			if err != nil {
				continue // other users' processes: pid stays unknown
			}
			for _, fd := range fds {
				target, err := os.Readlink(filepath.Join("/proc", e.Name(), "fd", fd.Name()))
				if err != nil {
					continue
				}
				if strings.HasPrefix(target, "socket:[") && strings.HasSuffix(target, "]") {
					inode := target[len("socket:[") : len(target)-1]
					if _, taken := pidByInode[inode]; !taken {
						pidByInode[inode] = e.Name()
					}
				}
			}
		}
	}
	rows := make([]listenerRow, 0, len(socks))
	for _, s := range socks {
		rows = append(rows, listenerRow{s.port, s.address, pidByInode[s.inode]})
	}
	return rows, nil
}

func decodeProcAddress(hexAddr, file string) string {
	raw, err := hex.DecodeString(hexAddr)
	if err != nil {
		return hexAddr
	}
	if strings.HasSuffix(file, "tcp6") && len(raw) == 16 {
		// /proc/net/tcp6 stores each 32-bit word little-endian.
		ip := make(net.IP, 16)
		for w := 0; w < 4; w++ {
			for i := 0; i < 4; i++ {
				ip[w*4+i] = raw[w*4+3-i]
			}
		}
		if ip.IsUnspecified() {
			return "[::]"
		}
		return "[" + ip.String() + "]"
	}
	if len(raw) == 4 {
		return net.IPv4(raw[3], raw[2], raw[1], raw[0]).String()
	}
	return hexAddr
}

func isNumeric(s string) bool {
	if s == "" {
		return false
	}
	for _, c := range s {
		if c < '0' || c > '9' {
			return false
		}
	}
	return true
}

// lsofListeners parses `lsof -nP -iTCP -sTCP:LISTEN -Fpcn`
// (p<pid>, c<command>, n<address:port> lines), bounded by timeout.
func lsofListeners(ports map[string]bool, timeout time.Duration) ([]listenerRow, error) {
	path, err := exec.LookPath("lsof")
	if err != nil {
		return nil, fmt.Errorf("lsof: %v", err)
	}
	out, err := runBounded(timeout, path, "-nP", "-iTCP", "-sTCP:LISTEN", "-Fpcn")
	if err != nil {
		// lsof exits 1 when nothing matches; that is an answer.
		if exitErr, ok := err.(*exec.ExitError); !ok || exitErr.ExitCode() != 1 {
			return nil, fmt.Errorf("lsof: %v", err)
		}
	}
	var rows []listenerRow
	pid := ""
	for _, line := range strings.Split(out, "\n") {
		if strings.HasPrefix(line, "p") {
			pid = line[1:]
		} else if strings.HasPrefix(line, "n") {
			local := line[1:]
			idx := strings.LastIndex(local, ":")
			if idx < 0 {
				continue
			}
			if port := local[idx+1:]; ports[port] {
				rows = append(rows, listenerRow{port, local, pid})
			}
		}
	}
	return rows, nil
}

func runBounded(timeout time.Duration, name string, args ...string) (string, error) {
	cmd := exec.Command(name, args...)
	var buf bytes.Buffer
	cmd.Stdout = &buf
	if err := cmd.Start(); err != nil {
		return "", err
	}
	done := make(chan error, 1)
	go func() { done <- cmd.Wait() }()
	select {
	case err := <-done:
		return buf.String(), err
	case <-time.After(timeout):
		cmd.Process.Kill()
		<-done
		return buf.String(), fmt.Errorf("timed out after %s", timeout)
	}
}

// probeListeners answers "who listens on these ports" or explains
// why it cannot. Linux: /proc directly. Elsewhere: lsof.
func probeListeners(ports map[string]bool, timeout time.Duration) ([]listenerRow, error) {
	if runtime.GOOS == "linux" {
		rows, err := linuxListeners(ports)
		if err == nil {
			return rows, nil
		}
		// Fall through to lsof before declaring the state unknown.
		if rows2, err2 := lsofListeners(ports, timeout); err2 == nil {
			return rows2, nil
		} else {
			return nil, fmt.Errorf("proc: %v; %v", err, err2)
		}
	}
	return lsofListeners(ports, timeout)
}

func cmdPurgeListeners(args []string) int {
	if len(args) < 1 {
		fmt.Println("__PURGE_ERROR__|usage: purge-listeners <timeout> <ports...>")
		return 2
	}
	timeoutSec := atoiOr(args[0], 0)
	if timeoutSec < 1 {
		timeoutSec = 1
	}
	ports := map[string]bool{}
	for _, p := range args[1:] {
		ports[p] = true
	}
	rows, err := probeListeners(ports, time.Duration(timeoutSec)*time.Second)
	if err != nil {
		fmt.Printf("__PURGE_ERROR__|no listener tool could answer (%v)\n", err)
		return 2
	}
	seen := map[string]bool{}
	for _, r := range rows {
		line := fmt.Sprintf("%s|%s|%s", r.port, r.address, r.pid)
		if !seen[line] {
			seen[line] = true
			fmt.Println(line)
		}
	}
	return 0
}

// cmdListeners: address|pid lines for one port (delete shape). The
// old block used ss only and printed nothing on failure (the shell
// wrapped it in || true); this answers from /proc or lsof instead.
func cmdListeners(args []string) error {
	if err := need(args, 1, "listeners <port>"); err != nil {
		return err
	}
	rows, err := probeListeners(map[string]bool{args[0]: true}, 10*time.Second)
	if err != nil {
		return nil
	}
	for _, r := range rows {
		fmt.Printf("%s|%s\n", r.address, r.pid)
	}
	return nil
}

// cmdHealthSignature probes /bughub/v1/health then /health within
// the budget (2s per path). Exit 0 + a "health: ..." line only for a
// provable Bugworld signature.
func cmdHealthSignature(args []string) int {
	if len(args) < 3 {
		return 1
	}
	port, pid := args[0], args[1]
	budget := atoiOr(args[2], 0)
	if budget < 1 {
		budget = 1
	}
	deadline := time.Now().Add(time.Duration(budget) * time.Second)
	for _, path := range []string{"/bughub/v1/health", "/health"} {
		left := time.Until(deadline)
		if left <= 0 {
			break
		}
		perPath := 2 * time.Second
		if left < perPath {
			perPath = left
		}
		client := &http.Client{Timeout: perPath}
		resp, err := client.Get("http://127.0.0.1:" + port + path)
		if err != nil {
			continue
		}
		body, err := io.ReadAll(io.LimitReader(resp.Body, 1<<20))
		resp.Body.Close()
		if err != nil {
			continue
		}
		v, err := parseJSON(body)
		if err != nil {
			continue
		}
		doc, ok := v.(obj)
		if !ok {
			continue
		}
		svc := getStr(doc, "service")
		if svc == "bughub-orchestrator" {
			if root, ok := doc.get("bughub_root"); ok && truthy(root) {
				fmt.Printf("health: bughub-orchestrator root=%s\n", pyPrint(root))
				return 0
			}
		}
		if strings.HasPrefix(svc, "activate-") && strings.HasSuffix(svc, "-node") {
			if pidVal, ok := doc.get("pid"); ok && pyPrint(pidVal) == pid {
				fmt.Printf("health: %s pid=%s\n", svc, pid)
				return 0
			}
		}
	}
	return 1
}

// processChildren maps ppid -> child pids, from /proc on Linux and
// `ps -axo pid=,ppid=` elsewhere (the purge block's fallback).
func processChildren() map[int][]int {
	children := map[int][]int{}
	if runtime.GOOS == "linux" {
		entries, err := os.ReadDir("/proc")
		if err != nil {
			return children
		}
		for _, e := range entries {
			if !isNumeric(e.Name()) {
				continue
			}
			data, err := os.ReadFile(filepath.Join("/proc", e.Name(), "stat"))
			if err != nil {
				continue
			}
			stat := string(data)
			idx := strings.LastIndex(stat, ")")
			if idx < 0 || idx+2 > len(stat) {
				continue
			}
			fields := strings.Fields(stat[idx+2:])
			if len(fields) < 2 {
				continue
			}
			ppid, err := strconv.Atoi(fields[1])
			if err != nil {
				continue
			}
			pid, _ := strconv.Atoi(e.Name())
			children[ppid] = append(children[ppid], pid)
		}
		return children
	}
	out, err := runBounded(5*time.Second, "ps", "-axo", "pid=,ppid=")
	if err != nil {
		return children
	}
	for _, line := range strings.Split(out, "\n") {
		f := strings.Fields(line)
		if len(f) == 2 && isNumeric(f[0]) && isNumeric(f[1]) {
			pid, _ := strconv.Atoi(f[0])
			ppid, _ := strconv.Atoi(f[1])
			children[ppid] = append(children[ppid], pid)
		}
	}
	return children
}

func cmdDescendants(args []string) error {
	if err := need(args, 1, "descendants <pid> [purge]"); err != nil {
		return err
	}
	root, err := strconv.Atoi(args[0])
	if err != nil {
		return err
	}
	// Default is the purge shape (PID > 4, de-duplicated, ps fallback
	// off Linux): both scripts call it bare, and for the delete
	// caller real descendants are always > 4, so this is the same
	// list with the safety filter kept. "all" asks for the old
	// delete shape verbatim.
	purgeShape := !(len(args) > 1 && args[1] == "all")
	children := processChildren()
	var order []int
	inOrder := map[int]bool{}
	stack := []int{root}
	for len(stack) > 0 {
		x := stack[len(stack)-1]
		stack = stack[:len(stack)-1]
		for _, kid := range children[x] {
			if purgeShape && (kid <= 4 || inOrder[kid]) {
				continue
			}
			order = append(order, kid)
			inOrder[kid] = true
			stack = append(stack, kid)
		}
	}
	parts := make([]string, len(order))
	for i, p := range order {
		parts[i] = strconv.Itoa(p)
	}
	fmt.Println(strings.Join(parts, " "))
	return nil
}

// cmdRollbackStop stops only processes provably inside the project
// root (cmdline names it, or cwd is inside it), TERM then KILL
// after 2s, exactly as EOF_ROLLBACK_STOP did. Linux /proc based,
// like the original.
func cmdRollbackStop(args []string) error {
	if err := need(args, 1, "rollback-stop <project-root>"); err != nil {
		return err
	}
	root := args[0]
	ours := func(pid string) bool {
		cmdline, err := os.ReadFile(filepath.Join("/proc", pid, "cmdline"))
		if err != nil {
			return false
		}
		cwd, err := os.Readlink(filepath.Join("/proc", pid, "cwd"))
		if err != nil {
			return false
		}
		return strings.Contains(string(cmdline), root+"/") ||
			cwd == root || strings.HasPrefix(cwd, root+"/")
	}
	var pids []int
	if entries, err := os.ReadDir("/proc"); err == nil {
		for _, e := range entries {
			if !isNumeric(e.Name()) {
				continue
			}
			pid, _ := strconv.Atoi(e.Name())
			if pid != os.Getpid() && ours(e.Name()) {
				pids = append(pids, pid)
			}
		}
	}
	for _, pid := range pids {
		if proc, err := os.FindProcess(pid); err == nil {
			proc.Signal(syscall.SIGTERM)
		}
	}
	time.Sleep(2 * time.Second)
	for _, pid := range pids {
		// SIGKILL only survivors (the original probed with kill(pid, 0)).
		if proc, err := os.FindProcess(pid); err == nil &&
			proc.Signal(syscall.Signal(0)) == nil {
			proc.Kill()
		}
	}
	fmt.Printf("rollback: stopped %d process(es) provably inside %s\n", len(pids), root)
	return nil
}

func cmdHTTPHealth(args []string) int {
	if len(args) < 1 {
		return 1
	}
	timeout := 2.0
	if len(args) > 1 {
		if f, err := strconv.ParseFloat(args[1], 64); err == nil && f > 0 {
			timeout = f
		}
	}
	client := &http.Client{Timeout: time.Duration(timeout * float64(time.Second))}
	resp, err := client.Get(args[0])
	if err != nil {
		return 1
	}
	io.Copy(io.Discard, io.LimitReader(resp.Body, 1<<20))
	resp.Body.Close()
	if resp.StatusCode >= 200 && resp.StatusCode < 300 {
		return 0
	}
	return 1
}

// cmdUBIProbe is the EOF_UBIPROBE legacy framed-protocol probe: one
// JSON message, 4-byte big-endian length prefix, reply must say
// status ok and name the same port. Prints OK, exit 0 on success.
func cmdUBIProbe(args []string) int {
	if len(args) < 1 {
		return 1
	}
	port, err := strconv.Atoi(args[0])
	if err != nil {
		return 1
	}
	conn, err := net.DialTimeout("tcp", net.JoinHostPort("127.0.0.1", args[0]), 5*time.Second)
	if err != nil {
		return 1
	}
	defer conn.Close()
	conn.SetDeadline(time.Now().Add(5 * time.Second))
	payload := []byte("{}")
	header := []byte{0, 0, 0, byte(len(payload))}
	if _, err := conn.Write(append(header, payload...)); err != nil {
		return 1
	}
	head := make([]byte, 4)
	if _, err := io.ReadFull(conn, head); err != nil {
		return 1
	}
	length := int(head[0])<<24 | int(head[1])<<16 | int(head[2])<<8 | int(head[3])
	if length < 0 || length > 1<<24 {
		return 1
	}
	body := make([]byte, length)
	if _, err := io.ReadFull(conn, body); err != nil {
		return 1
	}
	v, err := parseJSON(body)
	if err != nil {
		return 1
	}
	doc, ok := v.(obj)
	if !ok || getStr(doc, "status") != "ok" {
		return 1
	}
	portVal, _ := doc.get("port")
	if n, ok := numInt(portVal); !ok || int(n) != port {
		return 1
	}
	fmt.Println("OK")
	return 0
}

// ---------------------------------------------------------------------
// Records: binding, hierarchy manifest, supervisor manifest, Grade 0,
// services manifest + check, delete-side port/manifest helpers.
// ---------------------------------------------------------------------

func cmdBinding(args []string) error {
	if err := need(args, 8, "binding <path> <pair> <ubi-req> <ubi> <orch-req> <orch> <uci-req> <uci>"); err != nil {
		return err
	}
	nums := make([]int, 7)
	for i := 0; i < 7; i++ {
		n, err := strconv.Atoi(args[i+1])
		if err != nil {
			return err
		}
		nums[i] = n
	}
	pair, ubiReq, ubi, orchReq, orch, uciReq, uci := nums[0], nums[1], nums[2], nums[3], nums[4], nums[5], nums[6]
	doc := obj{
		{"pair_index", pair},
		{"unelevated_ubi_requested", ubiReq}, {"unelevated_ubi_bound", ubi},
		{"unelevated_uci_requested", uciReq}, {"unelevated_uci_bound", uci},
		{"orchestrator_requested", orchReq}, {"orchestrator_bound", orch},
		{"dbpa_bumps", obj{
			{"ubi", floorDiv(ubi-ubiReq, 10000)},
			{"uci", floorDiv(uci-uciReq, 10000)},
			{"orchestrator", floorDiv(orch-orchReq, 10000)},
		}},
	}
	if err := os.MkdirAll(filepath.Dir(args[0]), 0o755); err != nil {
		return err
	}
	// Python json.dump(..., indent=2) with no trailing newline here.
	return os.WriteFile(args[0], []byte(dumpJSON(doc, 2)), 0o644)
}

func floorDiv(a, b int) int {
	q := a / b
	if (a%b != 0) && ((a < 0) != (b < 0)) {
		q--
	}
	return q
}

func cmdHierarchyJSON(args []string) error {
	if err := need(args, 9, "hierarchy-json <role> <rank> <dom-root> <dom-port> <par-root> <par-port> <project> <top> <total>"); err != nil {
		return err
	}
	role, rank, domRoot, domPort := args[0], args[1], args[2], args[3]
	parRoot, parPort, proj, top, total := args[4], args[5], args[6], args[7], args[8]
	reason := os.Getenv("BUGWORLD_DOMINANCE_REASON")
	if reason == "" {
		if role == "dominant" {
			reason = "new-install"
		} else {
			reason = "ancestor"
		}
	}
	intOrNil := func(s string) any {
		if s == "" {
			return nil
		}
		return atoiOr(s, 0)
	}
	strOrNil := func(s string) any {
		if s == "" {
			return nil
		}
		return s
	}
	rankInt, err := strconv.Atoi(rank)
	if err != nil {
		return err
	}
	fmt.Println(dumpJSON(obj{
		{"design_status", "deterministic_dominance_douglas_2026-12-20"},
		{"dominance_reason", reason},
		{"role", role}, {"seniority_rank", rankInt},
		{"central_hub", role == "dominant"},
		{"leases_managed_by", "dominant"},
		{"dominant_bughub_root", domRoot},
		{"dominant_orchestrator_port", intOrNil(domPort)},
		{"parent_bughub_root", strOrNil(parRoot)},
		{"parent_orchestrator_port", intOrNil(parPort)},
		{"project_root", strOrNil(proj)}, {"top_folder_name", strOrNil(top)},
		{"total_instances", intOrNil(total)},
	}, -1))
	return nil
}

func cmdManifestEntries(args []string) error {
	if err := need(args, 1, "manifest-entries hierarchy|supervisor ..."); err != nil {
		return err
	}
	switch {
	case args[0] == "hierarchy":
		return manifestEntriesHierarchy(args[1:])
	case args[0] == "supervisor":
		return manifestEntriesSupervisor(args[1:])
	case len(args) == 6:
		// Bare form (scripts as wired): 6 args = hierarchy variant.
		return manifestEntriesHierarchy(args)
	case len(args) == 2:
		// Bare form: 2 args = supervisor variant.
		return manifestEntriesSupervisor(args)
	default:
		return fmt.Errorf("usage: bugworld-generator manifest-entries hierarchy <dominant-root> <dominant-port> <top-role> <project-root> <top-name> <env> | supervisor <project-root> <top-name>  (pair lines on stdin; the mode word may be omitted, 6 args = hierarchy, 2 = supervisor)")
	}
}

// manifestEntriesHierarchy writes hierarchy.json into every pair's
// sessions/<GUID_BA>/<ENV>/config (found via identity.json, the BA
// config marker), each copy carrying the whole declared chain plus
// its own "self" object and dominant_orchestrator_location.
func manifestEntriesHierarchy(args []string) error {
	if err := need(args, 6, "manifest-entries hierarchy <dominant-root> <dominant-port> <top-role> <project-root> <top-name> <env>"); err != nil {
		return err
	}
	dominantRoot, dominantPort, topRole := args[0], args[1], args[2]
	projectRoot, topName, env := args[3], args[4], args[5]
	pairs, err := readPairLines()
	if err != nil {
		return err
	}
	pairObjs := []any{}
	for _, p := range pairs {
		var parentRoot any
		if p.parentRoot != "" {
			parentRoot = p.parentRoot
		}
		pairObjs = append(pairObjs, obj{
			{"pair_index", p.pair}, {"role", p.role},
			{"seniority_rank", p.rank}, {"pair_parent", p.parent},
			{"bughub_root", p.parent + "/.bughub"},
			{"unelevated_ubi_port", p.ubi}, {"unelevated_uci_port", p.uci},
			{"orchestrator_port", p.orch},
			{"parent_bughub_root", parentRoot},
		})
	}
	reason := os.Getenv("BUGWORLD_DOMINANCE_REASON")
	if reason == "" || reason == "stale-only" || reason == "none" {
		if topRole == "subsidiary" {
			reason = "ancestor"
		} else {
			reason = "new-install"
		}
	}
	lines := func(name string) []any {
		out := []any{}
		for _, l := range strings.Split(os.Getenv(name), "\n") {
			if l != "" {
				out = append(out, l)
			}
		}
		return out
	}
	var domPortVal any
	if dominantPort != "" {
		domPortVal = atoiOr(dominantPort, 0)
	}
	manifest := obj{
		{"design_status", "deterministic_dominance_douglas_2026-12-20"},
		{"dominance_reason", reason},
		{"scan_candidate_decisions", lines("BUGWORLD_SCAN_DECISIONS")},
		{"stale_folder_decisions", lines("BUGWORLD_STALE_FOLDER_DECISIONS")},
		{"central_hub", "dominant leases/releases ports; subsidiaries defer directly to the dominant"},
		{"dominant_bughub_root", dominantRoot},
		{"dominant_orchestrator_port", domPortVal},
		{"project_root", projectRoot}, {"top_folder_name", topName},
		{"top_role", topRole}, {"pairs", pairObjs},
	}
	for i, p := range pairs {
		cands, _ := filepath.Glob(filepath.Join(p.parent, "dbug", "workspace",
			"sessions", "*", env, "config", "identity.json"))
		sort.Strings(cands)
		if len(cands) == 0 {
			return fmt.Errorf("STOPPED: hierarchy manifest cannot be written for pair %d: no sessions/<GUID_BA>/%s/config/identity.json under %s. The install remains in place; delete it and retry.",
				p.pair, env, p.parent)
		}
		orchMatch := func(identityPath string) bool {
			cfgDir := filepath.Dir(identityPath)
			for _, name := range []string{"bugworld_runtime.json", "bugworld-runtime.json"} {
				v, err := parseJSONFile(filepath.Join(cfgDir, name))
				if err != nil {
					continue
				}
				if data, ok := v.(obj); ok {
					port, _ := getObj(data, "ports").get("orchestrator")
					if n, ok := numInt(port); ok && int(n) == p.orch {
						return true
					}
				}
			}
			return false
		}
		var matches []string
		for _, c := range cands {
			if orchMatch(c) {
				matches = append(matches, c)
			}
		}
		pool := matches
		if len(pool) == 0 {
			pool = cands
		}
		chosen := pool[0]
		for _, c := range pool[1:] {
			if mtime(c).After(mtime(chosen)) {
				chosen = c
			}
		}
		out := filepath.Join(filepath.Dir(chosen), "hierarchy.json")
		doc := make(obj, len(manifest))
		copy(doc, manifest)
		entry := pairObjs[i].(obj)
		underneath := filepath.Clean(getStr(entry, "bughub_root")) != filepath.Clean(dominantRoot)
		doc.set("self", obj{
			{"pair_index", p.pair}, {"role", p.role},
			{"seniority_rank", p.rank}, {"pair_parent", p.parent},
			{"underneath_dominant_bughub", underneath},
		})
		rel, err := filepath.Rel(filepath.Dir(out), dominantRoot)
		if err != nil {
			rel = dominantRoot
		}
		doc.set("dominant_orchestrator_location", obj{
			{"dominant_bughub_root_relative_to_this_file",
				strings.ReplaceAll(rel, string(os.PathSeparator), "/")},
			{"dominant_bughub_root", dominantRoot},
			{"dominant_orchestrator_port", domPortVal},
		})
		if err := os.WriteFile(out, []byte(dumpJSON(doc, 2)+"\n"), 0o644); err != nil {
			return err
		}
		fmt.Printf("OK hierarchy manifest (pair %d, %s): %s\n", p.pair, p.role, out)
	}
	return nil
}

// manifestEntriesSupervisor health-probes every instance's three
// servers and finalises every instance manifest with the full set.
func manifestEntriesSupervisor(args []string) error {
	if err := need(args, 2, "manifest-entries supervisor <project-root> <top-name>"); err != nil {
		return err
	}
	topName := args[1]
	pairs, err := readPairLines()
	if err != nil {
		return err
	}
	now := nowISO()
	servers := []any{}
	var manifestPaths []string
	type probe struct {
		name, node string
		port       int
		canon      int
		path       string
	}
	for _, p := range pairs {
		project := topName
		if p.pair != 1 {
			project = fmt.Sprintf("bugworld_project_%d", p.pair-1)
		}
		for _, pr := range []probe{
			{"bughub-orchestrator", "ORCHESTRATOR", p.orch, 0, "/bughub/v1/health"},
			{"activate-uci-node", "UCI", p.uci, 2004, "/health"},
			{"activate-ubi-node", "UBI", p.ubi, 2005, "/health"},
		} {
			url := fmt.Sprintf("http://127.0.0.1:%d%s", pr.port, pr.path)
			ok := false
			client := &http.Client{Timeout: 3 * time.Second}
			if resp, err := client.Get(url); err == nil {
				ok = resp.StatusCode == 200
				io.Copy(io.Discard, io.LimitReader(resp.Body, 1<<20))
				resp.Body.Close()
			}
			status := "not_responding"
			if ok {
				status = "activated/running"
			}
			entry := obj{
				{"name", pr.name}, {"instance", project}, {"project", project},
				{"pair_index", p.pair}, {"role", p.role}, {"node", pr.node},
				{"elevation", "unelevated"}, {"port", pr.port},
				{"status", status}, {"timestamp", now}, {"checked_at", now},
				{"health_url", url},
			}
			if pr.node == "UCI" || pr.node == "UBI" {
				grade := "0.1"
				if ok {
					grade = "0.2"
				}
				entry.set("grade", grade)
			} else {
				entry.set("graded", false)
			}
			if pr.canon != 0 {
				entry.set("canonical_port", pr.canon)
			}
			servers = append(servers, entry)
		}
		paths, _ := filepath.Glob(filepath.Join(p.parent, "dbug", "workspace",
			"sessions", "*", "0", "config", "services_manifest.json"))
		sort.Strings(paths)
		manifestPaths = append(manifestPaths, paths...)
	}
	for _, mp := range manifestPaths {
		v, err := parseJSONFile(mp)
		if err != nil {
			return err
		}
		m, ok := v.(obj)
		if !ok {
			return fmt.Errorf("services manifest at %s is not a JSON object", mp)
		}
		m.set("running_servers", servers)
		m.set("running_servers_recorded_at", now)
		m.set("running_servers_scope", "all instances (six servers for two instances)")
		if _, ok := m.get("canonical_services"); !ok {
			m.set("canonical_services", []any{})
		}
		m.set("supervisor_default_start_canonical_services", false)
		if err := os.WriteFile(mp, []byte(dumpJSON(m, 2)), 0o644); err != nil {
			return err
		}
		fmt.Printf("OK services_manifest.json running servers recorded (%d): %s\n", len(servers), mp)
	}
	for _, s := range servers {
		entry := s.(obj)
		fmt.Printf("INFO running server: %s %s:%s %s at %s\n",
			getStr(entry, "project"), getStr(entry, "node"),
			pyPrint(mustGet(entry, "port")), getStr(entry, "status"), now)
	}
	return nil
}

// cmdGrade0 is the journal-first form of grade0_record: same eleven
// arguments, but the client/pair bugbase.db paths are now journal
// paths (a .db path journals beside itself; "-" skips the mirror).
// The node_pts row the old Node block upserted becomes a journal
// entry for the toolchain-handover importer, replaced by ptsPath on
// re-record so grade progression 0 -> 0.1 -> 0.2 converges.
func cmdGrade0(args []string) error {
	if err := need(args, 11, "grade0 <journal> <mirror-journal|-> <instance-id> <UBI|UCI> <role> <base> <type> <pts> <grade> <evidence> <dbug-root>"); err != nil {
		return err
	}
	clientJournal, mirrorJournal := args[0], args[1]
	instanceID, node, role, base, ntype := args[2], args[3], args[4], args[5], args[6]
	pts, grade, evidence, rootPath := args[7], args[8], args[9], args[10]
	if grade != "0" && grade != "0.1" && grade != "0.2" {
		return fmt.Errorf("FATAL Grade 0 family only (0, 0.1, 0.2); got %s", grade)
	}
	mat := "materialized"
	if grade == "0" {
		mat = "not_materialized"
	}
	now := nowJSISO()
	var materializedAt any
	if mat == "materialized" {
		materializedAt = now
	}
	payload := obj{
		{"table", "node_pts"},
		{"ptsId", newUUID()},
		{"instanceId", instanceID},
		{"nodeBaseName", base},
		{"nodeClassification", ntype},
		{"ptsType", node},
		{"ptsPath", pts},
		{"materializationState", mat},
		{"materializedAt", materializedAt},
		{"grade", grade},
		{"nodeRole", role},
		{"elevation", "unelevated"},
		{"gradeCheckedAt", now},
		{"gradeEvidence", evidence},
		{"rootPath", rootPath},
		{"clientDatabasePath", clientJournal},
		{"databasePath", mirrorJournal},
		{"createdAt", now},
		{"updatedAt", now},
	}
	journal := journalPathFor(clientJournal)
	if envJournal := os.Getenv("BUGWORLD_JOURNAL_PATH"); envJournal != "" {
		journal = envJournal
	}
	if err := journalAppend(journal, "grade0-node-pts", payload); err != nil {
		return err
	}
	mirrored := false
	if mirrorJournal != "" && mirrorJournal != "-" {
		mirror := journalPathFor(mirrorJournal)
		// The old mirror only wrote when the pair bugbase existed;
		// the journal mirror writes when its directory exists (the
		// pair tree is being installed) and is best-effort.
		if exists(filepath.Dir(mirror)) {
			if err := journalAppend(mirror, "grade0-node-pts", payload); err != nil {
				fmt.Printf("WARN Grade 0 mirror to pair journal failed: %v\n", err)
			} else {
				mirrored = true
			}
		}
	}
	suffix := ""
	if mirrored {
		suffix = " mirrored=pair-journal"
	}
	fmt.Printf("OK Grade 0 recorded: %s grade %s (%s) client=%s%s\n", role, grade, evidence, journal, suffix)
	return nil
}

func cmdRecords(args []string) error {
	if err := need(args, 9, "records <manifest> <client-journal> <uci-port> <ubi-port> <orch-port> <uci-started> <quiet> <guid_ba> <guid_ca> [pair-index] [role] [project] [ubi-started] [orch-started] [ubi-grade] [uci-grade] [ubi-pts] [uci-pts]"); err != nil {
		return err
	}
	manifestPath, clientJournal := args[0], args[1]
	uciPort, ubiPort, orchPort := atoiOr(args[2], 0), atoiOr(args[3], 0), atoiOr(args[4], 0)
	uciStarted := args[5] == "true"
	quiet, guidBA, guidCA := args[6], args[7], args[8]
	arg := func(i int) string {
		if i < len(args) {
			return args[i]
		}
		return ""
	}
	var pairIndex any
	if s := arg(9); s != "" && isNumeric(s) {
		pairIndex = atoiOr(s, 0)
	}
	var hierarchyRole, projectName any
	if s := arg(10); s != "" {
		hierarchyRole = s
	}
	if s := arg(11); s != "" {
		projectName = s
	}
	ubiStarted := arg(12) == "true"
	orchStarted := arg(13) == "true"
	ubiGrade, uciGrade := arg(14), arg(15)
	if ubiGrade == "" {
		ubiGrade = "0.1"
	}
	if uciGrade == "" {
		uciGrade = "0.1"
	}
	var ubiPTS, uciPTS any
	if s := arg(16); s != "" {
		ubiPTS = s
	}
	if s := arg(17); s != "" {
		uciPTS = s
	}
	now := nowISO()
	srvStatus := func(started bool) string {
		if started {
			return "activated/running"
		}
		if quiet == "true" {
			return "not_started_quiet_tenancy"
		}
		return "not_running_grade_0.1_no_go_handler"
	}
	manifest := obj{
		{"schema_version", 1}, {"phase", "pre-foundation"}, {"recorded_at", now},
		{"supervisor_default_start_canonical_services", false},
		{"safety_lock", obj{
			{"enabled", true}, {"reserved_series", "5000-series"},
			{"reserved_for", "Bug World processes only"},
		}},
		{"available_services", []any{
			obj{
				{"service", "activate-uci-node"}, {"node", "UCI"}, {"elevation", "unelevated"},
				{"canonical_port", 2004}, {"port_ending", 4}, {"port", uciPort},
				{"entry", "workspace/services/activate-uci-node/index.js"},
				{"staging", "foundation-stage home; pre-foundation IPO UCI runs from its go/handler beside mcp/server.py (server.py materialised, not started in IPO)"},
				{"modes", []any{"materialise", "activate", "activate-elevated"}},
				{"supervisor_default_start", true}, {"ready", true},
				{"foundation_stage", "pre-foundation"}, {"grade", uciGrade}, {"pts_path", uciPTS},
			},
			obj{
				{"service", "activate-ubi-node"}, {"node", "UBI"}, {"elevation", "unelevated"},
				{"canonical_port", 2005}, {"port_ending", 5}, {"port", ubiPort},
				{"entry", "workspace/services/activate-ubi-node/index.js"},
				{"staging", "foundation-stage home; installer embeds logic at pre-foundation"},
				{"modes", []any{"materialise", "activate", "activate-elevated"}},
				{"supervisor_default_start", true}, {"ready", true},
				{"foundation_stage", "pre-foundation"}, {"grade", ubiGrade}, {"pts_path", ubiPTS},
			},
		}},
		{"running_servers", []any{
			obj{
				{"name", "bughub-orchestrator"}, {"instance", projectName}, {"project", projectName},
				{"pair_index", pairIndex}, {"role", hierarchyRole}, {"node", "ORCHESTRATOR"},
				{"elevation", "unelevated"}, {"port", orchPort},
				{"status", srvStatus(orchStarted)}, {"graded", false},
				{"timestamp", now}, {"checked_at", now},
				{"health_url", fmt.Sprintf("http://127.0.0.1:%d/bughub/v1/health", orchPort)},
			},
			obj{
				{"name", "activate-uci-node"}, {"instance", projectName}, {"project", projectName},
				{"pair_index", pairIndex}, {"role", hierarchyRole}, {"node", "UCI"},
				{"elevation", "unelevated"}, {"port", uciPort}, {"canonical_port", 2004},
				{"status", srvStatus(uciStarted)}, {"grade", uciGrade}, {"pts_path", uciPTS},
				{"timestamp", now}, {"checked_at", now},
				{"health_url", fmt.Sprintf("http://127.0.0.1:%d/health", uciPort)},
			},
			obj{
				{"name", "activate-ubi-node"}, {"instance", projectName}, {"project", projectName},
				{"pair_index", pairIndex}, {"role", hierarchyRole}, {"node", "UBI"},
				{"elevation", "unelevated"}, {"port", ubiPort}, {"canonical_port", 2005},
				{"status", srvStatus(ubiStarted)}, {"grade", ubiGrade}, {"pts_path", ubiPTS},
				{"timestamp", now}, {"checked_at", now},
				{"health_url", fmt.Sprintf("http://127.0.0.1:%d/health", ubiPort)},
			},
		}},
		{"canonical_services", []any{}},
		{"grade0", obj{
			{"UBI", ubiGrade}, {"UCI", uciGrade},
			{"note", "Grade 0 registered, 0.1 materialised, 0.2 activated+verified running; unelevated = not admin_role; Grades 1/2/3 admin_role only; services not graded. Core three auto-start default yes; canonical/optional services default no."},
		}},
		{"note", "Pre-foundation: canonical services empty, supervisor starts no canonical services by default (core three Orchestrator+unelevated UCI/UBI default yes); running_servers records actual status + Grade 0 grade per unelevated node."},
	}
	if err := os.MkdirAll(filepath.Dir(manifestPath), 0o755); err != nil {
		return err
	}
	if err := os.WriteFile(manifestPath, []byte(dumpJSON(manifest, 2)), 0o644); err != nil {
		return err
	}
	// The old block's client bugbase rows (node_status, safety_lock,
	// services_manifest_record) become journal entries for the
	// toolchain-handover importer (journal-first; no DB at Grade 0).
	journal := journalPathFor(clientJournal)
	if envJournal := os.Getenv("BUGWORLD_JOURNAL_PATH"); envJournal != "" {
		journal = envJournal
	}
	type nodeRow struct {
		node, service string
		port, canon   int
		ending        int
		started       bool
		grade         string
		pts           any
	}
	for _, r := range []nodeRow{
		{"UCI", "activate-uci-node", uciPort, 2004, 4, uciStarted, uciGrade, uciPTS},
		{"UBI", "activate-ubi-node", ubiPort, 2005, 5, ubiStarted, ubiGrade, ubiPTS},
	} {
		payload := obj{
			{"table", "node_status"},
			{"node", r.node}, {"service", r.service},
			{"elevation", "unelevated"}, {"port", r.port},
			{"canonicalPort", r.canon}, {"portEnding", r.ending},
			{"status", srvStatus(r.started)},
			{"guidBa", guidBA}, {"guidCa", guidCA},
			{"recordedAt", now}, {"grade", r.grade}, {"ptsPath", r.pts},
		}
		if err := journalAppend(journal, "node-status", payload); err != nil {
			return err
		}
	}
	if err := journalAppend(journal, "safety-lock", obj{
		{"table", "safety_lock"}, {"id", 1}, {"enabled", 1},
		{"reservedSeries", "5000-series"},
		{"reservedFor", "Bug World processes only"},
		{"recordedAt", now},
	}); err != nil {
		return err
	}
	if err := journalAppend(journal, "services-manifest-record", obj{
		{"table", "services_manifest_record"}, {"id", 1},
		{"manifestPath", manifestPath}, {"recordedAt", now},
	}); err != nil {
		return err
	}
	fmt.Println("records written")
	return nil
}

func cmdManifestCheck(args []string) error {
	if err := need(args, 2, "manifest-check <manifest> <client-journal-or-db>"); err != nil {
		return err
	}
	manifestPath, clientJournal := args[0], args[1]
	v, err := parseJSONFile(manifestPath)
	if err != nil {
		return err
	}
	manifest, ok := v.(obj)
	if !ok {
		return fmt.Errorf("services manifest at %s is not a JSON object", manifestPath)
	}
	var available []any
	var availableNames []string
	if raw, ok := manifest.get("available_services"); ok {
		if arr, ok := raw.([]any); ok {
			for _, e := range arr {
				if entry, ok := e.(obj); ok {
					name, _ := entry.get("service")
					available = append(available, name)
					availableNames = append(availableNames, pyPrint(name))
				}
			}
		}
	}
	if available == nil {
		available = []any{}
	}
	canonical, _ := manifest.get("canonical_services")
	if canonical == nil {
		canonical = []any{}
	}
	canonicalArr, _ := canonical.([]any)
	defaultStartRaw, _ := manifest.get("supervisor_default_start_canonical_services")
	defaultStart := truthy(defaultStartRaw)
	toStart := []any{}
	if defaultStart {
		for _, e := range canonicalArr {
			if entry, ok := e.(obj); ok {
				ready, _ := entry.get("ready")
				sup, _ := entry.get("supervisor_default_start")
				if truthy(ready) && truthy(sup) {
					name, _ := entry.get("service")
					toStart = append(toStart, name)
				}
			}
		}
	}
	now := nowISO()
	var running []any
	if raw, ok := manifest.get("running_servers"); ok {
		running, _ = raw.([]any)
	}
	outcome := obj{
		{"available_services", available},
		{"canonical_services", canonical},
		{"supervisor_default_start_canonical_services", defaultStart},
		{"canonical_services_started", toStart},
		{"checked_at", now},
		{"running_servers_recorded", len(running)},
	}
	availText := strings.Join(availableNames, ", ")
	if availText == "" {
		availText = "none"
	}
	fmt.Println("INFO Manifest check: available services: " + availText)
	startText := "none (default: no)"
	if len(toStart) > 0 {
		startText = pyRepr(toStart)
	}
	fmt.Printf("INFO Manifest check: canonical services known: %d; supervisor default start: %s; starting: %s\n",
		len(canonicalArr), pyPrint(defaultStart), startText)
	var runningText []string
	for _, e := range running {
		if entry, ok := e.(obj); ok {
			runningText = append(runningText, fmt.Sprintf("%s:%s %s",
				pyPrint(mustGet(entry, "node")), pyPrint(mustGet(entry, "port")),
				pyPrint(mustGet(entry, "status"))))
		}
	}
	fmt.Printf("INFO Manifest check: running servers recorded: %d %s\n",
		len(running), strings.Join(runningText, ", "))
	journal := journalPathFor(clientJournal)
	if err := journalAppend(journal, "services-manifest-check", obj{
		{"table", "services_manifest_check"}, {"id", 1},
		{"manifestPath", manifestPath},
		{"outcome", outcome},
		{"outcomeJson", dumpJSON(outcome, -1)},
		{"checkedAt", now},
	}); err != nil {
		return err
	}
	fmt.Println("OK Manifest check outcome recorded in client journal")
	return nil
}

func cmdProjectPorts(args []string) error {
	var ports []string
	seen := map[string]bool{}
	add := func(v any) {
		if !truthy(v) {
			return
		}
		s := pyPrint(v)
		if !seen[s] {
			seen[s] = true
			ports = append(ports, s)
		}
	}
	for _, pair := range args {
		ws := filepath.Join(pair, "dbug", "workspace")
		runtimePath, ok := pickRuntime(runtimeCandidates(ws), declaredOrchPort(pair))
		if !ok {
			runtimePath = filepath.Join(pair, "dbug", "workspace", "config", "bugworld-runtime.json")
		}
		for _, rel := range []string{runtimePath,
			filepath.Join(pair, ".bughub", "config", "port-binding.json")} {
			v, err := parseJSONFile(rel)
			if err != nil {
				continue
			}
			data, ok := v.(obj)
			if !ok {
				continue
			}
			if _, hasPorts := data.get("ports"); hasPorts {
				portsObj := getObj(data, "ports")
				for _, key := range []string{"orchestrator", "unelevated_ubi", "unelevated_uci"} {
					add(mustGet(portsObj, key))
				}
			} else {
				for _, key := range []string{"orchestrator_bound", "unelevated_ubi_bound", "unelevated_uci_bound"} {
					add(mustGet(data, key))
				}
			}
		}
	}
	fmt.Println(strings.Join(ports, " "))
	return nil
}

func cmdPairPorts(args []string) error {
	if err := need(args, 2, "pair-ports <bughub.json> <runtime-config> [early]"); err != nil {
		return err
	}
	early := len(args) > 2 && args[2] == "early"
	var ports []string
	seen := map[string]bool{}
	add := func(v any) {
		s := pyPrint(v)
		if !seen[s] {
			seen[s] = true
			ports = append(ports, s)
		}
	}
	// Runtime config first, then bughub.json, then (full form only)
	// the port-binding record beside bughub.json. A file that fails
	// to parse or lacks a key contributes nothing (old try/except).
	if v, err := parseJSONFile(args[1]); err == nil {
		if data, ok := v.(obj); ok {
			portsObj := getObj(data, "ports")
			vals := []any{mustGet(portsObj, "orchestrator"),
				mustGet(portsObj, "unelevated_ubi"), mustGet(portsObj, "unelevated_uci")}
			if vals[0] != nil && vals[1] != nil && vals[2] != nil {
				for _, val := range vals {
					add(val)
				}
			}
		}
	}
	if v, err := parseJSONFile(args[0]); err == nil {
		if data, ok := v.(obj); ok {
			listen, _ := getObj(data, "control").get("listen_port")
			ubi, _ := getObj(data, "port_doctrine").get("unelevated_ubi_port")
			if listen != nil && ubi != nil {
				add(listen)
				add(ubi)
				if !early {
					bindingPath := strings.Replace(args[0], "bughub.json", "port-binding.json", 1)
					if bv, err := parseJSONFile(bindingPath); err == nil {
						if b, ok := bv.(obj); ok {
							for _, key := range []string{"unelevated_uci_bound", "unelevated_ubi_bound", "orchestrator_bound"} {
								if val, present := b.get(key); present {
									add(val)
								}
							}
						}
					}
				}
			}
		}
	}
	fmt.Println(strings.Join(ports, " "))
	return nil
}

func cmdManifestDelete(args []string) error {
	if err := need(args, 1, "manifest-delete <dbug-root>"); err != nil {
		return err
	}
	now := nowISO()
	paths, _ := filepath.Glob(filepath.Join(args[0], "workspace", "sessions",
		"*", "0", "config", "services_manifest.json"))
	sort.Strings(paths)
	for _, mp := range paths {
		v, err := parseJSONFile(mp)
		if err != nil {
			fmt.Printf("services_manifest.json unreadable (%s): %v\n", mp, err)
			continue
		}
		m, ok := v.(obj)
		if !ok {
			fmt.Printf("services_manifest.json unreadable (%s): not a JSON object\n", mp)
			continue
		}
		var servers []any
		if raw, ok := m.get("running_servers"); ok {
			servers, _ = raw.([]any)
		}
		var canonical []any
		if raw, ok := m.get("canonical_services"); ok {
			canonical, _ = raw.([]any)
		}
		fmt.Printf("services_manifest.json: %d running server(s) recorded; canonical services: %d (supervisor default: none; six-only, no Theia autostart)\n",
			len(servers), len(canonical))
		for i, e := range servers {
			entry, ok := e.(obj)
			if !ok {
				continue
			}
			fmt.Printf("  %s %s:%s %s at %s\n",
				pyPrint(mustGet(entry, "project")), pyPrint(mustGet(entry, "node")),
				pyPrint(mustGet(entry, "port")), pyPrint(mustGet(entry, "status")),
				pyPrint(mustGet(entry, "timestamp")))
			entry.set("status", "stopped")
			entry.set("stopped_at", now)
			entry.set("checked_at", now)
			servers[i] = entry
		}
		m.set("running_servers", servers)
		m.set("running_servers_stopped_at", now)
		if err := os.WriteFile(mp, []byte(dumpJSON(m, 2)), 0o644); err != nil {
			return err
		}
		fmt.Printf("services_manifest.json running_servers marked stopped at %s: %s\n", now, mp)
	}
	return nil
}

// cmdHeartbeatDelete: journal-first installs have no bugbase.db yet,
// so an absent DB is a journal/no-op success. A present legacy DB
// cannot be read or updated without SQLite (standard library only),
// so the delete record is journalled beside it and that limit is
// reported plainly; delete continues either way (the shell wrapped
// this in || true).
func cmdHeartbeatDelete(args []string) error {
	if err := need(args, 2, "heartbeat-delete <db-path> <before|after>"); err != nil {
		return err
	}
	path, phase := args[0], args[1]
	journal := journalPathFor(path)
	payload := obj{
		{"table", "mcp_activations"},
		{"phase", phase},
		{"databasePath", path},
		{"recordedAt", nowISO()},
	}
	if !exists(path) {
		// No database yet (journal-first): nothing to mark, but keep
		// the record beside where the DB will be created. Best
		// effort: the pair tree may already be partly gone.
		if exists(filepath.Dir(journal)) {
			payload.set("state", "no-database-journal-first")
			_ = journalAppend(journal, "heartbeat-delete", payload)
		}
		fmt.Printf("Heartbeat (%s): no bugbase.db at %s yet (journal-first install; database is created at the toolchain handover), so there is no mcp_activations record to update.\n", phase, path)
		return nil
	}
	payload.set("state", "legacy-database-not-updated")
	if err := journalAppend(journal, "heartbeat-delete", payload); err != nil {
		fmt.Printf("Heartbeat (%s) record failed for %s: %v (delete continues; flagged)\n", phase, path, err)
		return nil
	}
	fmt.Printf("Heartbeat (%s): legacy bugbase.db present at %s; this generator has no SQLite driver (journal-first), so mcp_activations was not updated in place — the delete record was journalled at %s for the toolchain stage (delete continues; flagged).\n",
		phase, path, journal)
	return nil
}
