------------------
---- MONITORS ----
------------------

-- Monitor + workspace layout is per-machine and lives in its own
-- file so it isn't clobbered when copying this config between
-- machines. Edit ~/.config/hypr/monitors.lua for this machine.
--
-- require() on a missing module is fatal -- it aborts the rest of THIS file --
-- and monitors.lua is deliberately not shared between machines. So guard it
-- and fall back to autoconfiguring whatever is plugged in.
if not pcall(require, "monitors") then
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
end


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "thunar"
local menu        = "fuzzel"


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd(fileManager .. " --daemon")
    hl.exec_cmd("waybar -c ~/.config/waybar/config")
    hl.exec_cmd("mako --config ~/.config/mako/config")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hyprsunset")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- This box has a single AMD Phoenix1 iGPU (no NVIDIA). The NVIDIA env vars below
-- were copied from an old setup and broke VAAPI/GBM/GLX (forcing software encode,
-- etc.). Mesa autodetects on AMD, so radeonsi for VAAPI and no GBM/GLX overrides.
hl.env("LIBVA_DRIVER_NAME", "radeonsi")
hl.env("XDG_SESSION_TYPE", "wayland")
-- hl.env("GBM_BACKEND", "nvidia-drm")               -- NVIDIA-only; wrong on AMD
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")     -- NVIDIA-only; wrong on AMD
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("NVD_BACKEND", "direct")

-- Runs on every config load / reload (the old `exec =` behaviour).
hl.exec_cmd('gsettings set org.gnome.desktop.interface gtk-theme "Adwaita:dark"')
hl.exec_cmd('gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"')

hl.config({
    cursor = {
        no_hardware_cursors = true,
    },
})


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 0,
        gaps_out = 0,

        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = true,
        allow_tearing    = false,

        layout = "scrolling",
    },

    decoration = {
        rounding       = 0,
        active_opacity = 1.0,
    },

    animations = {
        enabled = true,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1} } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1} } })

hl.animation({ leaf = "global",     enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",     enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",    enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",     enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",    enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",     enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",   enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",  enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
        column_width             = 0.6,
        focus_fit_method         = 1,
        follow_focus             = true,
        direction                = "right",
    },
})


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper    = 0,
        disable_hyprland_logo      = true,
        font_family                = "Iosevka",
        initial_workspace_tracking = 0,
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout    = "us",
        sensitivity  = 0,
        repeat_rate  = 25,
        repeat_delay = 600,

        touchpad = {
            natural_scroll = false,
        },
    },
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- Apps
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R",      hl.dsp.exec_cmd(menu))

-- Window actions
hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }))

-- float + center
hl.bind(mainMod .. " + V", function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.dispatch(hl.dsp.window.center())
end)

-- scrolling: cycle column width (using preconfigured widths: 0.333, 0.5, 0.667, 1.0)
hl.bind(mainMod .. " + W",         hl.dsp.layout("colresize +conf"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.layout("colresize -conf"))

-- Focus (no SHIFT)
hl.bind(mainMod .. " + left",  hl.dsp.layout("focus l"))
hl.bind(mainMod .. " + right", hl.dsp.layout("focus r"))
hl.bind(mainMod .. " + up",    hl.dsp.layout("focus u"))
hl.bind(mainMod .. " + down",  hl.dsp.layout("focus d"))

hl.bind(mainMod .. " + H", hl.dsp.layout("focus l"))
hl.bind(mainMod .. " + L", hl.dsp.layout("focus r"))
hl.bind(mainMod .. " + K", hl.dsp.layout("focus u"))
hl.bind(mainMod .. " + J", hl.dsp.layout("focus d"))

-- Move windows (with SHIFT)
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "d" }))

hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }))

