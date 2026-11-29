import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications

ShellRoot {
    id: root

    function toggle(name) {
        if (name === "launcher") Config.launcherOpen = !Config.launcherOpen
        else if (name === "settings") Config.settingsOpen = !Config.settingsOpen
        else if (name === "notifications") Config.notificationsOpen = !Config.notificationsOpen
        else if (name === "wallpaper") Config.wallpaperOpen = !Config.wallpaperOpen
        else if (name === "powermenu") Config.powerOpen = !Config.powerOpen
        if (Config.launcherOpen || Config.settingsOpen || Config.wallpaperOpen || Config.powerOpen) Config.notificationsOpen = false
    }

    NotificationServer { id: notifServer }

    IpcHandler { target: "launcher"; function toggle() { root.toggle("launcher") } function open() { Config.launcherOpen = true } function close() { Config.launcherOpen = false } }
    IpcHandler { target: "settings"; function toggle() { root.toggle("settings") } function open() { Config.settingsOpen = true } function close() { Config.settingsOpen = false } }
    IpcHandler { target: "notifications"; function toggle() { root.toggle("notifications") } }
    IpcHandler { target: "wallpaper"; function toggle() { root.toggle("wallpaper") } }
    IpcHandler { target: "powermenu"; function toggle() { root.toggle("powermenu") } }
    IpcHandler { target: "theme"; function reload() { themeReload.running = true } }
    IpcHandler { target: "shell"; function reload() { Qt.quit() } }
    Process {
        id: themeReload
        command: ["sh", "-c", "cat ~/.config/stylishshell/colors.json 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                var t = text.trim(); if (!t) return
                try { Style.apply(JSON.parse(t)) } catch (e) {}
            }
        }
    }

    Variants {
        model: Quickshell.screens
        delegate: Component {
            Scope {
                required property var modelData
                property var screen: modelData

                PanelWindow {
                    id: bar
                    screen: modelData
                    anchors { top: true; left: true; right: true }
                    implicitHeight: Config.get("bar.height", 38)
                    color: "transparent"
                    exclusionMode: ExclusionMode.Auto
                    WlrLayershell.namespace: "stylish-bar"
                    WlrLayershell.layer: WlrLayer.Top

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 6
                        radius: Style.radius
                        color: Qt.rgba(parseInt(Style.surface.slice(1,3),16)/255, parseInt(Style.surface.slice(3,5),16)/255, parseInt(Style.surface.slice(5,7),16)/255, 0.88)
                        border.color: Qt.rgba(1,1,1,0.08)
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 10

                            RowLayout {
                                spacing: 8
                                Rectangle {
                                    width: 28; height: 28; radius: 9
                                    color: mouseLogo.containsMouse ? Style.surfaceHigh : Style.surfaceAlt
                                    Text { anchors.centerIn: parent; text: "󰣇"; font.pixelSize: 16; color: Style.accent }
                                    MouseArea { id: mouseLogo; anchors.fill: parent; hoverEnabled: true; onClicked: root.toggle("launcher") }
                                }
                                Text { text: "StylishShell beta"; color: Style.text; font.pixelSize: 13; font.weight: Font.DemiBold }
                            }
                            Item { Layout.fillWidth: true }
                            RowLayout {
                                spacing: 8
                                PillButton { label: "󰕾"; onClicked: root.toggle("settings") }
                                PillButton { label: "󰂚"; onClicked: root.toggle("notifications") }
                                PillButton { label: "󰸉"; onClicked: root.toggle("wallpaper") }
                                Rectangle {
                                    radius: 10; color: Style.surfaceAlt
                                    implicitWidth: clockText.implicitWidth + 18; implicitHeight: 28
                                    Text { id: clockText; anchors.centerIn: parent; color: Style.text; font.pixelSize: 12; text: Qt.formatDateTime(new Date(), "ddd dd MMM  HH:mm") }
                                    Timer { interval: 10000; running: true; repeat: true; onTriggered: clockText.text = Qt.formatDateTime(new Date(), "ddd dd MMM  HH:mm") }
                                }
                                PillButton { label: "⏻"; danger: true; onClicked: root.toggle("powermenu") }
                            }
                        }
                    }
                }

                Loader { active: Config.launcherOpen; sourceComponent: launcherComp; onLoaded: item.screen = modelData }
                Loader { active: Config.settingsOpen; sourceComponent: settingsComp; onLoaded: item.screen = modelData }
                Loader { active: Config.notificationsOpen; sourceComponent: notifComp; onLoaded: { item.screen = modelData; item.notifServer = notifServer } }
                Loader { active: Config.wallpaperOpen; sourceComponent: wallpaperComp; onLoaded: item.screen = modelData }
                Loader { active: Config.powerOpen; sourceComponent: powerComp; onLoaded: item.screen = modelData }
            }
        }
    }

    component PillButton: Rectangle {
        id: pill
        property string label: ""
        property bool danger: false
        signal clicked()
        width: 30; height: 28; radius: 10
        color: ma.containsMouse ? (danger ? Qt.rgba(0.96,0.46,0.56,0.2) : Style.surfaceHigh) : Style.surfaceAlt
        Text { anchors.centerIn: parent; text: pill.label; color: pill.danger ? Style.danger : Style.text; font.pixelSize: 14 }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: pill.clicked() }
    }

    Component { id: launcherComp
        PanelWindow {
            id: win; property var screen; screen: win.screen
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"; WlrLayershell.namespace: "stylish-launcher"; WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            Rectangle { anchors.fill: parent; color: Qt.rgba(0,0,0,0.28); MouseArea { anchors.fill: parent; onClicked: Config.launcherOpen = false } }
            Rectangle {
                width: Math.min(640, parent.width - 80); height: Math.min(480, parent.height - 120)
                anchors.centerIn: parent; radius: 24; color: Style.surface; border.color: Qt.rgba(1,1,1,0.08)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 20; spacing: 14
                    Text { text: "Launcher"; color: Style.text; font.pixelSize: 24; font.weight: Font.DemiBold }
                    Rectangle { Layout.fillWidth: true; height: 42; radius: 12; color: Style.surfaceAlt
                        TextField { anchors.fill: parent; anchors.margins: 8; background: null; color: Style.text; placeholderText: "Search apps or type command..."; placeholderTextColor: Style.textDim
                            onAccepted: { appRun.command = ["sh","-c",text]; appRun.running = true; Config.launcherOpen = false } }
                    }
                    Text { text: "Beta launcher: command runner now; app grid integration next."; color: Style.textDim; wrapMode: Text.Wrap; Layout.fillWidth: true }
                    Item { Layout.fillHeight: true }
                }
            }
            Process { id: appRun }
        }
    }

    Component { id: settingsComp
        PanelWindow {
            id: win; property var screen; screen: win.screen
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"; WlrLayershell.namespace: "stylish-settings"; WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            Rectangle { anchors.fill: parent; color: Qt.rgba(0,0,0,0.22); MouseArea { anchors.fill: parent; onClicked: Config.settingsOpen = false } }
            Rectangle {
                width: Math.min(720, parent.width - 80); height: Math.min(560, parent.height - 120)
                anchors.centerIn: parent; radius: 24; color: Style.surface; border.color: Qt.rgba(1,1,1,0.08)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 22; spacing: 14
                    Text { text: "StylishShell Settings (beta)"; color: Style.text; font.pixelSize: 24; font.weight: Font.DemiBold }
                    Text { text: "Matugen colors reload from ~/.config/stylishshell/colors.json. Config: ~/.config/stylishshell/config.json"; color: Style.textDim; wrapMode: Text.Wrap; Layout.fillWidth: true }
                    Rectangle { Layout.fillWidth: true; height: 1; color: Style.outline; opacity: 0.3 }
                    GridLayout { columns: 2; columnSpacing: 12; rowSpacing: 12; Layout.fillWidth: true
                        Text { text: "Accent"; color: Style.text } Rectangle { width: 24; height: 24; radius: 6; color: Style.accent }
                        Text { text: "Surface"; color: Style.text } Rectangle { width: 24; height: 24; radius: 6; color: Style.surfaceAlt }
                        Text { text: "Wallpaper"; color: Style.text } Text { text: Config.wallpaperPath || "(none)"; color: Style.textDim; elide: Text.ElideMiddle; Layout.fillWidth: true }
                    }
                    Item { Layout.fillHeight: true }
                    Text { text: "Beta scaffold: bar, launcher, notifications, wallpaper, powermenu, matugen hooks, Hyprland/Niri presets."; color: Style.textDim; wrapMode: Text.Wrap; Layout.fillWidth: true }
                }
            }
        }
    }

    Component { id: notifComp
        NotificationCenter {}
    }

    Component { id: wallpaperComp
        PanelWindow {
            id: win; property var screen; screen: win.screen
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"; WlrLayershell.namespace: "stylish-wallpaper"; WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            Rectangle { anchors.fill: parent; color: Qt.rgba(0,0,0,0.22); MouseArea { anchors.fill: parent; onClicked: Config.wallpaperOpen = false } }
            Rectangle {
                width: Math.min(760, parent.width - 80); height: Math.min(520, parent.height - 120)
                anchors.centerIn: parent; radius: 24; color: Style.surface; border.color: Qt.rgba(1,1,1,0.08)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 22; spacing: 12
                    Text { text: "Wallpapers & Matugen"; color: Style.text; font.pixelSize: 24; font.weight: Font.DemiBold }
                    Text { text: "Use: stylishshell-wallpaper set /path/image.jpg. Matugen generates ~/.config/stylishshell/colors.json."; color: Style.textDim; wrapMode: Text.Wrap; Layout.fillWidth: true }
                    Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; radius: 16; color: Style.surfaceAlt
                        Text { anchors.centerIn: parent; color: Style.textDim; text: "Wallpaper grid placeholder (beta)" }
                    }
                }
            }
        }
    }

    Component { id: powerComp
        PanelWindow {
            id: win; property var screen; screen: win.screen
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"; WlrLayershell.namespace: "stylish-powermenu"; WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            Rectangle { anchors.fill: parent; color: Qt.rgba(0,0,0,0.35); MouseArea { anchors.fill: parent; onClicked: Config.powerOpen = false } }
            Row { anchors.centerIn: parent; spacing: 18
                Repeater { model: [
                    {l:"Lock", c:["loginctl","lock-session"]},
                    {l:"Logout", c:["sh","-c","hyprctl dispatch exit || niri msg action quit || loginctl terminate-user $USER"]},
                    {l:"Reboot", c:["systemctl","reboot"]},
                    {l:"Shutdown", c:["systemctl","poweroff"]}
                ]
                    delegate: Rectangle { required property var modelData
                        width: 120; height: 120; radius: 24; color: ma.containsMouse ? Style.surfaceHigh : Style.surface; border.color: Qt.rgba(1,1,1,0.08)
                        Column { anchors.centerIn: parent; spacing: 8
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.l[0]; color: Style.accent; font.pixelSize: 28; font.weight: Font.Bold }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.l; color: Style.text; font.pixelSize: 14 }
                        }
                        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: { powerRun.command = modelData.c; powerRun.running = true; Config.powerOpen = false } }
                    }
                }
            }
            Process { id: powerRun }
        }
    }
}

