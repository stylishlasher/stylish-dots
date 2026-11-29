-- DarkShadowShell + Hyprland Lua preset for stylish-dots.
-- Generic by default: monitor is auto/highrr; set your monitor/output manually if needed.
-- Re-apply monitor max refresh with: stylish-dots monitor setup script/action.

pcall(require, "rice-guard")

------------------
---- MONITORS ----
------------------
hl.monitor({
    output   = "",
    mode     = "highrr",
    position = "auto",
    scale    = 1,
})

---------------------
---- MY PROGRAMS ----
---------------------
local terminal    = "$HOME/.local/bin/rice-term"
local fileManager = "$HOME/.local/bin/rice-files"
local browser     = os.getenv("BROWSER") or "firefox"
local menu        = "$HOME/.local/bin/rice-launch"

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("$HOME/.local/bin/rice-desktop start")
    hl.exec_cmd("$HOME/.local/bin/rice-walls awww")
    hl.exec_cmd("$HOME/.local/bin/rice-notifyd")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("$HOME/.local/bin/border-sync")
    hl.exec_cmd("$HOME/.local/bin/ws-watch")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
pcall(function()
    local d = os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"
    if d == "" then d = "/usr/local/share:/usr/share" end
    local h = os.getenv("HOME") or ""
    for _, p in ipairs({ h .. "/.local/share/flatpak/exports/share", "/var/lib/flatpak/exports/share" }) do
        if not string.find(":" .. d .. ":", ":" .. p .. ":", 1, true) then d = d .. ":" .. p end
    end
    hl.env("XDG_DATA_DIRS", d)
end)

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        gaps_in = 7,
        gaps_out = 5,
        border_size = 0,
        col = {
            active_border = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)"}, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 9,
        rounding_power = 2,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = true, range = 12, render_power = 4, color = 0xee1a1a1a },
        blur = { enabled = true, size = 12, passes = 2, vibrancy = 0.1696 },
    },
    animations = { enabled = true },
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = true, tap_to_click = true },
    },
    dwindle = { preserve_split = true },
    master = { new_status = "master" },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true },
})

hl.curve("smooth", { type = "bezier", points = { { 0.22, 1 }, { 0.1, 1.1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0.85 }, { 0.25, 1.0 } } })
hl.curve("linearish", { type = "bezier", points = { { 0.3, 0.0 }, { 0.7, 1.0 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "smooth", style = "popin 95%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "quick", style = "popin 90%" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "smooth", style = "slidefade 20%" })

-- Minimal keybinds; DarkShadowShell full rice keybinds can be layered from config/hypr/rice-*.lua
local SUPER = "SUPER"
hl.bind(SUPER .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(SUPER .. " + Q",      hl.dsp.window.close())
hl.bind(SUPER .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(SUPER .. " + R",      hl.dsp.exec_cmd(menu))
hl.bind("ALT + Space",        hl.dsp.exec_cmd(menu))
hl.bind(SUPER .. " + U",      hl.dsp.exec_cmd("$HOME/.local/bin/rice-settings"))
hl.bind(SUPER .. " + L",      hl.dsp.exec_cmd("$HOME/.local/bin/rice-lock now"))
hl.bind(SUPER .. " + F",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(SUPER .. " + P",      hl.dsp.window.pseudo())
hl.bind(SUPER .. " + J",      hl.dsp.layout("togglesplit"))
hl.bind(SUPER .. " + left",   hl.dsp.focus({ direction = "l" }))
hl.bind(SUPER .. " + right",  hl.dsp.focus({ direction = "r" }))
hl.bind(SUPER .. " + up",     hl.dsp.focus({ direction = "u" }))
hl.bind(SUPER .. " + down",   hl.dsp.focus({ direction = "d" }))
hl.bind(SUPER .. " + SHIFT + left",  hl.dsp.window.move({ direction = "l" }))
hl.bind(SUPER .. " + SHIFT + right", hl.dsp.window.move({ direction = "r" }))
hl.bind(SUPER .. " + SHIFT + up",    hl.dsp.window.move({ direction = "u" }))
hl.bind(SUPER .. " + SHIFT + down",  hl.dsp.window.move({ direction = "d" }))
hl.bind(SUPER .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(SUPER .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(SUPER .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(SUPER .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind("PRINT",              hl.dsp.exec_cmd("$HOME/.local/bin/rice-shot region"))
for i = 1, 10 do
    local key = i % 10
    hl.bind(SUPER .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(SUPER .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })

-- DarkShadowShell modules / keybind layers
for _, m in ipairs({ "hyprland-gui", "rice-settings", "rice-dock", "rice-notify", "rice-rofi" }) do
    pcall(require, m)
end
pcall(require, "rice-keys")
pcall(require, "rice-infinite")
pcall(require, "rice-dashboard")
pcall(require, "rice-gaming")
pcall(require, "rice-keymap")
pcall(require, "rice-rules")
pcall(require, "user")
