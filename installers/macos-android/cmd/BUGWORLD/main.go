package main

import (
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
		mgr := servers.NewManager(0)
		var view uintptr
		status := "Ready. Scenario two, stage two background running: Materialise creates bugworld_project_0 (dominant) and _1 (subsidiary) in app storage. Start servers runs the six localhost servers inside the app (Orchestrator, UBI, UCI for each instance) and keeps them running in the background with a notification, even with the app closed to the home screen or the screen off. Dashboards are localhost only. Sideloaded APK. Bugs are free !!!"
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
					if _, err := materialise.Install(root()); err != nil {
						status = "Install failed: " + err.Error()
					} else if err := writeScripts(root()); err != nil {
						status = "Install failed: " + err.Error()
					} else {
						status = "Materialised in " + root() + " bugworld_project_0 (5026/5005/5004) bugworld_project_1 (5126/5105/5104). Tap Start servers."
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
					layout.Rigid(material.Body2(th, "Version 1.0.0.9, Android target SDK 36").Layout),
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
