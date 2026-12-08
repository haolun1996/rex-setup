#!/usr/bin/env python3
"""Export or import Rex for Mac's appearance settings (theme, font, cursor, window look).

Rex keeps these in its app preferences (com.superlogical.rex), not in a file.
  python3 sync_settings.py export   # Mac -> repo: settings.plist, themes/, init.lua
  python3 sync_settings.py import   # settings.plist -> Mac  (quit Rex first)
Only the keys below are synced; machine state such as open sessions is left alone.
"""
import json, os, plistlib, shutil, subprocess, sys

DOMAIN = "com.superlogical.rex"
HERE = os.path.dirname(os.path.abspath(__file__))
SETTINGS = os.path.join(HERE, "settings.plist")
THEMES_DIR = os.path.join(HERE, "themes")
LIVE_INIT = os.path.expanduser("~/.config/rex/init.lua")
REPO_INIT = os.path.join(HERE, "init.lua")

# Workspace.* keys that are state, not preferences.
SKIP = {"Workspace.lastFocusedSession", "Workspace.programActivitySeen",
        "Workspace.launchKeyboardLayoutID"}
EXTRA = {"rex.agents.names-sessions", "rex.developer-mode-enabled"}


def wanted(key):
    return (key.startswith("Workspace.") and key not in SKIP) or key in EXTRA


def read_domain():
    out = subprocess.run(["defaults", "export", DOMAIN, "-"], check=True,
                         capture_output=True).stdout
    return plistlib.loads(out)


def hexcolor(c):
    return "#%02x%02x%02x" % tuple(round(c[k] * 255) for k in ("red", "green", "blue"))


def write_ghostty_themes(prefs):
    """Also save each custom theme as a Ghostty theme file: readable, and
    importable in Rex via Settings > Themes > Import Theme."""
    raw = prefs.get("Workspace.customThemes")
    if not raw:
        return
    os.makedirs(THEMES_DIR, exist_ok=True)
    for th in json.loads(raw):
        p = th["palette"]
        lines = [f"palette = {i}={hexcolor(c)}" for i, c in enumerate(p.get("ansi", []))]
        for key, name in [("background", "background"), ("foreground", "foreground"),
                          ("cursor", "cursor-color"), ("cursorText", "cursor-text"),
                          ("selectionBackground", "selection-background"),
                          ("selectionForeground", "selection-foreground")]:
            if key in p:
                lines.append(f"{name} = {hexcolor(p[key])}")
        fname = th["name"].lower().replace(" ", "-")
        with open(os.path.join(THEMES_DIR, fname), "w") as f:
            f.write("\n".join(lines) + "\n")


def export():
    prefs = read_domain()
    subset = {k: v for k, v in prefs.items() if wanted(k)}
    with open(SETTINGS, "wb") as f:
        plistlib.dump(subset, f, sort_keys=True)
    write_ghostty_themes(prefs)
    print(f"Exported {len(subset)} settings to {SETTINGS}")
    if os.path.exists(LIVE_INIT) and not os.path.samefile(LIVE_INIT, REPO_INIT):
        shutil.copyfile(LIVE_INIT, REPO_INIT)
        print(f"Copied {LIVE_INIT} to {REPO_INIT}")


def rex_running():
    return subprocess.run(["pgrep", "-x", "Rex"], capture_output=True).returncode == 0


def write_key(key, value):
    if isinstance(value, bool):
        args = ["-bool", "true" if value else "false"]
    elif isinstance(value, int):
        args = ["-int", str(value)]
    elif isinstance(value, float):
        args = ["-float", repr(value)]
    elif isinstance(value, str):
        args = ["-string", value]
    elif isinstance(value, bytes):
        args = ["-data", value.hex()]
    else:  # dicts/arrays: write via a temp plist round-trip
        print(f"  skipped {key} (unsupported type {type(value).__name__})")
        return
    subprocess.run(["defaults", "write", DOMAIN, key, *args], check=True)


def do_import():
    if rex_running():
        sys.exit("Rex is running. Quit Rex (Cmd+Q) first, then run this again; "
                 "otherwise Rex overwrites these settings when it quits.")
    with open(SETTINGS, "rb") as f:
        subset = plistlib.load(f)
    for k, v in subset.items():
        write_key(k, v)
    print(f"Imported {len(subset)} settings into {DOMAIN}. Open Rex to see them.")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    {"export": export, "import": do_import}.get(cmd, lambda: sys.exit(__doc__))()
