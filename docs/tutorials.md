# Tutorials (IPO regime v2.2 draft)

Bugs are free !!!

Ruling (Dbug, 2026-12-19): the initialize scripts materialise, in every
instance, `dbug/workspace/tutorials/` beside `sessions/` and `services/`,
containing `tutorials_manifest.json` initially
`{"version":1,"tutorials":[]}` plus a generated `tutorials_manifest.js`
mirror in the same folder.

`dbug/workspace/tutorials.html` (beside `index.html` and `dashboard.html`)
reads `tutorials/tutorials_manifest.json`: fetched over http(s); under
`file://`, where browsers block JSON fetch and folder listing, it loads the
JS mirror by script tag. The JSON is canonical, so adding tutorials never
requires touching index, dashboard or tutorials pages.

Tutorial source lives in `bugworld2026/dbug` (main) at
`workspace/tutorials/`: manifest JSON/JS and `00-download-tutorials.html`.
The first tutorial is downloading the tutorials: `tutorials.html` shows
copy-paste PowerShell (Windows) and shell (Linux) snippets, run from
`dbug/workspace`, which download the manifest and listed tutorials into the
local `workspace/tutorials/` and rewrite manifest + JS mirror, touching
nothing else.

Scripts: `scripts/initialize_ipo_regime.v2.2-draft2.sh` (Linux) and
`scripts/initialize_ipo_regime.ps1` (Windows), kept aligned; deletion pair
unchanged by this development. Executable binaries are not committed to
this branch; they are shared via the Google Drive folder
"BUGWORLD installer 2026-12-19" (dbugproductions@gmail.com).
