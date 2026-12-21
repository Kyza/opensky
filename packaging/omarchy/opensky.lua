-- Copy the lines you want into ~/.config/hypr/bindings.lua.
-- Change the chords if your keymap already uses them.
o.bind("SUPER + ALT + O", "Open Opensky", "opensky")
o.bind("SUPER + ALT + ESCAPE", "Stop Opensky", "opensky --stop")

hl.window_rule({
    name = "opensky-bar",
    match = { title = "^Opensky$" },
    float = true,
    pin = true,
    border_size = 0,
    -- The surfaces are translucent by design; the compositor's blur and
    -- shadow behind them only muddy them.
    no_blur = true,
    no_shadow = true,
    move = { "monitor_w * 0.5 - window_w * 0.5", 40 },
})
hl.window_rule({
    name = "opensky-annotations",
    match = { title = "^Opensky Overlay$" },
    float = true,
    no_focus = true,
    no_initial_focus = true,
    border_size = 0,
    no_blur = true,
    no_shadow = true,
    move = { 0, 0 },
    size = { "monitor_w", "monitor_h" },
})
