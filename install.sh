#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
destination="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids/local.portfolio.monitor"
mkdir -p "$destination/contents/code"
cp package/metadata.json "$destination/"
cp -r package/contents/{ui,config} "$destination/contents/"
cp package/contents/code/ptf_monitor.py "$destination/contents/code/"
if [[ -f package/contents/code/portfolios.json ]]; then
    cp -n package/contents/code/portfolios.json "$destination/contents/code/"
fi
printf '%s\n' 'Installed. Add “Portfolio Monitor” from the panel’s Add Widgets menu.'
