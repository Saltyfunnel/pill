local mod  = "SUPER"
local term = "kitty"
local ed   = "zeditor"
local br   = "firefox"
local fm   = "thunar"

-- core
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(term))
hl.bind(mod .. " + Escape", hl.dsp.exit())
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))

-- apps
hl.bind(mod .. " + F", hl.dsp.exec_cmd(fm))
hl.bind(mod .. " + W", hl.dsp.exec_cmd("qs ipc call WallpaperPicker toggle"))
hl.bind(mod .. " + D", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind(mod .. " + C", hl.dsp.exec_cmd(ed))
hl.bind(mod .. " + A", hl.dsp.exec_cmd("python3 ~/.config/scripts/chat.py"))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(br))
hl.bind(mod .. " + I", hl.dsp.exec_cmd(term .. " -e btop"))
hl.bind(mod .. " + S", hl.dsp.exec_cmd("spotify-launcher"))
hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mod .. " + V", hl.dsp.exec_cmd("qs ipc call island clipboard"))
hl.bind(mod .. " + N", hl.dsp.exec_cmd("qs ipc call notifs dnd"))
hl.bind(mod .. " + R", hl.dsp.exec_cmd("qs ipc call recorder toggle"))

-- screenshots (saved to ~/Pictures/Screenshots and copied to the clipboard)
local shot = "~/.config/quickshell/scripts/screenshot.sh"
hl.bind("Print", hl.dsp.exec_cmd(shot .. " area"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(shot .. " screen"))
hl.bind("ALT + Print", hl.dsp.exec_cmd(shot .. " window"))

-- trash
hl.bind(mod .. " + ALT + E", hl.dsp.exec_cmd(
    "sh -c \"trash-empty -f; notify-send -i user-trash-full 'Trash Service' 'Wastebasket has been cleared across all drives.'\""
))

-- media
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("sh -c 'wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+; qs ipc call laptop volume sink'"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("sh -c 'wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-; qs ipc call laptop volume sink'"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("sh -c 'wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle; qs ipc call laptop volume sink'"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("sh -c 'wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle; qs ipc call laptop volume mic'"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("qs ipc call laptop brightness up"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("qs ipc call laptop brightness down"), { repeating = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))

-- focus
hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))

-- workspaces
for i = 1, 5 do
    hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- scroll workspaces
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- move/resize with mouse
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
