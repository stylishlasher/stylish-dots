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
    property int page: 0
    Process { id: cmd }

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.28 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.settingsOpen = false } }

    Rectangle {
        id: panel
        width: Math.min(980, parent.width - 72); height: Math.min(680, parent.height - 80)
        anchors.centerIn: parent; radius: 28
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.22)
        opacity: win.anim; scale: 0.975 + 0.025 * win.anim
        MouseArea { anchors.fill: parent } // block outside-close through panel

        RowLayout {
            anchors.fill: parent; spacing: 0

            // Navigation rail
            Rectangle {
                Layout.preferredWidth: 220; Layout.fillHeight: true
                color: Style.c(Style.surfaceAlt, 0.28)
                clip: true

                Column {
                    anchors.fill: parent; anchors.margins: 16; spacing: 4
                    Row {
                        width: parent.width; spacing: 10; height: 40
                        Rectangle { width: 36; height: 36; radius: 10; color: Style.c(Style.accent, 0.16); anchors.verticalCenter: parent.verticalCenter
                            Text { anchors.centerIn: parent; text: "󰒓"; color: Style.accent; font.pixelSize: 18 } }
                        Column { anchors.verticalCenter: parent.verticalCenter; spacing: 0
                            Text { text: "Settings"; color: Style.text; font.pixelSize: 18; font.weight: Font.DemiBold }
                            Text { text: "StylishShell"; color: Style.textDim; font.pixelSize: 11 } }
                    }
                    Item { width: 1; height: 10 }

                    Repeater {
                        model: [
                            {icon:"󰏘", label:"Appearance"},
                            {icon:"󰍹", label:"Bar"},
                            {icon:"󰕰", label:"Dashboard"},
                            {icon:"󰍜", label:"Sidebar"},
                            {icon:"󰂚", label:"Notifications"},
                            {icon:"󰸉", label:"Wallpapers"},
                            {icon:"󰘳", label:"Modules"},
                            {icon:"󰋽", label:"About"}
                        ]
                        delegate: Rectangle {
                            required property var modelData; required property int index
                            width: parent.width; height: 38; radius: 10
                            property bool active: win.page === index
                            color: active ? Style.c(Style.accent, 0.14) : (navMa.containsMouse ? Style.c(Style.surfaceHigh, 0.22) : "transparent")
                            Row { anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                                Text { width: 18; height: parent.height; verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignHCenter; text: modelData.icon; color: active ? Style.accent : Style.textDim; font.pixelSize: 14 }
                                Text { height: parent.height; width: parent.width - 40; verticalAlignment: Text.AlignVCenter; text: modelData.label; color: active ? Style.accent : Style.text; font.pixelSize: 13; font.weight: active ? Font.DemiBold : Font.Normal; elide: Text.ElideRight } }
                            MouseArea { id: navMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.page = index }
                        }
                    }
                }
                Column { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 16; spacing: 8
                    Rectangle { width: parent.width; height: 1; color: Style.c(Style.outline, 0.1) }
                    Text { width: parent.width; text: "~/.config/stylishshell/config.json"; color: Style.textDim; font.pixelSize: 10; wrapMode: Text.WrapAnywhere }
                }
            }

            // Content
            ColumnLayout {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.margins: 24; spacing: 0
                RowLayout { Layout.fillWidth: true
                    Text { text: ["Appearance","Bar","Dashboard","Sidebar","Notifications","Wallpapers","Modules","About"][win.page]; color: Style.text; font.pixelSize: 28; font.weight: Font.DemiBold; Layout.fillWidth: true }
                }
                Item { height: 14 }

                Flickable {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    contentHeight: pageCol.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                    ColumnLayout {
                        id: pageCol; width: parent.width; spacing: 14

                        // Appearance
                        ColumnLayout { visible: win.page === 0; Layout.fillWidth: true; spacing: 14
                            Desc { text: "Matugen generates colors from your wallpaper. Reapply a wallpaper to refresh the palette across shell, Hyprland, and apps." }
                            Section { title: "Palette"; desc: "Live colors from ~/.config/stylishshell/colors.json" }
                            GridLayout { Layout.fillWidth: true; columns: 4; columnSpacing: 10; rowSpacing: 10
                                Repeater { model: [
                                    {n:"Accent",c:Style.accent}, {n:"Accent 2",c:Style.accentAlt},
                                    {n:"Surface",c:Style.surface}, {n:"Surface Alt",c:Style.surfaceAlt},
                                    {n:"Text",c:Style.text}, {n:"Dim",c:Style.textDim},
                                    {n:"Success",c:Style.success}, {n:"Danger",c:Style.danger}
                                ]; delegate: Rectangle { required property var modelData; Layout.fillWidth: true; height: 70; radius: 16; color: Style.c(Style.surfaceAlt,0.45); border.color: Style.c(Style.outline,0.08)
                                    ColumnLayout { anchors.centerIn: parent; spacing: 6
                                        Rectangle { Layout.alignment: Qt.AlignHCenter; width: 28; height: 28; radius: 9; color: modelData.c; border.color: Style.c(Style.outline,0.25) }
                                        Text { Layout.alignment: Qt.AlignHCenter; text: modelData.n; color: Style.textDim; font.pixelSize: 11 } } } }
                            }
                            Section { title: "Shape & opacity" }
                            RowCard { label: "Corner radius"; value: String(Config.get("theme.radius",20)) + "px" }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Repeater { model: [12,16,20,24]; delegate: Rectangle { required property var modelData; property bool active: Config.get("theme.radius",20)===modelData
                                    Layout.fillWidth: true; height: 32; radius: 10; color: active?Style.c(Style.accent,0.18):Style.c(Style.surfaceAlt,0.45); border.color: active?Style.c(Style.accent,0.3):Style.c(Style.outline,0.08)
                                    Text { anchors.centerIn: parent; text: modelData+"px"; color: active?Style.accent:Style.text; font.pixelSize: 11 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("theme.radius", modelData) } } }
                            }
                            RowCard { label: "Bar opacity"; value: Math.round(Config.get("theme.barAlpha",0.9)*100) + "%" }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Repeater { model: [0.7,0.8,0.9,1.0]; delegate: Rectangle { required property var modelData; property bool active: Math.abs(Config.get("theme.barAlpha",0.9)-modelData)<0.01
                                    Layout.fillWidth: true; height: 32; radius: 10; color: active?Style.c(Style.accent,0.18):Style.c(Style.surfaceAlt,0.45); border.color: active?Style.c(Style.accent,0.3):Style.c(Style.outline,0.08)
                                    Text { anchors.centerIn: parent; text: Math.round(modelData*100)+"%"; color: active?Style.accent:Style.text; font.pixelSize: 11 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("theme.barAlpha", modelData) } } }
                            }
                            RowCard { label: "Panel opacity"; value: Math.round(Config.get("theme.panelAlpha",0.96)*100) + "%" }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Repeater { model: [0.85,0.9,0.96,1.0]; delegate: Rectangle { required property var modelData; property bool active: Math.abs(Config.get("theme.panelAlpha",0.96)-modelData)<0.01
                                    Layout.fillWidth: true; height: 32; radius: 10; color: active?Style.c(Style.accent,0.18):Style.c(Style.surfaceAlt,0.45); border.color: active?Style.c(Style.accent,0.3):Style.c(Style.outline,0.08)
                                    Text { anchors.centerIn: parent; text: Math.round(modelData*100)+"%"; color: active?Style.accent:Style.text; font.pixelSize: 11 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("theme.panelAlpha", modelData) } } }
                            }
                            RowCard { label: "Animation speed"; value: Config.get("theme.animScale",1.0)===0 ? "Off" : Math.round(Config.get("theme.animScale",1.0)*100)+"%" }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Repeater { model: [{v:0,l:"Off"},{v:0.7,l:"Fast"},{v:1.0,l:"Normal"},{v:1.4,l:"Slow"}]; delegate: Rectangle { required property var modelData; property bool active: Math.abs(Config.get("theme.animScale",1.0)-modelData.v)<0.01
                                    Layout.fillWidth: true; height: 32; radius: 10; color: active?Style.c(Style.accent,0.18):Style.c(Style.surfaceAlt,0.45); border.color: active?Style.c(Style.accent,0.3):Style.c(Style.outline,0.08)
                                    Text { anchors.centerIn: parent; text: modelData.l; color: active?Style.accent:Style.text; font.pixelSize: 11 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("theme.animScale", modelData.v) } } }
                            }
                        }

                        // Bar
                        ColumnLayout { visible: win.page === 1; Layout.fillWidth: true; spacing: 14
                            Desc { text: "The bar is the main control surface. It keeps workspaces, app context, clock/media, tray, and quick actions visible." }
                            Section { title: "Layout" }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Repeater { model: ["top","bottom","left","right"]; delegate: Rectangle {
                                    required property var modelData
                                    property bool active: Config.get("bar.position","top") === modelData
                                    Layout.fillWidth: true; height: 36; radius: 10
                                    color: active ? Style.c(Style.accent,0.18) : Style.c(Style.surfaceAlt,0.45)
                                    border.color: active ? Style.c(Style.accent,0.3) : Style.c(Style.outline,0.08)
                                    Text { anchors.centerIn: parent; text: modelData; color: active?Style.accent:Style.text; font.pixelSize: 12; font.weight: Font.Medium }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("bar.position", modelData) }
                                } }
                            }
                            RowCard { label: "Height"; value: String(Config.get("bar.height",42)) + "px" }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Repeater { model: [38,42,46]; delegate: Rectangle {
                                    required property var modelData
                                    property bool active: Config.get("bar.height",42) === modelData
                                    Layout.fillWidth: true; height: 32; radius: 10
                                    color: active ? Style.c(Style.accent,0.18) : Style.c(Style.surfaceAlt,0.45)
                                    border.color: active ? Style.c(Style.accent,0.3) : Style.c(Style.outline,0.08)
                                    Text { anchors.centerIn: parent; text: modelData+"px"; color: active?Style.accent:Style.text; font.pixelSize: 11 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("bar.height", modelData) }
                                } }
                            }
                            RowCard { label: "Floating margin"; value: String(Config.get("bar.margin",0)) + "px" }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Repeater { model: [0,4,8,12]; delegate: Rectangle {
                                    required property var modelData
                                    property bool active: Config.get("bar.margin",0) === modelData
                                    Layout.fillWidth: true; height: 32; radius: 10
                                    color: active ? Style.c(Style.accent,0.18) : Style.c(Style.surfaceAlt,0.45)
                                    border.color: active ? Style.c(Style.accent,0.3) : Style.c(Style.outline,0.08)
                                    Text { anchors.centerIn: parent; text: modelData+"px"; color: active?Style.accent:Style.text; font.pixelSize: 11 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("bar.margin", modelData) }
                                } }
                            }
                            Section { title: "Style" }
                            RowLayout { Layout.fillWidth: true; spacing: 8
                                Repeater { model: ["islands","solid","minimal"]; delegate: Rectangle {
                                    required property var modelData
                                    property bool active: Config.get("bar.style","islands") === modelData
                                    Layout.fillWidth: true; height: 36; radius: 10
                                    color: active ? Style.c(Style.accent,0.18) : Style.c(Style.surfaceAlt,0.45)
                                    border.color: active ? Style.c(Style.accent,0.3) : Style.c(Style.outline,0.08)
                                    Text { anchors.centerIn: parent; text: modelData; color: active?Style.accent:Style.text; font.pixelSize: 12; font.weight: Font.Medium }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("bar.style", modelData) }
                                } }
                            }
                            SwitchCard { label: "Hug edges"; sub: "In solid style, bar stretches to screen edges (like end-4 Hug)"; cfg: "bar.hug"; def: false }
                            Section { title: "Behavior" }
                            SwitchCard { label: "Show workspaces"; sub: "Workspace pills on the left island"; cfg: "modules.workspaces" }
                            SwitchCard { label: "Show clock/media island"; sub: "Center island with time or active media"; cfg: "modules.clock" }
                            SwitchCard { label: "Show tray"; sub: "System tray icons in the right island"; cfg: "modules.tray"; def: true }
                        }

                        // Dashboard
                        ColumnLayout { visible: win.page === 2; Layout.fillWidth: true; spacing: 14
                            Desc { text: "Dashboard is for glance info: weather, clock, calendar, music, and quick actions. Toggles live in the sidebar." }
                            Section { title: "Weather" }
                            RowCard { label: "City"; value: Config.get("weather.city", "") || "Not set" }
                            Rectangle {
                                Layout.fillWidth: true; height: 44; radius: 14
                                color: Style.c(Style.surfaceAlt, 0.55); border.color: cityInput.activeFocus ? Style.c(Style.accent,0.45) : Style.c(Style.outline,0.08)
                                RowLayout { anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 8
                                    TextField {
                                        id: cityInput; Layout.fillWidth: true; background: null; color: Style.text
                                        placeholderText: "Enter city (e.g. Chisinau)"; placeholderTextColor: Style.textDim
                                        text: Config.get("weather.city", "")
                                        Keys.onReturnPressed: { Config.set("weather.city", text.trim()) }
                                    }
                                    Rectangle { width: 64; height: 28; radius: 8; color: saveMa.containsMouse ? Style.c(Style.accent,0.22) : Style.c(Style.accent,0.14)
                                        Text { anchors.centerIn: parent; text: "Save"; color: Style.accent; font.pixelSize: 11; font.weight: Font.Medium }
                                        MouseArea { id: saveMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("weather.city", cityInput.text.trim()) }
                                    }
                                }
                            }
                            Section { title: "Access" }
                            RowCard { label: "Toggle"; value: "Super+D or bar clock" }
                            RowCard { label: "IPC"; value: "qs -c StylishShell ipc call dashboard toggle" }
                        }

                        // Sidebar
                        ColumnLayout { visible: win.page === 3; Layout.fillWidth: true; spacing: 14
                            Desc { text: "Sidebar is the control panel: quick toggles, sliders, media, notifications. Weather/calendar live in the dashboard." }
                            Section { title: "Contents" }
                            SwitchCard { label: "Quick toggles"; sub: "Network, Bluetooth, night light, DND"; cfg: "sidebar.showToggles"; def: true }
                            SwitchCard { label: "Notifications"; sub: "Recent notifications in sidebar"; cfg: "sidebar.showNotifications"; def: true }
                            Section { title: "Access" }
                            RowCard { label: "Toggle"; value: "Super+A" }
                            RowCard { label: "IPC"; value: "qs -c StylishShell ipc call sidebar toggle" }
                        }

                        // Notifications
                        ColumnLayout { visible: win.page === 4; Layout.fillWidth: true; spacing: 14
                            Desc { text: "Notifications appear as toasts and are collected in the notification center/sidebar." }
                            Section { title: "Behavior" }
                            SwitchCard { label: "Notification toasts"; sub: "Popup toasts for incoming notifications"; cfg: "modules.notifications" }
                            RowCard { label: "Position"; value: "Top right" }
                            RowCard { label: "Clear"; value: "Click notification or Clear all" }
                        }

                        // Wallpapers
                        ColumnLayout { visible: win.page === 5; Layout.fillWidth: true; spacing: 14
                            Desc { text: "Wallpaper changes drive Matugen, which regenerates shell and Hyprland colors." }
                            Section { title: "Current" }
                            RowCard { label: "Path"; value: Config.wallpaperPath || Config.get("wallpaper.path", "") }
                            ActionBtn { label: "Open Wallpaper Picker"; icon: "󰸉"; onClicked: { Config.settingsOpen = false; Config.wallpaperOpen = true } }
                            ActionBtn { label: "Reapply Matugen"; icon: "󰏘"; onClicked: { cmd.command = ["stylishshell-matugen"]; cmd.running = true } }
                            Section { title: "CLI" }
                            RowCard { label: "Set wallpaper"; value: "stylishshell-wallpaper set /path/image.jpg" }
                        }

                        // Modules
                        ColumnLayout { visible: win.page === 6; Layout.fillWidth: true; spacing: 14
                            Desc { text: "Enable or disable major shell surfaces. Changes are saved to config.json." }
                            Section { title: "Surfaces" }
                            SwitchCard { label: "Launcher"; sub: "App launcher and quick actions"; cfg: "modules.launcher" }
                            SwitchCard { label: "Dashboard"; sub: "Central control center overlay"; cfg: "modules.dashboard" }
                            SwitchCard { label: "Sidebar"; sub: "Right quick panel"; cfg: "modules.sidebar"; def: true }
                            SwitchCard { label: "Notifications"; sub: "Toasts and notification center"; cfg: "modules.notifications" }
                            SwitchCard { label: "OSD"; sub: "Volume/brightness overlay"; cfg: "modules.osd" }
                        }

                        // About
                        ColumnLayout { visible: win.page === 7; Layout.fillWidth: true; spacing: 14
                            Desc { text: "StylishShell is a polished, configurable Quickshell profile for Hyprland, with MangoWC/Niri best-effort support." }
                            Section { title: "Profile" }
                            RowCard { label: "Version"; value: "1.0-redesign" }
                            RowCard { label: "Config"; value: "~/.config/stylishshell" }
                            RowCard { label: "Colors"; value: "~/.config/stylishshell/colors.json" }
                            RowCard { label: "Bar inspiration"; value: "Serpantinum + DarkShadowShell" }
                            RowCard { label: "Dashboard inspiration"; value: "DarkShadowShell + Caelestia" }
                            RowCard { label: "Settings/Sidebar"; value: "end-4 illogical-impulse" }
                            Section { title: "Actions" }
                            ActionBtn { label: "Reload theme"; icon: "󰑐"; onClicked: { cmd.command = ["qs","-c","StylishShell","ipc","call","theme","reload"]; cmd.running = true } }
                            ActionBtn { label: "Open config folder"; icon: "󰉋"; onClicked: { cmd.command = ["xdg-open", Quickshell.env("HOME") + "/.config/stylishshell"]; cmd.running = true } }
                        }
                    }
                }
            }
        }
    }

    component Desc: Text { Layout.fillWidth: true; text: ""; color: Style.textDim; font.pixelSize: 13; wrapMode: Text.Wrap; lineHeight: 1.3 }
    component Section: ColumnLayout { property string title; property string desc: ""; Layout.fillWidth: true; spacing: 2
        Text { text: title; color: Style.text; font.pixelSize: 16; font.weight: Font.DemiBold }
        Text { visible: desc !== ""; text: desc; color: Style.textDim; font.pixelSize: 11; wrapMode: Text.Wrap; Layout.fillWidth: true } }
    component RowCard: Rectangle { property string label; property string value; property string hint: ""; Layout.fillWidth: true; implicitHeight: Math.max(48, rc.implicitHeight+20); radius: 16; color: Style.c(Style.surfaceAlt,0.45); border.color: Style.c(Style.outline,0.08)
        ColumnLayout { id: rc; anchors.fill: parent; anchors.margins: 14; spacing: 2
            RowLayout { Layout.fillWidth: true; Text { text: label; color: Style.text; font.pixelSize: 13; Layout.fillWidth: true } Text { text: value; color: Style.textDim; font.pixelSize: 12; elide: Text.ElideRight; Layout.maximumWidth: 340 } }
            Text { visible: hint !== ""; text: hint; color: Style.textDim; font.pixelSize: 10; wrapMode: Text.Wrap; Layout.fillWidth: true } } }
    component SwitchCard: Rectangle { id: sc; property string label; property string sub: ""; property string cfg; property bool def: true
        property bool on: Config.get(cfg, def)
        Layout.fillWidth: true; implicitHeight: 58; radius: 16; color: Style.c(Style.surfaceAlt,0.45); border.color: Style.c(Style.outline,0.08)
        RowLayout { anchors.fill: parent; anchors.margins: 14; spacing: 12
            ColumnLayout { Layout.fillWidth: true; spacing: 1; Text { text: sc.label; color: Style.text; font.pixelSize: 13; font.weight: Font.Medium } Text { visible: sc.sub!==""; text: sc.sub; color: Style.textDim; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true } }
            Rectangle { width: 44; height: 26; radius: 13; color: sc.on ? Style.c(Style.accent,0.35) : Style.c(Style.surfaceHigh,0.8); border.color: sc.on ? Style.c(Style.accent,0.4) : Style.c(Style.outline,0.12)
                Rectangle { width: 20; height: 20; radius: 10; y: 3; x: sc.on ? 21 : 3; color: sc.on ? Style.accent : Style.textDim; Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.set(sc.cfg, !sc.on); sc.on = !sc.on } } } } }
    component ActionBtn: Rectangle { id: ab; property string label; property string icon; signal clicked(); Layout.fillWidth: true; height: 44; radius: 14
        color: ma.containsMouse ? Style.c(Style.accent,0.16) : Style.c(Style.surfaceAlt,0.45); border.color: Style.c(Style.outline,0.08)
        RowLayout { anchors.centerIn: parent; spacing: 8; Text { text: ab.icon; color: Style.accent; font.pixelSize: 15 } Text { text: ab.label; color: Style.text; font.pixelSize: 13; font.weight: Font.Medium } }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ab.clicked() } }
}