-- Workspaces
-- SUPER + [0-9] switches, SUPER + SHIFT + [0-9] moves the window there
-- without following it (the old `movetoworkspacesilent`).
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Scroll workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Resize
hl.bind(mainMod .. " + comma",          hl.dsp.window.resize({ x = -10, y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + period",         hl.dsp.window.resize({ x = 10,  y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + comma",  hl.dsp.window.resize({ x = 0,   y = 10,  relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + period", hl.dsp.window.resize({ x = 0,   y = -10, relative = true }), { repeating = true })

-- Mouse move/resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- KAM -- keyboard replacement for the mouse. Starts its own daemon if none is
-- running, so this works from a cold boot. The portal alternative is
-- `global, kam:activate`; see ~/Projects/hypr-kam/docs/hotkey.md for why both
-- exist and why neither can be avoided.
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("/home/dh/.local/bin/kam trigger"))

-- Screenshots & Recording
hl.bind("CTRL + PRINT",       hl.dsp.exec_cmd('grim -g "$(slurp -d)" - | wl-copy'))
-- BMP, not PNG: Remmina passes image/png to Windows in a format Paint cannot paste; image/bmp works.
hl.bind("CTRL + SHIFT + PRINT", hl.dsp.exec_cmd('grim -g "$(slurp -d)" - | magick png:- BMP3:- | wl-copy --type image/bmp'))
hl.bind("PRINT",              hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh"))
hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd("~/.config/hypr/scripts/record.sh"))

-- Volume (use multimedia hotkeys from keyboard)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pamixer -i 5"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pamixer -d 5"), { repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("pamixer -t"))

-- Hyprsunset
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("hyprctl hyprsunset temperature +100"), { repeating = true })
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("hyprctl hyprsunset temperature -100"), { repeating = true })


-----------------
---- SCRIPTS ----
-----------------

-- Bluetooth devices
hl.bind(mainMod .. " + F2", hl.dsp.exec_cmd("~/.config/hypr/scripts/bose-qc-ultra-2-toggle.sh"))
-- QC Ultra 2 HP call helper (fixes HFP/SCO freeze in Remmina/Teams)
hl.bind("CTRL + F2",         hl.dsp.exec_cmd("~/.config/hypr/scripts/bt-headset-call.sh prep"))
hl.bind("CTRL + SHIFT + F2", hl.dsp.exec_cmd("~/.config/hypr/scripts/bt-headset-call.sh restore"))
-- NOTE: not CTRL + ALT + F2 -- that is the kernel VT-switch combo (jumps to tty2)
hl.bind(mainMod .. " + SHIFT + F2", hl.dsp.exec_cmd("~/.config/hypr/scripts/bt-headset-call.sh status"))
hl.bind(mainMod .. " + F3", hl.dsp.exec_cmd("~/.config/hypr/scripts/bose-soundlink-max-toggle.sh"))
hl.bind(mainMod .. " + F6", hl.dsp.exec_cmd("~/.config/hypr/scripts/dlclip.sh"))

-- Sunset / Sunrise
hl.bind(mainMod .. " + F9",         hl.dsp.exec_cmd("~/.config/hypr/scripts/sunrise.sh"))
hl.bind(mainMod .. " + SHIFT + F9", hl.dsp.exec_cmd("~/.config/hypr/scripts/sunset.sh"))

-- Alacritty (disabled -- alacritty replaced by kitty; scripts hard-depend on Alacritty class + OSC)
-- hl.bind(mainMod .. " + T",       hl.dsp.exec_cmd("~/.config/hypr/scripts/alacritty-randomize-theme.sh"))
-- hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("~/.config/hypr/scripts/alacritty-reset-theme.sh"))


-- hypr-tagger plugin
-- Converted to hypr-tagger.lua, but only partially usable: the .so needs a
-- rebuild against 0.56.1, and presets/labels/rules/hotkeys need the plugin to
-- register Lua functions. Details in the file.
-- require("hypr-tagger")

-- hypr-bond plugin
-- Converted to hypr-bond.lua, but inert: libhypr-bond.so isn't installed on
-- this machine. Details in the file.
-- require("hypr-bond")

-- DOIO KB16 macro pad binds (per machine, see /home/dh/Projects/common/projects/doio-kb16-via-layout)
pcall(require, "kb16-pad")

----------------------
---- WINDOW RULES ----
----------------------

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

-- Without this, XWayland drag icons take focus mid-drag and the drop is lost.
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})
