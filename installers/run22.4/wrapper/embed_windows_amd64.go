// Embedded assets for Windows (amd64) only. The _windows_amd64 filename suffix is a
// Go build constraint, so this file (and therefore these bytes) is
// compiled only into the Windows (amd64) wrapper: every shipped binary carries
// just its own platform's scripts and prebuilts, keeping it small.
// build.sh populates assets/ from ../revised, ../src and
// ../prebuilt before compiling; the expected hashes are generated
// into hashes_windows_amd64.go by the same script. Bugs are free !!!
package main

import _ "embed"

const (
	platformLabel    = "Windows (amd64)"
	expectedGOOS     = "windows"
	expectedGOARCH   = "amd64"
	initScriptName   = "initialize_ipo_regime.v2.5-draft5.ps1"
	deleteScriptName = "delete_ipo_regime.v2.5-draft5.ps1"
	handlerName      = "handler.exe"
	orchestratorName = "orchestrator.exe"
	generatorName    = "bugworld-generator.exe"
)

//go:embed assets/scripts/windows/initialize_ipo_regime.v2.5-draft5.ps1
var initScript []byte

//go:embed assets/scripts/windows/delete_ipo_regime.v2.5-draft5.ps1
var deleteScript []byte

//go:embed assets/prebuilt/windows-amd64/handler.exe
var handlerBin []byte

//go:embed assets/prebuilt/windows-amd64/orchestrator.exe
var orchestratorBin []byte

//go:embed assets/prebuilt/windows-amd64/bugworld-generator.exe
var generatorBin []byte

//go:embed assets/src/handler.go
var handlerSrc []byte

//go:embed assets/src/orchestrator.go
var orchestratorSrc []byte

//go:embed assets/src/bugworld-generator.go
var generatorSrc []byte
