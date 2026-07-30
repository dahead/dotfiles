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

## Repo layout

- `install.sh` — first-time setup wrapper. Creates `$HOME` target dirs,
  then runs `scripts/deploy.sh`.
- `scripts/deploy.sh` — copies `preview/` into `$HOME`, preserving
  directory structure and the executable bit.
- `preview/` — mirror of the desired state under `$HOME`. Add a file at
  `preview/<rel>` and `deploy.sh` writes it to `$HOME/<rel>`. Files outside
  this subtree (anywhere in `$HOME`) are not tracked.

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
| `SUPER + RETURN` | Open Ghostty |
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
| `PRINT` | Fullscreen screenshot to `~/Pictures/Screenshots/` |
| `CTRL + PRINT` | Area screenshot to clipboard (slurp + grim) |
| `SUPER + PRINT` | Toggle area screen recording to `~/Videos/Captures/` (slurp + wf-recorder) |

### Audio (SUPER layer)

| Binding | Action |
|---|---|
| `SUPER + F1` | AirPods toggle |
| `SUPER + F2` | Bose QC Ultra 2 toggle |
| `SUPER + F3` | Bose SoundLink Max toggle |
| `SUPER + F11` | Volume -5 (pamixer) |
| `SUPER + F12` | Volume +5 |
| `XF86AudioRaiseVolume` | Volume +5 |
| `XF86AudioLowerVolume` | Volume -5 |
| `XF86AudioMute` | Mute toggle |

### Display (CTRL+SUPER layer)

| Binding | Action |
|---|---|
| `CTRL + SUPER + F1` | Toggle HDMI monitor on/off — workspaces 6–10 migrate to/from DP-1 |
| `CTRL + SUPER + F2` | DPMS toggle DP-1 (screen blank only, workspaces stay) |
| `CTRL + SUPER + F3` | DPMS toggle HDMI-A-1 (screen blank only, workspaces stay) |
| `CTRL + SUPER + O` | hyprsunset +100 K (warmer) |
| `CTRL + SUPER + P` | hyprsunset -100 K (cooler) |
| `CTRL + SUPER + F9` | Sunrise transition |
| `CTRL + SUPER + SHIFT + F9` | Sunset transition |

### Other

| Binding | Action |
|---|---|
| `SUPER + F6` | dlclip — yt-dlp on URL from clipboard |

The former `SUPER + T` / `SUPER + ALT + T` Alacritty theme bindings are
commented out in `hyprland.conf` — the terminal is Ghostty now, and the
theme scripts hard-depend on the Alacritty window class + OSC codes.

## Custom scripts

Scripts are split by ownership:

- `~/.config/hypr/scripts/` (repo: `preview/.config/hypr/scripts/`) —
  everything belonging to Hyprland itself, i.e. bound from the Hyprland
  config.
- `~/scripts/` (repo: `preview/scripts/`) — Hyprland-independent helpers.

| Script | Purpose |
|---|---|
| `record.sh` | Toggle area screen recording. First call → slurp + start wf-recorder. Second call → SIGINT, finalize file, copy path to clipboard, notify. Output: `~/Videos/Captures/<YYYY-MM-DD_HH-MM-SS>.mp4` |
| `alacritty-randomize-theme.sh` | Randomize bg/fg of the focused Alacritty window via OSC 10/11; tint Hyprland border to match. (Legacy — binding disabled since the switch to Ghostty.) |
| `alacritty-reset-theme.sh` | Reset the focused Alacritty window's bg/fg via OSC 110/111 to alacritty.toml defaults; clear the per-window Hyprland border override. (Legacy, see above.) |
| `audio-set-default.sh` | Set the default audio sink by name pattern and move active streams to it, so Waybar mirrors the audible device. |
| `airpods-toggle.sh`, `bose-qc-ultra-2-toggle.sh`, `bose-soundlink-max-toggle.sh` | Bluetooth audio device connect toggles via `bluetoothctl`. |
| `8BitDo-GamePad-pair.sh`, `8BitDo-GamePad-unpair.sh`, `Wobkey80-pair.sh` | Bluetooth pairing helpers for specific devices. |
| `dlclip.sh` | yt-dlp helper that reads a URL from the clipboard and downloads. |
| `gamemode.sh` | Gaming mode toggle (CPU governor / settings). |
| `sunrise.sh`, `sunset.sh` | Gradual hyprsunset transitions toward day / night temperatures. |
| `toggle-monitor-dpms-DP.sh`, `toggle-monitor-dpms-HDMI.sh` | Per-output DPMS on/off (screen blank only, workspaces stay put). |
| `toggle-monitor-HDMI.sh` | Enable/disable HDMI-A-1 as a Hyprland output. Disabling migrates workspaces 6–10 to DP-1; re-enabling moves them back via the persistent workspace rules. For HDMI monitors that stay electrically connected when powered off. |
| `bak` | Create a `.bak` (or `.bak.N`) copy of a file. |
| `hw-info.sh` | Print hardware summary (CPU/GPU/RAM). |
| `network-info.sh` | Print network summary. |
| `ssd-info.py` | Print SSD health/SMART info. |
| `llama-helper.sh` | llama.cpp helper. |
| `upd.sh` | System update helper. |
| `clean-rust-targets.sh` | Remove `target/` build dirs from Cargo projects under `~/RustroverProjects` (or given dirs) to reclaim disk space. |

## Notes

- The `~/.config/hypr/hyprland.conf` sets NVIDIA-specific environment
  variables (`LIBVA_DRIVER_NAME`, `GBM_BACKEND`, `__GLX_VENDOR_LIBRARY_NAME`,
  `NVD_BACKEND`) and `cursor.no_hardware_cursors = true`. Remove or
  adjust these on non-NVIDIA hardware.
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
