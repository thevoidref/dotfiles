#!/usr/bin/env bash
# starship-palette.sh — build ~/.config/starship.toml = tracked base + this machine's Noctalia palette
set -euo pipefail
BASE="$HOME/.dotfiles/.config/starship.base.toml"
P="$HOME/.cache/noctalia/starship-palette.toml"
OUT="$HOME/.config/starship.toml"
rm -f "$OUT"  # may be an old symlink into the repo
cat "$BASE" > "$OUT"
[[ -f "$P" ]] || exit 0
{ echo '# >>> NOCTALIA STARSHIP PALETTE >>>'; cat "$P"; } >> "$OUT"
