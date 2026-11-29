import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray

PanelWindow {
    id: bar
    required property var screen
    property var notifServer: null
    screen: bar.screen
    readonly property string pos: Config.get("bar.position", "top")
    readonly property bool bottom: pos === "bottom"
    readonly property bool left: pos === "left"
    readonly property bool right: pos === "right"
    readonly property bool vertical: left || right
    readonly property int barMargin: Config.get("bar.margin", 0)
    readonly property bool hug: Config.get("bar.hug", false)
    anchors.top: !bottom
    anchors.bottom: bottom || vertical
    anchors.left: !right
    anchors.right: !left
    margins.left: (vertical ? (left ? (hug ? 0 : barMargin) : 0) : barMargin)
    margins.right: (vertical ? (right ? (hug ? 0 : barMargin) : 0) : barMargin)
    margins.top: vertical ? barMargin : (!bottom ? (hug ? 0 : barMargin) : 0)
    margins.bottom: vertical ? barMargin : (bottom ? (hug ? 0 : barMargin) : 0)
    implicitHeight: vertical ? 0 : Config.get("bar.height", 42)
    implicitWidth: vertical ? Config.get("bar.height", 42) : 0
    color: "transparent"
    exclusionMode: ExclusionMode.Auto
    WlrLayershell.namespace: "stylish-bar"
    WlrLayershell.layer: WlrLayer.Top

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: sink ? [sink] : [] }

    property string activeWs: String(Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : "1")
    property var wsList: {
        var base = Math.max(5, Config.get("bar.workspaceCount", 5));
        var maxWs = Math.min(10, Math.max(base, parseInt(bar.activeWs) || 1));
        if ((parseInt(bar.activeWs)||1) >= maxWs && maxWs < 10) maxWs = Math.min(10, (parseInt(bar.activeWs)||1) + 1);
        var ids = [];
        var seen = {};
        for (var i = 1; i <= maxWs; i++) { ids.push(i); seen[i] = true; }
        var ws = Hyprland.workspaces ? Hyprland.workspaces.values : [];
        for (var j = 0; j < ws.length; j++) {
            var id = ws[j].id;
            if (id > 0 && !seen[id] && id <= 10) { ids.push(id); seen[id] = true; }
        }
        ids.sort(function(a,b){return a-b});
        return ids;
    }
    property string activeTitle: "Desktop"
    property string netName: ""
    property bool netWifi: true

    function refreshActive() {
        var fw = Hyprland.focusedWorkspace;
        if (fw && fw.id !== undefined) bar.activeWs = String(fw.id);
        wsProc.running = true;
    }
    function refreshTitle() {
        var t = Hyprland.activeToplevel;
        var title = t ? (t.title || t.wayland?.appId || "") : "";
        if (title && title.length) { bar.activeTitle = title.slice(0, 60); return; }
        titleProc.running = true;
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            var n = event.name;
            if (n === "workspace" || n === "workspacev2" || n === "focusedmon" || n === "createworkspace" || n === "destroyworkspace") {
                refreshActive(); refreshTitle();
            } else if (n === "activewindow" || n === "activewindowv2" || n === "openwindow" || n === "closewindow" || n === "windowtitle") {
                refreshTitle();
            }
        }
    }
    Connections { target: Hyprland.focusedWorkspace; function onIdChanged() { refreshActive() } }

    Process { id: wsProc; command: ["sh","-c","hyprctl activeworkspace -j 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin).get(\"id\",1))' 2>/dev/null || echo 1"]
        stdout: StdioCollector { onStreamFinished: { var t=text.trim(); if(t) bar.activeWs=t } } }
    Process { id: titleProc; command: ["sh","-c","hyprctl activewindow -j 2>/dev/null | python3 -c 'import json,sys; d=json.load(sys.stdin); print((d.get(\"title\") or d.get(\"class\") or \"Desktop\")[:60])' 2>/dev/null || echo Desktop"]
        stdout: StdioCollector { onStreamFinished: { var t=text.trim(); if(t) bar.activeTitle=t } } }
    Process { id: netProc; command: ["sh","-c","nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}'; echo '###'; nmcli -t -f TYPE,STATE dev 2>/dev/null | grep ':connected' | head -1"]
        stdout: StdioCollector { onStreamFinished: { var p=String(text).split("###"); bar.netName=(p[0]||"").trim(); bar.netWifi=(p[1]||"").indexOf("wifi")!==-1 } } }

    Timer { interval: 15000; running: true; repeat: true; triggeredOnStart: true; onTriggered: { refreshActive(); refreshTitle(); netProc.running = true } }
    Timer { interval: 8000; running: true; repeat: true; onTriggered: netProc.running = true }
    Process { id: cmd }
    function goWorkspace(ws) {
        var n = parseInt(ws);
        if (isNaN(n) || n < 1) return;
        bar.activeWs = String(n);
        try { Hyprland.dispatch("hl.dsp.focus({ workspace = " + n + " })"); }
        catch(e) { Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({workspace = " + n + "})"]); }
    }

    component Pill: Rectangle {
        id: p
        property bool hover: ma.containsMouse
        default property alias content: row.data
        signal clicked()
        implicitHeight: 32
        implicitWidth: row.implicitWidth + 18
        radius: 16
        color: hover ? Style.c(Style.surfaceHigh, 0.85) : (Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Style.barAlpha))
        border.color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.outline, hover ? 0.28 : 0.14)
        border.width: 1
        Behavior on color { ColorAnimation { duration: Style.animFast } }
        Behavior on border.color { ColorAnimation { duration: Style.animFast } }
        RowLayout { id: row; anchors.centerIn: parent; spacing: 8 }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.clicked() }
    }
    component Dot: Rectangle { width: 4; height: 4; radius: 2; color: Style.c(Style.textDim, 0.5) }

    Rectangle {
        visible: Config.get("bar.style","islands") === "solid"
        anchors.fill: parent
        radius: bar.hug ? 0 : (bar.barMargin > 0 ? 16 : 0)
        color: Style.c(Style.surface, 0.96)
        border.color: Style.c(Style.outline, (!bar.hug && bar.barMargin > 0) ? 0.12 : 0.08)
        border.width: (!bar.hug && bar.barMargin > 0) ? 1 : 0
    }

    // Horizontal layout
    Item {
        visible: !bar.vertical
        anchors.fill: parent
        anchors.leftMargin: (Config.get("bar.style","islands") === "solid" && !bar.hug) ? 10 : 8
        anchors.rightMargin: 8

        RowLayout {
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; spacing: 8
            Rectangle {
                id: logoRect
                implicitWidth: 38; implicitHeight: 32; radius: 16
                color: logoMa.containsMouse ? Style.c(Style.surfaceHigh, 0.95) : (Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Style.barAlpha))
                border.color: logoMa.containsMouse ? Style.c(Style.outline, 0.28) : (Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.outline, 0.14))
                border.width: 1
                property string distroIcon: "󰣇"
                Process {
                    running: true
                    command: ["sh","-c"," . /etc/os-release 2>/dev/null; echo ${ID:-}|tr A-Z a-z; echo '---'; echo ${ID_LIKE:-}|tr A-Z a-z"]
                    stdout: StdioCollector { onStreamFinished: {
                        var p = String(text).split('---'); var id = (p[0]||'').trim(); var like = (p[1]||'').trim();
                        if (id.indexOf('endeavour') !== -1) logoRect.distroIcon = '';
                        else if (id.indexOf('arch') !== -1 || like.indexOf('arch') !== -1) logoRect.distroIcon = '󰣇';
                        else if (id.indexOf('nixos') !== -1) logoRect.distroIcon = '󱄅';
                        else if (id.indexOf('fedora') !== -1) logoRect.distroIcon = '󰣛';
                        else if (id.indexOf('ubuntu') !== -1) logoRect.distroIcon = '󰕈';
                        else if (id.indexOf('debian') !== -1) logoRect.distroIcon = '󰣚';
                        else logoRect.distroIcon = '󰌽';
                    } }
                }
                Text { anchors.centerIn: parent; text: logoRect.distroIcon; color: Style.text; font.pixelSize: 18; font.weight: Font.DemiBold }
                MouseArea { id: logoMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.toggle("launcher") }
            }
            Rectangle {
                visible: Config.get("modules.workspaces", true)
                implicitHeight: 32; implicitWidth: wsRow.implicitWidth + 14; radius: 16
                color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Style.barAlpha)
                border.color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.outline, 0.14)
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; onWheel: (wheel) => { var dir = wheel.angleDelta.y > 0 ? -1 : 1; var cur = parseInt(bar.activeWs)||1; var next = Math.max(1, Math.min(10, cur+dir)); if (next!==cur) bar.goWorkspace(next) } }
                Row {
                    id: wsRow; anchors.centerIn: parent; spacing: Config.get("bar.style","islands")==="minimal" ? 3 : 4
                    Repeater { model: bar.wsList; delegate: Rectangle {
                        required property var modelData
                        property bool active: String(modelData) === String(bar.activeWs)
                        property bool occupied: { var ws = Hyprland.workspaces ? Hyprland.workspaces.values : []; var id = parseInt(modelData); for (var i=0;i<ws.length;i++) if (ws[i].id===id) return true; return false }
                        width: active ? 30 : 10; height: 10; radius: 5; y: (parent ? (parent.height-height)/2 : 0)
                        color: active ? Style.accent : (wsMa.containsMouse ? Style.c(Style.textDim, 0.85) : (occupied ? Style.c(Style.textDim, 0.55) : Style.c(Style.textDim, 0.20)))
                        Behavior on width { NumberAnimation { duration: Style.anim; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: Style.animFast } }
                        MouseArea { id: wsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.goWorkspace(modelData) }
                    } }
                }
            }
            Pill { visible: bar.activeTitle !== "" && Config.get("bar.style","islands") !== "minimal"; Layout.maximumWidth: 320; onClicked: Config.toggle("launcher")
                Text { text: ""; color: Style.textDim; font.pixelSize: 12 }
                Text { text: bar.activeTitle; color: Style.text; font.pixelSize: 12; elide: Text.ElideRight; Layout.maximumWidth: 260 }
            }
        }

        Rectangle {
            id: centerIsland
            visible: Config.get("modules.clock", true) && Config.get("bar.style","islands") !== "minimal"
            anchors.horizontalCenter: parent.horizontalCenter; anchors.verticalCenter: parent.verticalCenter
            implicitHeight: 34; implicitWidth: centerRow.implicitWidth + 24; radius: 17
            color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Math.min(0.96, Style.barAlpha + 0.08))
            border.color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.accent, 0.18)
            border.width: Config.get("bar.style","islands")==="solid" ? 0 : 1
            property bool hasMedia: Mpris.players.values.length > 0
            property var player: hasMedia ? Mpris.players.values[0] : null
            RowLayout {
                id: centerRow; anchors.centerIn: parent; spacing: 10
                Rectangle { width: 6; height: 6; radius: 3; color: Style.accent; visible: centerIsland.hasMedia && centerIsland.player && centerIsland.player.playbackState === MprisPlaybackState.Playing
                    SequentialAnimation on opacity { loops: Animation.Infinite; running: visible; NumberAnimation { to: 0.3; duration: 700 } NumberAnimation { to: 1; duration: 700 } } }
                Text { id: clockText; text: centerIsland.hasMedia ? ((centerIsland.player.trackTitle || "Playing") + (centerIsland.player.trackArtist ? " • " + centerIsland.player.trackArtist : "")) : Qt.formatDateTime(new Date(), "ddd, dd MMM  •  HH:mm")
                    color: Style.text; font.pixelSize: 12; font.weight: Font.Medium; elide: Text.ElideRight; Layout.maximumWidth: centerIsland.hasMedia ? 360 : 300
                    Timer { interval: 10000; running: !centerIsland.hasMedia; repeat: true; triggeredOnStart: true; onTriggered: clockText.text = Qt.formatDateTime(new Date(), "ddd, dd MMM  •  HH:mm") } }
                Row { visible: centerIsland.hasMedia; spacing: 2
                    Repeater { model: [ "󰒮", centerIsland.player && centerIsland.player.playbackState === MprisPlaybackState.Playing ? "󰏤" : "󰐊", "󰒭" ]
                        delegate: Rectangle { required property var modelData; required property int index; width: 24; height: 24; radius: 8; color: cma.containsMouse ? Style.c(Style.accent,0.18) : "transparent"
                            Text { anchors.centerIn: parent; text: modelData; color: Style.text; font.pixelSize: 12 }
                            MouseArea { id: cma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (!centerIsland.player) return; if (index===0) centerIsland.player.previous(); else if (index===1) centerIsland.player.togglePlaying(); else centerIsland.player.next() } } } } }
            }
            MouseArea { anchors.fill: parent; z: -1; onClicked: Config.toggle("dashboard") }
        }

        RowLayout {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 8
            Rectangle { visible: Config.get("modules.tray", true) && trayRow.implicitWidth > 0; implicitHeight: 32; implicitWidth: trayRow.implicitWidth + 14; radius: 16
                color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Style.barAlpha)
                border.color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.outline, 0.14)
                Tray { id: trayRow; anchors.centerIn: parent; barWindow: bar } }
            Pill { onClicked: Config.toggle("dashboard")
                Text { text: bar.netWifi ? "󰤨" : "󰈀"; color: Style.textDim; font.pixelSize: 12 }
                Text { text: bar.netName || "Network"; color: Style.text; font.pixelSize: 11; elide: Text.ElideRight; Layout.maximumWidth: 90 }
                Dot {}
                Text { text: bar.sink && bar.sink.audio && bar.sink.audio.muted ? "󰝟" : "󰕾"; color: Style.textDim; font.pixelSize: 12 }
                Text { text: bar.sink && bar.sink.audio ? Math.round(bar.sink.audio.volume*100)+"%" : "--"; color: Style.text; font.pixelSize: 11 }
                Dot {}
                Text { text: UPower.onBattery ? "󰁹" : "󰚥"; color: Style.textDim; font.pixelSize: 12 }
                Text { text: UPower.displayDevice ? Math.round(UPower.displayDevice.percentage*100)+"%" : "AC"; color: Style.text; font.pixelSize: 11 }
            }
            // merged notifications + settings button
            Rectangle {
                implicitWidth: 68; implicitHeight: 32; radius: 16
                color: panelMa.containsMouse ? Style.c(Style.surfaceHigh,0.85) : (Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Style.barAlpha))
                border.color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.outline, 0.14)
                Row {
                    anchors.centerIn: parent; spacing: 14
                    Item { width: 18; height: 18
                        Text { anchors.centerIn: parent; text: "󰂚"; color: Style.text; font.pixelSize: 15 }
                        Rectangle { visible: notifServer && notifServer.trackedNotifications.values.length > 0; width: 7; height: 7; radius: 4; color: Style.danger; anchors.top: parent.top; anchors.right: parent.right; anchors.topMargin: -1; anchors.rightMargin: -3 }
                    }
                    Item { width: 18; height: 18
                        Text { anchors.centerIn: parent; text: "󰒓"; color: Style.text; font.pixelSize: 15 }
                    }
                }
                MouseArea { id: panelMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => { if (mouse.x < width/2) Config.toggle("notifications"); else Config.toggle("settings") } }
            }
        }
    }

    // Vertical layout
    Item {
        visible: bar.vertical
        anchors.fill: parent
        anchors.margins: 6

        ColumnLayout {
            anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter; spacing: 8
            Rectangle {
                Layout.alignment: Qt.AlignHCenter; width: 34; height: 34; radius: 12
                color: vlogoMa.containsMouse ? Style.c(Style.surfaceHigh, 0.95) : (Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Style.barAlpha))
                Text { anchors.centerIn: parent; text: "󰣇"; color: Style.text; font.pixelSize: 18 }
                MouseArea { id: vlogoMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.toggle("launcher") }
            }
            Rectangle {
                visible: Config.get("modules.workspaces", true)
                Layout.alignment: Qt.AlignHCenter; width: 32; implicitHeight: vwsCol.implicitHeight + 12; radius: 16
                color: Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Style.barAlpha)
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; onWheel: (wheel) => { var dir = wheel.angleDelta.y > 0 ? -1 : 1; var cur = parseInt(bar.activeWs)||1; var next = Math.max(1, Math.min(10, cur+dir)); if (next!==cur) bar.goWorkspace(next) } }
                Column { id: vwsCol; anchors.centerIn: parent; spacing: 4
                    Repeater { model: bar.wsList; delegate: Rectangle {
                        required property var modelData
                        property bool active: String(modelData) === String(bar.activeWs)
                        property bool occupied: { var ws = Hyprland.workspaces ? Hyprland.workspaces.values : []; var id = parseInt(modelData); for (var i=0;i<ws.length;i++) if (ws[i].id===id) return true; return false }
                        width: 10; height: active ? 28 : 10; radius: 5
                        color: active ? Style.accent : (vwsMa.containsMouse ? Style.c(Style.textDim,0.85) : (occupied ? Style.c(Style.textDim,0.55) : Style.c(Style.textDim,0.2)))
                        Behavior on height { NumberAnimation { duration: Style.anim; easing.type: Easing.OutCubic } }
                        MouseArea { id: vwsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.goWorkspace(modelData) }
                    } }
                }
            }
        }

        Column {
            anchors.centerIn: parent; spacing: 8
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(new Date(), "HH"); color: Style.text; font.pixelSize: 13; font.weight: Font.DemiBold }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(new Date(), "mm"); color: Style.textDim; font.pixelSize: 13 }
            Timer { interval: 10000; running: bar.vertical; repeat: true; triggeredOnStart: true; onTriggered: { parent.children[0].text = Qt.formatDateTime(new Date(),"HH"); parent.children[1].text = Qt.formatDateTime(new Date(),"mm") } }
        }

        ColumnLayout {
            anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; spacing: 8
            Text { Layout.alignment: Qt.AlignHCenter; text: bar.sink && bar.sink.audio && bar.sink.audio.muted ? "󰝟" : "󰕾"; color: Style.textDim; font.pixelSize: 14 }
            Text { Layout.alignment: Qt.AlignHCenter; text: bar.netWifi ? "󰤨" : "󰈀"; color: Style.textDim; font.pixelSize: 14 }
            Rectangle {
                Layout.alignment: Qt.AlignHCenter; width: 34; height: 58; radius: 12
                color: vpanelMa.containsMouse ? Style.c(Style.surfaceHigh,0.85) : (Config.get("bar.style","islands")==="solid" ? "transparent" : Style.c(Style.surface, Style.barAlpha))
                Column { anchors.centerIn: parent; spacing: 10
                    Item { width: 18; height: 18; anchors.horizontalCenter: parent.horizontalCenter
                        Text { anchors.centerIn: parent; text: "󰂚"; color: Style.text; font.pixelSize: 15 }
                        Rectangle { visible: notifServer && notifServer.trackedNotifications.values.length > 0; width: 6; height: 6; radius: 3; color: Style.danger; anchors.top: parent.top; anchors.right: parent.right; anchors.topMargin: -1; anchors.rightMargin: -3 }
                    }
                    Item { width: 18; height: 18; anchors.horizontalCenter: parent.horizontalCenter
                        Text { anchors.centerIn: parent; text: "󰒓"; color: Style.text; font.pixelSize: 15 }
                    }
                }
                MouseArea { id: vpanelMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => { if (mouse.y < height/2) Config.toggle("notifications"); else Config.toggle("settings") } }
            }
        }
    }
}
