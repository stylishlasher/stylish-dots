import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property var screen
    property string label: "Volume"
    property real value: 0.5
    property bool shown: false
    screen: win.screen
    anchors.bottom: true
    margins.bottom: 80
    implicitWidth: 280; implicitHeight: 64
    color: "transparent"
    visible: shown
    WlrLayershell.namespace: "stylish-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    Timer { id: hideT; interval: 1400; onTriggered: win.shown = false }
    function show(l, v) { label = l; value = Math.max(0, Math.min(1, v)); shown = true; hideT.restart() }

    Rectangle {
        anchors.fill: parent; radius: 18; color: Style.surface; border.color: Qt.rgba(1,1,1,0.08)
        Column {
            anchors.centerIn: parent; width: parent.width - 36; spacing: 8
            Text { text: win.label; color: Style.text; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter }
            Rectangle {
                width: parent.width; height: 8; radius: 4; color: Style.surfaceAlt
                Rectangle { width: parent.width * win.value; height: parent.height; radius: 4; color: Style.accent }
            }
        }
    }
}
