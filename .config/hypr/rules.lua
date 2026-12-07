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

