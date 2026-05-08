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

Tested on Arch Linux. Install with `pacman -S --needed`:

```text
# base
neovim linux-headers git

# terminals
alacritty kitty tmux

# Hyprland stack
hyprland hyprpaper hyprutils hyprwayland-scanner hyprcursor hyprsunset
xdg-desktop-portal-hyprland niri

# WM addons
waybar mako fuzzel swaylock brightnessctl wl-clipboard
slurp grim wf-recorder otf-font-awesome jq

# theming
xdg-desktop-portal-gnome xdg-desktop-portal-gtk adwaita-cursors
adwaita-icon-theme gnome-themes-extra nwg-look

# audio / system
pipewire pamixer pavucontrol pango fwupd cmus xdg-user-dirs
ttf-font-awesome ttf-iosevka fzf nmap nethogs htop btop man openssh

# bluetooth
bluez bluez-utils blueman

# applications
firefox mpv thunar thunar-volman tumbler unzip gvfs ffmpegthumbnailer
net-tools traceroute imv thunar-archive-plugin xarchiver yt-dlp secrets

# nvidia (only if applicable)
nvidia nvidia-utils lib32-nvidia-utils egl-wayland

# games (optional)
ttf-liberation steam

# development (optional)
mono dotnet-runtime godot go gimp

# virtualization (optional)
qemu-full libvirt virt-manager dnsmasq iptables-nft
```

Apply fonts (one-off):

```sh
gsettings set org.gnome.desktop.interface font-name "Iosevka Regular 11"
gsettings set org.gnome.desktop.interface monospace-font-name "Iosevka Regular 11"
gsettings set org.gnome.desktop.interface document-font-name "Iosevka Regular 11"
```

## Hyprland keybindings

Modifier `$mainMod` is `SUPER`.

### Apps

| Binding | Action |
|---|---|
| `SUPER + RETURN` | Open Alacritty |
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

### Audio (multimedia keys)

| Binding | Action |
|---|---|
| `XF86AudioRaiseVolume` | Volume +5 (pamixer) |
| `XF86AudioLowerVolume` | Volume -5 |
| `XF86AudioMute` | Mute toggle |

### Color temperature

| Binding | Action |
|---|---|
| `SUPER + O` | hyprsunset +100 K (warmer) |
| `SUPER + P` | hyprsunset -100 K (cooler) |
| `SUPER + F9` | Sunrise transition |
| `SUPER + SHIFT + F9` | Sunset transition |

### Bluetooth toggles

| Binding | Action |
|---|---|
| `SUPER + F1` | AirPods toggle |
| `SUPER + F2` | Bose QC Ultra 2 toggle |
| `SUPER + F3` | Bose SoundLink Max toggle |

### Other

| Binding | Action |
|---|---|
| `SUPER + F6` | dlclip — yt-dlp on URL from clipboard |
| `SUPER + T` | Randomize Alacritty theme on focused window (bg/fg + Hyprland border) |

## Custom scripts

### `~/.config/hypr/scripts/`

| Script | Purpose |
|---|---|
| `record.sh` | Toggle area screen recording. First call → slurp + start wf-recorder. Second call → SIGINT, finalize file, copy path to clipboard, notify. Output: `~/Videos/Captures/<YYYY-MM-DD_HH-MM-SS>.mp4` |
| `alacritty-randomize-theme.sh` | Randomize bg/fg of the focused Alacritty window via OSC 10/11; tint Hyprland border to match. |
| `airpods-toggle.sh`, `bose-qc-ultra-2-toggle.sh`, `bose-soundlink-max-toggle.sh` | Bluetooth audio device connect toggles via `bluetoothctl`. |
| `8BitDo-GamePad-pair.sh`, `8BitDo-GamePad-unpair.sh`, `Wobkey80-pair.sh` | Bluetooth pairing helpers for specific devices. |
| `dlclip.sh` | yt-dlp helper that reads a URL from the clipboard and downloads. |
| `gamemode.sh` | Gaming mode toggle (CPU governor / settings). |
| `sunrise.sh`, `sunset.sh` | Gradual hyprsunset transitions toward day / night temperatures. |
| `toggle-monitor-dpms-DP.sh`, `toggle-monitor-dpms-HDMI.sh` | Per-output DPMS on/off. |

### `~/scripts/` (general user scripts)

| Script | Purpose |
|---|---|
| `bak` | Create a `.bak` (or `.bak.N`) copy of a file. |
| `dlclip.sh` | yt-dlp helper, same as the hypr/scripts/ duplicate. |
| `record.sh` | wf-recorder toggle, same as the hypr/scripts/ duplicate. |
| `hw-info.sh` | Print hardware summary (CPU/GPU/RAM). |
| `network-info.sh` | Print network summary. |
| `ssd-info.py` | Print SSD health/SMART info. |
| `llama-helper.sh` | llama.cpp helper. |
| `upd.sh` | System update helper. |

## Notes

- The `~/.config/hypr/hyprland.conf` sets NVIDIA-specific environment
  variables (`LIBVA_DRIVER_NAME`, `GBM_BACKEND`, `__GLX_VENDOR_LIBRARY_NAME`,
  `NVD_BACKEND`) and `cursor.no_hardware_cursors = true`. Remove or
  adjust these on non-NVIDIA hardware.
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
- `alacritty-reset-theme.sh` — counterpart to the theme randomizer, bound
  to `SUPER + SHIFT + T`. Sends OSC 110 / OSC 111 to the focused
  Alacritty window's PTY to reset foreground / background to the
  `alacritty.toml` defaults, then resets the Hyprland border via
  `hyprctl setprop address:0x… activebordercolor -1`.
