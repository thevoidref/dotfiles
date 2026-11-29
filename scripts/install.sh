#!/usr/bin/env bash
# install.sh — full setup on a new machine
# Usage: install.sh <name> [folder]   e.g. install.sh hp  ->  hosts/hp-laptop
#   nix-shell -p git
#   git clone https://github.com/thevoidref/dotfiles.git ~/.dotfiles
#   ~/.dotfiles/scripts/install.sh hp
set -euo pipefail

die() { echo "ERR: $*" >&2; exit 1; }
[[ $EUID -eq 0 ]] && die "Run as user, not root."
name="${1:?Usage: install.sh <name> [folder]}"
folder="${2:-main}"

DOTFILES="$HOME/.dotfiles"
NIRI="$HOME/.config/niri"
NIXCFG="$HOME/Code/Nixos/$folder"
NIXREPO="https://github.com/thevoidref/nixos-main"
NIXOPT=(--option experimental-features 'nix-command flakes')

sudo -v  # ask password once, up front

# 0. Dotfiles first: ~/.config filled before anything else
find "$DOTFILES/scripts" -type f -exec chmod +x {} +
"$DOTFILES/scripts/sync-dotfiles.sh"

# Type: battery = laptop
if compgen -G "/sys/class/power_supply/BAT*" >/dev/null; then host=laptop; else host=desktop; fi
machine="$name-$host"
HOSTDIR="$NIXCFG/hosts/$machine"
REG="$NIXCFG/hosts/registry.nix"

# 1. NixOS repo
[[ -d "$NIXCFG/.git" ]] || git clone "$NIXREPO" "$NIXCFG"
[[ -f "$REG" ]] || die "$REG missing."

# 2. Host dir from an existing *-$host template
tpl=$(find "$NIXCFG/hosts" -mindepth 1 -maxdepth 1 -type d -name "*-$host" ! -name "$machine" -printf '%f\n' -quit)
[[ -n "$tpl" ]] || die "No hosts/*-$host template found."

new=0
if [[ ! -d "$HOSTDIR" ]]; then
  cp -r "$NIXCFG/hosts/$tpl" "$HOSTDIR"
  nixos-generate-config --show-hardware-config > "$HOSTDIR/hardware.nix"
  git -C "$NIXCFG" add "hosts/$machine"   # flakes ignore untracked files
  echo "  nix: hosts/$machine created from $tpl"
  new=1
fi

# 3. Registry: copy template entry (brace-aware), insert right after it
if ! grep -q "^[[:space:]]*$machine[[:space:]]*=" "$REG"; then
  awk -v tpl="$tpl" -v new="$machine" '
    function n(s, c,  t) { t = s; return gsub(c, "", t) }
    !done && $0 ~ "^[[:space:]]*" tpl "[[:space:]]*=" { cap = 1 }
    { print }
    cap {
      blk = blk $0 "\n"; d += n($0, "[{]") - n($0, "[}]")
      if (d <= 0 && $0 ~ /;[[:space:]]*$/) { gsub(tpl, new, blk); printf "%s", blk; cap = 0; done = 1 }
    }
  ' "$REG" > "$REG.tmp"
  grep -q "^[[:space:]]*$machine[[:space:]]*=" "$REG.tmp" || { rm -f "$REG.tmp"; die "Registry edit failed."; }
  mv "$REG.tmp" "$REG"
  echo "  nix: registry entry $machine added (copy of $tpl)"
fi

(( new )) && read -rp "Check $HOSTDIR/graphics.nix (GPU), then Enter to rebuild..."

# 4. Rebuild: eval as user (no root-owned flake.lock), activate via sudo
nixos-rebuild switch --use-remote-sudo --flake "$NIXCFG#$machine" "${NIXOPT[@]}"

# 5. /etc/nixos -> config repo (backup original dir once)
if [[ -d /etc/nixos && ! -L /etc/nixos ]]; then
  bak="/etc/nixos.bak.$(date +%s)"
  sudo mv /etc/nixos "$bak"
  echo "  nix: /etc/nixos backed up to $bak"
fi
sudo ln -sfn "$NIXCFG" /etc/nixos
echo "  nix: /etc/nixos -> $NIXCFG"

# 6. Dotfiles + niri host
[[ -f "$NIRI/$host.kdl" ]] || die "$NIRI/$host.kdl missing."
ln -sfn "$host.kdl" "$NIRI/host.kdl"
echo "  niri: $host.kdl -> host.kdl"

niri validate || die "niri validate failed."
echo "Done: $machine. Reboot."