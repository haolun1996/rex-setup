#!/bin/bash
# Set up Rex on this Mac from this repo.
#   1. Asks which folders to use and writes ~/.config/rex/folders.lua (per machine, not in git).
#   2. Installs the Maple Mono NF CN font into ~/Library/Fonts.
#   3. Copies the repo's init.lua to ~/.config/rex/init.lua (backs up any existing one).
#   4. Imports the theme and appearance settings (Rex must be quit for this step).
set -e
REPO="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$HOME/.config/rex"
FOLDERS="$CONFIG_DIR/folders.lua"
mkdir -p "$CONFIG_DIR"

# Ask a question; an empty answer (or no input) takes the default.
ask() {  # ask "Question" "default" -> sets REPLY
  local answer=""
  printf '%s [%s]: ' "$1" "$2"
  read -r answer || true
  [ -t 0 ] || echo "$answer"  # show piped answers in the output
  REPLY="${answer:-$2}"
}

expand() { case "$1" in "~") echo "$HOME" ;; "~/"*) echo "$HOME/${1#\~/}" ;; *) echo "$1" ;; esac; }
lua_str() { printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"; }

# Make sure a folder exists, offering to create it.
check_dir() {
  local path; path="$(expand "$1")"
  [ -d "$path" ] && return 0
  ask "  $1 doesn't exist. Create it? (y/n)" "y"
  case "$REPLY" in [yY]*) mkdir -p "$path" && echo "  Created $1" ;; *) echo "  Skipped; Rex falls back to ~ there." ;; esac
}

# --- 1. Folders -------------------------------------------------------------
echo "== Folders"
write_folders=1
if [ -f "$FOLDERS" ]; then
  echo "This Mac already has folder settings ($FOLDERS):"
  grep -E 'default_dir|project_roots' "$FOLDERS" | sed 's/^/  /'
  ask "Keep them? (y/n)" "y"
  case "$REPLY" in [yY]*) write_folders=0 ;; esac
fi
if [ "$write_folders" = 1 ]; then
  echo "New tabs (Cmd+T then Enter) and splits (Cmd+D) start in the default folder."
  ask "Default folder" "~"
  default_dir="$REPLY"
  check_dir "$default_dir"

  echo "The Cmd+T picker lists these folders and every folder inside them."
  echo "Claude Code sessions in them also resume after a restart."
  ask "Project folders, separated by commas" "$default_dir"
  roots_lua=""
  IFS=',' read -r -a roots <<< "$REPLY"
  for root in "${roots[@]}"; do
    root="$(echo "$root" | sed 's/^ *//; s/ *$//')"
    [ -z "$root" ] && continue
    check_dir "$root"
    roots_lua="$roots_lua$(lua_str "$root"), "
  done
  cat > "$FOLDERS" <<EOF
-- This machine's folders for the Rex config (written by install.sh; not in git).
return {
  default_dir   = $(lua_str "$default_dir"),
  project_roots = { ${roots_lua%, } },
}
EOF
  echo "Saved $FOLDERS"
fi

# --- 2. Font ----------------------------------------------------------------
echo
echo "== Font"
installed=0
mkdir -p "$HOME/Library/Fonts"
for font in "$REPO"/fonts/*.ttf; do
  name="$(basename "$font")"
  if [ ! -f "$HOME/Library/Fonts/$name" ] && [ ! -f "/Library/Fonts/$name" ]; then
    cp "$font" "$HOME/Library/Fonts/" && installed=$((installed + 1))
  fi
done
if [ "$installed" -gt 0 ]; then
  echo "Installed $installed Maple Mono NF CN font file(s) into ~/Library/Fonts"
else
  echo "Maple Mono NF CN is already installed"
fi

# --- 3. init.lua ------------------------------------------------------------
echo
echo "== init.lua"
if [ -e "$CONFIG_DIR/init.lua" ] || [ -L "$CONFIG_DIR/init.lua" ]; then
  if cmp -s "$REPO/init.lua" "$CONFIG_DIR/init.lua"; then
    echo "Already up to date"
  else
    BACKUP="$CONFIG_DIR/init.lua.backup.$(date +%Y%m%d%H%M%S)"
    mv "$CONFIG_DIR/init.lua" "$BACKUP"
    cp "$REPO/init.lua" "$CONFIG_DIR/init.lua"
    echo "Backed up the old one to $BACKUP"
    echo "Copied init.lua to $CONFIG_DIR/init.lua"
  fi
else
  cp "$REPO/init.lua" "$CONFIG_DIR/init.lua"
  echo "Copied init.lua to $CONFIG_DIR/init.lua"
fi

# --- 4. Theme and appearance ------------------------------------------------
echo
echo "== Theme and appearance"
if pgrep -x Rex >/dev/null; then
  command -v rex >/dev/null 2>&1 && rex config reload >/dev/null 2>&1 && echo "Reloaded the Rex config"
  echo "Rex is running, so the theme/appearance settings were NOT imported."
  echo "Quit Rex (Cmd+Q), then run:  python3 \"$REPO/sync_settings.py\" import"
else
  python3 "$REPO/sync_settings.py" import
fi
