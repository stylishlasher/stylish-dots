import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

PanelWindow {
    id: win
    property var screen
    property var notifServer
    screen: win.screen
    anchors { top: true; right: true }
    margins.top: 52; margins.right: 12
    implicitWidth: 360; implicitHeight: 460
    color: "transparent"
    visible: Config.notificationsOpen
    WlrLayershell.namespace: "stylish-notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    Rectangle {
        anchors.fill: parent; radius: 20; color: Style.surface; border.color: Qt.rgba(1,1,1,0.08)
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 16; spacing: 10
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Notifications"; color: Style.text; font.pixelSize: 20; font.weight: Font.DemiBold; Layout.fillWidth: true }
                Rectangle {
                    width: 64; height: 28; radius: 8; color: clearMa.containsMouse ? Style.surfaceHigh : Style.surfaceAlt
                    Text { anchors.centerIn: parent; text: "Clear"; color: Style.textDim; font.pixelSize: 12 }
                    MouseArea { id: clearMa; anchors.fill: parent; hoverEnabled: true; onClicked: { for (let i = notifServer.trackedNotifications.count - 1; i >= 0; i--) notifServer.trackedNotifications.get(i).dismiss() } }
                }
            }
            ListView {
                Layout.fillWidth: true; Layout.fillHeight: true
                model: notifServer ? notifServer.trackedNotifications : null
                spacing: 8; clip: true
                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width; height: col.implicitHeight + 20; radius: 14; color: Style.surfaceAlt
                    ColumnLayout {
                        id: col; anchors.fill: parent; anchors.margins: 10; spacing: 4
                        Text { text: modelData.appName || "Notification"; color: Style.accent; font.pixelSize: 11; font.weight: Font.DemiBold }
                        Text { text: modelData.summary || ""; color: Style.text; font.pixelSize: 13; wrapMode: Text.Wrap; Layout.fillWidth: true }
                        Text { visible: !!modelData.body; text: modelData.body || ""; color: Style.textDim; font.pixelSize: 12; wrapMode: Text.Wrap; Layout.fillWidth: true }
                    }
                    MouseArea { anchors.fill: parent; onClicked: modelData.dismiss() }
                }
                Text { anchors.centerIn: parent; visible: !parent.count; text: "No notifications"; color: Style.textDim }
            }
        }
    }
}
