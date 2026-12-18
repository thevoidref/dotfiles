#!/usr/bin/env bash
# niri-startup-laptop.sh — launch laptop apps; placement via niri at-startup rules
firefox "https://mail.proton.me/u/2/" "https://claude.ai/new" &
codium ~/.dotfiles &
foot --app-id=btop -e btop &

sleep 5  # Avoid app taking focus
niri msg action focus-workspace 4