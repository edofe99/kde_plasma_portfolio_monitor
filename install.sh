#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
destination="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids/edofe99.portfolio.monitor"
mkdir -p "$destination"
cp -r package/. "$destination/"
printf '%s\n' 'Installed. Add “Portfolio Monitor” from the panel’s Add Widgets menu.'
