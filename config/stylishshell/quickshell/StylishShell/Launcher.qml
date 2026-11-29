import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindowBase {
    id: win
    property var screen
    property string query: ""
    property var allApps: []
    property var filtered: []
    screen: win.screen
    ns: "stylish-launcher"
    show: Config.launcherOpen
    anchors { top: true; bottom: true; left: true; right: true }

    function refresh() { appsProc.running = true }
    function iconSrc(icon) {
        if (!icon) return ""
        if (icon.indexOf("/") === 0) return "file://" + icon
        var p = Quickshell.iconPath(icon, true)
        return p ? ("file://" + p) : ""
    }
    function applyFilter() {
        var q = query.toLowerCase().trim()
        var out = []
        for (var i = 0; i < allApps.length; i++) {
            var a = allApps[i]
            var hay = (a.name + " " + (a.comment||"") + " " + (a.keywords||"") + " " + (a.exec||"")).toLowerCase()
            if (!q || hay.indexOf(q) !== -1) out.push(a)
        }
        filtered = out.slice(0, 50)
    }
    onQueryChanged: applyFilter()
    onShowChanged: { if (show) { query = ""; refresh(); search.forceActiveFocus() } }

    Process {
        id: appsProc
        command: ["python3", "-c", `
import json,glob,os,configparser
apps=[]; seen=set()
dirs=['/usr/share/applications', '/usr/local/share/applications', os.path.expanduser('~/.local/share/applications')]
for d in dirs:
    for f in glob.glob(os.path.join(d,'*.desktop')):
        try:
            c=configparser.ConfigParser(interpolation=None, strict=False)
            c.read(f, encoding='utf-8')
            if 'Desktop Entry' not in c: continue
            e=c['Desktop Entry']
            if e.get('NoDisplay','false').lower()=='true' or e.get('Hidden','false').lower()=='true': continue
            name=e.get('Name','').strip(); execv=e.get('Exec','').strip(); icon=e.get('Icon','').strip()
            if not name or not execv: continue
            key=name.lower()+"|"+execv
            if key in seen: continue
            seen.add(key)
            apps.append({'name':name,'exec':execv,'icon':icon,'comment':e.get('Comment','').strip(),'keywords':e.get('Keywords','').strip(),'terminal':e.get('Terminal','false').lower()=='true'})
        except Exception:
            pass
apps.sort(key=lambda x:x['name'].lower())
print(json.dumps(apps))
`]
        stdout: StdioCollector {
            onStreamFinished: {
                try { win.allApps = JSON.parse(text || "[]") } catch (e) { win.allApps = [] }
                win.applyFilter()
            }
        }
    }
    Process { id: launchProc }
    function launchApp(app) {
        var cmd = String(app.exec || "").replace(/%[fFuUdDnNickvm]/g, "").trim()
        if (!cmd) return
        if (app.terminal) launchProc.command = ["sh","-c","kitty -e " + cmd]
        else launchProc.command = ["sh","-c", cmd]
        launchProc.running = true
        Config.launcherOpen = false
    }

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.30 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.launcherOpen = false } }

    Rectangle {
        width: Math.min(760, parent.width - 80)
        height: Math.min(600, parent.height - 100)
        anchors.centerIn: parent
        radius: Style.radius + 8
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.30)
        border.width: 1
        opacity: win.anim
        scale: 0.965 + 0.035 * win.anim

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 24; spacing: 16
            RowLayout {
                Layout.fillWidth: true; spacing: 12
                Rectangle { width: 40; height: 40; radius: 12; color: Style.c(Style.accent, 0.16)
                    Text { anchors.centerIn: parent; text: "󰀻"; font.pixelSize: 22; color: Style.accent } }
                ColumnLayout { Layout.fillWidth: true; spacing: 0
                    Text { text: "Launcher"; color: Style.text; font.pixelSize: 24; font.weight: Font.DemiBold }
                    Text { text: "Apps, commands, quick actions"; color: Style.textDim; font.pixelSize: 12 }
                }
                Text { text: filtered.length; color: Style.textDim; font.pixelSize: 12 }
            }

            Rectangle {
                Layout.fillWidth: true; height: 48; radius: 14
                color: Style.c(Style.surfaceAlt, 0.85)
                border.color: search.activeFocus ? Style.c(Style.accent, 0.55) : Style.c(Style.outline, 0.22)
                border.width: 1
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 10
                    Text { text: ""; color: Style.textDim; font.pixelSize: 14 }
                    TextField {
                        id: search
                        Layout.fillWidth: true
                        background: null; color: Style.text
                        placeholderText: "Search apps or type a command..."
                        placeholderTextColor: Style.textDim
                        font.pixelSize: 15
                        text: win.query
                        onTextChanged: win.query = text
                        Keys.onEscapePressed: Config.launcherOpen = false
                        Keys.onDownPressed: appList.incrementCurrentIndex()
                        Keys.onUpPressed: appList.decrementCurrentIndex()
                        Keys.onReturnPressed: {
                            if (appList.currentItem && appList.currentItem.appData) win.launchApp(appList.currentItem.appData)
                            else if (text.trim()) { launchProc.command = ["sh","-c",text.trim()]; launchProc.running=true; Config.launcherOpen=false }
                        }
                    }
                    Rectangle { visible: search.text.length > 0; width: 22; height: 22; radius: 11; color: Style.c(Style.surfaceHigh,0.8)
                        Text { anchors.centerIn: parent; text: "×"; color: Style.textDim }
                        MouseArea { anchors.fill: parent; onClicked: { win.query=""; search.forceActiveFocus() } } }
                }
            }

            ListView {
                id: appList
                Layout.fillWidth: true; Layout.fillHeight: true
                clip: true; spacing: 6; currentIndex: 0
                model: win.filtered
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    property var appData: modelData
                    width: ListView.view.width; height: 58; radius: 14
                    color: ListView.isCurrentItem || ma.containsMouse ? Style.c(Style.accent, 0.14) : Style.c(Style.surfaceAlt, 0.35)
                    border.color: ListView.isCurrentItem ? Style.c(Style.accent, 0.30) : "transparent"
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 14; spacing: 12
                        Rectangle {
                            width: 38; height: 38; radius: 12; color: Style.c(Style.surfaceHigh, 0.7)
                            Image {
                                anchors.centerIn: parent; width: 28; height: 28
                                source: win.iconSrc(modelData.icon)
                                sourceSize.width: 64; sourceSize.height: 64
                                fillMode: Image.PreserveAspectFit; smooth: true; asynchronous: true
                                visible: status === Image.Ready
                            }
                            Text { anchors.centerIn: parent; visible: !parent.children[0].visible; text: (modelData.name||"?")[0].toUpperCase(); color: Style.accent; font.bold: true; font.pixelSize: 16 }
                        }
                        ColumnLayout { Layout.fillWidth: true; spacing: 1
                            Text { text: modelData.name; color: Style.text; font.pixelSize: 14; font.weight: Font.Medium; elide: Text.ElideRight; Layout.fillWidth: true }
                            Text { text: modelData.comment || modelData.exec; color: Style.textDim; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true; maximumLineCount: 1 }
                        }
                        Rectangle { visible: row.ListView.isCurrentItem; width: 44; height: 24; radius: 8; color: Style.c(Style.accent,0.18)
                            Text { anchors.centerIn: parent; text: "Enter"; color: Style.accent; font.pixelSize: 10; font.weight: Font.Medium } }
                    }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onEntered: appList.currentIndex = index; onClicked: win.launchApp(modelData) }
                }
                Text { anchors.centerIn: parent; visible: !appList.count; text: win.query ? "No match — press Enter to run as command" : "Loading apps..."; color: Style.textDim }
            }
        }
    }
}
