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
    ns: "stylish-dashboard"
    show: Config.dashboardOpen
    anchors { top: true; left: true; right: true }
    margins.top: 52
    implicitHeight: 560
    kbdFocus: WlrKeyboardFocus.None

    readonly property var player: Mpris.players.values.length ? Mpris.players.values[0] : null

    property string weatherTemp: "--"
    property string weatherDesc: "Set city in Settings"
    property string weatherIcon: "󰖐"
    property string weatherCity: Config.get("weather.city", "")

    function refreshWeather() {
        var city = Config.get("weather.city", "").trim()
        weatherCity = city
        if (!city) { weatherTemp = "--"; weatherDesc = "Set city in Settings"; weatherIcon = "󰖐"; return }
        weatherProc.command = ["bash","-c","curl -sf --max-time 6 'https://wttr.in/" + encodeURIComponent(city).replace(/'/g,"") + "?format=%t|%C|%c' 2>/dev/null"]
        weatherProc.running = true
    }
    onShowChanged: if (show) refreshWeather()
    Timer { interval: 30 * 60 * 1000; running: win.show; repeat: true; onTriggered: win.refreshWeather() }

    Process {
        id: weatherProc
        stdout: StdioCollector {
            onStreamFinished: {
                var s = String(text || "").trim()
                var p = s.split("|")
                if (p.length >= 2 && p[0].indexOf("Unknown") === -1) {
                    win.weatherTemp = p[0].replace(/\+/g,"").trim()
                    win.weatherDesc = p[1].trim()
                    var ic = (p[2] || "").trim()
                    win.weatherIcon = ic.length > 0 ? ic : "󰖐"
                } else if (!s) {
                    win.weatherDesc = "Weather unavailable"
                }
            }
        }
    }
    Process { id: actionProc }

    MouseArea { anchors.fill: parent; onClicked: Config.dashboardOpen = false }

    Loader {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(920, parent.width - 40)
        height: Math.min(parent.height - 20, 520)
        active: win.show || win.anim > 0.01
        asynchronous: true
        sourceComponent: Rectangle {
            anchors.fill: parent
            radius: 28
            color: Style.c(Style.surface, 0.94)
            border.color: Style.c(Style.outline, 0.16)
            opacity: win.anim
            y: 8 - 8 * win.anim
            scale: 0.985 + 0.015 * win.anim
            MouseArea { anchors.fill: parent }

            RowLayout {
                anchors.fill: parent; anchors.margins: 18; spacing: 14

                // Left: clock + calendar + weather
                Rectangle {
                    Layout.preferredWidth: 280; Layout.fillHeight: true
                    radius: 22; color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08)
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 18; spacing: 10
                        Text { id: clock; text: Qt.formatDateTime(new Date(), "HH:mm"); color: Style.text; font.pixelSize: 46; font.weight: Font.DemiBold }
                        Text { id: date; text: Qt.formatDateTime(new Date(), "dddd, d MMMM"); color: Style.textDim; font.pixelSize: 13 }
                        Timer { interval: 10000; running: true; repeat: true; triggeredOnStart: true; onTriggered: { clock.text = Qt.formatDateTime(new Date(), "HH:mm"); date.text = Qt.formatDateTime(new Date(), "dddd, d MMMM") } }

                        Rectangle {
                            Layout.fillWidth: true; implicitHeight: 72; radius: 16
                            color: Style.c(Style.surfaceHigh, 0.35)
                            RowLayout {
                                anchors.fill: parent; anchors.margins: 14; spacing: 12
                                Text { text: win.weatherIcon; color: Style.accent; font.pixelSize: 28 }
                                ColumnLayout { Layout.fillWidth: true; spacing: 0
                                    Text { text: win.weatherTemp; color: Style.text; font.pixelSize: 22; font.weight: Font.DemiBold }
                                    Text { text: win.weatherCity ? (win.weatherDesc + " • " + win.weatherCity) : win.weatherDesc; color: Style.textDim; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true }
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: Style.c(Style.outline, 0.1) }

                        GridLayout {
                            columns: 7; columnSpacing: 4; rowSpacing: 4; Layout.fillWidth: true
                            Repeater { model: ["M","T","W","T","F","S","S"]; delegate: Text { required property var modelData; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: modelData; color: Style.textDim; font.pixelSize: 10 } }
                            Repeater {
                                model: 42
                                delegate: Rectangle {
                                    required property int index
                                    Layout.fillWidth: true; Layout.preferredHeight: 24; radius: 8
                                    property var cell: {
                                        var d = new Date(); var f = new Date(d.getFullYear(), d.getMonth(), 1);
                                        var off = (f.getDay() + 6) % 7; var n = index - off + 1;
                                        var dim = new Date(d.getFullYear(), d.getMonth() + 1, 0).getDate();
                                        return { day: n, inMonth: n >= 1 && n <= dim, today: n === d.getDate() }
                                    }
                                    color: cell.inMonth && cell.today ? Style.c(Style.accent, 0.22) : "transparent"
                                    opacity: cell.inMonth ? 1 : 0
                                    Text { anchors.centerIn: parent; text: cell.inMonth ? cell.day : ""; color: cell.today ? Style.accent : Style.textDim; font.pixelSize: 10; font.weight: cell.today ? Font.DemiBold : Font.Normal }
                                }
                            }
                        }
                        Item { Layout.fillHeight: true }
                    }
                }

                // Middle: media
                Rectangle {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    radius: 22; color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08)
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 18; spacing: 12
                        Text { text: "Now Playing"; color: Style.textDim; font.pixelSize: 11; font.weight: Font.DemiBold }

                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: 18; color: Style.c(Style.surfaceHigh, 0.3)
                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 20; spacing: 8
                                Rectangle {
                                    Layout.alignment: Qt.AlignHCenter
                                    width: 96; height: 96; radius: 24
                                    color: Style.c(Style.accent, 0.14)
                                    Text { anchors.centerIn: parent; text: "󰝚"; color: Style.accent; font.pixelSize: 42 }
                                }
                                Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: win.player ? (win.player.trackTitle || "Unknown track") : "Nothing playing"; color: Style.text; font.pixelSize: 18; font.weight: Font.DemiBold; elide: Text.ElideRight; maximumLineCount: 2; wrapMode: Text.Wrap }
                                Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: win.player ? (win.player.trackArtist || "") : "Play something to see it here"; color: Style.textDim; font.pixelSize: 12; elide: Text.ElideRight }
                                Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; visible: win.player && (win.player.trackAlbum||"") !== ""; text: win.player ? (win.player.trackAlbum || "") : ""; color: Style.c(Style.textDim,0.7); font.pixelSize: 11; elide: Text.ElideRight }
                                Item { Layout.fillHeight: true }
                                RowLayout { Layout.alignment: Qt.AlignHCenter; spacing: 12
                                    MediaBtn { icon: "󰒮"; onClicked: if (win.player) win.player.previous() }
                                    MediaBtn { icon: win.player && win.player.playbackState === MprisPlaybackState.Playing ? "󰏤" : "󰐊"; accent: true; big: true; onClicked: if (win.player) win.player.togglePlaying() }
                                    MediaBtn { icon: "󰒭"; onClicked: if (win.player) win.player.next() }
                                }
                            }
                        }
                    }
                }

                // Right: quick actions / info
                Rectangle {
                    Layout.preferredWidth: 230; Layout.fillHeight: true
                    radius: 22; color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08)
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 18; spacing: 10
                        Text { text: "Quick Actions"; color: Style.textDim; font.pixelSize: 11; font.weight: Font.DemiBold }
                        Action { icon: "󰸉"; label: "Wallpapers"; onClick: function(){ Config.dashboardOpen=false; Config.wallpaperOpen=true } }
                        Action { icon: "󰒓"; label: "Settings"; onClick: function(){ Config.dashboardOpen=false; Config.settingsOpen=true } }
                        Action { icon: "󰄀"; label: "Screenshot area"; cmdline: "grim -g \"$(slurp)\" - | wl-copy" }
                        Action { icon: "󰐥"; label: "Power menu"; onClick: function(){ Config.dashboardOpen=false; Config.powerOpen=true } }
                        Item { Layout.fillHeight: true }
                        Rectangle {
                            Layout.fillWidth: true; implicitHeight: 60; radius: 14
                            color: Style.c(Style.surfaceHigh, 0.28)
                            ColumnLayout { anchors.fill: parent; anchors.margins: 12; spacing: 2
                                Text { text: win.weatherCity ? "Weather for " + win.weatherCity : "No city set"; color: Style.text; font.pixelSize: 12; font.weight: Font.Medium; elide: Text.ElideRight; Layout.fillWidth: true }
                                Text { text: win.weatherCity ? "Updates every 30 min" : "Open Settings → Dashboard"; color: Style.textDim; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
                            }
                        }
                    }
                }
            }
        }
    }

    component MediaBtn: Rectangle {
        id: mb; property string icon; property bool accent: false; property bool big: false; signal clicked()
        width: big ? 52 : 40; height: big ? 52 : 40; radius: width/2
        color: mbMa.containsMouse ? Style.c(Style.accent, 0.22) : (accent ? Style.c(Style.accent, 0.16) : Style.c(Style.surfaceHigh, 0.45))
        Text { anchors.centerIn: parent; text: mb.icon; color: mb.accent ? Style.accent : Style.text; font.pixelSize: mb.big ? 22 : 16 }
        MouseArea { id: mbMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mb.clicked() }
    }
    component Action: Rectangle {
        id: a; property string icon; property string label; property string cmdline: ""; property var onClick: null
        Layout.fillWidth: true; height: 40; radius: 12
        color: ma.containsMouse ? Style.c(Style.surfaceHigh, 0.45) : Style.c(Style.surfaceHigh, 0.18)
        RowLayout { anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
            Text { text: a.icon; color: Style.accent; font.pixelSize: 14 }
            Text { text: a.label; color: Style.text; font.pixelSize: 12; Layout.fillWidth: true }
        }
        Process { id: ap }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (a.onClick) { a.onClick(); return } if (a.cmdline !== "") { ap.command = ["sh","-c",a.cmdline]; ap.running = true } } }
    }
}
