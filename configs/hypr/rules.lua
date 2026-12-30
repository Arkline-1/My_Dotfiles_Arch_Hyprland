-- Блюр для слоёв (Waybar и Rofi должны иметь полупрозрачный фон в своих стилях)
hl.layer_rule({ match = { namespace = "waybar" }, blur = true })
hl.layer_rule({ match = { namespace = "rofi" },   blur = true })

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name   = "nmtui-float",
    match  = { class = "^nmtui$" },
    float  = true,
    size   = { 700, 500 },
    center = true,
})
