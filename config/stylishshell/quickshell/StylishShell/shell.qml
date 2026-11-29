import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire

ShellRoot {
    id: root

    NotificationServer { id: notifServer }
    Lock { id: lockScreen }

    // Global escape closes any open panel
    Shortcut {
        sequences: ["Escape"]
        onActivated: Config.closePanels()
    }

    IpcHandler { target: "launcher"; function toggle() { Config.launcherMode = "apps"; Config.toggle("launcher") } function open() { Config.closePanels(); Config.launcherOpen = true } function close() { Config.launcherOpen = false } function mode(m: string) { Config.launcherMode = m } }
    IpcHandler { target: "settings"; function toggle() { Config.toggle("settings") } function open() { Config.closePanels(); Config.settingsOpen = true } function close() { Config.settingsOpen = false } }
    IpcHandler { target: "dashboard"; function toggle() { Config.toggle("dashboard") } function open() { Config.closePanels(); Config.dashboardOpen = true } function close() { Config.dashboardOpen = false } }
    IpcHandler { target: "sidebar"; function toggle() { Config.toggle("sidebar") } function open() { Config.closePanels(); Config.sidebarOpen = true } function close() { Config.sidebarOpen = false } }
    IpcHandler { target: "cheatsheet"; function toggle() { Config.toggle("cheatsheet") } function open() { Config.closePanels(); Config.cheatsheetOpen = true } function close() { Config.cheatsheetOpen = false } }
    IpcHandler { target: "gamepanel"; function toggle() { Config.toggle("game") } function open() { Config.closePanels(); Config.gameOpen = true } function close() { Config.gameOpen = false } }
    IpcHandler { target: "widgets"; function toggle() { Config.toggle("widgets") } function open() { Config.closePanels(); Config.widgetsOpen = true } function close() { Config.widgetsOpen = false } }
    IpcHandler { target: "notifications"; function toggle() { Config.toggle("notifications") } function open() { Config.closePanels(); Config.notificationsOpen = true } function close() { Config.notificationsOpen = false } }
    IpcHandler { target: "wallpaper"; function toggle() { Config.toggle("wallpaper") } function open() { Config.closePanels(); Config.wallpaperOpen = true } function close() { Config.wallpaperOpen = false } }
    IpcHandler { target: "powermenu"; function toggle() { Config.toggle("power") } function open() { Config.closePanels(); Config.powerOpen = true } function close() { Config.powerOpen = false } }
    IpcHandler { target: "dock"; function toggle() { Config.set("dock.enabled", !Config.get("dock.enabled", true)) } }
    IpcHandler { target: "theme"; function reload() { Style.reload() } }
    IpcHandler { target: "lock"; function lock() { lockScreen.lockNow() } }
    IpcHandler { target: "shell"; function reload() { Qt.quit() } }

    Variants {
        model: Quickshell.screens
        delegate: Component {
            Scope {
                required property var modelData

                Loader { active: Config.get("modules.bar", true); sourceComponent: Component { Bar { screen: modelData; notifServer: notifServer } } }
                Loader { active: Config.get("modules.launcher", true); sourceComponent: Component { Launcher { screen: modelData } } }
                Loader { active: true; sourceComponent: Component { SettingsPanel { screen: modelData } } }
                Loader { active: Config.get("modules.dashboard", true); sourceComponent: Component { Dashboard { screen: modelData } } }
                Loader { active: Config.get("modules.sidebar", true); sourceComponent: Component { Sidebar { screen: modelData; notifServer: notifServer } } }
                Loader { active: Config.get("modules.notifications", true); sourceComponent: Component { NotificationCenter { screen: modelData; notifServer: notifServer } } }
                Loader { active: Config.get("modules.notifications", true); sourceComponent: Component { Toast { screen: modelData; notifServer: notifServer } } }
                Loader { active: true; sourceComponent: Component { WallpaperPicker { screen: modelData } } }
                Loader { active: true; sourceComponent: Component { PowerMenu { screen: modelData } } }
                Loader { active: true; sourceComponent: Component { Cheatsheet { screen: modelData } } }
                Loader { active: true; sourceComponent: Component { GamePanel { screen: modelData } } }
                Loader { active: true; sourceComponent: Component { WidgetsPanel { screen: modelData } } }
                Loader { active: Config.get("dock.enabled", true); sourceComponent: Component { Dock { screen: modelData } } }
                Loader { id: osdLoader; active: Config.get("modules.osd", true); sourceComponent: Component { Osd { screen: modelData } } }

                Connections {
                    target: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio : null
                    ignoreUnknownSignals: true
                    function onVolumeChanged() { if (osdLoader.item) osdLoader.item.display("Volume", Pipewire.defaultAudioSink.audio.volume, "󰕾") }
                    function onMutedChanged() { if (osdLoader.item) osdLoader.item.display("Volume", Pipewire.defaultAudioSink.audio.muted ? 0 : Pipewire.defaultAudioSink.audio.volume, Pipewire.defaultAudioSink.audio.muted ? "󰝟" : "󰕾") }
                }
            }
        }
    }
}
