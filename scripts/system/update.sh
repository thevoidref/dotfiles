#!/usr/bin/env bash
# update.sh — pull dotfiles + nixos config, relink, rebuild (flake target = hostname)
set -euo pipefail
git -C ~/.dotfiles pull --rebase --autostash
git -C ~/Code/Nixos/main pull --rebase --autostash
~/.dotfiles/scripts/system/sync-dotfiles.sh
sudo nixos-rebuild switch --flake ~/Code/Nixos/main

# yt-dlp: self-update, or download if missing
Y=~/.dotfiles/scripts/download/yt-dlp
[ -x "$Y" ] && "$Y" -U || { curl -fL https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o "$Y" && chmod +x "$Y"; }