import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindowBase {
    id: win
    property var screen
    screen: win.screen
    ns: "stylish-cheatsheet"
    show: Config.cheatsheetOpen
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.keyboardFocus: show ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.22 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.cheatsheetOpen = false } }
    Rectangle {
        width: Math.min(920, parent.width - 80)
        height: Math.min(620, parent.height - 100)
        anchors.centerIn: parent; radius: 24
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.2)
        opacity: win.anim; scale: 0.98 + 0.02 * win.anim
        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 24; spacing: 14
            RowLayout { Layout.fillWidth: true
                Text { text: "Keybinds"; color: Style.text; font.pixelSize: 28; font.weight: Font.DemiBold; Layout.fillWidth: true }
                Text { text: "Press the same key again to close"; color: Style.textDim; font.pixelSize: 12 }
            }
            GridLayout {
                Layout.fillWidth: true; Layout.fillHeight: true
                columns: 2; columnSpacing: 20; rowSpacing: 8
                Repeater { model: [
                    ["Super+Space","Launcher"], ["Super+V","Clipboard"], ["Super+.","Emoji picker"],
                    ["Super+D","Dashboard"], ["Super+A","Sidebar"],
                    ["Super+N","Notifications"], ["Super+S","Settings"], ["Super+W","Wallpaper picker"],
                    ["Super+G","Widgets panel"], ["Super+Shift+G","Game panel"], ["Super+/","This cheatsheet"], ["Super+Escape","Power menu"],
                    ["Super+Return","Terminal"], ["Super+Q","Close window"], ["Super+E","File manager"],
                    ["Super+1..0","Workspaces"], ["Super+Shift+1..0","Move window to workspace"],
                    ["Super+Wheel","Switch workspaces"], ["Super+LMB","Move window"], ["Super+RMB","Resize window"],
                    ["Fn+F1","Mute"], ["Fn+F2","Volume down"], ["Fn+F3","Volume up"],
                    ["Fn+F4","Play/Pause"], ["Fn+F5","Previous"], ["Fn+F6","Next"],
                    ["Print","Screenshot region"], ["Shift+Print","Screenshot full"]
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true; height: 34; radius: 10; color: Style.c(Style.surfaceAlt, 0.35)
                    RowLayout { anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                        Rectangle { Layout.preferredWidth: Math.min(180, keyText.implicitWidth+16); height: 24; radius: 8; color: Style.c(Style.surfaceHigh, 0.7); border.color: Style.c(Style.outline,0.12)
                            Text { id: keyText; anchors.centerIn: parent; text: modelData[0]; color: Style.text; font.pixelSize: 11; font.family: "monospace" } }
                        Text { text: modelData[1]; color: Style.textDim; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideRight } }
                } }
            }
        }
    }
}
