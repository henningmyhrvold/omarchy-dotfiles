-- Blur strength. Applied at the end of ~/.config/hypr/hyprland.lua, after
-- Omarchy's toggles: the Glassy bar toggle runs default/hypr/glass.lua, which
-- sets blur to size 4 / 2 passes and would override anything in looknfeel.lua.
-- Glass's other settings (brightness, vibrancy, noise) are kept.
hl.config({
  decoration = {
    blur = { enabled = true, size = 6, passes = 2, new_optimizations = true, ignore_opacity = true },
  },
})
