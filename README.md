# rex-setup

My [Rex](https://www.superlogical.com/rex) terminal setup: key bindings, custom actions,
theme (Catppuccin Mocha / Latte), font and appearance.

| File | What it is |
| --- | --- |
| `init.lua` | Rex config. `~/.config/rex/init.lua` is a symlink to it. |
| `settings.plist` | Theme, font, cursor and window appearance, exported from Rex's app preferences. |
| `themes/` | The custom themes as Ghostty theme files (readable; importable via Settings → Themes → Import Theme). |
| `sync_settings.py` | Exports / imports `settings.plist`. |
| `install.sh` | Sets up a new Mac from this repo. |

## New Mac

```sh
git clone https://github.com/haolun1996/rex-setup.git ~/SelfWorkSpace/rex-setup
# Quit Rex first (Cmd+Q) so the appearance settings can be imported
~/SelfWorkSpace/rex-setup/install.sh
```

Then open Rex. `~/WorkSpace` and `~/SelfWorkSpace` should exist, since the
new-tab, split and project-picker shortcuts open there.

## After changing things

- **init.lua**: edit either path (it's the same file), run `rex config reload`, then commit.
- **Theme / font / appearance changed in Rex Settings**:
  ```sh
  python3 sync_settings.py export
  git commit -am "Update Rex appearance"
  ```

## What init.lua does

- `Cmd+T` / `Shift+Cmd+O`: project picker (WorkSpace, SelfWorkSpace, and every project
  folder in them), opens the pick in a new tab and switches to it. `Esc` cancels.
- `Cmd+D`, `Shift+Cmd+D`, `Shift+Cmd+←`, `Shift+Cmd+↑`: split panes that start in `~/WorkSpace`.
- `Cmd+K` clears the terminal; `Shift+Cmd+K` opens the session switcher.
- Claude Code sessions in `~/WorkSpace` and `~/SelfWorkSpace` resume after a restart.
