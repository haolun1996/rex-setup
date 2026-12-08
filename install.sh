#!/bin/sh
# Set up Rex on this Mac from this repo.
#   1. Links ~/.config/rex/init.lua to the repo's init.lua (edits stay in git).
#   2. Imports the theme, font and appearance settings (Rex must be quit).
set -e
REPO="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$HOME/.config/rex"

mkdir -p "$CONFIG_DIR"
if [ -e "$CONFIG_DIR/init.lua" ] && [ ! -L "$CONFIG_DIR/init.lua" ]; then
  mv "$CONFIG_DIR/init.lua" "$CONFIG_DIR/init.lua.backup.$(date +%Y%m%d%H%M%S)"
  echo "Backed up the existing init.lua"
fi
ln -sfn "$REPO/init.lua" "$CONFIG_DIR/init.lua"
echo "Linked $CONFIG_DIR/init.lua -> $REPO/init.lua"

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
