// Package run20scripts embeds the proven RUN20 shell pair byte-for-byte.
// initialize_ipo_regime.v2.2-draft2.sh: 584421 bytes,
// sha256 3ff101a5d8f83fc251cb48c72f567e5cbf1a36d270c184cefe1da0520cefa68d
// delete_ipo_regime.v2.2-draft2.sh: 99977 bytes,
// sha256 9e774ce5c3d1ff2ce3071daa11e03f9feae14bb9dce7c994371641d5b1075738
// Embedded on Douglas's explicit word, 26 Dec 2026.
package run20scripts

import _ "embed"

//go:embed initialize_ipo_regime.v2.2-draft2.sh
var Initialize []byte

//go:embed delete_ipo_regime.v2.2-draft2.sh
var Delete []byte

const (
	InitializeName = "initialize_ipo_regime.v2.2-draft2.sh"
	DeleteName     = "delete_ipo_regime.v2.2-draft2.sh"
)
