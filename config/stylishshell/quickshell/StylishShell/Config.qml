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
    property string wallpaperPath: ""

    function get(path, fallback) {
        var parts = path.split("."), cur = cfg
        for (var i = 0; i < parts.length; i++) {
            if (cur && cur[parts[i]] !== undefined) cur = cur[parts[i]]
            else return fallback
        }
        return cur
    }

    Process {
        id: loader
        command: ["sh", "-c", "cat ~/.config/stylishshell/config.json 2>/dev/null || echo '{}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.cfg = JSON.parse(text) } catch (e) { root.cfg = {} }
                root.wallpaperPath = root.get("wallpaper.path", "")
                if (root.wallpaperPath.indexOf("~/") === 0)
                    root.wallpaperPath = Quickshell.env("HOME") + root.wallpaperPath.slice(1)
            }
        }
    }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: loader.running = true }
    Component.onCompleted: loader.running = true

    function save() {
        saver.command = ["python3", "-c", "import json,os,sys; p=os.path.expanduser('~/.config/stylishshell/config.json'); os.makedirs(os.path.dirname(p),exist_ok=True); json.dump(json.loads(sys.argv[1]),open(p,'w'),indent=2)", JSON.stringify(cfg)]
        saver.running = true
    }
    Process { id: saver }
}
