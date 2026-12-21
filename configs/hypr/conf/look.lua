-- Wallpaper colours (matugen writes ~/.config/hypr/colors.lua)
local ok, theme = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/colors.lua")
if not ok or type(theme) ~= "table" then theme = {} end

local border_a   = theme.primary         or "rgba(33ccffee)"
local border_b   = theme.tertiary        or "rgba(00ff99ee)"
local border_off = theme.outline_variant or "rgba(595959aa)"

-- Look and feel
hl.config({
    general = {
        gaps_in          = 4,
        gaps_out         = 8,
        border_size      = 2,
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
        col              = {
            active_border   = { colors = { border_a, border_b }, angle = 45 },
            inactive_border = border_off,
        },
    },

    decoration = {
        rounding         = 12,
        active_opacity   = 1.0,
        inactive_opacity = 0.95,
        shadow = {
            enabled = true,
            range = 8,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },
        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            vibrancy = 0,
        },
    },

    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        vrr                      = 0,
    },

    cursor = {
        no_hardware_cursors = false,
    },

    animations = {
        enabled = true,
    },
})

-- Animations (jazzed up)
hl.curve("smoothOut", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("bounce", { type = "bezier", points = { { 0.175, 0.885 }, { 0.32, 1.275 } } })
hl.curve("liner", { type = "bezier", points = { { 1, 1 }, { 1, 1 } } })

hl.animation({ leaf = "windows",    enabled = true, speed = 3, bezier = "bounce",    style = "popin" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 3, bezier = "quick",     style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "smoothOut", style = "popin 80%" })
hl.animation({ leaf = "windowsMove",enabled = true, speed = 3, bezier = "quick",     style = "slide" })
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "quick" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "smoothOut", style = "slide" })
