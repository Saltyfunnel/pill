-- GPU environment (gpu-env.lua is written by install.sh)
local gpu_env = dofile(os.getenv("HOME") .. "/.config/hypr/gpu-env.lua")
for k, v in pairs(gpu_env) do
    hl.env(k, v)
end

-- Monitor
hl.monitor({
    output   = "",         -- Matches any screen (laptop panel eDP-1, DP-1, HDMI, etc.)
    mode     = "highres",  -- Automatically uses the highest resolution available
    position = "auto",
    scale    = "1",        -- Strict 1:1 scale (prevents desktop scaling/zooming)
})

-- Input
hl.config({
    input = {
        kb_layout    = "gb",
        follow_mouse = 1,
        sensitivity  = 0,
        touchpad     = {
            natural_scroll = false,
        },
    }
})
