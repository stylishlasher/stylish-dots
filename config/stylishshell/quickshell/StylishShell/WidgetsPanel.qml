import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris

PanelWindowBase {
    id: win
    property var screen
    screen: win.screen
    ns: "stylish-widgets"
    show: Config.widgetsOpen
    anchors { top: true; bottom: true; left: true }
    margins.top: 52
    margins.left: 8
    margins.bottom: 8
    implicitWidth: 420
    kbdFocus: WlrKeyboardFocus.OnDemand

    readonly property var player: Mpris.players.values.length ? Mpris.players.values[0] : null
    property string weatherTemp: "--"
    property string weatherDesc: "Set city in Settings"
    property string weatherIcon: "󰖐"
    property string cpu: "--"
    property string mem: "--"
    property string uptime: "--"

    function refresh() {
        if (!show) return
        sysProc.running = true
        var city = String(Config.get("weather.city","")).trim()
        if (city) {
            weatherProc.command = ["bash","-c","curl -sf --max-time 6 'https://wttr.in/" + encodeURIComponent(city).replace(/'/g,"") + "?format=%t|%C|%c' 2>/dev/null"]
            weatherProc.running = true
        } else {
            weatherTemp = "--"; weatherDesc = "Set city in Settings"; weatherIcon = "󰖐"
        }
    }
    onShowChanged: if (show) refresh()
    Timer { interval: 15000; running: win.show; repeat: true; onTriggered: win.refresh() }

    Process {
        id: weatherProc
        stdout: StdioCollector { onStreamFinished: {
            var s = String(text||"").trim(); var p = s.split("|")
            if (p.length >= 2 && p[0].indexOf("Unknown")===-1) {
                win.weatherTemp = p[0].replace(/\+/g,"").trim()
                win.weatherDesc = p[1].trim()
                var ic = (p[2]||"").trim(); win.weatherIcon = ic.length>0 ? ic : "󰖐"
            }
        } }
    }
    Process {
        id: sysProc
        command: ["sh","-c","printf 'CPU:'; head -1 /proc/stat; echo; free -m | awk '/Mem:/{printf \"MEM:%s/%sMB\\n\",$3,$2}'; uptime -p 2>/dev/null | sed 's/^up /UP:/'"]
        stdout: StdioCollector { onStreamFinished: {
            var lines = String(text||"").split("\n")
            for (var i=0;i<lines.length;i++) {
                var l = lines[i].trim()
                if (l.indexOf("CPU:cpu")===0) {
                    var parts = l.replace("CPU:cpu","").trim().split(/\s+/).map(Number)
                    var idle=(parts[3]||0)+(parts[4]||0); var total=parts.reduce(function(a,b){return a+b},0)
                    if (win._pt) { var dt=total-win._pt; var di=idle-win._pi; if (dt>0) win.cpu=Math.round((1-di/dt)*100)+"%" }
                    win._pt=total; win._pi=idle
                } else if (l.indexOf("MEM:")===0) win.mem=l.slice(4)
                else if (l.indexOf("UP:")===0) win.uptime=l.slice(3)
            }
        } }
    }
    property real _pt: 0; property real _pi: 0
    Process { id: actionProc }

    MouseArea { anchors.fill: parent; onClicked: Config.widgetsOpen = false }

    Rectangle {
        anchors.fill: parent
        radius: 28
        color: Style.c(Style.surface, 0.95)
        border.color: Style.c(Style.outline, 0.14)
        opacity: win.anim
        x: -20 + 20 * win.anim
        MouseArea { anchors.fill: parent }

        Flickable {
            anchors.fill: parent
            anchors.margins: 16
            contentHeight: col.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: col
                width: parent.width
                spacing: 12

                // Clock/weather card
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 150; radius: 22
                    color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08)
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 18; spacing: 4
                        Text { id: wClock; text: Qt.formatDateTime(new Date(), "HH:mm"); color: Style.text; font.pixelSize: 44; font.weight: Font.DemiBold }
                        Text { id: wDate; text: Qt.formatDateTime(new Date(), "dddd, d MMMM"); color: Style.textDim; font.pixelSize: 13 }
                        Timer { interval: 10000; running: win.show; repeat: true; triggeredOnStart: true; onTriggered: { wClock.text=Qt.formatDateTime(new Date(),"HH:mm"); wDate.text=Qt.formatDateTime(new Date(),"dddd, d MMMM") } }
                        Item { Layout.fillHeight: true }
                        RowLayout { spacing: 8
                            Text { text: win.weatherIcon; color: Style.accent; font.pixelSize: 18 }
                            Text { text: win.weatherTemp; color: Style.text; font.pixelSize: 14; font.weight: Font.Medium }
                            Text { text: win.weatherDesc; color: Style.textDim; font.pixelSize: 12; elide: Text.ElideRight; Layout.fillWidth: true }
                        }
                    }
                }

                // Media
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 116; radius: 20
                    color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08)
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 14; spacing: 6
                        Text { text: "Now playing"; color: Style.textDim; font.pixelSize: 11; font.weight: Font.DemiBold }
                        Text { Layout.fillWidth: true; text: win.player ? (win.player.trackTitle || "Unknown") : "Nothing playing"; color: Style.text; font.pixelSize: 14; font.weight: Font.Medium; elide: Text.ElideRight }
                        Text { Layout.fillWidth: true; text: win.player ? (win.player.trackArtist || "") : "Open a media player"; color: Style.textDim; font.pixelSize: 12; elide: Text.ElideRight }
                        RowLayout { spacing: 8
                            MBtn { icon: "󰒮"; onClicked: if (win.player) win.player.previous() }
                            MBtn { icon: win.player && win.player.playbackState === MprisPlaybackState.Playing ? "󰏤" : "󰐊"; accent: true; onClicked: if (win.player) win.player.togglePlaying() }
                            MBtn { icon: "󰒭"; onClicked: if (win.player) win.player.next() }
                            Item { Layout.fillWidth: true }
                        }
                    }
                }

                // System
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 90; radius: 20
                    color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08)
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 14; spacing: 10
                        StatMini { label: "CPU"; value: win.cpu; icon: "󰍛" }
                        StatMini { label: "RAM"; value: win.mem; icon: "󰘚" }
                    }
                }

                // Quick actions
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: actionsCol.implicitHeight + 28; radius: 20
                    color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08)
                    ColumnLayout {
                        id: actionsCol
                        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 14; spacing: 8
                        Text { text: "Quick actions"; color: Style.textDim; font.pixelSize: 11; font.weight: Font.DemiBold }
                        GridLayout { Layout.fillWidth: true; columns: 2; columnSpacing: 8; rowSpacing: 8
                            QA { icon: "󰸉"; label: "Wallpapers"; onClick: function(){ Config.closePanels(); Config.wallpaperOpen=true } }
                            QA { icon: "󰒓"; label: "Settings"; onClick: function(){ Config.closePanels(); Config.settingsOpen=true } }
                            QA { icon: "󰊴"; label: "Game panel"; onClick: function(){ Config.closePanels(); Config.gameOpen=true } }
                            QA { icon: "󰄀"; label: "Screenshot"; cmd: "grim -g \"$(slurp)\" - | wl-copy" }
                        }
                    }
                }

                // Uptime / info
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 56; radius: 18
                    color: Style.c(Style.surfaceAlt, 0.35); border.color: Style.c(Style.outline, 0.06)
                    RowLayout { anchors.fill: parent; anchors.margins: 14; spacing: 8
                        Text { text: "󰔟"; color: Style.accent; font.pixelSize: 14 }
                        Text { text: win.uptime !== "" ? "Up " + win.uptime : "System info"; color: Style.textDim; font.pixelSize: 12; elide: Text.ElideRight; Layout.fillWidth: true }
                    }
                }
            }
        }
    }

    component MBtn: Rectangle {
        id: mb; property string icon; property bool accent: false; signal clicked()
        width: 34; height: 34; radius: 10
        color: ma.containsMouse ? Style.c(Style.accent,0.18) : (accent ? Style.c(Style.accent,0.14) : Style.c(Style.surfaceHigh,0.35))
        Text { anchors.centerIn: parent; text: mb.icon; color: mb.accent ? Style.accent : Style.text; font.pixelSize: 14 }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mb.clicked() }
    }
    component StatMini: Rectangle {
        property string label; property string value; property string icon
        Layout.fillWidth: true; Layout.fillHeight: true; radius: 14
        color: Style.c(Style.surfaceHigh, 0.25)
        ColumnLayout { anchors.centerIn: parent; spacing: 2
            Text { Layout.alignment: Qt.AlignHCenter; text: icon; color: Style.accent; font.pixelSize: 16 }
            Text { Layout.alignment: Qt.AlignHCenter; text: value; color: Style.text; font.pixelSize: 13; font.weight: Font.Medium }
            Text { Layout.alignment: Qt.AlignHCenter; text: label; color: Style.textDim; font.pixelSize: 10 }
        }
    }
    component QA: Rectangle {
        id: qa; property string icon; property string label; property string cmd: ""; property var onClick: null
        Layout.fillWidth: true; height: 40; radius: 12
        color: qma.containsMouse ? Style.c(Style.surfaceHigh,0.45) : Style.c(Style.surfaceHigh,0.22)
        RowLayout { anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
            Text { text: qa.icon; color: Style.accent; font.pixelSize: 14 }
            Text { text: qa.label; color: Style.text; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideRight }
        }
        Process { id: qap }
        MouseArea { id: qma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (qa.onClick){qa.onClick(); return} if (qa.cmd){qap.command=["sh","-c",qa.cmd]; qap.running=true} } }
    }
}
