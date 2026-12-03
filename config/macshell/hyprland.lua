-- MacShell + Hyprland Lua preset for stylish-dots.
-- Generic by default: monitor is auto/highrr; set your monitor/output manually if needed.
-- Re-apply monitor max refresh with: stylish-dots -> Software/Extras monitor action or set hl.monitor below.

pcall(require, "macshell")

------------------
---- MONITORS ----
------------------
-- Generic: pick max refresh automatically. Replace output "" with your monitor name for a fixed setup.
hl.monitor({
    output   = "",
    mode     = "highrr",
    position = "auto",
    scale    = 1,
})

---------------------
---- MY PROGRAMS ----
---------------------
local terminal    = os.getenv("TERMINAL") or "kitty"
local fileManager = os.getenv("FILE_MANAGER") or "thunar"
local browser     = os.getenv("BROWSER") or "firefox"
local menu        = "qs -c MacShell ipc call spotlight toggle"

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd([[sh -c 'w=$(find ~/Pictures ~/Wallpapers -maxdepth 3 -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" -o -iname "*.webp" \) 2>/dev/null | head -1); [ -n "$w" ] && awww img --transition-type none "$w"']])
    hl.exec_cmd("sh ~/.config/quickshell/MacLock/enable-sleep-lock.sh")
    hl.exec_cmd("sh ~/.local/bin/macshell-start")
    hl.exec_cmd("$HOME/.local/bin/border-sync")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = { colors = {"rgba(cba6f7ee)", "rgba(89b4faee)"}, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 14,
        rounding_power = 2,
        active_opacity = 1.0,
        inactive_opacity = 0.97,
        shadow = { enabled = true, range = 20, render_power = 3, color = 0xee1a1a1a },
        blur = { enabled = true, size = 8, passes = 2, vibrancy = 0.1696 },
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

-- Blur the bar's background layer and Spotlight (see MacBar.qml layerrule notes).
hl.layer_rule({ name = "macbarbg", match = { namespace = "macbarbg" }, blur = true, ignore_alpha = 0.05, no_anim = true })
hl.layer_rule({ name = "macspot",  match = { namespace = "macspot" },  blur = true, ignore_alpha = 0.05, no_anim = true })

hl.curve("easeOutQuint", { type = "bezier", points = { {0.23,1}, {0.32,1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65,0.05}, {0.36,1} } })
hl.curve("quick", { type = "bezier", points = { {0.15,0}, {0.1,1} } })
hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "quick", style = "popin 87%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "easeOutQuint", style = "slide" })

---------------------
---- KEYBINDS    ----
---------------------
local SUPER = "SUPER"
hl.bind(SUPER .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(SUPER .. " + Q",      hl.dsp.window.close())
hl.bind(SUPER .. " + M",      hl.dsp.exit())
hl.bind(SUPER .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(SUPER .. " + F",      hl.dsp.exec_cmd(browser))
hl.bind(SUPER .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(SUPER .. " + P",      hl.dsp.window.pseudo())
hl.bind(SUPER .. " + J",      hl.dsp.layout("togglesplit"))
hl.bind(SUPER .. " + left",   hl.dsp.focus({ direction = "l" }))
hl.bind(SUPER .. " + right",  hl.dsp.focus({ direction = "r" }))
hl.bind(SUPER .. " + up",     hl.dsp.focus({ direction = "u" }))
hl.bind(SUPER .. " + down",   hl.dsp.focus({ direction = "d" }))

-- MacShell IPC
local qs = "qs -c MacShell ipc call "
hl.bind("SUPER + Z",          hl.dsp.exec_cmd(qs .. "settings toggle"))
hl.bind("SUPER + V",          hl.dsp.exec_cmd(qs .. "spotlight clipboard"))
hl.bind("SUPER + period",     hl.dsp.exec_cmd(qs .. "spotlight emoji"))
hl.bind("SUPER + Space",      hl.dsp.exec_cmd(qs .. "spotlight toggle"))
hl.bind("ALT + TAB",          hl.dsp.exec_cmd(qs .. "switcher next"))
hl.bind("CTRL + ALT + W",     hl.dsp.exec_cmd(qs .. "wallpapers toggle"))
hl.bind("PRINT",              hl.dsp.exec_cmd(qs .. "screenshot region"))
hl.bind("SUPER + L",          hl.dsp.exec_cmd("sh ~/.config/quickshell/MacLock/lock-via-ipc.sh"))

for i = 1, 10 do
    local key = i % 10
    hl.bind(SUPER .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(SUPER .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(SUPER .. " + mouse:272", hl.dsp.window.drag())
hl.bind(SUPER .. " + mouse:273", hl.dsp.window.resize())

local function hw(action, fallback)
    return "sh -c '" .. qs .. "hardware " .. action .. " >/dev/null 2>&1 || " .. fallback .. "'"
end
local hwkeys = {
    { "XF86AudioRaiseVolume",  hw("volumeUp", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), true },
    { "XF86AudioLowerVolume",  hw("volumeDown", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), true },
    { "XF86AudioMute",         hw("mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), false },
    { "XF86AudioMicMute",      hw("micMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), false },
    { "XF86MonBrightnessUp",   hw("brightnessUp", "brightnessctl -q set 5%+"), true },
    { "XF86MonBrightnessDown", hw("brightnessDown", "brightnessctl -q -n1 set 5%-"), true },
    { "XF86AudioPlay",         "playerctl play-pause", false },
    { "XF86AudioNext",         "playerctl next", false },
    { "XF86AudioPrev",         "playerctl previous", false },
}
for _, k in ipairs(hwkeys) do
    pcall(hl.unbind, k[1])
    hl.bind(k[1], hl.dsp.exec_cmd(k[2]), { locked = true, repeating = k[3] })
end

hl.window_rule({
    name = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})
