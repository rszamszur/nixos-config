----------------
--  MONITORS  --
----------------

hl.monitor({
    output   = "eDP-1",
    mode     = "2880x1800@120.0",
    position = "3200x450",
    scale    = 2.0,
})

hl.monitor({
    output   = "DP-1",
    mode     = "5120x2160@120.0",
    position = "0x0",
    scale    = 1.6,
})

-- Fallback for any other monitor
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

--------------------------
--  LIBRARY: HYPRSPLIT  --
--------------------------

hs.config({
    num_workspaces       = 10,
    persistent_workspaces = true,
})

-------------------
--  MY PROGRAMS  --
-------------------

local terminal    = "alacritty"
local fileManager = "alacritty -T ranger -e ranger"
local menu        = "wofi --show drun"

-----------------
--  AUTOSTART  --
-----------------

-- Runs once at Hyprland startup
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar --style ~/.config/waybar/style.css")
    hl.exec_cmd("swaybg --image ~/.config/wallpapers/w1.png")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("mako")
end)

-----------------------------
--  ENVIRONMENT VARIABLES  --
-----------------------------

hl.env("XCURSOR_SIZE", 20)
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", 20)

---------------------
--  LOOK AND FEEL  --
---------------------

-- General
hl.config({
    general = {
        gaps_in          = 0,
        gaps_out         = 0,
        border_size      = 2,
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "master",
        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
    },
})

-- Decoration
hl.config({
    decoration = {
        rounding         = 5,
        active_opacity   = 1.0,      -- opacity of focused windows
        inactive_opacity = 1.0,      -- opacity of unfocused windows
        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },
        blur = {
            enabled   = true,
            size      = 3,
            passes    = 1,
            vibrancy  = 0.1696,
        },
    },
})

-- Animations
hl.config({
    animations = {
        enabled = true,
    },
})

hl.curve("easeOutQuint", {
    type   = "bezier",
    points = { { 0.23, 1 }, { 0.32, 1 } },
})

hl.curve("easeInOutCubic", {
    type   = "bezier",
    points = { { 0.65, 0.05 }, { 0.36, 1 } },
})

hl.curve("linear", {
    type   = "bezier",
    points = { { 0, 0 }, { 1, 1 } },
})

hl.curve("almostLinear", {
    type   = "bezier",
    points = { { 0.5, 0.5 }, { 0.75, 1.0 } },
})

hl.curve("quick", {
    type   = "bezier",
    points = { { 0.15, 0 }, { 0.1, 1 } },
})

hl.animation({ leaf = "global",          enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",          enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",         enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",       enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",      enabled = true, speed = 1.49, bezier = "linear",      style = "popin 87%" })
hl.animation({ leaf = "fadeIn",          enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",         enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",            enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",          enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",       enabled = true, speed = 4,     bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",      enabled = true, speed = 1.5,   bezier = "linear",      style = "fade" })
hl.animation({ leaf = "fadeLayersIn",   enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut",   enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",      enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",    enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut",   enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

-- Dwindle layout
hl.config({
    dwindle = {
        preserve_split = true,   -- you probably want this
    },
})

-- Master layout
hl.config({
    master = {
        new_status = "master",
    },
})

-- Misc
hl.config({
    misc = {
        force_default_wallpaper = 0,   -- 0 or 1 disables the anime mascot wallpaper
        disable_hyprland_logo   = true, -- disables the random hyprland logo background
    },
})

-------------
--  INPUT  --
-------------

hl.config({
    input = {
        kb_layout    = "pl",
        follow_mouse = 1,
        sensitivity  = 0,   -- -1.0 to 1.0; 0 means no modification
        touchpad = {
            natural_scroll = false,
        },
    },
})

-- Example per-device config
hl.device({
    name       = "epic-mouse-v1",
    sensitivity = -0.5,
})

-------------------
--  KEYBINDINGS  --
-------------------

local mainMod = "SUPER" -- Windows/Cmd key

-- Core binds
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("hyprshot -m region"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

---- MASTER LAYOUT ----

-- Switch layouts at runtime; hl.config() merges, so only
-- the general.layout key changes. No hyprctl needed.
hl.bind(mainMod .. " + SHIFT + L", function()
    hl.config({ general = { layout = "master" } })
end)

hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.layout("mfact +0.05"))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.layout("mfact -0.05"))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.layout("rollnext"))
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.layout("rollprev"))
hl.bind(mainMod .. " + SHIFT + S",     hl.dsp.layout("swapwithmaster"))

---- DWINDLE LAYOUT ----

hl.bind(mainMod .. " + CTRL_L + L", function()
    hl.config({ general = { layout = "dwindle" } })
end)

hl.bind(mainMod .. " + CTRL_L + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + CTRL_L + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + CTRL_L + K", hl.dsp.layout("swapsplit"))
hl.bind(mainMod .. " + CTRL_L + S", hl.dsp.layout("movetoroot active unstable"))

---- HYPRSPLIT WORKSPACE BINDS ----

-- Focus workspace <i> and move the focused window to it,
-- both scoped to the current monitor. Key 10 maps to 0.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hs.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hs.dsp.window.move({ workspace = i, follow = true }))
end

-- Recover windows stranded in invalid workspaces (e.g. after
-- unplugging a monitor)
hl.bind(mainMod .. " + g", hs.dsp.grab_rogue_windows())

-- Swap the active workspaces of the current monitor and the next one
hl.bind(mainMod .. " + d", hs.dsp.workspace.swap_monitors({ monitor1 = "current", monitor2 = "+1" }))

-- Scroll through existing workspaces on this monitor with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hs.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hs.dsp.focus({ workspace = "e-1" }))

---- SPECIAL WORKSPACE (SCRATCHPAD) ----

hl.bind(mainMod .. " + T", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.window.move({ workspace = "special:magic" }))

---- MOUSE ----

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

---- MEDIA KEYS ----

-- Brightness
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s 10%+"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"), { repeating = true, locked = true })

-- Volume (pipewire/wireplumber)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true, locked = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { repeating = true, locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { repeating = true, locked = true })

-- Media playback (requires playerctl)
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

------------------------------
--  WINDOWS AND WORKSPACES  --
------------------------------

hl.window_rule({
    name  = "suppress-maximize-events",
    match = {
        class = ".*",
    },
    suppress_event = "maximize",
})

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

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})
