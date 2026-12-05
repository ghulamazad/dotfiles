-- Monitors.
--
-- The rule with an empty output name is the fallback for any display that has
-- no rule of its own, so an unknown monitor is still used instead of ignored.
-- Check names with `hyprctl monitors`.

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- Laptop panel and an external monitor on its left.
hl.monitor({
    output   = "DP-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1,
})

hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "1920x0",
    scale    = 1,
})
