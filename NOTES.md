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

- Scripts are split by ownership, not merged into one directory. Anything
  that belongs to Hyprland itself — i.e. bound from the Hyprland config —
  lives in `~/.config/hypr/scripts/` (repo:
  `preview/.config/hypr/scripts/`). Only Hyprland-independent scripts live
  in `~/scripts/` (repo: `preview/scripts/`). Not `~/.local/bin`.
  This reverses the 2026-07-18 merge, which had pulled the Hyprland-owned
  scripts out of the config directory.
- Script style: `#!/usr/bin/env bash` shebang, `set -euo pipefail`,
  US English in code/comments/CLI output. README and commit messages
  also US English. Chat is German.
- Commits are SSH-signed (global `commit.gpgsign=true`). If the agent has
  no identity loaded (`ssh-add -l`), load the key with a GUI passphrase
  prompt: `SSH_ASKPASS=/usr/lib/seahorse/ssh-askpass SSH_ASKPASS_REQUIRE=force
  ssh-add ~/.ssh/id_ed25519 < /dev/null`. The agent is a systemd user
  service, so the key stays loaded across sessions.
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

Layer scheme (since the 2026-07-18 keybind reorg): `SUPER` = daily use,
`SUPER+SHIFT` = secondary variant of the same key, `CTRL+SUPER` =
display/hardware (rarely used). New binds should follow this scheme.

Free slots in `hyprland.conf` (none of these are bound currently):

- `SUPER+I` — reserved for lock-toggle TODO
- `SUPER+A/B/C/D/G/M/N/O/P/S/U/X/Y/Z` (single-letter, no shift) — free
  (`O`/`P` moved to the CTRL+SUPER display layer)
- `SUPER+SHIFT+<letter>` for the same set — free
- `SUPER+F4/F5/F7/F8/F9/F10` — free (`F11`/`F12` are now volume)
- `CTRL+SUPER+*` — bound: `F1/F2/F3` (monitor toggles), `O/P` (color
  temperature), `F9` (+`SHIFT` variant, sunrise/sunset); everything else free
- All `SUPER+ALT+*` (besides the retired `SUPER+ALT+T`) — free

Bound: see the keybinding tables in `README.md`.
