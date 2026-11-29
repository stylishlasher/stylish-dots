pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property string background: "#111318"
    property string surface: "#181c22"
    property string surfaceAlt: "#202633"
    property string surfaceHigh: "#273041"
    property string text: "#e5eaf4"
    property string textDim: "#9ba7be"
    property string accent: "#7aa2f7"
    property string accentAlt: "#bb9af7"
    property string accentText: "#0d1320"
    property string success: "#9ece6a"
    property string danger: "#f7768e"
    property string outline: "#39465d"
    property real radius: 18
    property int anim: 180

    function apply(obj) {
        for (var k in obj) if (root.hasOwnProperty(k)) root[k] = obj[k]
    }

    Process {
        id: loader
        command: ["sh", "-c", "cat ~/.config/stylishshell/colors.json 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                var t = text.trim(); if (!t) return
                try { root.apply(JSON.parse(t)) } catch (e) {}
            }
        }
    }
    Timer { interval: 2500; running: true; repeat: true; onTriggered: loader.running = true }
    Component.onCompleted: loader.running = true
}
