import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    required property var screen
    property var notifServer
    screen: win.screen
    anchors { top: true; right: true }
    margins.top: 52; margins.right: 12
    implicitWidth: 360; implicitHeight: col.implicitHeight + 20
    color: "transparent"
    visible: popupModel.count > 0
    WlrLayershell.namespace: "stylish-toast"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region { item: col }

    ListModel { id: popupModel }
    property bool serverReady: notifServer !== null && notifServer !== undefined
    Connections {
        target: win.serverReady ? notifServer : null
        ignoreUnknownSignals: true
        function onNotification(notification) {
            popupModel.insert(0, { summary: notification.summary || "", body: notification.body || "", app: notification.appName || "Notification" })
            if (popupModel.count > 4) popupModel.remove(popupModel.count - 1)
            ttl.restart()
        }
    }
    Timer { id: ttl; interval: 4500; onTriggered: popupModel.clear() }

    Column {
        id: col
        width: parent.width; spacing: 8
        Repeater {
            model: popupModel
            delegate: Rectangle {
                required property var model
                width: col.width; height: c.implicitHeight + 20; radius: 14
                color: Style.c(Style.surface, Style.panelAlpha)
                border.color: Style.c(Style.outline, 0.25)
                ColumnLayout {
                    id: c; anchors.fill: parent; anchors.margins: 12; spacing: 3
                    Text { text: model.app; color: Style.accent; font.pixelSize: 10; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                    Text { text: model.summary; color: Style.text; font.pixelSize: 13; font.weight: Font.Medium; wrapMode: Text.Wrap; Layout.fillWidth: true; maximumLineCount: 2; elide: Text.ElideRight }
                    Text { visible: !!model.body; text: model.body; color: Style.textDim; font.pixelSize: 11; wrapMode: Text.Wrap; Layout.fillWidth: true; maximumLineCount: 2; elide: Text.ElideRight }
                }
            }
        }
    }
}
