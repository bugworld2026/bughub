//go:build !android

package main

import "gioui.org/app"

// Non-Android stub: the foreground service only exists on Android.
// The app itself is built for Android with gogio; this keeps the
// package vettable/testable on desktop Go.
func startForegroundService() error         { return nil }
func stopForegroundService() error          { return nil }
func requestNotificationPermission(uintptr) {}

func viewHandle(app.ViewEvent) uintptr { return 0 }
