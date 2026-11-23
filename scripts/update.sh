#!/usr/bin/env bash
# update.sh — pull dotfiles + nixos config, relink, rebuild
set -euo pipefail
git -C ~/.dotfiles pull
git -C ~/Code/Nixos/main pull
sync-dotfiles.sh
sudo nixos-rebuild switch --flake ~/Code/Nixos/main