# Portfolio Monitor for Plasma 6

A panel widget based on `ptf_monitor.py`, with a Python quote/calculation backend and two QML screens. No server, database, build system or environment-variable toggle.

## Install

Requires Plasma 6, its Plasma5Support executable data engine, Python, `uv`, and GNU `timeout`. Dependencies are managed separately.

Copy the `package` folder to `~/.local/share/plasma/plasmoids/` and rename the copied folder to `local.portfolio.monitor`. If you use `XDG_DATA_HOME`, use its `plasma/plasmoids/` directory instead.

Or run the copy-only installer:

```sh
./install.sh
```
