-- visual configuration
-- Charcoal + muted sage

hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 0,

        border_size = 1,

        col = {
            active_border = {
                colors = {
                    "rgba(6FB394FF)",
                    "rgba(6FB394FF)",
                },
                angle = 45,
            },

            inactive_border = "rgba(25332DFF)",
        },

        resize_on_border = true,
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding = 0,

        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = false,
        },

        -- Shell surfaces are solid, so blur is off (saves GPU).
        blur = {
            enabled = false,
        },
    },

    dwindle = {
        preserve_split = true,
        force_split    = 2,   -- always open the new window on the right / bottom
    },

    -- A plain tiling window manager: windows appear and move instantly.
    animations = {
        enabled = false,
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
})
