# Project notes

Internal log for the dotfiles-claude project. Captures architectural
decisions, pending work, and conventions so a fresh session can pick up
where we left off. Lives at the repo root, **not** inside `preview/`, so
it does not get pushed to codeberg.

## Architecture

- `preview/` mirrors `$HOME` one-to-one. A file at `preview/<rel>` deploys
  to `$HOME/<rel>`. Files outside `preview/` are never touched by deploy.
- `install.sh` (top-level): first-time bootstrap. Creates target
  directories under `$HOME` (`Videos/Captures`, `Pictures/Screenshots`,
  `Wallpaper`, `scripts`) and runs `scripts/deploy.sh`.
- `scripts/deploy.sh`: pure file copy from `preview/` into `$HOME`,
  preserving directory structure and the executable bit. Idempotent.
  Manual — never auto-invoked outside of `install.sh`.
- No symlinks. Repo is the source of truth, but updates go through
  copy. To pull live changes back into the repo, copy from `$HOME` into
  `preview/` and commit.
- Real `$HOME` is not git-managed. Only the `preview/` subset is
  tracked. Codeberg upload is **manual** — user decides per-commit what
  to push.

## Conventions

- Bash scripts target `~/.config/hypr/scripts/` (Hyprland-related) or
  `~/scripts/` (general user scripts). Not `~/.local/bin`.
- Script style: `#!/usr/bin/env bash` shebang, `set -euo pipefail`,
  US English in code/comments/CLI output. README and commit messages
  also US English. Chat is German.
- Commits unsigned via `git -c commit.gpgsign=false commit -m …` (user
  has SSH signing globally on but no askpass, so it would block).
- Push to remote is always manual — never `git push` from automation.
- Numbered lists in chat use letter-prefixed IDs (A1, A2, B1 …) for
  unambiguous references.

## Pending TODOs

- `alacritty-lock-toggle.sh` — block input on the focused Alacritty
  window via `SUPER+I`. Mechanism: `hyprctl setprop … nofocus 1` plus
  alpha dim, with a LIFO state file in `/tmp` so re-pressing the key
  unlocks the most-recently-locked window. Process inside keeps
  running, output keeps rendering; only keyboard input is blocked.
  (SIGSTOP was rejected because it freezes the display — see decisions.)
- `alacritty-reset-theme.sh` — undo the random theme set by
  `alacritty-randomize-theme.sh` on the focused Alacritty window via
  `SUPER+ALT+T`. Mechanism: send OSC 110 (`\e]110\a`) and OSC 111
  (`\e]111\a`) to the terminal's PTY to reset fg/bg to the
  alacritty.toml defaults; reset Hyprland border with
  `hyprctl setprop address:0x… activebordercolor -1`.

## Decisions log

- **Lock mechanism:** chose `nofocus` over `kill -STOP`. SIGSTOP
  freezes the alacritty surface so output buffers until unlock — does
  not match the "terminal/process keep running" requirement.
- **`record.sh` naming:** kept the codeberg name rather than introducing
  `screen-record-toggle.sh`. Avoids splitting the binding away from the
  pre-existing convention.
- **`hyprland.conf` in repo:** initially deferred (G1: live edit only).
  Later folded into `preview/` along with the rest of the codeberg-
  tracked configs, so it is now part of the deploy flow.
- **Source of truth for the import:** live `$HOME` for files that exist
  in both live and codeberg (current truth), codeberg snapshot for
  codeberg-only files (legacy kept). Live-only files that were never on
  codeberg (e.g. `~/scripts/giffer*`, `~/.config/waybar/airpods.sh`) are
  not tracked — they were never selected for the share-set.

## Hotkey allocation

Free slots in `hyprland.conf` (none of these are bound currently):

- `SUPER+I` — reserved for lock-toggle TODO
- `SUPER+ALT+T` — reserved for reset-theme TODO
- `SUPER+A/B/C/D/G/M/N/S/U/X/Y/Z` (single-letter, no shift) — free
- `SUPER+SHIFT+<letter>` for the same set — free
- `SUPER+F4/F5/F7/F8/F10/F11/F12` — free
- All other `SUPER+ALT+*` and `SUPER+CTRL+*` combinations — free

Bound: see the keybinding tables in `README.md`.
