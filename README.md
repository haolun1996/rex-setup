# rex-setup

My [Rex](https://www.superlogical.com/rex) terminal setup: key bindings, custom actions,
theme (Catppuccin Mocha / Latte), font and appearance.

| File | What it is |
| --- | --- |
| `init.lua` | Rex config. `install.sh` copies it to `~/.config/rex/init.lua`. |
| `settings.plist` | Theme, font, cursor and window appearance, exported from Rex's app preferences. |
| `fonts/` | Maple Mono NF CN (Regular, Bold, Italic, Bold Italic) and its license (SIL OFL 1.1). `install.sh` installs it. |
| `themes/` | The custom themes as Ghostty theme files (readable; importable via Settings → Themes → Import Theme). |
| `sync_settings.py` | `export` saves your current Rex setup into the repo; `import` loads the appearance settings. |
| `install.sh` | Sets up a new Mac from this repo. |

## New Mac

```sh
git clone https://github.com/haolun1996/rex-setup.git   # clone anywhere you like
cd rex-setup
# Quit Rex first (Cmd+Q) so the appearance settings can be imported
./install.sh
```

The installer asks two questions, so it works for anyone's folder layout:

- **Default folder**: where new tabs and splits start (e.g. `~/WorkSpace`).
- **Project folders**: comma-separated folders whose sub-folders appear in the
  Cmd+T picker (e.g. `~/WorkSpace, ~/SelfWorkSpace`). Claude Code sessions in
  them resume after a restart.

The answers are saved in `~/.config/rex/folders.lua` on that Mac only (not in
git). Edit that file and run `rex config reload` to change them later. Without
it, everything uses your home folder.

It also installs the font into `~/Library/Fonts` and copies `init.lua`.

## After changing things

After editing `~/.config/rex/init.lua` (then `rex config reload`) or changing the
theme / font / appearance in Rex Settings, save it all back to the repo:

```sh
cd rex-setup   # wherever you cloned it
python3 sync_settings.py export   # copies init.lua + exports settings and themes
git commit -am "Update Rex setup" && git push
```

On another Mac, `git pull` then `./install.sh` (with Rex quit) to get the changes.

## What init.lua does

- `Cmd+T` / `Shift+Cmd+O`: project picker (the default folder, the project folders, and every
  folder in them), opens the pick in a new tab and switches to it. `Esc` cancels.
- `Cmd+D`, `Shift+Cmd+D`, `Shift+Cmd+←`, `Shift+Cmd+↑`: split panes that start in the default folder.
- `Cmd+K` clears the terminal; `Shift+Cmd+K` opens the session switcher.
- Claude Code sessions in the project folders resume after a restart.
