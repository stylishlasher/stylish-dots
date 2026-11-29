pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var cfg: ({})
    property bool launcherOpen: false
    property bool settingsOpen: false
    property bool notificationsOpen: false
    property bool wallpaperOpen: false
    property bool powerOpen: false
    property bool dashboardOpen: false
    property string wallpaperPath: ""

    function get(path, fallback) {
        var parts = String(path).split("."), cur = cfg
        for (var i = 0; i < parts.length; i++) {
            if (cur && cur[parts[i]] !== undefined) cur = cur[parts[i]]
            else return fallback
        }
        return cur
    }
    function set(path, value) {
        var parts = String(path).split("."), cur = cfg
        for (var i = 0; i < parts.length - 1; i++) {
            if (!cur[parts[i]] || typeof cur[parts[i]] !== "object") cur[parts[i]] = {}
            cur = cur[parts[i]]
        }
        cur[parts[parts.length - 1]] = value
        cfg = JSON.parse(JSON.stringify(cfg))
        save()
    }
    function toggle(name) {
        var was = root[name + "Open"]
        closePanels()
        root[name + "Open"] = !was
    }
    function closePanels() {
        launcherOpen = settingsOpen = notificationsOpen = wallpaperOpen = powerOpen = dashboardOpen = false
    }

    function load() { loader.running = true }
    Process {
        id: loader
        command: ["sh", "-c", "cat ~/.config/stylishshell/config.json 2>/dev/null || echo '{}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.cfg = JSON.parse(text) } catch (e) { root.cfg = {} }
                root.wallpaperPath = String(root.get("wallpaper.path", ""))
                if (root.wallpaperPath.indexOf("~/") === 0)
                    root.wallpaperPath = Quickshell.env("HOME") + root.wallpaperPath.slice(1)
            }
        }
    }
    FileView {
        path: Quickshell.env("HOME") + "/.config/stylishshell/config.json"
        watchChanges: true
        onFileChanged: reloadTimer.restart()
        onLoaded: root.load()
    }
    Timer { id: reloadTimer; interval: 120; onTriggered: root.load() }
    Component.onCompleted: root.load()

    function save() {
        saver.command = ["python3", "-c", "import json,os,sys\np=os.path.expanduser('~/.config/stylishshell/config.json')\nos.makedirs(os.path.dirname(p),exist_ok=True)\njson.dump(json.loads(sys.argv[1]),open(p,'w'),indent=2,ensure_ascii=False)\n", JSON.stringify(cfg)]
        saver.running = true
    }
    Process { id: saver }
}
