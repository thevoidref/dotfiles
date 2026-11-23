#!/usr/bin/env bash
# install.sh — full setup on a new machine (run inside: nix-shell -p git)
# Usage: install.sh <name>   e.g. install.sh hp  ->  hosts/hp-laptop
set -euo pipefail

[[ $EUID -eq 0 ]] && { echo "Run as user, not root."; exit 1; }
name="${1:?Usage: install.sh <name>}"

DOTFILES="$HOME/.dotfiles"
NIRI="$HOME/.config/niri"
NIXCFG="$HOME/Code/Nixos/main"
NIXREPO="https://github.com/thevoidref/nixos-main"

# Type: battery = laptop
if compgen -G "/sys/class/power_supply/BAT*" >/dev/null; then host="laptop"; else host="desktop"; fi
machine="$name-$host"
HOSTDIR="$NIXCFG/hosts/$machine"
REG="$NIXCFG/hosts/registry.nix"

# 1. NixOS repo
[[ -d "$NIXCFG/.git" ]] || git clone "$NIXREPO" "$NIXCFG"

# 2. Host dir from an existing *-$host template
tpl=$(find "$NIXCFG/hosts" -mindepth 1 -maxdepth 1 -type d -name "*-$host" ! -name "$machine" | head -n1)
[[ -n "$tpl" ]] || { echo "No hosts/*-$host template found."; exit 1; }
tpl=$(basename "$tpl")
if [[ ! -d "$HOSTDIR" ]]; then
  cp -r "$NIXCFG/hosts/$tpl" "$HOSTDIR"
  sudo nixos-generate-config --show-hardware-config > "$HOSTDIR/hardware.nix"
  git -C "$NIXCFG" add "hosts/$machine"
  echo "  nix: hosts/$machine created from $tpl"
fi

# 3. Registry: clone template entry, insert before final }
if ! grep -q "^[[:space:]]*$machine[[:space:]]*=" "$REG"; then
  awk -v tpl="$tpl" -v new="$machine" '
    $0 ~ "^[[:space:]]*" tpl "[[:space:]]*=" { cap = 1 }
    cap { blk = blk $0 "\n"; if ($0 ~ /^[[:space:]]*};/) cap = 0 }
    /^}/ && blk != "" { gsub(tpl, new, blk); printf "%s", blk }
    { print }
  ' "$REG" > "$REG.tmp" && mv "$REG.tmp" "$REG"
  grep -q "$machine" "$REG" || { echo "Registry edit failed."; exit 1; }
  echo "  nix: registry entry $machine added (copy of $tpl)"
fi

# 4. Rebuild
sudo nixos-rebuild switch --flake "$NIXCFG#$machine" \
  --extra-experimental-features 'nix-command flakes'

# 5. Dotfiles + niri host
chmod +x "$DOTFILES"/scripts/*.sh
"$DOTFILES/scripts/sync-dotfiles.sh"
ln -sfn "$host.kdl" "$NIRI/host.kdl"
echo "  niri: $host.kdl -> host.kdl"

niri validate && echo "Done: $machine. Reboot."