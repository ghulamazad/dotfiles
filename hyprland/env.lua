-- Environment variables for programs started from Hyprland.

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Native Wayland for Qt applications, with X11 as the fallback.
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

-- Chromium-based browsers (Brave) use Wayland instead of XWayland.
hl.env("NIXOS_OZONE_WL", "1")
