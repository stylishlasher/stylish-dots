-- StylishShell - Hyprland Lua preset
-- Generic monitor: auto/highrr. Adjust output/scale for your setup.

pcall(require, "stylishshell-local")
pcall(function() dofile(os.getenv("HOME") .. "/.config/hypr/stylishshell-colors.lua") end)

hl.monitor({ output = "", mode = "highrr", position = "auto", scale = 1 })

local terminal = os.getenv("TERMINAL") or "kitty"
local browser  = os.getenv("BROWSER") or "firefox"
local files    = os.getenv("FILE_MANAGER") or "nautilus"
local qs = "qs -c StylishShell ipc call "

hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("qs -c StylishShell")
    hl.exec_cmd("$HOME/.local/bin/stylishshell-wallpaper restore")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
end)

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 12,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(89b4faee)", "rgba(cba6f7ee)", "rgba(74c7ecee)"}, angle = 45 },
            inactive_border = "rgba(45475aaa)",
        },
        layout = "dwindle",
        resize_on_border = true,
        allow_tearing = false,
    },
    decoration = {
        rounding = 20,
        active_opacity = 1.0,
        inactive_opacity = 0.97,
        shadow = { enabled = true, range = 28, render_power = 3, color = 0x66000000, offset = "0 8" },
        blur = {
            enabled = true,
            size = 12,
            passes = 3,
            noise = 0.02,
            contrast = 0.9,
            brightness = 0.85,
            vibrancy = 0.25,
            vibrancy_darkness = 0.2,
            new_optimizations = true,
            ignore_opacity = true,
            popups = true,
        },
    },
    animations = { enabled = true },
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1,
        touchpad = { natural_scroll = true, tap_to_click = true, drag_lock = true },
        sensitivity = 0,
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        animate_manual_resizes = true,
        animate_mouse_windowdragging = true,
        focus_on_activate = true,
        vfr = true,
    },
    dwindle = { pseudotile = true, preserve_split = true, smart_split = false },
    master = { new_status = "master" },
})

hl.curve("stylish", { type = "bezier", points = { {0.2, 0.9}, {0.2, 1.0} } })
hl.curve("stylishOut", { type = "bezier", points = { {0.4, 0}, {1, 1} } })
hl.curve("overshot", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.1} } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "stylishOut", style = "popin 92%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "stylish" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "stylish" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "stylish", style = "slidefade 20%" })
hl.animation({ leaf = "layers", enabled = true, speed = 3, bezier = "stylish", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "stylish" })
hl.animation({ leaf = "borderangle", enabled = false })

local SUPER = "SUPER"
hl.bind(SUPER .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(SUPER .. " + Q", hl.dsp.window.close())
hl.bind(SUPER .. " + E", hl.dsp.exec_cmd(files))
hl.bind(SUPER .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(SUPER .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(SUPER .. " + G", hl.dsp.exec_cmd(qs .. "widgets toggle"))
hl.bind(SUPER .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(SUPER .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(SUPER .. " + P", hl.dsp.window.pin())
hl.bind(SUPER .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(SUPER .. " + Space", hl.dsp.exec_cmd(qs .. "launcher open; " .. "qs -c StylishShell ipc call launcher mode apps"))
hl.bind(SUPER .. " + V", hl.dsp.exec_cmd(qs .. "launcher open; " .. "qs -c StylishShell ipc call launcher mode clipboard"))
hl.bind(SUPER .. " + period", hl.dsp.exec_cmd(qs .. "launcher open; " .. "qs -c StylishShell ipc call launcher mode emoji"))
hl.bind(SUPER .. " + D", hl.dsp.exec_cmd(qs .. "dashboard toggle"))
hl.bind(SUPER .. " + N", hl.dsp.exec_cmd(qs .. "notifications toggle"))
hl.bind(SUPER .. " + S", hl.dsp.exec_cmd(qs .. "settings toggle"))
hl.bind(SUPER .. " + W", hl.dsp.exec_cmd(qs .. "wallpaper toggle"))
hl.bind(SUPER .. " + slash", hl.dsp.exec_cmd("qs -c StylishShell ipc call cheatsheet toggle"))
hl.bind(SUPER .. " + SHIFT + G", hl.dsp.exec_cmd("qs -c StylishShell ipc call gamepanel toggle"))
hl.bind(SUPER .. " + A", hl.dsp.exec_cmd(qs .. "sidebar toggle"))
hl.bind(SUPER .. " + Escape", hl.dsp.exec_cmd(qs .. "powermenu toggle"))
hl.bind(SUPER .. " + L", hl.dsp.exec_cmd(qs .. "lock lock"))
hl.bind(SUPER .. " + SHIFT + W", hl.dsp.exec_cmd("$HOME/.local/bin/stylishshell-wallpaper random"))
hl.bind("ALT + Tab", hl.dsp.exec_cmd(qs .. "launcher toggle"))
hl.bind("PRINT", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy && notify-send Screenshot \"Region copied\""))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("grim - | wl-copy && notify-send Screenshot \"Screen copied\""))

for i = 1, 10 do
    local key = i % 10
    hl.bind(SUPER .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(SUPER .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(SUPER .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(SUPER .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bindl(", XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bindel(", XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"))
hl.bindel(", XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
hl.bindel(", XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +5%"))
hl.bindel(", XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"))
hl.bindl(", XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bindl(", XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bindl(", XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))

hl.layer_rule({ name = "stylish-blur", match = { namespace = "stylish-.*" }, blur = true, ignore_alpha = 0.1 })
hl.layer_rule({ name = "stylish-bar-blur", match = { namespace = "stylish-bar" }, blur = true, ignore_alpha = 0.1 })
hl.layer_rule({ name = "stylish-dock-blur", match = { namespace = "stylish-dock" }, blur = true, ignore_alpha = 0.1 })
hl.window_rule({ name = "pip", match = { title = "Picture-in-Picture" }, float = true, pin = true, size = "480 270", move = "100%-500 100%-300" })
