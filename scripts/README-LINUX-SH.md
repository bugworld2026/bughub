# Linux scripts (.sh)

Tested on a Linux virtual machine (RUN13, 2026-12-12: clean delete, clean install, health check ok). This copy replaces the test machine's home path with `$HOME` so it runs in your own home folder; nothing else was changed.

## Run

```sh
chmod +x scripts/initialize_ipo_regime.sh scripts/delete_ipo_regime.sh
./scripts/initialize_ipo_regime.sh
```

Press Enter to install the pair in the usual place (`$HOME/dbug` + `$HOME/.bughub`), or type another folder under your home to hold the pair. Run only on a clean test machine or a fresh location, never against a live pair.

## Delete everything it made

```sh
./scripts/delete_ipo_regime.sh
```

Deletes exactly the pair the installer made, nothing else, so you can start clean and rerun.

Bugs are free !!!
