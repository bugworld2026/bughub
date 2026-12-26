package main

import (
	"encoding/json"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"

	"bugworld/installers/internal/materialise"
	"bugworld/installers/internal/run20scripts"
	"bugworld/installers/internal/servers"
	"bugworld/installers/internal/terminal"

	"gioui.org/app"
	"gioui.org/font/gofont"
	"gioui.org/io/clipboard"
	"gioui.org/layout"
	"gioui.org/op"
	"gioui.org/text"
	"gioui.org/unit"
	"gioui.org/widget"
	"gioui.org/widget/material"
)

func root() string {
	if d, err := os.UserHomeDir(); err == nil && d != "" {
		return filepath.Join(d, "Bugworld")
	}
	return "Bugworld"
}

func main() {
	go func() {
		w := new(app.Window)
		w.Option(app.Title("BUGWORLD"))
		th := material.NewTheme()
		th.Shaper = text.NewShaper(text.WithCollection(gofont.Collection()))
		// v14 layout (Douglas phone feedback): smaller overall
		// display so everything, incl. terminal Run, is reachable.
		th.TextSize = 13
		var installBtn, startBtn, stopBtn, deleteBtn widget.Clickable
		// Username + ENV questions, as on Linux/Windows. Defaults
		// match the desktop proofs; both editable, free text.
		// ENV ruling (Douglas, 2026-12-26): as open as possible —
		// any characters, any length within reason (may look like
		// a long API key). No Filter, no MaxLen; the ENV editor
		// wraps long values instead of truncating them.
		var usernameEd, envEd widget.Editor
		usernameEd.SingleLine = true
		usernameEd.SetText("x")
		envEd.SingleLine = false
		envEd.Submit = true
		envEd.WrapPolicy = text.WrapGraphemes
		envEd.SetText("0")
		mgr := servers.NewManager(0)

		// Guided terminal (stage B, Douglas 2026-12-26: "let's do
		// it within our own application"). Safe allowlisted
		// commands only, inside the app-private sandbox; no real
		// shell, no arbitrary binaries, no network.
		term := terminal.New(root(), func() terminal.Info {
			username, env := usernameEd.Text(), envEd.Text()
			// Prefer the recorded manifest answers once
			// materialised.
			if data, err := os.ReadFile(filepath.Join(root(), materialise.Marker)); err == nil {
				var m materialise.Manifest
				if json.Unmarshal(data, &m) == nil {
					username, env = m.Username, m.ENV
				}
			}
			return terminal.Info{Username: username, ENV: env,
				ServersRunning: mgr.Running()}
		})
		var cmdEd widget.Editor
		cmdEd.SingleLine = true
		cmdEd.Submit = true
		var runBtn, copyBtn widget.Clickable
		copyLabel := "Copy output"
		examples := []string{"help", "ls", "tree bugworld_project_0",
			"manifest", "ports", "lessons"}
		exampleBtns := make([]widget.Clickable, len(examples))
		termLines := []string{
			"Guided terminal — safe commands inside your Bugworld.",
			"Tap an example below, or type a command and tap Run.",
			"Try: lessons",
		}
		runCommand := func(line string) {
			copyLabel = "Copy output"
			line = strings.TrimSpace(line)
			if line == "" {
				return
			}
			out, clear := term.Exec(line)
			if clear {
				termLines = nil
			} else {
				termLines = append(termLines, term.Prompt()+line)
				if out != "" {
					termLines = append(termLines, strings.Split(out, "\n")...)
				}
			}
			if len(termLines) > 400 {
				termLines = termLines[len(termLines)-400:]
			}
		}
		var pageList, outList widget.List
		pageList.Axis = layout.Vertical
		outList.Axis = layout.Vertical
		outList.ScrollToEnd = true

		var view uintptr
		status := "Ready. Scenario two: Materialise creates bugworld_project_0 (dominant) and _1 (subsidiary), recording username/ENV in the manifest. Start servers runs six localhost servers (Orchestrator, UBI, UCI x2) in the background with a notification. Guided terminal below. Bugs are free !!!"
		var ops op.Ops
		for {
			switch e := w.Event().(type) {
			case app.ViewEvent:
				view = viewHandle(e)
			case app.DestroyEvent:
				// While the servers run, the foreground service
				// keeps this process alive in the background;
				// do not exit just because the window went away.
				if !mgr.Running() {
					os.Exit(0)
				}
			case app.FrameEvent:
				gtx := app.NewContext(&ops, e)
				if installBtn.Clicked(gtx) {
					username, env := usernameEd.Text(), envEd.Text()
					if _, err := materialise.InstallWithIdentity(root(), username, env); err != nil {
						status = "Install failed: " + err.Error()
					} else if err := writeScripts(root()); err != nil {
						status = "Install failed: " + err.Error()
					} else {
						status = "Materialised in " + root() + " bugworld_project_0 (5026/5005/5004) bugworld_project_1 (5126/5105/5104). Username: " + displayValue(username) + " ENV: " + displayValue(env) + " (stored in full in the manifest). Tap Start servers, or explore with the terminal: ls"
					}
				}
				if startBtn.Clicked(gtx) {
					if _, err := os.Stat(filepath.Join(root(), "bugworld_project_0")); err != nil {
						status = "Tap Materialise Bugworld first, then Start servers."
					} else if err := mgr.Start(); err != nil {
						status = "Start failed: " + err.Error()
					} else {
						requestNotificationPermission(view)
						if err := startForegroundService(); err != nil {
							status = mgr.Status() + "\nBackground service failed to start: " + err.Error() + " Servers run while the app is open only."
						} else {
							status = mgr.Status()
						}
					}
				}
				if stopBtn.Clicked(gtx) {
					_ = stopForegroundService()
					if err := mgr.Stop(); err != nil {
						status = err.Error()
					} else {
						status = "Servers stopped. Background service stopped, notification removed, all six localhost ports freed."
					}
				}
				if deleteBtn.Clicked(gtx) {
					_ = stopForegroundService()
					if mgr.Running() {
						_ = mgr.Stop()
					}
					if err := materialise.Delete(root()); err != nil {
						status = "Delete refused: " + err.Error()
					} else {
						status = "Marked Bugworld structure deleted."
					}
				}
				if copyBtn.Clicked(gtx) {
					gtx.Execute(clipboard.WriteCmd{Type: "application/text",
						Data: io.NopCloser(strings.NewReader(strings.Join(termLines, "\n")))})
					copyLabel = "Copied"
				}
				if runBtn.Clicked(gtx) {
					runCommand(cmdEd.Text())
					cmdEd.SetText("")
				}
				for {
					ev, ok := cmdEd.Update(gtx)
					if !ok {
						break
					}
					if _, submit := ev.(widget.SubmitEvent); submit {
						runCommand(cmdEd.Text())
						cmdEd.SetText("")
					}
				}
				for i := range examples {
					if exampleBtns[i].Clicked(gtx) {
						runCommand(examples[i])
					}
				}

				spacer := func(h int) layout.Widget {
					return layout.Spacer{Height: unit.Dp(h)}.Layout
				}
				exampleRow := func(from, to int) layout.Widget {
					return func(gtx layout.Context) layout.Dimensions {
						var children []layout.FlexChild
						for i := from; i < to; i++ {
							i := i
							children = append(children,
								layout.Flexed(1, func(gtx layout.Context) layout.Dimensions {
									b := material.Button(th, &exampleBtns[i], examples[i])
									b.Inset = layout.UniformInset(unit.Dp(5))
									b.TextSize = 11
									return b.Layout(gtx)
								}),
								layout.Rigid(layout.Spacer{Width: unit.Dp(8)}.Layout))
						}
						return layout.Flex{Axis: layout.Horizontal}.Layout(gtx, children...)
					}
				}
				btn := func(c *widget.Clickable, label string) layout.Widget {
					b := material.Button(th, c, label)
					b.Inset = layout.UniformInset(unit.Dp(7))
					return b.Layout
				}
				sections := []layout.Widget{
					material.H6(th, "BUGWORLD").Layout,
					material.Body2(th, "Version 1.0.0.15, Android target SDK 36").Layout,
					spacer(8),
					material.Body2(th, "Username").Layout,
					material.Editor(th, &usernameEd, "Username").Layout,
					spacer(6),
					material.Body2(th, "ENV (any characters, any length)").Layout,
					func(gtx layout.Context) layout.Dimensions {
						// Cap the editor height so a long ENV wraps
						// and scrolls inside its box instead of
						// pushing the buttons off screen.
						if max := gtx.Dp(unit.Dp(52)); gtx.Constraints.Max.Y > max {
							gtx.Constraints.Max.Y = max
						}
						return material.Editor(th, &envEd, "ENV").Layout(gtx)
					},
					spacer(8),
					btn(&installBtn, "Materialise Bugworld"),
					material.Body2(th, "Creates your Bugworld — then explore it with terminal: ls").Layout,
					spacer(6),
					btn(&startBtn, "Start servers"),
					material.Body2(th, "Six localhost servers — see them with terminal: ports").Layout,
					spacer(6),
					btn(&stopBtn, "Stop servers"),
					spacer(6),
					btn(&deleteBtn, "Delete marked structure"),
					spacer(8),
					material.Body2(th, status).Layout,
					spacer(10),
					material.Body1(th, "Guided terminal").Layout,
					material.Body2(th, "Safe commands inside your Bugworld only — no real shell. Type help.").Layout,
					spacer(8),
					func(gtx layout.Context) layout.Dimensions {
						gtx.Constraints.Min.Y = gtx.Dp(unit.Dp(150))
						gtx.Constraints.Max.Y = gtx.Dp(unit.Dp(150))
						return material.List(th, &outList).Layout(gtx, len(termLines),
							func(gtx layout.Context, i int) layout.Dimensions {
								lbl := material.Body2(th, termLines[i])
								lbl.Font.Typeface = "Go Mono"
								return lbl.Layout(gtx)
							})
					},
					spacer(8),
					exampleRow(0, 3),
					spacer(8),
					exampleRow(3, 6),
					spacer(8),
					btn(&copyBtn, copyLabel),
					spacer(8),
					func(gtx layout.Context) layout.Dimensions {
						return layout.Flex{Axis: layout.Horizontal,
							Alignment: layout.Middle}.Layout(gtx,
							layout.Rigid(material.Body2(th, term.Prompt()).Layout),
							layout.Flexed(1, material.Editor(th, &cmdEd, "type a command, e.g. ls").Layout),
							layout.Rigid(layout.Spacer{Width: unit.Dp(8)}.Layout),
							layout.Rigid(btn(&runBtn, "Run")),
						)
					},
					spacer(16),
				}
				layout.UniformInset(unit.Dp(16)).Layout(gtx,
					func(gtx layout.Context) layout.Dimensions {
						return material.List(th, &pageList).Layout(gtx, len(sections),
							func(gtx layout.Context, i int) layout.Dimensions {
								return sections[i](gtx)
							})
					})
				e.Frame(gtx.Ops)
			}
		}
	}()
	app.Main()
}

// displayValue truncates long answers for the status line only;
// the full value is stored verbatim in the manifest.
func displayValue(s string) string {
	r := []rune(s)
	if len(r) <= 60 {
		return s
	}
	return fmt.Sprintf("%s… (%d characters)", string(r[:60]), len(r))
}

// writeScripts writes the embedded proven RUN20 shell pair into each
// instance. Android sandbox has no bash: they are carried for parity /
// export, not executed in-app. No six-server parity is claimed.
func writeScripts(root string) error {
	for _, inst := range []string{"bugworld_project_0", "bugworld_project_1"} {
		dir := filepath.Join(root, inst, "dbug", "workspace", "tools", "sh")
		if err := os.MkdirAll(dir, 0o755); err != nil {
			return err
		}
		if err := os.WriteFile(filepath.Join(dir, run20scripts.InitializeName), run20scripts.Initialize, 0o644); err != nil {
			return err
		}
		if err := os.WriteFile(filepath.Join(dir, run20scripts.DeleteName), run20scripts.Delete, 0o644); err != nil {
			return err
		}
	}
	return nil
}
