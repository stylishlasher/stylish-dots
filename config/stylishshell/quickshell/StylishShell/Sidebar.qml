import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris

PanelWindowBase {
    id: win
    property var screen
    property var notifServer
    screen: win.screen
    ns: "stylish-sidebar"
    show: Config.sidebarOpen
    anchors { top: true; right: true; bottom: true }
    margins.top: 48; margins.right: 8; margins.bottom: 8
    implicitWidth: 380
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [sink, source].filter(x => x) }
    readonly property var player: Mpris.players.values.length ? Mpris.players.values[0] : null

    property string netSsid: ""
    property bool wifiOn: true
    property bool btOn: false
    property bool dnd: false
    property bool night: false
    property int brightness: 70
    property bool nightPending: false
    property bool pendingNet: false
    property bool calOpen: false
    property int calMonth: new Date().getMonth()
    property int calYear: new Date().getFullYear()

    function refresh() { if (!win.show) return; statusProc.running = true }
    onShowChanged: if (show) refresh()
    Timer { interval: 20000; running: win.show; repeat: true; onTriggered: win.refresh() }
    Timer { id: nightPt; interval: 2500; onTriggered: win.nightPending = false }
    Timer { id: netPt; interval: 3000; onTriggered: win.pendingNet = false }

    Process {
        id: statusProc
        command: ["bash", "-c", "nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}'; echo '---'; nmcli -t -f WIFI g 2>/dev/null | head -1; echo '---'; bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo on || echo off; echo '---'; brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d '%'; echo '---'; pgrep -x hyprsunset >/dev/null && echo on || echo off"]
        stdout: StdioCollector {
            onStreamFinished: {
                var p = String(text).split("---");
                win.netSsid = (p[0] || "").trim();
                if (!win.pendingNet) {
                    win.wifiOn = (p[1] || "").trim() === "enabled";
                    win.btOn = (p[2] || "").trim() === "on";
                }
                var b = parseInt((p[3] || "").replace(/[^0-9]/g, ""));
                if (!isNaN(b)) win.brightness = b;
                if (!win.nightPending) win.night = (p[4] || "").trim() === "on";
            }
        }
    }
    Process { id: cmd }

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.18)
        opacity: win.anim
        x: 16 * (1 - win.anim)
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 14

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                ColumnLayout {
                    spacing: 0
                    Text { text: Qt.formatDateTime(new Date(), "HH:mm"); color: Style.text; font.pixelSize: 32; font.weight: Font.DemiBold }
                    Text { text: Qt.formatDateTime(new Date(), "dddd, d MMMM"); color: Style.textDim; font.pixelSize: 12 }
                }
                Item { Layout.fillWidth: true }
                ActionBtn { icon: "󰒓"; onClicked: { Config.sidebarOpen = false; Config.settingsOpen = true } }
                ActionBtn { icon: "󰐥"; danger: true; onClicked: { Config.sidebarOpen = false; Config.powerOpen = true } }
            }

            // Quick toggles
            GridLayout {
                visible: Config.get("sidebar.showToggles", true)
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 10
                rowSpacing: 10

                Toggle {
                    icon: win.wifiOn ? "󰤨" : "󰤭"
                    label: "Wi-Fi"
                    sub: win.wifiOn ? (win.netSsid || "Connected") : "Off"
                    active: win.wifiOn
                    onClicked: { win.wifiOn = !win.wifiOn; win.pendingNet = true; netPt.restart(); cmd.command = ["nmcli","radio","wifi", win.wifiOn ? "on":"off"]; cmd.running = true }
                }
                Toggle {
                    icon: win.btOn ? "󰂯" : "󰂲"
                    label: "Bluetooth"
                    sub: win.btOn ? "On" : "Off"
                    active: win.btOn
                    onClicked: { win.btOn = !win.btOn; win.pendingNet = true; netPt.restart(); cmd.command = ["bluetoothctl","power", win.btOn ? "on":"off"]; cmd.running = true }
                }
                Toggle {
                    icon: "󰖔"
                    label: "Night Light"
                    sub: win.night ? "On" : "Off"
                    active: win.night
                    onClicked: {
                        win.night = !win.night; win.nightPending = true; nightPt.restart();
                        var on = win.night;
                        cmd.running = false;
                        cmd.command = ["bash","-c", on ? "pkill -x hyprsunset 2>/dev/null; sleep 0.1; setsid hyprsunset -t 4500 >/dev/null 2>&1 < /dev/null &" : "pkill -x hyprsunset 2>/dev/null; hyprctl hyprsunset identity >/dev/null 2>&1 || true"];
                        cmd.running = true;
                    }
                }
                Toggle {
                    icon: "󰂛"
                    label: "Do Not Disturb"
                    sub: win.dnd ? "On" : "Off"
                    active: win.dnd
                    onClicked: win.dnd = !win.dnd
                }
            }

            // Sliders
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: sliderCol.implicitHeight + 24
                radius: 18
                color: Style.c(Style.surfaceAlt, 0.35)
                border.color: Style.c(Style.outline, 0.06)
                ColumnLayout {
                    id: sliderCol
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                    anchors.margins: 14; spacing: 12
                    SliderRow { icon: "󰕾"; value: win.sink && win.sink.audio ? win.sink.audio.volume : 0; onMoved: function(v) { if (win.sink && win.sink.audio) win.sink.audio.volume = v } }
                    SliderRow { icon: "󰃠"; value: win.brightness / 100; onMoved: function(v) { win.brightness = Math.round(v * 100); cmd.command = ["sh","-c","brightnessctl set " + win.brightness + "%"]; cmd.running = true } }
                }
            }

            // Media
            Rectangle {
                Layout.fillWidth: true
                visible: win.player !== null
                implicitHeight: mediaRow.implicitHeight + 24
                radius: 18
                color: Style.c(Style.surfaceAlt, 0.35)
                border.color: Style.c(Style.outline, 0.06)
                RowLayout {
                    id: mediaRow
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                    anchors.margins: 12; spacing: 12
                    Rectangle {
                        width: 44; height: 44; radius: 12
                        color: Style.c(Style.accent, 0.16)
                        Text { anchors.centerIn: parent; text: "󰝚"; color: Style.accent; font.pixelSize: 20 }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 2
                        Text { text: win.player ? (win.player.trackTitle || "Unknown") : ""; color: Style.text; font.pixelSize: 13; font.weight: Font.Medium; elide: Text.ElideRight; Layout.fillWidth: true }
                        Text { text: win.player ? (win.player.trackArtist || "") : ""; color: Style.textDim; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true }
                    }
                    Row {
                        spacing: 2
                        MediaBtn { icon: "󰒮"; onClicked: if (win.player) win.player.previous() }
                        MediaBtn { icon: win.player && win.player.playbackState === MprisPlaybackState.Playing ? "󰏤" : "󰐊"; accent: true; onClicked: if (win.player) win.player.togglePlaying() }
                        MediaBtn { icon: "󰒭"; onClicked: if (win.player) win.player.next() }
                    }
                }
            }

            // Notifications
            RowLayout {
                visible: Config.get("sidebar.showNotifications", true)
                Layout.fillWidth: true
                Text { text: "Notifications"; color: Style.text; font.pixelSize: 14; font.weight: Font.DemiBold; Layout.fillWidth: true }
                Text {
                    text: "Clear"; color: clearMa.containsMouse ? Style.accent : Style.textDim; font.pixelSize: 12
                    MouseArea { id: clearMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (!notifServer) return; var l = notifServer.trackedNotifications.values.slice(); for (var i = l.length - 1; i >= 0; i--) l[i].dismiss() } }
                }
            }

            ListView {
                visible: Config.get("sidebar.showNotifications", true)
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 80
                clip: true
                spacing: 8
                model: notifServer ? notifServer.trackedNotifications : null
                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    implicitHeight: nCol.implicitHeight + 20
                    radius: 14
                    color: Style.c(Style.surfaceAlt, 0.35)
                    border.color: Style.c(Style.outline, 0.05)
                    ColumnLayout {
                        id: nCol
                        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                        anchors.margins: 12; spacing: 2
                        Text { text: modelData.appName || "Notification"; color: Style.accent; font.pixelSize: 10; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                        Text { text: modelData.summary || ""; color: Style.text; font.pixelSize: 12; font.weight: Font.Medium; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; Layout.fillWidth: true }
                        Text { visible: (modelData.body || "") !== ""; text: modelData.body || ""; color: Style.textDim; font.pixelSize: 11; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; Layout.fillWidth: true }
                    }
                    MouseArea { anchors.fill: parent; onClicked: modelData.dismiss() }
                }
                Text { anchors.centerIn: parent; visible: parent.count === 0; text: "No notifications"; color: Style.textDim; font.pixelSize: 12 }
            }

            // Calendar
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: calCol.implicitHeight + 20
                radius: 18
                color: Style.c(Style.surfaceAlt, 0.35)
                border.color: Style.c(Style.outline, 0.06)
                ColumnLayout {
                    id: calCol
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                    anchors.margins: 12; spacing: 8
                    Item {
                        Layout.fillWidth: true; implicitHeight: calHeader.implicitHeight
                        RowLayout {
                            id: calHeader; anchors.left: parent.left; anchors.right: parent.right
                            Text { text: "Calendar"; color: Style.text; font.pixelSize: 13; font.weight: Font.DemiBold; Layout.fillWidth: true }
                            Text { text: win.calOpen ? "󰅃" : "󰅀"; color: Style.textDim; font.pixelSize: 14 }
                        }
                        MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.calOpen = !win.calOpen }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: win.calOpen
                        spacing: 6
                        Row {
                            Layout.fillWidth: true
                            Repeater {
                                model: ["Mo","Tu","We","Th","Fr","Sa","Su"]
                                delegate: Text { required property var modelData; width: Math.floor((calCol.width - 24) / 7); text: modelData; color: Style.textDim; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter }
                            }
                        }
                        Grid {
                            id: calGrid
                            Layout.fillWidth: true
                            columns: 7
                            spacing: 0
                            property var cells: {
                                var first = new Date(win.calYear, win.calMonth, 1);
                                var startDay = (first.getDay() + 6) % 7; // Mon=0
                                var daysInMonth = new Date(win.calYear, win.calMonth + 1, 0).getDate();
                                var prevDays = new Date(win.calYear, win.calMonth, 0).getDate();
                                var today = new Date();
                                var arr = [];
                                for (var i = 0; i < 42; i++) {
                                    var d = i - startDay + 1;
                                    var m = win.calMonth, y = win.calYear, inMonth = true;
                                    if (d < 1) { d = prevDays + d; m--; inMonth = false; }
                                    else if (d > daysInMonth) { d = d - daysInMonth; m++; inMonth = false; }
                                    if (m < 0) { m = 11; y--; }
                                    if (m > 11) { m = 0; y++; }
                                    arr.push({ day: d, inMonth: inMonth, today: inMonth && d === today.getDate() && win.calMonth === today.getMonth() && win.calYear === today.getFullYear() });
                                }
                                return arr;
                            }
                            Repeater {
                                model: calGrid.cells
                                delegate: Rectangle {
                                    required property var modelData
                                    width: Math.floor((calCol.width - 24) / 7); height: 30; radius: 8
                                    color: modelData.today ? Style.c(Style.accent, 0.22) : "transparent"
                                    opacity: modelData.inMonth ? 1 : 0.35
                                    Text { anchors.centerIn: parent; text: modelData.day; color: modelData.today ? Style.accent : Style.text; font.pixelSize: 11; font.weight: modelData.today ? Font.DemiBold : Font.Normal }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component ActionBtn: Rectangle {
        id: ab
        property string icon
        property bool danger: false
        signal clicked()
        width: 36; height: 36; radius: 12
        color: abMa.containsMouse ? Style.c(danger ? Style.danger : Style.accent, 0.16) : Style.c(Style.surfaceAlt, 0.4)
        Text { anchors.centerIn: parent; text: ab.icon; color: ab.danger ? Style.danger : Style.text; font.pixelSize: 15 }
        MouseArea { id: abMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ab.clicked() }
    }

    component Toggle: Rectangle {
        id: tg
        property string icon
        property string label
        property string sub: ""
        property bool active: false
        signal clicked()
        Layout.fillWidth: true
        implicitHeight: 64
        radius: 16
        color: tgMa.containsMouse ? Style.c(Style.accent, active ? 0.22 : 0.12) : Style.c(active ? Style.accent : Style.surfaceAlt, active ? 0.18 : 0.35)
        border.color: active ? Style.c(Style.accent, 0.22) : Style.c(Style.outline, 0.05)
        Behavior on color { ColorAnimation { duration: Style.animFast } }
        RowLayout {
            anchors.fill: parent; anchors.margins: 12; spacing: 10
            Rectangle {
                width: 34; height: 34; radius: 10
                color: tg.active ? Style.c(Style.accent, 0.22) : Style.c(Style.surface, 0.25)
                Text { anchors.centerIn: parent; text: tg.icon; color: tg.active ? Style.accent : Style.text; font.pixelSize: 15 }
            }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 0
                Text { text: tg.label; color: Style.text; font.pixelSize: 12; font.weight: Font.Medium; elide: Text.ElideRight; Layout.fillWidth: true }
                Text { text: tg.sub; color: Style.textDim; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
            }
        }
        MouseArea { id: tgMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tg.clicked() }
    }

    component SliderRow: RowLayout {
        id: sr
        property string icon
        property real value: 0
        signal moved(real v)
        Layout.fillWidth: true
        spacing: 10
        Text { text: sr.icon; color: Style.textDim; font.pixelSize: 15; Layout.preferredWidth: 22 }
        Item {
            Layout.fillWidth: true
            implicitHeight: 28
            Rectangle {
                anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                height: 8; radius: 4
                color: Style.c(Style.surfaceHigh, 0.7)
                Rectangle { width: sl.visualPosition * parent.width; height: parent.height; radius: 4; color: Style.accent }
            }
            Slider {
                id: sl
                anchors.fill: parent
                from: 0; to: 1
                value: pressed ? value : sr.value
                onMoved: sr.moved(value)
                background: Item {}
                handle: Rectangle {
                    x: sl.leftPadding + sl.visualPosition * (sl.availableWidth - width)
                    y: sl.topPadding + sl.availableHeight / 2 - height / 2
                    width: 18; height: 18; radius: 9; color: Style.text
                    border.width: 3; border.color: Style.surface
                }
            }
        }
    }

    component MediaBtn: Rectangle {
        id: mb
        property string icon
        property bool accent: false
        signal clicked()
        width: accent ? 36 : 30; height: accent ? 36 : 30; radius: accent ? 18 : 15
        color: mbMa.containsMouse ? Style.c(Style.accent, 0.18) : (accent ? Style.c(Style.accent, 0.14) : "transparent")
        Text { anchors.centerIn: parent; text: mb.icon; color: mb.accent ? Style.accent : Style.text; font.pixelSize: 13 }
        MouseArea { id: mbMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mb.clicked() }
    }
}
