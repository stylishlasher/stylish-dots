import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray

PanelWindow {
    id: dock
    required property var screen
    screen: dock.screen
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 88
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "stylish-dock"
    WlrLayershell.layer: WlrLayer.Top
    mask: Region { item: dockHit }

    property bool shown: Config.get("dock.enabled", true)
    property bool hovered: dockHit.containsMouse
    property var pinned: Config.get("dock.pinned", ["firefox","kitty","org.kde.dolphin","code"])
    property var runningApps: []
    property real iconSize: 44

    visible: shown

    Process {
        id: appsProc
        command: ["python3", "-c", `
import json,subprocess,os
try:
    out=subprocess.check_output(['hyprctl','clients','-j'],text=True)
    clients=json.loads(out)
except Exception:
    clients=[]
seen=[]; ids=set()
for c in clients:
    cls=(c.get('class') or c.get('initialClass') or '').strip()
    if not cls: continue
    k=cls.lower()
    if k in ids: continue
    ids.add(k)
    seen.append({'class':cls,'title':(c.get('title') or cls)[:40],'address':c.get('address','')})
print(json.dumps(seen[:20]))
`]
        stdout: StdioCollector {
            onStreamFinished: { try { dock.runningApps = JSON.parse(text||"[]") } catch(e) { dock.runningApps=[] } }
        }
    }
    Timer { interval: 2500; running: dock.shown; repeat: true; triggeredOnStart: true; onTriggered: appsProc.running = true }
    Process { id: launchProc }

    function iconFor(cls) {
        var c = String(cls||"").toLowerCase();
        var map = {
            "firefox":"firefox","kitty":"utilities-terminal","code":"visual-studio-code","codium":"vscodium",
            "org.kde.dolphin":"org.kde.dolphin","dolphin":"org.kde.dolphin","nautilus":"org.gnome.Nautilus",
            "thunar":"thunar","discord":"discord","spotify":"spotify","telegram-desktop":"telegram",
            "steam":"steam","obs":"com.obsproject.Studio","darkshadow-files":"system-file-manager"
        };
        var name = map[c] || cls || "application-x-executable";
        var p = Quickshell.iconPath(name, true);
        if (!p) p = Quickshell.iconPath(String(cls||""), true);
        if (!p) p = Quickshell.iconPath("application-x-executable", true);
        if (!p) return "";
        if (p.indexOf("/") === 0) return "file://" + p;
        return p;
    }
    function launchOrFocus(app) {
        var cls = app.class || app;
        // try focus existing
        launchProc.command = ["sh","-c","hyprctl clients -j | python3 -c \"import json,sys,subprocess; cls=sys.argv[1].lower(); cs=json.loads(sys.stdin.read());\nfor c in cs:\n if (c.get('class') or '').lower()==cls:\n  subprocess.call(['hyprctl','dispatch','focuswindow','address:'+c.get('address','')]); raise SystemExit(0)\nsubprocess.Popen([sys.argv[1]])\" '"+String(cls).replace(/'/g,"")+"' "];
        launchProc.running = true;
    }

    // hover hit area
    MouseArea {
        id: dockHit
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: dockBg.width + 80
        height: dock.hovered ? 88 : 24
        hoverEnabled: true
        propagateComposedEvents: true
        onPressed: (mouse) => mouse.accepted = false
        Behavior on height { NumberAnimation { duration: Style.anim; easing.type: Easing.OutCubic } }

        Rectangle {
            id: dockBg
            anchors.bottom: parent.bottom
            anchors.bottomMargin: dock.hovered ? 10 : -60
            anchors.horizontalCenter: parent.horizontalCenter
            height: 64
            width: dockRow.implicitWidth + 24
            radius: 24
            color: Style.c(Style.surface, 0.88)
            border.color: Style.c(Style.outline, 0.16)
            border.width: 1
            opacity: dock.hovered ? 1 : 0
            scale: dock.hovered ? 1 : 0.96
            transformOrigin: Item.Bottom

            Behavior on anchors.bottomMargin { NumberAnimation { duration: Style.animSlow; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: Style.anim; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: Style.anim; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: Style.anim; easing.type: Easing.OutCubic } }

            RowLayout {
                id: dockRow
                anchors.centerIn: parent
                spacing: 8

                Repeater {
                    model: {
                        var out = [];
                        var seen = {};
                        var pins = dock.pinned || [];
                        for (var i=0; i<pins.length; i++) { var p = String(pins[i]); var k=p.toLowerCase(); if(!seen[k]) { seen[k]=true; out.push({class:p, pinned:true}); } }
                        var run = dock.runningApps || [];
                        for (var j=0; j<run.length; j++) { var r=run[j]; var rk=String(r.class||"").toLowerCase(); if(!seen[rk]) { seen[rk]=true; out.push({class:r.class,title:r.title,pinned:false}); } }
                        return out;
                    }
                    delegate: Item {
                        required property var modelData
                        required property int index
                        width: dock.iconSize + 8; height: dock.iconSize + 14
                        property bool appHover: appMa.containsMouse
                        scale: appHover ? 1.18 : 1.0
                        y: appHover ? -6 : 0
                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 4; width: dock.iconSize; height: dock.iconSize; radius: 14
                            color: appHover ? Style.c(Style.surfaceHigh, 0.85) : Style.c(Style.surfaceAlt, 0.35)
                            border.color: appHover ? Style.c(Style.accent, 0.28) : "transparent"
                            Behavior on color { ColorAnimation { duration: Style.animFast } }

                            IconImage {
                                anchors.centerIn: parent
                                width: 30; height: 30
                                source: dock.iconFor(modelData.class)
                                asynchronous: true
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: parent.children[0].status !== Image.Ready
                                text: "󰣆"; color: Style.textDim; font.pixelSize: 20
                            }
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom; anchors.bottomMargin: 1
                            width: modelData.pinned || dock.runningApps.some(function(r){return String(r.class).toLowerCase()===String(modelData.class).toLowerCase()}) ? 5 : 0
                            height: 5; radius: 2.5
                            color: Style.c(Style.accent, 0.9)
                            Behavior on width { NumberAnimation { duration: 150 } }
                        }
                        MouseArea {
                            id: appMa
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: dock.launchOrFocus(modelData)
                        }
                    }
                }
            }
        }

        // tiny reveal hint
        Rectangle {
            anchors.bottom: parent.bottom; anchors.bottomMargin: 4
            anchors.horizontalCenter: parent.horizontalCenter
            width: 56; height: 4; radius: 2
            color: Style.c(Style.textDim, 0.35)
            opacity: dock.hovered ? 0 : 0.8
            Behavior on opacity { NumberAnimation { duration: Style.animFast } }
        }
    }
}
