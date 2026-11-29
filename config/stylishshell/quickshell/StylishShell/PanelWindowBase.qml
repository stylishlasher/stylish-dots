import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property bool show: false
    property real anim: show ? 1 : 0
    property string ns: "stylish-panel"
    color: "transparent"
    visible: show || anim > 0.01
    WlrLayershell.namespace: ns
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: show ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    Behavior on anim { NumberAnimation { duration: Style.anim; easing.type: Easing.OutCubic } }
}
