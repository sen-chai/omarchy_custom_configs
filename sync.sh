#!/bin/bash
set -e
REPO="$(cd "$(dirname "$0")" && pwd)"

sync_dir() {
  local src="$1" dest="$REPO/$2"
  if [ -d "$src" ]; then
    rsync -a --delete \
      --exclude='*.bak' --exclude='*.bak.*' --exclude='.claude/' \
      "$src/" "$dest/"
    echo "synced: $src"
  else
    echo "skipped (not found): $src"
  fi
}

sync_dir ~/.config/waybar    waybar
sync_dir ~/.config/walker    walker
sync_dir ~/.config/alacritty alacritty
sync_dir ~/.config/kitty     kitty
sync_dir ~/.config/ghostty   ghostty

# omarchy: only custom subdirs, not current/ (auto-managed by omarchy)
mkdir -p "$REPO/omarchy"
rsync -a --delete ~/.config/omarchy/branding/   "$REPO/omarchy/branding/"
rsync -a --delete ~/.config/omarchy/extensions/ "$REPO/omarchy/extensions/"
rsync -a --delete ~/.config/omarchy/hooks/      "$REPO/omarchy/hooks/"

echo ""
echo "All configs synced. To commit:"
echo "  cd ~/omarchy_custom_configs"
echo "  git add ."
echo "  git commit -m 'sync configs'"
echo "  git push"
