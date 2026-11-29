pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    // Matugen-driven palette with polished defaults
    property string background: "#0f1117"
    property string surface: "#171923"
    property string surfaceAlt: "#1e2230"
    property string surfaceHigh: "#262b3d"
    property string surfacePop: "#1a1f2b"
    property string text: "#e7ebf4"
    property string textDim: "#98a3b8"
    property string accent: "#89b4fa"
    property string accentAlt: "#cba6f7"
    property string accentSoft: "#89b4fa33"
    property string accentText: "#0b1220"
    property string success: "#a6e3a1"
    property string warn: "#f9e2af"
    property string danger: "#f38ba8"
    property string outline: "#31394f"
    property string shadow: "#000000"

    property real radius: Config.get("theme.radius", 20)
    property real radiusSm: Math.max(8, radius - 8)
    property real radiusXs: Math.max(6, radius - 12)
    readonly property real animScale: Config.get("theme.animScale", 1.0)
    property int animFast: Math.round(140 * animScale)
    property int anim: Math.round(220 * animScale)
    property int animSlow: Math.round(360 * animScale)
    property string font: Config.get("theme.font", "Inter")
    property real barAlpha: Config.get("theme.barAlpha", 0.90)
    property real panelAlpha: Config.get("theme.panelAlpha", 0.96)

    function c(hex, a) {
        var h = String(hex).replace("#","")
        if (h.length === 8) h = h.slice(2)
        var r = parseInt(h.slice(0,2),16)/255
        var g = parseInt(h.slice(2,4),16)/255
        var b = parseInt(h.slice(4,6),16)/255
        return Qt.rgba(r,g,b,a === undefined ? 1 : a)
    }
    function apply(obj) {
        for (var k in obj) if (root.hasOwnProperty(k)) root[k] = obj[k]
        root.accentSoft = root.c(root.accent, 0.20)
    }
    function reload() { loader.running = true }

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
    Timer { id: reloadTimer; interval: 120; onTriggered: root.reload() }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: root.reload() }
    Component.onCompleted: root.reload()
}
