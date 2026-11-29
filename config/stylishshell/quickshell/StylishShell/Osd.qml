import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindowBase {
    id: win
    property var screen
    property string label: "Volume"
    property string icon: "󰕾"
    property real value: 0.5
    screen: win.screen
    ns: "stylish-osd"
    show: shown
    property bool shown: false
    anchors.bottom: true
    margins.bottom: 84
    implicitWidth: 320; implicitHeight: 72
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region { item: bg }

    function display(l, v, i) { label = l; value = Math.max(0, Math.min(1, v)); if (i) icon = i; shown = true; hideT.restart() }
    Timer { id: hideT; interval: 1500; onTriggered: win.shown = false }

    Rectangle {
        id: bg
        anchors.centerIn: parent
        width: 300; height: 56; radius: Style.radius
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.3)
        opacity: win.anim
        y: 8 * (1 - win.anim)
        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 12
            Text { text: win.icon; color: Style.accent; font.pixelSize: 20 }
            ColumnLayout { Layout.fillWidth: true; spacing: 5
                RowLayout { Layout.fillWidth: true
                    Text { text: win.label; color: Style.text; font.pixelSize: 12; font.weight: Font.Medium; Layout.fillWidth: true }
                    Text { text: Math.round(win.value * 100) + "%"; color: Style.textDim; font.pixelSize: 11 }
                }
                Rectangle {
                    Layout.fillWidth: true; height: 6; radius: 3; color: Style.c(Style.surfaceAlt, 0.9)
                    Rectangle { width: parent.width * win.value; height: parent.height; radius: 3; color: Style.accent
                        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } } }
                }
            }
        }
    }
}
