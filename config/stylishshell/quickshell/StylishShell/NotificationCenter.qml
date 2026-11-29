import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindowBase {
    id: win
    property var screen
    property var notifServer
    screen: win.screen
    ns: "stylish-notifications"
    show: Config.notificationsOpen
    anchors { top: true; right: true }
    margins.top: 54; margins.right: 12
    implicitWidth: 390; implicitHeight: 560
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        radius: Style.radius + 2
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.28)
        opacity: win.anim
        scale: 0.985 + 0.015 * win.anim
        transformOrigin: Item.TopRight

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 16; spacing: 12
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout { Layout.fillWidth: true; spacing: 0
                    Text { text: "Notifications"; color: Style.text; font.pixelSize: 20; font.weight: Font.DemiBold }
                    Text { text: (notifServer ? notifServer.trackedNotifications.values.length : 0) + " active"; color: Style.textDim; font.pixelSize: 11 }
                }
                Rectangle {
                    width: 72; height: 32; radius: 10
                    color: clearMa.containsMouse ? Style.c(Style.accent, 0.18) : Style.c(Style.surfaceAlt, 0.75)
                    border.color: Style.c(Style.outline, 0.1)
                    Text { anchors.centerIn: parent; text: "Clear all"; color: Style.text; font.pixelSize: 11 }
                    MouseArea { id: clearMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: {
                        if (!notifServer) return
                        var list = notifServer.trackedNotifications.values.slice()
                        for (var i = list.length - 1; i >= 0; i--) list[i].dismiss()
                    }}
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Style.c(Style.outline, 0.15) }

            ListView {
                id: list
                Layout.fillWidth: true; Layout.fillHeight: true
                model: notifServer ? notifServer.trackedNotifications : null
                spacing: 8; clip: true
                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    implicitHeight: body.implicitHeight + 24
                    radius: 14
                    color: Style.c(Style.surfaceAlt, 0.65)
                    border.color: Style.c(Style.outline, 0.1)
                    ColumnLayout {
                        id: body; anchors.fill: parent; anchors.margins: 14; spacing: 5
                        RowLayout { Layout.fillWidth: true
                            Text { text: modelData.appName || "Notification"; color: Style.accent; font.pixelSize: 11; font.weight: Font.DemiBold; Layout.fillWidth: true; elide: Text.ElideRight }
                            Text { text: "Dismiss"; color: dismissMa.containsMouse ? Style.text : Style.textDim; font.pixelSize: 10
                                MouseArea { id: dismissMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: modelData.dismiss() } }
                        }
                        Text { text: modelData.summary || ""; color: Style.text; font.pixelSize: 13; font.weight: Font.Medium; wrapMode: Text.Wrap; Layout.fillWidth: true; visible: text.length > 0 }
                        Text { visible: !!modelData.body; text: modelData.body || ""; color: Style.textDim; font.pixelSize: 12; wrapMode: Text.Wrap; Layout.fillWidth: true; maximumLineCount: 5; elide: Text.ElideRight }
                        Flow {
                            Layout.fillWidth: true; spacing: 6; visible: modelData.actions && modelData.actions.length > 0
                            Repeater {
                                model: modelData.actions || []
                                delegate: Rectangle {
                                    required property var modelData
                                    width: actionText.implicitWidth + 16; height: 28; radius: 8
                                    color: actMa.containsMouse ? Style.c(Style.accent, 0.2) : Style.c(Style.surfaceHigh, 0.7)
                                    Text { id: actionText; anchors.centerIn: parent; text: modelData.text || "Action"; color: Style.text; font.pixelSize: 11 }
                                    MouseArea { id: actMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: modelData.invoke() }
                                }
                            }
                        }
                    }
                }
                Text { anchors.centerIn: parent; visible: list.count === 0; text: "No notifications"; color: Style.textDim; font.pixelSize: 14 }
            }
        }
    }
}
