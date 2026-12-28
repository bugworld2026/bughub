// Embedded assets for Linux (amd64) only. The _linux_amd64 filename suffix is a
// Go build constraint, so this file (and therefore these bytes) is
// compiled only into the Linux (amd64) wrapper: every shipped binary carries
// just its own platform's scripts and prebuilts, keeping it small.
// build.sh populates assets/ from ../revised, ../src and
// ../prebuilt before compiling; the expected hashes are generated
// into hashes_linux_amd64.go by the same script. Bugs are free !!!
package main

import _ "embed"

const (
	platformLabel    = "Linux (amd64)"
	expectedGOOS     = "linux"
	expectedGOARCH   = "amd64"
	initScriptName   = "initialize_ipo_regime.v2.5-draft5.sh"
	deleteScriptName = "delete_ipo_regime.v2.5-draft5.sh"
	handlerName      = "handler"
	orchestratorName = "orchestrator"
	generatorName    = "bugworld-generator"
)

//go:embed assets/scripts/linux/initialize_ipo_regime.v2.5-draft5.sh
var initScript []byte

//go:embed assets/scripts/linux/delete_ipo_regime.v2.5-draft5.sh
var deleteScript []byte

//go:embed assets/prebuilt/linux-amd64/handler
var handlerBin []byte

//go:embed assets/prebuilt/linux-amd64/orchestrator
var orchestratorBin []byte

//go:embed assets/prebuilt/linux-amd64/bugworld-generator
var generatorBin []byte

//go:embed assets/src/handler.go
var handlerSrc []byte

//go:embed assets/src/orchestrator.go
var orchestratorSrc []byte

//go:embed assets/src/bugworld-generator.go
var generatorSrc []byte
