-- Look and feel configuration

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 8,
        border_size = 2,
        extend_border_grab_area = 10,
        resize_on_border = true,
        col = {
            active_border = {
                colors = { SOL_BLUE, SOL_CYAN },
                angle = 45,
            },
            inactive_border = SOL_GREY,
        },
    },
    group = {
        col = {
            border_active = SOL_BLUE,
            border_inactive = SOL_GREY,
            border_locked_active = SOL_SURFACE,
            border_locked_inactive = SOL_GREY,
        },
        groupbar = {
            col = {
                active = SOL_CYAN,
                inactive = SOL_GREY,
                locked_active = SOL_SURFACE,
                locked_inactive = SOL_GREY,
            },
        },
    },
    decoration = {
        dim_special = 0.3,
        rounding = 10,
        active_opacity = 0.95,
        inactive_opacity = 0.85,
        fullscreen_opacity = 1,
        blur = {
            size = 5,
            passes = 4,
            special = true,
        },
    },
})
