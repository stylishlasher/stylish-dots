import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire

ShellRoot {
    id: root

    NotificationServer { id: notifServer }

    // Global escape closes any open panel
    Shortcut {
        sequences: ["Escape"]
        onActivated: Config.closePanels()
    }

    IpcHandler { target: "launcher"; function toggle() { Config.toggle("launcher") } function open() { Config.closePanels(); Config.launcherOpen = true } function close() { Config.launcherOpen = false } }
    IpcHandler { target: "settings"; function toggle() { Config.toggle("settings") } function open() { Config.closePanels(); Config.settingsOpen = true } function close() { Config.settingsOpen = false } }
    IpcHandler { target: "dashboard"; function toggle() { Config.toggle("dashboard") } function open() { Config.closePanels(); Config.dashboardOpen = true } function close() { Config.dashboardOpen = false } }
    IpcHandler { target: "notifications"; function toggle() { Config.toggle("notifications") } function open() { Config.closePanels(); Config.notificationsOpen = true } function close() { Config.notificationsOpen = false } }
    IpcHandler { target: "wallpaper"; function toggle() { Config.toggle("wallpaper") } function open() { Config.closePanels(); Config.wallpaperOpen = true } function close() { Config.wallpaperOpen = false } }
    IpcHandler { target: "powermenu"; function toggle() { Config.toggle("power") } function open() { Config.closePanels(); Config.powerOpen = true } function close() { Config.powerOpen = false } }
    IpcHandler { target: "theme"; function reload() { Style.reload() } }
    IpcHandler { target: "shell"; function reload() { Qt.quit() } }

    Variants {
        model: Quickshell.screens
        delegate: Component {
            Scope {
                required property var modelData

                Bar { screen: modelData; notifServer: notifServer }
                Launcher { screen: modelData }
                SettingsPanel { screen: modelData }
                Dashboard { screen: modelData }
                NotificationCenter { screen: modelData; notifServer: notifServer }
                Toast { screen: modelData; notifServer: notifServer }
                WallpaperPicker { screen: modelData }
                PowerMenu { screen: modelData }
                Osd { id: osd; screen: modelData }

                Connections {
                    target: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio : null
                    ignoreUnknownSignals: true
                    function onVolumeChanged() { osd.display("Volume", Pipewire.defaultAudioSink.audio.volume, "󰕾") }
                    function onMutedChanged() { osd.display("Volume", Pipewire.defaultAudioSink.audio.muted ? 0 : Pipewire.defaultAudioSink.audio.volume, Pipewire.defaultAudioSink.audio.muted ? "󰝟" : "󰕾") }
                }
            }
        }
    }
}
