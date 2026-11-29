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
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: ns
    WlrLayershell.layer: WlrLayer.Overlay
    property int kbdFocus: show ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.keyboardFocus: kbdFocus
    Behavior on anim { NumberAnimation { duration: Style.anim; easing.type: Easing.OutCubic } }
}
