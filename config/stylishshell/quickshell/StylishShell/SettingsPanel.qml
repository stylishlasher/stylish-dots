import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindowBase {
    id: win
    property var screen
    screen: win.screen
    ns: "stylish-settings"
    show: Config.settingsOpen
    anchors { top: true; bottom: true; left: true; right: true }
    Process { id: cmd }

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.22 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.settingsOpen = false } }
    Rectangle {
        width: Math.min(860, parent.width - 80); height: Math.min(620, parent.height - 100)
        anchors.centerIn: parent; radius: Style.radius + 6
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.35)
        opacity: win.anim; scale: 0.97 + 0.03 * win.anim

        RowLayout {
            anchors.fill: parent; anchors.margins: 20; spacing: 18

            Rectangle {
                Layout.preferredWidth: 220; Layout.fillHeight: true
                radius: Style.radius; color: Style.c(Style.surfaceAlt, 0.45)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 14; spacing: 8
                    Text { text: "Settings"; color: Style.text; font.pixelSize: 22; font.weight: Font.DemiBold }
                    Text { text: "StylishShell"; color: Style.textDim; font.pixelSize: 12 }
                    Rectangle { Layout.fillWidth: true; height: 1; color: Style.c(Style.outline, 0.2) }
                    Repeater { model: ["Appearance", "Bar", "Modules", "Wallpapers", "About"]
                        delegate: Rectangle { required property var modelData; required property int index
                            Layout.fillWidth: true; height: 36; radius: 10
                            property bool active: pageStack.currentIndex === index
                            color: active ? Style.c(Style.accent, 0.18) : (ma.containsMouse ? Style.c(Style.surfaceHigh, 0.5) : "transparent")
                            Text { anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 12; text: modelData; color: active ? Style.accent : Style.text; font.pixelSize: 13; font.weight: active ? Font.DemiBold : Font.Normal }
                            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: pageStack.currentIndex = index }
                        }
                    }
                    Item { Layout.fillHeight: true }
                    Text { text: "Config: ~/.config/stylishshell/config.json"; color: Style.textDim; font.pixelSize: 10; wrapMode: Text.Wrap; Layout.fillWidth: true }
                }
            }

            StackLayout {
                id: pageStack
                Layout.fillWidth: true; Layout.fillHeight: true
                currentIndex: 0

                ColumnLayout { spacing: 14
                    Text { text: "Appearance"; color: Style.text; font.pixelSize: 26; font.weight: Font.DemiBold }
                    Text { text: "Colors are driven by Matugen. Reapply a wallpaper to regenerate."; color: Style.textDim; wrapMode: Text.Wrap; Layout.fillWidth: true }
                    GridLayout { columns: 4; columnSpacing: 10; rowSpacing: 10; Layout.fillWidth: true
                        Repeater { model: [
                            {n:"Accent", c:Style.accent}, {n:"Accent 2", c:Style.accentAlt},
                            {n:"Surface", c:Style.surfaceAlt}, {n:"Text", c:Style.text}
                        ]; delegate: Rectangle { required property var modelData; Layout.fillWidth: true; height: 64; radius: 12; color: Style.c(Style.surfaceAlt,0.55)
                            Column { anchors.centerIn: parent; spacing: 6
                                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 24; height: 24; radius: 7; color: modelData.c; border.color: Style.c(Style.outline,0.3) }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.n; color: Style.textDim; font.pixelSize: 11 }
                            }
                        }}
                    }
                    SettingRow { label: "Corner radius"; value: String(Style.radius) }
                    SettingRow { label: "Bar opacity"; value: Math.round(Style.barAlpha*100) + "%" }
                    SettingRow { label: "Panel opacity"; value: Math.round(Style.panelAlpha*100) + "%" }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout { spacing: 14
                    Text { text: "Bar"; color: Style.text; font.pixelSize: 26; font.weight: Font.DemiBold }
                    SettingRow { label: "Position"; value: Config.get("bar.position","top") }
                    SettingRow { label: "Height"; value: String(Config.get("bar.height",38)) + "px" }
                    SettingRow { label: "Floating"; value: Config.get("bar.floating",true) ? "On" : "Off" }
                    Text { text: "Bar modules and layout are configurable in ~/.config/stylishshell/config.json."; color: Style.textDim; wrapMode: Text.Wrap; Layout.fillWidth: true }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout { spacing: 14
                    Text { text: "Modules"; color: Style.text; font.pixelSize: 26; font.weight: Font.DemiBold }
                    Repeater { model: ["launcher","notifications","quickSettings","media","clock","workspaces"]
                        delegate: Rectangle { required property var modelData; Layout.fillWidth: true; height: 44; radius: 12; color: Style.c(Style.surfaceAlt,0.45)
                            RowLayout { anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14
                                Text { text: modelData; color: Style.text; font.pixelSize: 13; Layout.fillWidth: true }
                                Text { text: Config.get("modules."+modelData, true) ? "Enabled" : "Disabled"; color: Config.get("modules."+modelData,true) ? Style.success : Style.textDim; font.pixelSize: 12 }
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout { spacing: 14
                    Text { text: "Wallpapers"; color: Style.text; font.pixelSize: 26; font.weight: Font.DemiBold }
                    Text { text: "Use the wallpaper picker or command: stylishshell-wallpaper set /path/image.jpg"; color: Style.textDim; wrapMode: Text.Wrap; Layout.fillWidth: true }
                    Rectangle { Layout.fillWidth: true; height: 44; radius: 12; color: openMa.containsMouse ? Style.c(Style.accent,0.2) : Style.c(Style.surfaceAlt,0.6)
                        Text { anchors.centerIn: parent; text: "Open Wallpaper Picker"; color: Style.text }
                        MouseArea { id: openMa; anchors.fill: parent; hoverEnabled: true; onClicked: { Config.settingsOpen = false; Config.wallpaperOpen = true } }
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout { spacing: 14
                    Text { text: "About StylishShell"; color: Style.text; font.pixelSize: 26; font.weight: Font.DemiBold }
                    Text { text: "A polished, configurable Quickshell desktop shell for Hyprland, with MangoWC/Niri best-effort support."; color: Style.textDim; wrapMode: Text.Wrap; Layout.fillWidth: true }
                    SettingRow { label: "Version"; value: "1.0" }
                    SettingRow { label: "Config"; value: "~/.config/stylishshell" }
                    SettingRow { label: "Matugen colors"; value: "~/.config/stylishshell/colors.json" }
                    Item { Layout.fillHeight: true }
                }
            }
        }
    }

    component SettingRow: Rectangle {
        property string label; property string value
        Layout.fillWidth: true; height: 42; radius: 12; color: Style.c(Style.surfaceAlt, 0.45)
        RowLayout { anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14
            Text { text: label; color: Style.text; font.pixelSize: 13; Layout.fillWidth: true }
            Text { text: value; color: Style.textDim; font.pixelSize: 12 }
        }
    }
}
