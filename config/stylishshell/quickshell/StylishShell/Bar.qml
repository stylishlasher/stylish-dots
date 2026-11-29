import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.Mpris
import Quickshell.Hyprland

PanelWindow {
    id: bar
    required property var screen
    screen: bar.screen
    anchors { top: true; left: true; right: true }
    implicitHeight: Config.get("bar.height", 40)
    color: "transparent"
    exclusionMode: ExclusionMode.Auto
    WlrLayershell.namespace: "stylish-bar"
    WlrLayershell.layer: WlrLayer.Top

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: bar.sink ? [bar.sink] : [] }
    property string activeWs: "1"
    property var workspaces: [1,2,3,4,5,6]
    property string netName: ""
    property bool netWifi: true

    Process {
        id: wsProc
        command: ["sh", "-c", "hyprctl activeworkspace -j 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin).get(\"id\",1))' 2>/dev/null || echo 1"]
        stdout: StdioCollector { onStreamFinished: { var t=text.trim(); if(t) bar.activeWs=t } }
    }
    Process {
        id: netProc
        command: ["sh", "-c", "nmcli -t -f ACTIVE,SSID,TYPE dev wifi 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}'; echo '###'; nmcli -t -f TYPE,STATE dev 2>/dev/null | grep ':connected' | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                var p = String(text).split("###")
                bar.netName = (p[0]||"").trim()
                bar.netWifi = (p[1]||"").indexOf("wifi") !== -1
            }
        }
    }
    Timer { interval: 1500; running: true; repeat: true; triggeredOnStart: true; onTriggered: wsProc.running = true }
    Timer { interval: 8000; running: true; repeat: true; triggeredOnStart: true; onTriggered: netProc.running = true }
    Process { id: cmd }

    Rectangle {
        id: bg
        anchors.fill: parent
        anchors.margins: Config.get("bar.margin", 7)
        radius: Style.radius
        color: Style.c(Style.surface, Style.barAlpha)
        border.color: Style.c(Style.outline, 0.24)
        border.width: 1

        // subtle top highlight
        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
            anchors.margins: 1; height: parent.radius
            radius: parent.radius - 1
            gradient: Gradient {
                GradientStop { position: 0.0; color: Style.c("#ffffff", 0.05) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 10

            // Left: launcher + workspaces
            RowLayout {
                spacing: 10
                Rectangle {
                    width: 32; height: 32; radius: 11
                    color: logoMa.containsMouse ? Style.c(Style.accent, 0.22) : Style.c(Style.accent, 0.12)
                    border.color: Style.c(Style.accent, logoMa.containsMouse ? 0.35 : 0.18)
                    Text { anchors.centerIn: parent; text: "󰣇"; color: Style.accent; font.pixelSize: 17 }
                    MouseArea { id: logoMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.toggle("launcher") }
                }

                Rectangle {
                    radius: 12; color: Style.c(Style.surfaceAlt, 0.45)
                    implicitHeight: 30; implicitWidth: wsRow.implicitWidth + 10
                    Row {
                        id: wsRow; anchors.centerIn: parent; spacing: 4
                        Repeater {
                            model: bar.workspaces
                            delegate: Rectangle {
                                required property var modelData
                                property bool active: String(modelData) === String(bar.activeWs)
                                width: active ? 30 : 24; height: 24; radius: 12
                                color: active ? Style.c(Style.accent, 0.22) : (wsMa.containsMouse ? Style.c(Style.surfaceHigh,0.75) : "transparent")
                                border.color: active ? Style.c(Style.accent,0.32) : "transparent"
                                Text { anchors.centerIn: parent; text: modelData; color: active ? Style.accent : Style.textDim; font.pixelSize: 10; font.weight: active ? Font.DemiBold : Font.Normal }
                                MouseArea {
                                    id: wsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: { cmd.command=["hyprctl","dispatch","workspace", String(modelData)]; cmd.running=true }
                                }
                                Behavior on width { NumberAnimation { duration: Style.animFast; easing.type: Easing.OutCubic } }
                                Behavior on color { ColorAnimation { duration: Style.animFast } }
                            }
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // Center: active media / window title
            Rectangle {
                id: centerPill
                radius: 12; color: Style.c(Style.surfaceAlt, 0.35)
                border.color: Style.c(Style.outline, 0.08)
                implicitHeight: 30; implicitWidth: Math.min(420, centerRow.implicitWidth + 20)
                Layout.maximumWidth: 420
                property bool hasMedia: Mpris.players.values.length > 0
                property string activeTitle: ""
                Process {
                    id: titleProc
                    command: ["sh", "-c", "hyprctl activewindow -j 2>/dev/null | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get(\"title\",\"\")[:80])' 2>/dev/null || true"]
                    stdout: StdioCollector { onStreamFinished: parent.activeTitle = text.trim() }
                }
                Timer { interval: 2000; running: true; repeat: true; triggeredOnStart: true; onTriggered: if (!centerPill.hasMedia) titleProc.running = true }
                RowLayout {
                    id: centerRow; anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
                    Text { text: centerPill.hasMedia ? (Mpris.players.values[0].playbackState === MprisPlaybackState.Playing ? "󰐊" : "󰏤") : ""; color: Style.accent; font.pixelSize: 12 }
                    Text {
                        Layout.fillWidth: true
                        text: centerPill.hasMedia ? ((Mpris.players.values[0].trackTitle || "Playing") + (Mpris.players.values[0].trackArtist ? " · " + Mpris.players.values[0].trackArtist : "")) : (centerPill.activeTitle || "Desktop")
                        color: Style.text; font.pixelSize: 11; elide: Text.ElideRight
                    }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.toggle(centerPill.hasMedia ? "dashboard" : "launcher") }
            }

            Item { Layout.fillWidth: true }

            // Right: status + clock + actions
            RowLayout {
                spacing: 6
                Rectangle { radius: 12; color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08); implicitHeight: 30; implicitWidth: trayRow.implicitWidth + 10; visible: trayRow.implicitWidth > 0
                    Tray { id: trayRow; anchors.centerIn: parent; barWindow: bar }
                }
                StatusPill { icon: bar.netWifi ? "󰤨" : "󰈀"; text: bar.netName || "Network"; onClicked: Config.toggle("dashboard") }
                StatusPill {
                    icon: bar.sink && bar.sink.audio && bar.sink.audio.muted ? "󰝟" : "󰕾"
                    text: bar.sink && bar.sink.audio ? Math.round(bar.sink.audio.volume * 100) + "%" : "--"
                    onClicked: Config.toggle("dashboard")
                }
                StatusPill {
                    icon: UPower.onBattery ? (UPower.displayDevice && UPower.displayDevice.percentage < 0.2 ? "󰂃" : "󰁹") : "󰚥"
                    text: UPower.displayDevice ? Math.round(UPower.displayDevice.percentage * 100) + "%" : "AC"
                    onClicked: Config.toggle("dashboard")
                }
                Rectangle {
                    radius: 12; color: clockMa.containsMouse ? Style.c(Style.surfaceHigh,0.75) : Style.c(Style.surfaceAlt,0.45)
                    border.color: Style.c(Style.outline, 0.1)
                    implicitWidth: clockCol.implicitWidth + 18; implicitHeight: 32
                    Column {
                        id: clockCol; anchors.centerIn: parent; spacing: -1
                        Text { id: clockText; anchors.horizontalCenter: parent.horizontalCenter; color: Style.text; font.pixelSize: 12; font.weight: Font.DemiBold; text: Qt.formatDateTime(new Date(), "HH:mm") }
                        Text { id: dateText; anchors.horizontalCenter: parent.horizontalCenter; color: Style.textDim; font.pixelSize: 9; text: Qt.formatDateTime(new Date(), "ddd dd MMM") }
                    }
                    Timer { interval: 10000; running: true; repeat: true; triggeredOnStart: true; onTriggered: { clockText.text = Qt.formatDateTime(new Date(), "HH:mm"); dateText.text = Qt.formatDateTime(new Date(), "ddd dd MMM") } }
                    MouseArea { id: clockMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.toggle("dashboard") }
                }
                IconBtn { icon: "󰂚"; badge: notifServer ? notifServer.trackedNotifications.count : 0; onClicked: Config.toggle("notifications") }
                IconBtn { icon: "󰒓"; onClicked: Config.toggle("settings") }
                IconBtn { icon: "⏻"; danger: true; onClicked: Config.toggle("power") }
            }
        }
    }

    property var notifServer: null

    component IconBtn: Rectangle {
        id: b; property string icon; property bool danger: false; property int badge: 0; signal clicked()
        width: 32; height: 32; radius: 11
        color: ma.containsMouse ? (danger ? Style.c(Style.danger,0.18) : Style.c(Style.accent,0.16)) : Style.c(Style.surfaceAlt,0.45)
        border.color: ma.containsMouse ? (danger ? Style.c(Style.danger,0.25) : Style.c(Style.accent,0.2)) : Style.c(Style.outline,0.08)
        Text { anchors.centerIn: parent; text: b.icon; color: b.danger ? Style.danger : Style.text; font.pixelSize: 14 }
        Rectangle { visible: b.badge > 0; width: 14; height: 14; radius: 7; color: Style.danger; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: -2
            Text { anchors.centerIn: parent; text: b.badge; color: "white"; font.pixelSize: 8; font.bold: true } }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
        Behavior on color { ColorAnimation { duration: Style.animFast } }
    }
    component StatusPill: Rectangle {
        id: p; property string icon; property string text; signal clicked()
        implicitWidth: row.implicitWidth + 16; implicitHeight: 30; radius: 12
        color: ma.containsMouse ? Style.c(Style.surfaceHigh,0.75) : Style.c(Style.surfaceAlt,0.45)
        border.color: Style.c(Style.outline, 0.08)
        RowLayout { id: row; anchors.centerIn: parent; spacing: 6
            Text { text: p.icon; color: Style.textDim; font.pixelSize: 12 }
            Text { text: p.text; color: Style.text; font.pixelSize: 11; elide: Text.ElideRight; Layout.maximumWidth: 110 }
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.clicked() }
        Behavior on color { ColorAnimation { duration: Style.animFast } }
    }
}
