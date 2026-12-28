// Embedded assets for macOS (Apple silicon, arm64) only. The _darwin_arm64 filename suffix is a
// Go build constraint, so this file (and therefore these bytes) is
// compiled only into the macOS (Apple silicon, arm64) wrapper: every shipped binary carries
// just its own platform's scripts and prebuilts, keeping it small.
// build.sh populates assets/ from ../revised, ../src and
// ../prebuilt before compiling; the expected hashes are generated
// into hashes_darwin_arm64.go by the same script. Bugs are free !!!
package main

import _ "embed"

const (
	platformLabel    = "macOS (Apple silicon, arm64)"
	expectedGOOS     = "darwin"
	expectedGOARCH   = "arm64"
	initScriptName   = "initialize_ipo_regime.macos.v2.5-draft5.sh"
	deleteScriptName = "delete_ipo_regime.macos.v2.5-draft5.sh"
	handlerName      = "handler"
	orchestratorName = "orchestrator"
	generatorName    = "bugworld-generator"
)

//go:embed assets/scripts/darwin/initialize_ipo_regime.macos.v2.5-draft5.sh
var initScript []byte

//go:embed assets/scripts/darwin/delete_ipo_regime.macos.v2.5-draft5.sh
var deleteScript []byte

//go:embed assets/prebuilt/darwin-arm64/handler
var handlerBin []byte

//go:embed assets/prebuilt/darwin-arm64/orchestrator
var orchestratorBin []byte

//go:embed assets/prebuilt/darwin-arm64/bugworld-generator
var generatorBin []byte

//go:embed assets/src/handler.go
var handlerSrc []byte

//go:embed assets/src/orchestrator.go
var orchestratorSrc []byte

//go:embed assets/src/bugworld-generator.go
var generatorSrc []byte
