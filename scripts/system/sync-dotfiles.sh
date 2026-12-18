#!/usr/bin/env bash
# sync-dotfiles.sh — symlink every dotfile into $HOME, then purge dead links in .config
set -euo pipefail

[[ $EUID -eq 0 ]] && { echo "Run as user, not root."; exit 1; }

DOTFILES="$HOME/.dotfiles"
CONFIG="$HOME/.config"
count=0

# Link
while IFS= read -r -d '' src; do
  rel="${src#"$DOTFILES"/}"
  dst="$HOME/$rel"
  mkdir -p "$(dirname "$dst")"
  [[ -e "$dst" && ! -L "$dst" ]] && mv "$dst" "$dst.bak" && echo "  backup: $rel.bak"
  ln -sfn "$src" "$dst"
  echo "  linked: $rel"
  count=$((count + 1))
done < <(find "$DOTFILES" -type f \
  -not -path "$DOTFILES/.git/*" \
  -not -path "$DOTFILES/scripts/*" \
  -not -path "$DOTFILES/strings/*" \
  -not -name "README.md" \
  -not -name ".gitignore" \
  -not -name "*.patch" \
  -print0)

# Purge: dead links to dotfiles, then empty dirs in .config
find "$HOME" -maxdepth 1 -xtype l -lname "$DOTFILES/*" -print -delete | sed 's/^/  removed link: /'
find "$CONFIG" -xtype l -lname "$DOTFILES/*" -print0 | while IFS= read -r -d '' l; do
  rm "$l"; echo "  removed link: ${l#"$HOME"/}"
  rmdir -p --ignore-fail-on-non-empty "$(dirname "$l")" 2>/dev/null || true
done

# Machine: battery = laptop -> host.kdl points to laptop.kdl or desktop.kdl
if compgen -G "/sys/class/power_supply/BAT*" >/dev/null; then host=laptop; else host=desktop; fi
ln -sfn "$host.kdl" "$CONFIG/niri/host.kdl"
echo "  niri: host.kdl -> $host.kdl"

# Generated per machine by Noctalia, never tracked
[[ -e "$CONFIG/niri/noctalia.kdl" ]] || touch "$CONFIG/niri/noctalia.kdl"
bash "$DOTFILES/scripts/theme/starship-palette.sh"

echo "Done. $count files linked."
