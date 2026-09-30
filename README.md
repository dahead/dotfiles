# dotfiles

Personal dotfiles for an Arch Linux + [Hyprland](https://hypr.land/) setup.
Tracks a curated subset of `$HOME` that lives under `preview/`. Deployment
is explicit and reversible — no auto-install hooks, no symlink magic. The
live `$HOME` is NOT git-managed; this repo is the chosen source of truth
for what gets shared.

## Quick start (fresh system)

```sh
git clone https://codeberg.org/dahead/dotfiles.git
cd dotfiles
# install required pacman packages — see "Packages" section below
./install.sh
hyprctl reload
```

`install.sh` creates the target directories under `$HOME` (e.g.
`~/Videos/Captures`, `~/Pictures/Screenshots`) and runs `scripts/deploy.sh`,
which copies every file from `preview/<rel>` to `$HOME/<rel>`. Files outside
`preview/` are never touched.

The Hyprland config is Lua (`hyprland.lua`). Since Hyprland 0.55 hyprlang is
deprecated and Hyprland loads `hyprland.lua` in preference to
`hyprland.conf` when both are present, so a fresh session picks it up on its
own and the `hyprctl reload` above is enough.

If you are switching an *already running* session that came up on
`hyprland.conf`, plain `reload` will not change the config provider — it is
resolved once at startup. Use `hyprctl reload full-reset`, which recreates
the config context and can switch between lua and hyprlang. Verify with
`hyprctl systeminfo | grep configProvider`.

`monitors.lua` is per-machine and deliberately **not** tracked here. The
`require` for it is wrapped in `pcall`, so a machine without it falls back to
autoconfiguring whatever is plugged in instead of aborting the config.

## Repo layout

- `install.sh` — first-time setup wrapper. Creates `$HOME` target dirs,
  then runs `scripts/deploy.sh`.
- `scripts/deploy.sh` — copies `preview/` into `$HOME`, preserving
  directory structure and the executable bit.
- `preview/` — mirror of the desired state under `$HOME`. Add a file at
  `preview/<rel>` and `deploy.sh` writes it to `$HOME/<rel>`. Files outside
  this subtree (anywhere in `$HOME`) are not tracked.
- `preview/.config/hypr/hyprland.lua` — the active Hyprland config.
- `preview/.config/hypr/hyprland.conf` — the same setup in the deprecated
  hyprlang syntax, kept only as a fallback for machines still on Hyprland
  0.54 or older. It is **not** kept in sync with the Lua config; its
  keybinds differ, and the tables below document the Lua config.
- `preview/.config/waybar/themes/` — six interchangeable Waybar colour
  schemes. Each is a complete stylesheet, not a patch. Install one by copying
  it over `style.css` **and** every `style-<appearance>.css` that exists — see
  the Waybar note under "Notes" for why all of them have to be written.

## Packages

Tested on Arch Linux. Complete list of explicitly installed packages
(`pacman -Qqen`), grouped by purpose. Install with `pacman -S --needed`:

```text
# base / boot
base base-devel linux linux-firmware linux-headers amd-ucode efibootmgr
kernel-modules-hook zram-generator dosfstools exfat-utils cpio

# CLI tools
neovim git git-filter-repo tmux fzf ripgrep jq tree dust wget rsync
keychain man-db reflector btop htop unzip zip unrar socat openbsd-netcat
perl-image-exiftool imagemagick vhs ttyd

# hardware / diagnostics
dmidecode fwupd nvme-cli smartmontools gnome-disk-utility nvtop perf

# network
iwd impala iw bind ldns net-tools traceroute nmap nethogs tcpdump

# terminals
ghostty kitty

# Hyprland / Wayland stack
hyprland hyprpaper hyprcursor hyprsunset xdg-desktop-portal-hyprland
xdg-desktop-portal-gtk niri sway cage egl-wayland

# WM addons
waybar mako fuzzel swaylock brightnessctl wl-clipboard slurp grim
wf-recorder

# theming / fonts
gnome-themes-extra nwg-look ttc-iosevka ttf-dejavu ttf-nerd-fonts-symbols
otf-font-awesome woff2-font-awesome

# audio
pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber
gst-plugin-pipewire pamixer pavucontrol libpulse cmus libmad qjackctl
jack-example-tools realtime-privileges

# bluetooth
bluez bluez-utils blueman

# applications
firefox mpv libaacs imv thunar thunar-volman thunar-archive-plugin tumbler
ffmpegthumbnailer gvfs xarchiver yt-dlp secrets seahorse gimp remmina
freerdp input-leap cdemu-client vhba-module-dkms

# nvidia (only if applicable)
nvidia-open nvidia-utils lib32-nvidia-utils cuda

# games (optional)
steam gamescope wine-staging dosbox

# development (optional)
clang cmake meson go rustup mono mingw-w64-gcc godot python-numpy
python-scipy
```

AUR (via `makepkg` or an AUR helper):

```text
sublime-text-4
```

To regenerate this list on the running system:

```sh
pacman -Qqen   # native, explicitly installed
pacman -Qqem   # foreign (AUR), explicitly installed
```

Apply fonts (one-off):

```sh
gsettings set org.gnome.desktop.interface font-name "Iosevka Regular 11"
gsettings set org.gnome.desktop.interface monospace-font-name "Iosevka Regular 11"
gsettings set org.gnome.desktop.interface document-font-name "Iosevka Regular 11"
```

## Hyprland keybindings

Modifier `$mainMod` is `SUPER`. Binds are organized in layers by usage
frequency and category:

- `SUPER` — daily use: apps, focus, workspaces, windows, audio
- `SUPER + SHIFT` — secondary variant of the same key (move instead of
  focus, sunset instead of sunrise, …)
- `CTRL + SUPER` — display/hardware, rarely used: monitors, DPMS, color
  temperature

### Apps

| Binding | Action |
|---|---|
| `SUPER + RETURN` | Open kitty |
| `SUPER + E` | Open Thunar |
| `SUPER + R` | Open Fuzzel launcher |

### Window management

| Binding | Action |
|---|---|
| `SUPER + Q` | Kill active window |
| `SUPER + F` | Fullscreen (mode 0) |
| `SUPER + SHIFT + F` | Fullscreen (mode 1) |
| `SUPER + V` | Toggle floating + center |
| `SUPER + W` | Cycle column width forward (0.333 → 0.5 → 0.667 → 1.0) |
| `SUPER + SHIFT + W` | Cycle column width backward |
| `SUPER + LMB` | Move window with mouse |
| `SUPER + RMB` | Resize window with mouse |

### Focus

| Binding | Action |
|---|---|
| `SUPER + ←` / `SUPER + H` | Focus left |
| `SUPER + →` / `SUPER + L` | Focus right |
| `SUPER + ↑` / `SUPER + K` | Focus up |
| `SUPER + ↓` / `SUPER + J` | Focus down |

### Move

| Binding | Action |
|---|---|
| `SUPER + SHIFT + ←` / `H` | Move window left |
| `SUPER + SHIFT + →` / `L` | Move window right |
| `SUPER + SHIFT + ↑` / `K` | Move window up |
| `SUPER + SHIFT + ↓` / `J` | Move window down |

### Workspaces

| Binding | Action |
|---|---|
| `SUPER + 1..9` / `0` | Switch to workspace 1..10 |
| `SUPER + SHIFT + 1..9` / `0` | Move active window silently to workspace 1..10 |
| `SUPER + scroll up` | Previous workspace |
| `SUPER + scroll down` | Next workspace |

### Resize (held)

| Binding | Action |
|---|---|
| `SUPER + ,` | Shrink width |
| `SUPER + .` | Grow width |
| `SUPER + SHIFT + ,` | Grow height |
| `SUPER + SHIFT + .` | Shrink height |

### Screenshots & recording

| Binding | Action |
|---|---|
| `PRINT` | Screenshot via `screenshot.sh` → `~/Pictures/Screenshots/` |
| `CTRL + PRINT` | Area screenshot to clipboard (slurp + grim) |
| `CTRL + SHIFT + PRINT` | Area screenshot to clipboard as `image/bmp`, which pastes into a Windows guest over Remmina |
| `SUPER + PRINT` | Toggle area screen recording to `~/Videos/Captures/` (slurp + wf-recorder) |

### Audio

| Binding | Action |
|---|---|
| `SUPER + F2` | Bose QC Ultra 2 toggle |
| `SUPER + F3` | Bose SoundLink Max toggle |
| `XF86AudioRaiseVolume` | Volume +5 (pamixer, repeats when held) |
| `XF86AudioLowerVolume` | Volume -5 (pamixer, repeats when held) |
| `XF86AudioMute` | Mute toggle |

### Bluetooth headset calls

Workaround for an HFP/SCO freeze with the QC Ultra 2 in Remmina/Teams.

| Binding | Action |
|---|---|
| `CTRL + F2` | `bt-headset-call.sh prep` — switch profile before a call |
| `CTRL + SHIFT + F2` | `bt-headset-call.sh restore` — back to A2DP afterwards |
| `SUPER + SHIFT + F2` | `bt-headset-call.sh status` |

Deliberately not `CTRL + ALT + F2` — that is the kernel VT-switch combo and
would jump to tty2.

### hyprsunset

| Binding | Action |
|---|---|
| `SUPER + O` | hyprsunset +100 K (warmer, repeats when held) |
| `SUPER + P` | hyprsunset -100 K (cooler, repeats when held) |
| `SUPER + F9` | Sunrise transition |
| `SUPER + SHIFT + F9` | Sunset transition |

There is no display/DPMS layer in the Lua config. `toggle-monitor-HDMI.sh`
and `toggle-monitor-dpms-*.sh` are still shipped and can be run by hand, but
only the legacy `hyprland.conf` binds them (on `CTRL + SUPER + F1/F2/F3`).

### Other

| Binding | Action |
|---|---|
| `SUPER + F6` | dlclip — yt-dlp on URL from clipboard |
| `SUPER + SPACE` | `kam trigger` — KAM keyboard mouse, starts its daemon if none runs |

The former `SUPER + T` / `SUPER + ALT + T` Alacritty theme bindings are
commented out in `hyprland.lua` — the terminal is kitty now, and the
theme scripts hard-depend on the Alacritty window class + OSC codes.

## Custom scripts

Scripts are split by ownership:

- `~/.config/hypr/scripts/` (repo: `preview/.config/hypr/scripts/`) —
  everything belonging to Hyprland itself, i.e. bound from the Hyprland
  config.
- `~/scripts/` (repo: `preview/scripts/`) — Hyprland-independent helpers.

### Hyprland-owned — `~/.config/hypr/scripts/`

Bound from `hyprland.lua`.

| Script | Purpose |
|---|---|
| `screenshot.sh` | Screenshot helper bound to `PRINT`. Output: `~/Pictures/Screenshots/` |
| `record.sh` | Toggle area screen recording. First call → slurp + start wf-recorder. Second call → SIGINT, finalize file, copy path to clipboard, notify. Output: `~/Videos/Captures/<YYYY-MM-DD_HH-MM-SS>.mp4` |
| `airpods-toggle.sh`, `bose-qc-ultra-2-toggle.sh`, `bose-soundlink-max-toggle.sh` | Bluetooth audio device connect toggles via `bluetoothctl`. |
| `bt-headset-call.sh` | `prep` / `restore` / `status` for the QC Ultra 2 HFP/SCO freeze in Remmina/Teams. |
| `sunrise.sh`, `sunset.sh` | Gradual hyprsunset transitions toward day / night temperatures. |
| `dlclip.sh` | yt-dlp helper that reads a URL from the clipboard and downloads. |
| `alacritty-randomize-theme.sh` | Randomize bg/fg of the focused Alacritty window via OSC 10/11; tint Hyprland border to match. (Legacy — binding disabled since the switch to Ghostty.) |
| `alacritty-reset-theme.sh` | Reset the focused Alacritty window's bg/fg via OSC 110/111 to alacritty.toml defaults; clear the per-window Hyprland border override. (Legacy, see above.) |

### Hyprland-independent — `~/scripts/`

Run by hand; not bound from the Hyprland config.

| Script | Purpose |
|---|---|
| `audio-set-default.sh` | Set the default audio sink by name pattern and move active streams to it, so Waybar mirrors the audible device. |
| `8BitDo-GamePad-pair.sh`, `8BitDo-GamePad-unpair.sh`, `Wobkey80-pair.sh` | Bluetooth pairing helpers for specific devices. |
| `gamemode.sh` | Gaming mode toggle (CPU governor / settings). |
| `toggle-monitor-dpms-DP.sh`, `toggle-monitor-dpms-HDMI.sh` | Per-output DPMS on/off (screen blank only, workspaces stay put). |
| `toggle-monitor-HDMI.sh` | Enable/disable HDMI-A-1 as a Hyprland output. Disabling migrates workspaces 6–10 to DP-1; re-enabling moves them back via the persistent workspace rules. For HDMI monitors that stay electrically connected when powered off. |
| `bak` | Create a `.bak` (or `.bak.N`) copy of a file. |
| `hw-info.sh` | Print hardware summary (CPU/GPU/RAM). |
| `network-info.sh` | Print network summary. |
| `ssd-info.py` | Print SSD health/SMART info. |
| `llama-helper.sh` | llama.cpp helper. |
| `upd.sh` | System update helper. |
| `clean-rust-targets.sh` | Remove `target/` build dirs from Cargo projects under `~/RustroverProjects` (or given dirs) to reclaim disk space. |

The three `toggle-monitor-*` scripts are Hyprland-related but sit here because
`hyprland.lua` does not bind them — only the legacy `hyprland.conf` does. Their
classification is still open.

## Notes

- `hyprland.lua` is set up for **AMD**, not NVIDIA: it sets
  `LIBVA_DRIVER_NAME=radeonsi` and leaves `GBM_BACKEND` /
  `__GLX_VENDOR_LIBRARY_NAME` commented out. Those two are NVIDIA-only and
  broke VAAPI/GBM/GLX on this AMD iGPU (forcing software encode). `NVD_BACKEND`
  and `cursor.no_hardware_cursors = true` are set. On NVIDIA hardware you need
  to reverse this: `LIBVA_DRIVER_NAME=nvidia` and uncomment the two GBM/GLX
  variables.
- `kernel-modules-hook` keeps the running kernel's modules available after
  a pacman kernel upgrade, so USB, filesystems etc. keep working without
  an immediate reboot. Enable its cleanup service once:
  `systemctl enable linux-modules-cleanup.service`.
- Bluray playback (`mpv bd:// --bluray-device=/dev/sr0`) needs `libaacs`
  plus an AACS key database at `~/.config/aacs/KEYDB.cfg` (not tracked
  here). Discs with additional BD+ protection would also need `libbdplus`
  (AUR).
- `record.sh` uses `wf-recorder` with software encoding (libx264). For
  long 4K captures consider switching to `gpu-screen-recorder` (NVENC) or
  `wl-screenrec` (VAAPI).
- **Waybar does not necessarily read `style.css`.** Since v0.15 it asks the
  desktop portal for the system appearance and prefers
  `~/.config/waybar/style-dark.css` or `style-light.css` over `style.css`.
  With `gsettings get org.gnome.desktop.interface color-scheme` returning
  `prefer-dark` and `style-dark.css` present, editing `style.css` alone
  changes nothing on screen. Waybar names its choice in its own log:
  `[info] Using CSS file /home/<user>/.config/waybar/style-dark.css`. That is
  why the three tracked stylesheets here are identical, and why installing a
  theme from `preview/.config/waybar/themes/` means copying it over all of
  them. `pkill -USR2 waybar` reloads without restarting the bar.
- The bar glyphs from `preview/.config/waybar/disk-gauge.sh` keep their own
  colours in every theme: the script emits Pango markup with `#ff4444`,
  `#ffaa00` and `#aaffaa` hardcoded, and Pango markup overrides the
  stylesheet. `#custom-disk-gauge { color: ... }` cannot reach those glyphs —
  only the module's background, border and padding follow the theme.
- The Mozilla Firefox userContent.css under
  `.mozilla/firefox/profile/chrome/` is a generic-path placeholder — copy
  it into your actual profile dir (e.g. `xxxxxx.default-release/chrome/`)
  for it to take effect, and enable
  `toolkit.legacyUserProfileCustomizations.stylesheets = true` in
  `about:config`.

## TODO

- `alacritty-lock-toggle.sh` — block input on the focused Alacritty window
  via `SUPER + I`. Mechanism: `hyprctl setprop … nofocus 1` plus alpha dim,
  with a LIFO state file in `/tmp` so re-pressing the key unlocks the
  most recently locked window. Process inside keeps running, output keeps
  rendering; only keyboard input is blocked.
