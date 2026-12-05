-- Started once, when Hyprland starts. Quickshell is not started here: it runs
-- as a systemd user service (modules/desktop/quickshell.nix).

hl.on("hyprland.start", function()
    -- Default screen brightness: 16 percent. Change it later with the
    -- brightness keys or `brightnessctl set 30%`.
    hl.exec_cmd("brightnessctl --quiet set 16%")
end)
