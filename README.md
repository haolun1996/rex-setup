# rex-setup

My [Rex](https://www.superlogical.com/rex) terminal setup: key bindings, custom actions,
theme (Catppuccin Mocha / Latte), font and appearance.

| File | What it is |
| --- | --- |
| `init.lua` | Rex config. `install.sh` copies it to `~/.config/rex/init.lua`. |
| `settings.plist` | Theme, font, cursor and window appearance, exported from Rex's app preferences. |
| `themes/` | The custom themes as Ghostty theme files (readable; importable via Settings → Themes → Import Theme). |
| `sync_settings.py` | `export` saves your current Rex setup into the repo; `import` loads the appearance settings. |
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

After editing `~/.config/rex/init.lua` (then `rex config reload`) or changing the
theme / font / appearance in Rex Settings, save it all back to the repo:

```sh
cd ~/SelfWorkSpace/rex-setup
python3 sync_settings.py export   # copies init.lua + exports settings and themes
git commit -am "Update Rex setup" && git push
```

On another Mac, `git pull` then `./install.sh` (with Rex quit) to get the changes.

## What init.lua does

- `Cmd+T` / `Shift+Cmd+O`: project picker (WorkSpace, SelfWorkSpace, and every project
  folder in them), opens the pick in a new tab and switches to it. `Esc` cancels.
- `Cmd+D`, `Shift+Cmd+D`, `Shift+Cmd+←`, `Shift+Cmd+↑`: split panes that start in `~/WorkSpace`.
- `Cmd+K` clears the terminal; `Shift+Cmd+K` opens the session switcher.
- Claude Code sessions in `~/WorkSpace` and `~/SelfWorkSpace` resume after a restart.
