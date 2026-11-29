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
    property string mode: Config.launcherMode || "apps"
    property var allApps: []
    property var clipItems: []
    property var emojiItems: []
    property var filtered: []
    screen: win.screen
    ns: "stylish-launcher"
    show: Config.launcherOpen
    anchors { top: true; bottom: true; left: true; right: true }

    function refreshApps() { appsProc.running = true }
    function refreshClip() { clipProc.command = ["bash","-c","cliphist list 2>/dev/null | head -60"]; clipProc.running = true }
    function refreshEmoji() {
        var list = ["😀 grin","😂 joy","🤣 rofl","😊 smile","😍 heart eyes","🥰 love","😎 cool","🤔 think","😅 sweat","😭 cry","😡 angry","👍 thumbs up","👎 thumbs down","🙏 pray","👏 clap","🔥 fire","✨ sparkles","💯 hundred","🎉 party","❤️ heart","💔 broken heart","✅ check","❌ cross","⚡ zap","⭐ star","🚀 rocket","💡 idea","🎵 music","📌 pin","🐛 bug","💻 laptop","📁 folder","🔒 lock","🔑 key","☕ coffee","🍕 pizza","🧠 brain","👀 eyes","💀 skull","🤝 handshake","🫡 salute","🫠 melt","😴 sleep","🤷 shrug","🫂 hug","🌙 moon","☀️ sun","🌈 rainbow","💤 zzz","📝 memo"];
        emojiItems = list.map(function(s){ var i=s.indexOf(" "); return {name:s.slice(i+1), emoji:s.slice(0,i), text:s.slice(0,i)+" "+s.slice(i+1)} });
    }
    function iconSrc(icon) {
        if (!icon) return ""
        var s = String(icon)
        if (s.indexOf("file://") === 0) return s
        if (s.indexOf("/") === 0) return "file://" + s
        var p = Quickshell.iconPath(s, true)
        if (p) return p.indexOf("/") === 0 ? "file://" + p : p
        p = Quickshell.iconPath(s, false)
        if (p) return p.indexOf("/") === 0 ? "file://" + p : p
        return ""
    }
    function applyFilter() {
        var q = query.toLowerCase().trim()
        var src = mode === "apps" ? allApps : (mode === "clipboard" ? clipItems : emojiItems)
        var out = []
        for (var i = 0; i < src.length; i++) {
            var a = src[i]
            var hay = mode === "apps"
                ? (a.name + " " + (a.comment||"") + " " + (a.keywords||"") + " " + (a.exec||"")).toLowerCase()
                : (mode === "clipboard" ? String(a.text||"").toLowerCase() : String(a.text||"").toLowerCase())
            if (!q || hay.indexOf(q) !== -1) out.push(a)
        }
        filtered = out.slice(0, 60)
    }
    onQueryChanged: applyFilter()
    onModeChanged: { query = ""; applyFilter(); if (mode === "clipboard") refreshClip(); if (mode === "emoji") refreshEmoji() }
    onShowChanged: {
        if (show) {
            mode = Config.launcherMode || "apps"
            if (mode === "apps") refreshApps()
            if (mode === "clipboard") refreshClip()
            if (mode === "emoji") refreshEmoji()
            query = ""; applyFilter(); search.forceActiveFocus()
        }
    }
    Connections { target: Config; function onLauncherModeChanged() { if (win.show) { win.mode = Config.launcherMode || "apps"; win.query=""; win.applyFilter(); if (win.mode==="clipboard") win.refreshClip(); if (win.mode==="emoji") win.refreshEmoji(); search.forceActiveFocus() } } }

    Process {
        id: appsProc
        command: ["python3", "-c", `
import json,glob,os,configparser
apps=[]; seen=set()
home=os.path.expanduser('~')
dirs=['/usr/share/applications','/usr/local/share/applications','/var/lib/flatpak/exports/share/applications',home+'/.local/share/applications',home+'/.local/share/flatpak/exports/share/applications']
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
    Process {
        id: clipProc
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = String(text || "").split("\n").filter(function(l){ return l.trim().length > 0 })
                win.clipItems = lines.map(function(l){ var m=l.match(/^(\S+)\s+(.*)$/); return {id:m?m[1]:l, text:m?m[2]:l} })
                if (win.mode === "clipboard") win.applyFilter()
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
    function pickItem(item) {
        if (mode === "apps") return launchApp(item)
        if (mode === "clipboard") {
            launchProc.command = ["bash","-c","cliphist decode " + String(item.id).replace(/[^0-9]/g,"") + " | wl-copy"]
            launchProc.running = true
            Config.launcherOpen = false
            return
        }
        if (mode === "emoji") {
            launchProc.command = ["bash","-c","printf %s " + JSON.stringify(item.emoji) + " | wl-copy"]
            launchProc.running = true
            Config.launcherOpen = false
        }
    }

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.30 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.launcherOpen = false } }

    Rectangle {
        width: Math.min(860, parent.width - 60)
        height: Math.min(680, parent.height - 80)
        anchors.centerIn: parent
        radius: Style.radius + 8
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.30)
        border.width: 1
        opacity: win.anim
        scale: 0.965 + 0.035 * win.anim
        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 24; spacing: 14
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Repeater {
                    model: [{id:"apps",l:"Apps",i:"󰀻"},{id:"clipboard",l:"Clipboard",i:"󰅌"},{id:"emoji",l:"Emoji",i:"󰞅"}]
                    delegate: Rectangle {
                        required property var modelData
                        property bool active: win.mode === modelData.id
                        width: tabRow.implicitWidth + 24; height: 34; radius: 10
                        color: active ? Style.c(Style.accent, 0.18) : (tabMa.containsMouse ? Style.c(Style.surfaceHigh,0.6) : "transparent")
                        border.color: active ? Style.c(Style.accent,0.25) : "transparent"
                        Row { id: tabRow; anchors.centerIn: parent; spacing: 6
                            Text { text: modelData.i; color: active ? Style.accent : Style.textDim; font.pixelSize: 13 }
                            Text { text: modelData.l; color: active ? Style.text : Style.textDim; font.pixelSize: 12; font.weight: Font.Medium }
                        }
                        MouseArea { id: tabMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Config.launcherMode = modelData.id; win.mode = modelData.id } }
                    }
                }
                Item { Layout.fillWidth: true }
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
                        placeholderText: win.mode === "apps" ? "Search apps or type a command..." : (win.mode === "clipboard" ? "Search clipboard..." : "Search emoji...")
                        placeholderTextColor: Style.textDim
                        font.pixelSize: 15
                        text: win.query
                        onTextChanged: win.query = text
                        Keys.onEscapePressed: Config.launcherOpen = false
                        Keys.onDownPressed: appList.incrementCurrentIndex()
                        Keys.onUpPressed: appList.decrementCurrentIndex()
                        Keys.onReturnPressed: {
                            if (appList.currentItem && appList.currentItem.appData) win.pickItem(appList.currentItem.appData)
                            else if (win.mode === "apps" && text.trim()) { launchProc.command = ["sh","-c",text.trim()]; launchProc.running=true; Config.launcherOpen=false }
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
                    width: ListView.view.width; height: win.mode === "emoji" ? 48 : 58; radius: 14
                    color: ListView.isCurrentItem || ma.containsMouse ? Style.c(Style.accent, 0.14) : Style.c(Style.surfaceAlt, 0.35)
                    border.color: ListView.isCurrentItem ? Style.c(Style.accent, 0.30) : "transparent"
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 14; spacing: 12
                        Rectangle {
                            visible: win.mode !== "clipboard"
                            width: 38; height: 38; radius: 12; color: Style.c(Style.surfaceHigh, 0.7)
                            Image {
                                anchors.centerIn: parent; width: 28; height: 28
                                source: win.mode === "apps" ? win.iconSrc(modelData.icon) : ""
                                sourceSize.width: 64; sourceSize.height: 64
                                fillMode: Image.PreserveAspectFit; smooth: true; asynchronous: true
                                visible: win.mode === "apps" && status === Image.Ready
                            }
                            Text { anchors.centerIn: parent; visible: win.mode === "emoji" || (win.mode === "apps" && !parent.children[0].visible)
                                text: win.mode === "emoji" ? (modelData.emoji||"") : (modelData.name||"?")[0].toUpperCase()
                                color: win.mode === "emoji" ? Style.text : Style.accent; font.bold: win.mode !== "emoji"; font.pixelSize: win.mode === "emoji" ? 22 : 16 }
                        }
                        ColumnLayout { Layout.fillWidth: true; spacing: 1
                            Text { text: win.mode === "apps" ? modelData.name : (win.mode === "clipboard" ? (modelData.text||"") : (modelData.name||"")); color: Style.text; font.pixelSize: 14; font.weight: Font.Medium; elide: Text.ElideRight; Layout.fillWidth: true; maximumLineCount: 1 }
                            Text { visible: win.mode !== "emoji"; text: win.mode === "apps" ? (modelData.comment || modelData.exec) : "Clipboard item"; color: Style.textDim; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true; maximumLineCount: 1 }
                        }
                        Rectangle { visible: row.ListView.isCurrentItem; width: 44; height: 24; radius: 8; color: Style.c(Style.accent,0.18)
                            Text { anchors.centerIn: parent; text: "Enter"; color: Style.accent; font.pixelSize: 10; font.weight: Font.Medium } }
                    }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onEntered: appList.currentIndex = index; onClicked: win.pickItem(modelData) }
                }
                Text { anchors.centerIn: parent; visible: !appList.count; text: win.mode === "apps" ? (win.query ? "No match — press Enter to run as command" : "Loading apps...") : "No results"; color: Style.textDim }
            }
        }
    }
}
