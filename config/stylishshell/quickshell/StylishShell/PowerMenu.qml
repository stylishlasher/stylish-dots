import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindowBase {
    id: win
    property var screen
    screen: win.screen
    ns: "stylish-powermenu"
    show: Config.powerOpen
    anchors { top: true; bottom: true; left: true; right: true }
    Process { id: cmd }

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.38 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.powerOpen = false } }

    Column {
        anchors.centerIn: parent; spacing: 22
        opacity: win.anim; scale: 0.96 + 0.04 * win.anim
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Power"; color: Style.text; font.pixelSize: 30; font.weight: Font.DemiBold }
        Row {
            spacing: 18
            Repeater {
                model: [
                    {l:"Lock", i:"󰌾", c:["loginctl","lock-session"]},
                    {l:"Suspend", i:"󰤄", c:["systemctl","suspend"]},
                    {l:"Logout", i:"󰍃", c:["sh","-c","hyprctl dispatch exit 2>/dev/null || niri msg action quit 2>/dev/null || loginctl terminate-user $USER"]},
                    {l:"Reboot", i:"󰜉", c:["systemctl","reboot"]},
                    {l:"Shutdown", i:"⏻", c:["systemctl","poweroff"], danger:true}
                ]
                delegate: Rectangle {
                    required property var modelData
                    width: 118; height: 118; radius: 24
                    color: ma.containsMouse ? (modelData.danger ? Style.c(Style.danger,0.22) : Style.c(Style.accent,0.2)) : Style.c(Style.surface,0.95)
                    border.color: ma.containsMouse ? (modelData.danger ? Style.c(Style.danger,0.5) : Style.c(Style.accent,0.45)) : Style.c(Style.outline,0.25)
                    scale: ma.containsMouse ? 1.03 : 1
                    Behavior on scale { NumberAnimation { duration: 120 } }
                    Column { anchors.centerIn: parent; spacing: 10
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.i; color: modelData.danger ? Style.danger : Style.accent; font.pixelSize: 30 }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.l; color: Style.text; font.pixelSize: 13; font.weight: Font.Medium }
                    }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: { cmd.command = modelData.c; cmd.running = true; Config.powerOpen = false } }
                }
            }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Esc or click outside to close"; color: Style.textDim; font.pixelSize: 12 }
    }
}
