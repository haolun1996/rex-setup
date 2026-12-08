#!/bin/sh
# Set up Rex on this Mac from this repo.
#   1. Copies the repo's init.lua to ~/.config/rex/init.lua (backs up any existing one).
#   2. Imports the theme, font and appearance settings (Rex must be quit).
set -e
REPO="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$HOME/.config/rex"

mkdir -p "$CONFIG_DIR"
if [ -e "$CONFIG_DIR/init.lua" ] || [ -L "$CONFIG_DIR/init.lua" ]; then
  BACKUP="$CONFIG_DIR/init.lua.backup.$(date +%Y%m%d%H%M%S)"
  mv "$CONFIG_DIR/init.lua" "$BACKUP"
  echo "Backed up the existing init.lua to $BACKUP"
fi
cp "$REPO/init.lua" "$CONFIG_DIR/init.lua"
echo "Copied init.lua to $CONFIG_DIR/init.lua"
if command -v rex >/dev/null 2>&1 && pgrep -x Rex >/dev/null; then
  rex config reload >/dev/null 2>&1 && echo "Reloaded the Rex config"
fi

if pgrep -x Rex >/dev/null; then
  echo
  echo "Rex is running, so the theme/appearance settings were NOT imported."
  echo "Quit Rex (Cmd+Q), then run:  python3 \"$REPO/sync_settings.py\" import"
else
  python3 "$REPO/sync_settings.py" import
fi

if ! fc-list 2>/dev/null | grep -qi "Maple Mono NF CN" && \
   ! ls ~/Library/Fonts /Library/Fonts 2>/dev/null | grep -qi "MapleMono"; then
  echo
  echo "Font 'Maple Mono NF CN' not found. Install it with:"
  echo "  brew install --cask font-maple-mono-nf-cn"
fi
