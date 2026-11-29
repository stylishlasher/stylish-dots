import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.Mpris

PanelWindowBase {
    id: win
    property var screen
    screen: win.screen
    ns: "stylish-dashboard"
    show: Config.dashboardOpen
    anchors { top: true; right: true }
    margins.top: 54; margins.right: 12
    implicitWidth: 400; implicitHeight: 640
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [win.sink, win.source].filter(x => x) }
    readonly property var player: Mpris.players.values.length ? Mpris.players.values[0] : null

    property string netSsid: ""
    property bool wifiOn: true
    property bool btOn: true
    property bool dnd: false
    property bool night: false
    property int brightness: 70

    function refresh() { statusProc.running = true }
    onShowChanged: if (show) refresh()
    Timer { interval: 10000; running: win.show; repeat: true; onTriggered: win.refresh() }

    Process {
        id: statusProc
        command: ["bash", "-c", "nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}'; echo '---'; nmcli -t -f WIFI g 2>/dev/null | head -1; echo '---'; bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo on || echo off; echo '---'; brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d '%' ; echo '---'; pgrep -x hyprsunset >/dev/null && echo on || echo off"]
        stdout: StdioCollector {
            onStreamFinished: {
                var parts = String(text).split("---")
                win.netSsid = (parts[0]||"").trim()
                win.wifiOn = (parts[1]||"").trim() === "enabled"
                win.btOn = (parts[2]||"").trim() === "on"
                var b = parseInt((parts[3]||"").replace(/[^0-9]/g,"")); if (!isNaN(b)) win.brightness = b
                win.night = (parts[4]||"").trim() === "on"
            }
        }
    }
    Process { id: cmd }
    Timer { id: refreshTimer; interval: 700; onTriggered: win.refresh() }

    Rectangle {
        anchors.fill: parent
        radius: Style.radius + 2
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.28)
        opacity: win.anim
        scale: 0.985 + 0.015 * win.anim
        transformOrigin: Item.TopRight

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 18; spacing: 14

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout { Layout.fillWidth: true; spacing: 0
                    Text { id: dashClock; text: Qt.formatDateTime(new Date(), "HH:mm"); color: Style.text; font.pixelSize: 28; font.weight: Font.DemiBold }
                    Text { id: dashDate; text: Qt.formatDateTime(new Date(), "dddd, d MMMM"); color: Style.textDim; font.pixelSize: 12 }
                    Timer { interval: 10000; running: true; repeat: true; triggeredOnStart: true; onTriggered: { dashClock.text = Qt.formatDateTime(new Date(), "HH:mm"); dashDate.text = Qt.formatDateTime(new Date(), "dddd, d MMMM") } }
                }
                Rectangle {
                    width: 36; height: 36; radius: 12; color: closeMa.containsMouse ? Style.c(Style.surfaceHigh,0.8) : Style.c(Style.surfaceAlt,0.6)
                    Text { anchors.centerIn: parent; text: "×"; color: Style.textDim; font.pixelSize: 18 }
                    MouseArea { id: closeMa; anchors.fill: parent; hoverEnabled: true; onClicked: Config.dashboardOpen = false }
                }
            }

            GridLayout {
                Layout.fillWidth: true; columns: 2; columnSpacing: 10; rowSpacing: 10
                QuickTile {
                    label: win.wifiOn ? (win.netSsid || "Wi-Fi") : "Wi-Fi off"
                    sub: win.wifiOn ? "Connected" : "Disabled"
                    icon: win.wifiOn ? "󰤨" : "󰤭"; active: win.wifiOn
                    onClicked: { cmd.command=["nmcli","radio","wifi", win.wifiOn?"off":"on"]; cmd.running=true; refreshTimer.restart() }
                }
                QuickTile {
                    label: win.btOn ? "Bluetooth" : "Bluetooth off"
                    sub: win.btOn ? "On" : "Off"
                    icon: win.btOn ? "󰂯" : "󰂲"; active: win.btOn
                    onClicked: { cmd.command=["bluetoothctl","power", win.btOn?"off":"on"]; cmd.running=true; refreshTimer.restart() }
                }
                QuickTile {
                    label: win.night ? "Night Light" : "Night Light"
                    sub: win.night ? "Warm" : "Off"
                    icon: "󰖔"; active: win.night
                    onClicked: { cmd.command=["sh","-c","pkill -x hyprsunset || hyprsunset -t 4500"]; cmd.running=true; refreshTimer.restart() }
                }
                QuickTile {
                    label: "Do Not Disturb"
                    sub: win.dnd ? "On" : "Off"
                    icon: "󰂛"; active: win.dnd
                    onClicked: win.dnd = !win.dnd
                }
            }

            Rectangle {
                Layout.fillWidth: true; radius: 16; color: Style.c(Style.surfaceAlt, 0.55)
                implicitHeight: sliders.implicitHeight + 28
                ColumnLayout {
                    id: sliders; anchors.fill: parent; anchors.margins: 16; spacing: 14
                    SliderRow { icon: "󰕾"; label: "Volume"; value: win.sink && win.sink.audio ? win.sink.audio.volume : 0
                        onMoved: function(v){ if (win.sink && win.sink.audio) win.sink.audio.volume = v } }
                    SliderRow { icon: "󰃠"; label: "Brightness"; value: win.brightness/100
                        onMoved: function(v){ win.brightness = Math.round(v*100); cmd.command=["sh","-c","brightnessctl set "+win.brightness+"%"]; cmd.running=true } }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 160; radius: 16
                color: Style.c(Style.surfaceAlt, 0.45)
                border.color: Style.c(Style.outline, 0.1)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 14; spacing: 8
                    RowLayout { Layout.fillWidth: true
                        Text { text: "Now Playing"; color: Style.textDim; font.pixelSize: 11; font.weight: Font.DemiBold; Layout.fillWidth: true }
                        Text { visible: !!win.player; text: win.player ? (win.player.identity || "") : ""; color: Style.textDim; font.pixelSize: 10 }
                    }
                    Text {
                        Layout.fillWidth: true
                        text: win.player ? (win.player.trackTitle || "Unknown track") : "Nothing playing"
                        color: Style.text; font.pixelSize: 14; font.weight: Font.Medium; elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: win.player ? ((win.player.trackArtist||"") + (win.player.trackAlbum ? " • " + win.player.trackAlbum : "")) : "Play media to see controls here"
                        color: Style.textDim; font.pixelSize: 12; elide: Text.ElideRight
                    }
                    Item { Layout.fillHeight: true }
                    RowLayout { Layout.alignment: Qt.AlignHCenter; spacing: 14
                        MediaBtn { label: "󰒮"; onClicked: if (win.player) win.player.previous() }
                        MediaBtn { label: win.player && win.player.playbackState === MprisPlaybackState.Playing ? "󰏤" : "󰐊"; accent: true; onClicked: if (win.player) win.player.togglePlaying() }
                        MediaBtn { label: "󰒭"; onClicked: if (win.player) win.player.next() }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; radius: 16
                color: Style.c(Style.surfaceAlt, 0.35)
                border.color: Style.c(Style.outline, 0.08)
                RowLayout {
                    anchors.fill: parent; anchors.margins: 14; spacing: 12
                    Rectangle { width: 52; height: 52; radius: 16; color: Style.c(Style.accent, 0.16)
                        Text { anchors.centerIn: parent; text: "󰃭"; color: Style.accent; font.pixelSize: 24 } }
                    ColumnLayout { Layout.fillWidth: true; spacing: 2
                        Text { text: Qt.formatDateTime(new Date(), "dddd"); color: Style.text; font.pixelSize: 14; font.weight: Font.Medium }
                        Text { text: Qt.formatDateTime(new Date(), "d MMMM yyyy"); color: Style.textDim; font.pixelSize: 12 }
                        Text { text: "StylishShell is ready"; color: Style.textDim; font.pixelSize: 11 }
                    }
                }
            }
        }
    }

    component QuickTile: Rectangle {
        id: t
        property string label; property string sub: ""; property string icon; property bool active: false
        signal clicked()
        Layout.fillWidth: true; height: 64; radius: 16
        color: ma.containsMouse ? Style.c(Style.accent, active ? 0.24 : 0.14) : Style.c(active ? Style.accent : Style.surfaceAlt, active ? 0.18 : 0.55)
        border.color: active ? Style.c(Style.accent, 0.28) : Style.c(Style.outline, 0.08)
        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
            Rectangle { width: 34; height: 34; radius: 12; color: Style.c(active ? Style.accent : Style.surfaceHigh, active ? 0.22 : 0.7)
                Text { anchors.centerIn: parent; text: t.icon; color: t.active ? Style.accent : Style.text; font.pixelSize: 16 } }
            ColumnLayout { Layout.fillWidth: true; spacing: 0
                Text { text: t.label; color: Style.text; font.pixelSize: 12; font.weight: Font.Medium; elide: Text.ElideRight; Layout.fillWidth: true }
                Text { text: t.sub; color: Style.textDim; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
            }
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.clicked() }
        Behavior on color { ColorAnimation { duration: Style.animFast } }
    }
    component SliderRow: ColumnLayout {
        id: sr; property string icon; property string label; property real value; signal moved(real v)
        Layout.fillWidth: true; spacing: 6
        RowLayout { Layout.fillWidth: true
            Text { text: sr.icon; color: Style.textDim; font.pixelSize: 14 }
            Text { text: sr.label; color: Style.text; font.pixelSize: 12; font.weight: Font.Medium; Layout.fillWidth: true }
            Text { text: Math.round(sr.value*100) + "%"; color: Style.textDim; font.pixelSize: 11 }
        }
        Slider {
            Layout.fillWidth: true; from: 0; to: 1; value: sr.value
            onMoved: sr.moved(value)
            background: Rectangle {
                x: parent.leftPadding; y: parent.topPadding + parent.availableHeight/2 - 4
                width: parent.availableWidth; height: 8; radius: 4; color: Style.c(Style.surfaceHigh, 0.85)
                Rectangle { width: parent.parent.visualPosition * parent.width; height: parent.height; radius: 4
                    gradient: Gradient { orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Style.accent } GradientStop { position: 1; color: Style.accentAlt } } }
            }
            handle: Rectangle { x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width); y: parent.topPadding + parent.availableHeight/2 - height/2; width: 18; height: 18; radius: 9; color: Style.text; border.color: Style.c(Style.surface,0.8); border.width: 3 }
        }
    }
    component MediaBtn: Rectangle {
        id: mb; property string label; property bool accent: false; signal clicked()
        width: accent ? 46 : 38; height: accent ? 46 : 38; radius: accent ? 23 : 19
        color: ma.containsMouse ? Style.c(Style.accent, 0.22) : (accent ? Style.c(Style.accent, 0.16) : Style.c(Style.surfaceHigh, 0.7))
        border.color: accent ? Style.c(Style.accent, 0.25) : "transparent"
        Text { anchors.centerIn: parent; text: mb.label; color: mb.accent ? Style.accent : Style.text; font.pixelSize: accent ? 20 : 16 }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mb.clicked() }
        Behavior on color { ColorAnimation { duration: Style.animFast } }
    }
}
