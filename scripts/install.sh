#!/usr/bin/env bash
# install.sh — first setup on a new machine: link dotfiles + pick niri host config
# Usage: install.sh [desktop|laptop]   (auto-detect if omitted)
set -euo pipefail

[[ $EUID -eq 0 ]] && { echo "Run as user, not root."; exit 1; }

DOTFILES="$HOME/.dotfiles"
NIRI="$HOME/.config/niri"

# Host: arg, else battery = laptop
if [[ -n "${1:-}" ]]; then
  host="$1"
elif compgen -G "/sys/class/power_supply/BAT*" >/dev/null; then
  host="laptop"
else
  host="desktop"
fi
[[ "$host" == desktop || "$host" == laptop ]] || { echo "Host must be desktop|laptop"; exit 1; }

chmod +x "$DOTFILES"/scripts/*.sh
"$DOTFILES/scripts/sync-dotfiles.sh"

[[ -f "$NIRI/$host.kdl" ]] || { echo "Missing $NIRI/$host.kdl"; exit 1; }
ln -sfn "$host.kdl" "$NIRI/host.kdl"
echo "  host: $host.kdl -> host.kdl"

niri validate && echo "Install done ($host)."