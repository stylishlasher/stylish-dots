import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

Scope {
    id: root
    property bool locked: false

    PamContext {
        id: pam
        onCompleted: (result) => {
            if (result === PamResult.Success) {
                root.locked = false;
                lock.locked = false;
            } else {
                for (var i=0;i<lock.surfaces.values.length;i++){ var srf=lock.surfaces.values[i]; if(srf && srf.showError) srf.showError(); }
                pam.start();
            }
        }
    }

    WlSessionLock {
        id: lock
        locked: root.locked
        WlSessionLockSurface {
            id: surface
            color: "transparent"

            property string password: ""
            property bool unlockError: false
            function showError() { unlockError = true; shakeAnim.restart(); passField.text = ""; surface.password = "" }

            Rectangle { anchors.fill: parent; color: Style.c(Style.background, 0.92) }
            Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0.0; color: Style.c(Style.accent, 0.08) } GradientStop { position: 1.0; color: Style.c("#000000", 0.25) } } }

            ColumnLayout {
                id: centerCol
                anchors.centerIn: parent
                spacing: 18

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(new Date(), "HH:mm")
                    color: Style.text
                    font.pixelSize: 88
                    font.weight: Font.Light
                    Timer { interval: 10000; running: lock.locked; repeat: true; triggeredOnStart: true; onTriggered: parent.text = Qt.formatDateTime(new Date(), "HH:mm") }
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(new Date(), "dddd, d MMMM")
                    color: Style.c(Style.text, 0.75)
                    font.pixelSize: 18
                }
                Item { height: 20 }

                Rectangle {
                    id: passBox
                    Layout.alignment: Qt.AlignHCenter
                    width: 320; height: 52; radius: 26
                    color: Style.c(Style.surface, 0.72)
                    border.color: passField.activeFocus ? Style.c(Style.accent, 0.7) : Style.c(Style.outline, 0.25)
                    border.width: 1
                    SequentialAnimation {
                        id: shakeAnim
                        NumberAnimation { target: passBox; property: "x"; to: passBox.x + 10; duration: 50 }
                        NumberAnimation { target: passBox; property: "x"; to: passBox.x - 10; duration: 50 }
                        NumberAnimation { target: passBox; property: "x"; to: passBox.x + 6; duration: 40 }
                        NumberAnimation { target: passBox; property: "x"; to: passBox.x; duration: 40 }
                    }
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 20; anchors.rightMargin: 16; spacing: 10
                        Text { text: "󰌾"; color: Style.textDim; font.pixelSize: 16 }
                        TextInput {
                            id: passField
                            Layout.fillWidth: true
                            color: Style.text
                            font.pixelSize: 15
                            echoMode: TextInput.Password
                            verticalAlignment: TextInput.AlignVCenter
                            focus: lock.locked
                            onAccepted: {
                                if (text.length === 0) return;
                                surface.unlockError = false;
                                pam.respond(text);
                                text = "";
                            }
                            Text { anchors.verticalCenter: parent.verticalCenter; visible: !parent.text && !parent.activeFocus; text: "Password"; color: Style.textDim; font.pixelSize: 14 }
                        }
                    }
                }
                Text {
                    id: errText
                    Layout.alignment: Qt.AlignHCenter
                    text: "Wrong password"
                    color: Style.danger
                    font.pixelSize: 13
                    visible: surface.unlockError
                }
            }

            Text {
                anchors.bottom: parent.bottom; anchors.bottomMargin: 40; anchors.horizontalCenter: parent.horizontalCenter
                text: "Press Enter to unlock"
                color: Style.c(Style.textDim, 0.7)
                font.pixelSize: 12
            }
        }
    }

    function lockNow() {
        if (locked) return;
        locked = true;
        lock.locked = true;
        pam.start();
    }

}
