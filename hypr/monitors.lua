-- Monitors. See https://wiki.hypr.land/configuring/core/monitors/
--
-- hl.monitor({
--     output = "DP-1",
--     mode = "preferred",
--     position = "auto",
--     scale = 1,
-- })

-- hl.monitor({
--     output   = "DP-1",
--     mode     = "1920x1080@60",
--     position = "0x0",
--     scale    = 1,
-- })

-- hl.monitor({
--     output   = "eDP-1",
--     mode     = "1920x1080@60",
--     position = "1920x0",
--     scale    = 1,
-- })

-- -- GTK applications: 1x scaling for 1080p
-- hl.env("GDK_SCALE", "1")


-- Hardware-safe display configuration. Hyprland detects connected displays.
-- Set explicit output/mode/scale rules only after checking: hyprctl monitors all
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Settings made in the bar's Display panel (written by bin/display.sh).
-- Not tracked in git; a missing file is fine.
pcall(require, "monitor-local")
