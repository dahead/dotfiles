# dotfiles-claude

Personal dotfiles for an Arch Linux + Hyprland setup. Source of truth for files
that get pushed to <https://codeberg.org/dahead/dotfiles>. The live `$HOME`
configuration is not git-managed directly; this repo holds a curated subset
under `preview/`, which is deployed manually.

## Layout

- `preview/` — exact mirror of the desired state under `$HOME`. Only files
  that should be deployed live here. Directory structure matches `$HOME`
  one-to-one.
- `scripts/deploy.sh` — copies everything from `preview/` into `$HOME`,
  preserving relative paths and the executable bit.

## Deploy

Manual, never automatic:

```sh
bash scripts/deploy.sh
```

For each file under `preview/<rel>`, the script writes `$HOME/<rel>`. Anything
not present in `preview/` is untouched in `$HOME`.

## Scripts

### `alacritty-randomize-theme.sh`

Randomizes the focused Alacritty window's background and foreground colors,
and tints its Hyprland active border with the new background color. Useful
for visually distinguishing multiple open terminals.

Mechanism: writes OSC 11 (background) and OSC 10 (foreground) escape
sequences to the terminal's PTY, then calls
`hyprctl setprop … activebordercolor` for the border tint.

Bound to `SUPER + T` in `~/.config/hypr/hyprland.conf`.

## TODO

- `alacritty-lock-toggle.sh` — block input on the focused Alacritty window
  via `SUPER + I`. Mechanism: `hyprctl setprop … nofocus 1` plus alpha dim,
  with a LIFO state file in `/tmp` so re-pressing the key unlocks the most
  recently locked window. Process inside the terminal keeps running and
  output keeps rendering; only keyboard input is blocked.
