import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindowBase {
    id: win
    property var screen
    screen: win.screen
    ns: "stylish-game"
    show: Config.gameOpen
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.keyboardFocus: show ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property bool gameMode: false
    property bool modePending: false
    property string cpu: "--"
    property string mem: "--"
    property string gpu: "--"
    property string temp: "--"
    property real prevCpuIdle: 0
    property real prevCpuTotal: 0

    function refresh() {
        if (!show) return
        statsProc.running = true
        modeProc.running = true
    }
    onShowChanged: if (show) refresh()
    Timer { interval: 3000; running: win.show; repeat: true; onTriggered: win.refresh() }

    Process {
        id: modeProc
        command: ["sh","-c","hyprctl getoption animations:enabled -j 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin).get(\"int\",1))' 2>/dev/null || echo 1"]
        stdout: StdioCollector { onStreamFinished: { if (!win.modePending) win.gameMode = String(text).trim() === "0" } }
    }
    Timer { id: modePendingTimer; interval: 1500; onTriggered: win.modePending = false }
    Process {
        id: statsProc
        command: ["sh","-c","printf 'CPU:'; head -1 /proc/stat; echo; free -m | awk '/Mem:/{printf \"MEM:%s/%s\\n\",$3,$2}'; (cat /sys/class/hwmon/hwmon*/temp1_input 2>/dev/null | head -1 | awk '{printf \"TEMP:%.0f\\n\",$1/1000}') || true; (nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -1 | awk '{printf \"GPU:%s%%\\n\",$1}') || (cat /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -1 | awk '{printf \"GPU:%s%%\\n\",$1}') || true"]
            stdout: StdioCollector {
            onStreamFinished: {
                var lines = String(text||"").split("\n")
                for (var i=0;i<lines.length;i++) {
                    var l = lines[i].trim()
                    if (l.indexOf("CPU:cpu") === 0) {
                        var p = l.replace("CPU:cpu","").trim().split(/\s+/).map(Number)
                        var idle = (p[3]||0) + (p[4]||0)
                        var total = p.reduce(function(a,b){return a+b},0)
                        var dt = total - win.prevCpuTotal; var di = idle - win.prevCpuIdle
                        if (dt > 0) win.cpu = Math.round((1-di/dt)*100) + "%"
                        win.prevCpuTotal = total; win.prevCpuIdle = idle
                    } else if (l.indexOf("MEM:")===0) win.mem = l.slice(4)
                    else if (l.indexOf("TEMP:")===0) win.temp = l.slice(5) + "°C"
                    else if (l.indexOf("GPU:")===0) win.gpu = l.slice(4)
                }
            }
        }
    }
    Process { id: actionProc }

    function setGameMode(on) {
        gameMode = on
        modePending = true
        modePendingTimer.restart()
        if (on) {
            actionProc.command = ["sh","-c","hyprctl --batch 'keyword animations:enabled 0; keyword decoration:shadow:enabled 0; keyword decoration:blur:enabled 0; keyword general:gaps_in 0; keyword general:gaps_out 0; keyword general:border_size 1; keyword decoration:rounding 0; keyword general:allow_tearing 1'"]
        } else {
            actionProc.command = ["sh","-c","hyprctl reload"]
        }
        actionProc.running = true
    }

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.28 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.gameOpen = false } }

    Rectangle {
        width: Math.min(760, parent.width - 80)
        height: Math.min(520, parent.height - 80)
        anchors.centerIn: parent
        radius: 28
        color: Style.c(Style.surface, 0.96)
        border.color: Style.c(Style.outline, 0.16)
        opacity: win.anim
        scale: 0.975 + 0.025 * win.anim
        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 24; spacing: 16

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout { Layout.fillWidth: true; spacing: 2
                    Text { text: "Game Panel"; color: Style.text; font.pixelSize: 26; font.weight: Font.DemiBold }
                    Text { text: "Performance toggles and quick stats"; color: Style.textDim; font.pixelSize: 12 }
                }
            }

            Rectangle {
                Layout.fillWidth: true; implicitHeight: 84; radius: 20
                color: win.gameMode ? Style.c(Style.accent, 0.14) : Style.c(Style.surfaceAlt, 0.45)
                border.color: win.gameMode ? Style.c(Style.accent, 0.28) : Style.c(Style.outline, 0.08)
                RowLayout {
                    anchors.fill: parent; anchors.margins: 18; spacing: 14
                    Rectangle { width: 48; height: 48; radius: 16; color: Style.c(win.gameMode ? Style.accent : Style.textDim, 0.14)
                        Text { anchors.centerIn: parent; text: "󰊴"; color: win.gameMode ? Style.accent : Style.textDim; font.pixelSize: 24 } }
                    ColumnLayout { Layout.fillWidth: true; spacing: 2
                        Text { text: "Game Mode"; color: Style.text; font.pixelSize: 17; font.weight: Font.DemiBold }
                        Text { text: win.gameMode ? "Animations/blur/gaps off, tearing allowed" : "Normal desktop effects"; color: Style.textDim; font.pixelSize: 12 }
                    }
                    Rectangle {
                        width: 74; height: 38; radius: 19
                        color: win.gameMode ? Style.accent : Style.c(Style.surfaceHigh, 0.6)
                        Rectangle { width: 30; height: 30; radius: 15; y: 4; x: win.gameMode ? parent.width - width - 4 : 4; color: win.gameMode ? Style.background : Style.textDim; Behavior on x { NumberAnimation { duration: Style.animFast; easing.type: Easing.OutCubic } } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setGameMode(!win.gameMode) }
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true; columns: 4; columnSpacing: 12; rowSpacing: 12
                Stat { label: "CPU"; value: win.cpu; icon: "󰍛" }
                Stat { label: "Memory"; value: win.mem; icon: "󰘚" }
                Stat { label: "GPU"; value: win.gpu === "" ? "n/a" : win.gpu; icon: "󰢮" }
                Stat { label: "Temp"; value: win.temp === "" ? "n/a" : win.temp; icon: "󰔏" }
            }

            Text { text: "Quick actions"; color: Style.textDim; font.pixelSize: 11; font.weight: Font.DemiBold }
            RowLayout {
                Layout.fillWidth: true; spacing: 10
                Action { icon: "󰓅"; label: "Gamemode"; sub: "Feral gamemode"; cmd: "gamemoderun echo ok" }
                Action { icon: "󰖺"; label: "MangoHud"; sub: "Overlay config"; cmd: "xdg-open ~/.config/MangoHud 2>/dev/null || true" }
                Action { icon: "󰒓"; label: "Hyprland reload"; sub: "Restore effects"; onClick: function(){ win.setGameMode(false) } }
            }
            Item { Layout.fillHeight: true }
            Text { text: "Shortcut: Super+Shift+G"; color: Style.c(Style.textDim,0.7); font.pixelSize: 11 }
        }
    }

    component Stat: Rectangle {
        property string label; property string value; property string icon
        Layout.fillWidth: true; implicitHeight: 88; radius: 18
        color: Style.c(Style.surfaceAlt, 0.45); border.color: Style.c(Style.outline, 0.08)
        ColumnLayout { anchors.fill: parent; anchors.margins: 14; spacing: 4
            Text { text: icon + "  " + label; color: Style.textDim; font.pixelSize: 11 }
            Text { text: value; color: Style.text; font.pixelSize: 24; font.weight: Font.DemiBold }
        }
    }
    component Action: Rectangle {
        id: a; property string icon; property string label; property string sub; property string cmd: ""; property var onClick: null
        Layout.fillWidth: true; height: 62; radius: 16
        color: ma.containsMouse ? Style.c(Style.surfaceHigh,0.45) : Style.c(Style.surfaceAlt,0.4)
        border.color: Style.c(Style.outline,0.08)
        RowLayout { anchors.fill: parent; anchors.margins: 12; spacing: 10
            Text { text: a.icon; color: Style.accent; font.pixelSize: 18 }
            ColumnLayout { Layout.fillWidth: true; spacing: 0
                Text { text: a.label; color: Style.text; font.pixelSize: 12; font.weight: Font.Medium }
                Text { text: a.sub; color: Style.textDim; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
            }
        }
        Process { id: ap }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (a.onClick) { a.onClick(); return } if (a.cmd) { ap.command=["sh","-c",a.cmd]; ap.running=true } } }
    }
}
