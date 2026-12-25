-- Window rules.

-- XWayland compatibility: empty-class, empty-title floating XWayland windows
-- must not steal focus.
hl.window_rule({
    name = "xwayland-empty-window-focus-fix",

    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },

    no_focus = true,
})

-- Small floating terminal windows started by the keybindings.
hl.window_rule({
    name = "floating-popups",
    match = { class = "^com\\.thesystemsdev\\.(todo|btop)$" },
    float = true,
    size = "1200 800",
    center = true,
})

-- mpv opens as a floating window.
hl.window_rule({
    name = "mpv-float",
    match = { class = "^mpv$" },
    float = true,
    size = "1200 800",
    center = true,
})
