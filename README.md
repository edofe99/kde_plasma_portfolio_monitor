# Portfolio Monitor for Plasma 6

A panel widget based on `ptf_monitor.py`, with a Python quote/calculation backend and two QML screens. No server, database, build system or environment-variable toggle.

## Install

Requires Plasma 6, its Plasma5Support executable data engine, Python, `uv`, and GNU `timeout`. Dependencies are managed separately.

Run the installer to update the widget while preserving your holdings. All panel instances read and save the installed `contents/code/portfolios.json`. Apply or OK saves portfolio edits.

```sh
bash install.sh
```
