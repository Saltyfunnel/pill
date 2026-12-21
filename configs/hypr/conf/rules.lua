-- Window rules
hl.window_rule({ match = { class = "pavucontrol" }, float = true })
hl.window_rule({ match = { class = "blueman-manager" }, float = true })
hl.window_rule({ match = { title = "WallpaperPicker" }, float = true })
hl.window_rule({ match = { title = "WallpaperPicker" }, center = true })

-- Browser and application opacities
hl.window_rule({ match = { class = "firefox" }, opacity = "0.90 0.90 1.0 override" })
hl.window_rule({ match = { class = "dev.zed.Zed" }, opacity = "0.90" })
hl.window_rule({ match = { class = "kitty" }, opacity = "0.80" })
hl.window_rule({ match = { class = "^[tT]hunar$" }, opacity = "0.80 0.80" })
hl.window_rule({ match = { class = "Spotify" }, opacity = "0.80 0.80" })
hl.window_rule({ match = { class = "kitty" }, suppress_event = "maximize" })

hl.window_rule({ match = { class = "updates" }, float = true })
hl.window_rule({ match = { class = "updates" }, center = true })
hl.window_rule({ match = { class = "updates" }, size = "900 500" })
hl.window_rule({ match = { class = "updates" }, opacity = "0.80" })
hl.window_rule({ match = { class = "updates" }, suppress_event = "maximize" })

-- Layer rules (blur behind the see-through island)
for _, ns in ipairs({ "^quickshell$", "^island$" }) do
    hl.layer_rule({
        match = { namespace = ns },
        blur = true,
        blur_popups = true,
        ignore_alpha = 0.3,
    })
end

-- Workspaces (1-5 always exist, matching the five dots in the bar)
for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end
