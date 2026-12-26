package main

import (
	"fmt"
	"os"
	"path/filepath"

	"bugworld/installers/internal/materialise"
	"bugworld/installers/internal/run20scripts"
	"bugworld/installers/internal/servers"

	"gioui.org/app"
	"gioui.org/font/gofont"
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
		var view uintptr
		status := "Ready. Scenario two, stage two background running: answer the username and ENV questions, then Materialise creates bugworld_project_0 (dominant) and _1 (subsidiary) in app storage and records your answers in the manifest. Start servers runs the six localhost servers inside the app (Orchestrator, UBI, UCI for each instance) and keeps them running in the background with a notification, even with the app closed to the home screen or the screen off. Dashboards are localhost only. Sideloaded APK. Bugs are free !!!"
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
						status = "Materialised in " + root() + " bugworld_project_0 (5026/5005/5004) bugworld_project_1 (5126/5105/5104). Username: " + displayValue(username) + " ENV: " + displayValue(env) + " (stored in full in the manifest). Tap Start servers."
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
				layout.Flex{Axis: layout.Vertical}.Layout(gtx,
					layout.Rigid(material.H5(th, "BUGWORLD").Layout),
					layout.Rigid(material.Body2(th, "Version 1.0.0.11, Android target SDK 36").Layout),
					layout.Rigid(layout.Spacer{Height: unit.Dp(16)}.Layout),
					layout.Rigid(material.Body1(th, "Username").Layout),
					layout.Rigid(material.Editor(th, &usernameEd, "Username").Layout),
					layout.Rigid(layout.Spacer{Height: unit.Dp(12)}.Layout),
					layout.Rigid(material.Body1(th, "ENV (environment variable — any characters, any length)").Layout),
					layout.Rigid(func(gtx layout.Context) layout.Dimensions {
						// Cap the editor height so a long ENV wraps
						// and scrolls inside its box instead of
						// pushing the buttons off screen.
						if max := gtx.Dp(unit.Dp(96)); gtx.Constraints.Max.Y > max {
							gtx.Constraints.Max.Y = max
						}
						return material.Editor(th, &envEd, "ENV").Layout(gtx)
					}),
					layout.Rigid(layout.Spacer{Height: unit.Dp(16)}.Layout),
					layout.Rigid(material.Button(th, &installBtn, "Materialise Bugworld").Layout),
					layout.Rigid(layout.Spacer{Height: unit.Dp(12)}.Layout),
					layout.Rigid(material.Button(th, &startBtn, "Start servers").Layout),
					layout.Rigid(layout.Spacer{Height: unit.Dp(12)}.Layout),
					layout.Rigid(material.Button(th, &stopBtn, "Stop servers").Layout),
					layout.Rigid(layout.Spacer{Height: unit.Dp(12)}.Layout),
					layout.Rigid(material.Button(th, &deleteBtn, "Delete marked structure").Layout),
					layout.Rigid(layout.Spacer{Height: unit.Dp(16)}.Layout),
					layout.Rigid(material.Body1(th, status).Layout),
				)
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
