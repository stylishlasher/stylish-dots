-- StylishShell beta - Hyprland Lua preset
-- Generic monitor: auto/highrr. Adjust output/scale for your setup.

pcall(require, "stylishshell-local")

hl.monitor({ output = "", mode = "highrr", position = "auto", scale = 1 })

local terminal = os.getenv("TERMINAL") or "kitty"
local browser  = os.getenv("BROWSER") or "firefox"
local files    = os.getenv("FILE_MANAGER") or "nautilus"
local qs = "qs -c StylishShell ipc call "

hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("qs -c StylishShell")
    hl.exec_cmd("$HOME/.local/bin/stylishshell-wallpaper restore")
end)

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 14,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(7aa2f7ee)", "rgba(bb9af7ee)", "rgba(7dcfffee)"}, angle = 45 },
            inactive_border = "rgba(414868aa)",
        },
        layout = "dwindle",
        resize_on_border = true,
    },
    decoration = {
        rounding = 18,
        active_opacity = 1.0,
        inactive_opacity = 0.96,
        shadow = { enabled = true, range = 24, render_power = 3, color = 0x66000000 },
        blur = {
            enabled = true,
            size = 10,
            passes = 3,
            vibrancy = 0.2,
            new_optimizations = true,
            ignore_opacity = true,
        },
    },
    animations = { enabled = true },
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1,
        touchpad = { natural_scroll = true, tap_to_click = true },
    },
    misc = {
        disable_hyprland_logo = true,
        force_default_wallpaper = 0,
        animate_manual_resizes = true,
        focus_on_activate = true,
    },
})

hl.curve("stylish", { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("stylishOut", { type = "bezier", points = { {0.7, 0}, {0.84, 0} } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "stylish", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "stylishOut", style = "popin 90%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "stylish" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "stylish", style = "slidefade 20%" })
hl.animation({ leaf = "layers", enabled = true, speed = 3, bezier = "stylish", style = "slide" })

local SUPER = "SUPER"
hl.bind(SUPER .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(SUPER .. " + Q", hl.dsp.window.close())
hl.bind(SUPER .. " + E", hl.dsp.exec_cmd(files))
hl.bind(SUPER .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(SUPER .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(SUPER .. " + G", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(SUPER .. " + Space", hl.dsp.exec_cmd(qs .. "launcher toggle"))
hl.bind(SUPER .. " + N", hl.dsp.exec_cmd(qs .. "notifications toggle"))
hl.bind(SUPER .. " + S", hl.dsp.exec_cmd(qs .. "settings toggle"))
hl.bind(SUPER .. " + W", hl.dsp.exec_cmd(qs .. "wallpaper toggle"))
hl.bind(SUPER .. " + Escape", hl.dsp.exec_cmd(qs .. "powermenu toggle"))
hl.bind("ALT + TAB", hl.dsp.exec_cmd(qs .. "launcher toggle"))
hl.bind("PRINT", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))

for i = 1, 10 do
    local key = i % 10
    hl.bind(SUPER .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(SUPER .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(SUPER .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(SUPER .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.layer_rule({ name = "stylish-blur", match = { namespace = "stylish-.*" }, blur = true, ignore_alpha = 0.1 })
hl.window_rule({ name = "float-settings", match = { class = "org.quickshell" }, float = false })
