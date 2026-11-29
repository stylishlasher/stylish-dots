import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Row {
    id: root
    spacing: 4
    property var barWindow

    Repeater {
        model: SystemTray.items
        delegate: Rectangle {
            id: itemRoot
            required property SystemTrayItem modelData
            width: 28; height: 28; radius: 9
            color: ma.containsMouse ? Style.c(Style.surfaceHigh, 0.8) : "transparent"
            border.color: ma.containsMouse ? Style.c(Style.outline, 0.1) : "transparent"

            IconImage {
                anchors.centerIn: parent
                width: 16; height: 16
                source: itemRoot.modelData.icon
                asynchronous: true
            }

            MouseArea {
                id: ma
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    if (mouse.button === Qt.LeftButton) itemRoot.modelData.activate()
                    else if (mouse.button === Qt.MiddleButton) itemRoot.modelData.secondaryActivate()
                    else if (mouse.button === Qt.RightButton) menu.open()
                }
                onWheel: (wheel) => itemRoot.modelData.scroll(wheel.angleDelta.y, false)
            }

            QsMenuAnchor {
                id: menu
                menu: itemRoot.modelData.menu
                anchor.window: root.barWindow
                anchor.rect.x: itemRoot.mapToItem(root.barWindow.contentItem, 0, 0).x
                anchor.rect.y: itemRoot.mapToItem(root.barWindow.contentItem, 0, itemRoot.height).y
                anchor.rect.width: itemRoot.width
                anchor.rect.height: itemRoot.height
                anchor.edges: Edges.Bottom
            }
        }
    }
}
