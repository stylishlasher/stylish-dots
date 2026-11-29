import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindowBase {
    id: win
    property var screen
    property var wallpapers: []
    property string selected: Config.wallpaperPath || ""
    screen: win.screen
    ns: "stylish-wallpaper"
    show: Config.wallpaperOpen
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.keyboardFocus: show ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function refresh() { scan.running = true }
    onShowChanged: {
        if (show) { selected = Config.wallpaperPath || ""; refresh() }
    }

    Process {
        id: scan
        command: ["python3", "-c", "import glob,os,json\nhome=os.path.expanduser('~')\npaths=[home+'/Pictures/Wallpapers/StylishShell',home+'/.local/share/stylishshell/wallpapers']\nfiles=[]\nfor p in paths:\n  os.makedirs(p,exist_ok=True)\n  for ext in ('*.jpg','*.jpeg','*.png','*.webp'):\n    files+=glob.glob(os.path.join(p,ext))\nfiles=sorted(set(files), key=lambda x: os.path.basename(x).lower())\nprint(json.dumps(files))"]
        stdout: StdioCollector { onStreamFinished: { try { win.wallpapers = JSON.parse(text||"[]") } catch(e){ win.wallpapers=[] } } }
    }
    Process { id: actionProc }

    function applyWall(path) {
        if (!path) return
        actionProc.command = [Quickshell.env("HOME")+"/.local/bin/stylishshell-wallpaper", "set", path]
        actionProc.running = true
        Config.wallpaperPath = path
        selected = path
    }

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.28 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.wallpaperOpen = false } }

    Rectangle {
        width: Math.min(1040, parent.width - 60)
        height: Math.min(700, parent.height - 60)
        anchors.centerIn: parent
        radius: Style.radius + 8
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.25)
        opacity: win.anim
        scale: 0.975 + 0.025 * win.anim
        MouseArea { anchors.fill: parent }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            // Preview
            Rectangle {
                Layout.preferredWidth: 360
                Layout.fillHeight: true
                radius: 20
                color: Style.c(Style.surfaceAlt, 0.35)
                border.color: Style.c(Style.outline, 0.08)
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 16
                        color: Style.c(Style.surfaceHigh, 0.35)
                        clip: true
                        Image {
                            anchors.fill: parent
                            source: win.selected ? "file://" + win.selected : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 900
                            visible: status === Image.Ready
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: !win.selected
                            text: "No wallpaper selected"
                            color: Style.textDim
                            font.pixelSize: 13
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: win.selected ? String(win.selected).split("/").pop() : "Pick a wallpaper"
                        color: Style.text
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        elide: Text.ElideMiddle
                    }
                    Text {
                        Layout.fillWidth: true
                        text: "Matugen updates shell/Hyprland colors on apply"
                        color: Style.textDim
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        ActionBtn { label: "Apply"; icon: "󰄬"; accent: true; onClicked: win.applyWall(win.selected) }
                        ActionBtn { label: "Random"; icon: "󰒝"; onClicked: { actionProc.command=[Quickshell.env("HOME")+"/.local/bin/stylishshell-wallpaper","random"]; actionProc.running=true; Config.wallpaperOpen=false } }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        ActionBtn { label: "Folder"; icon: "󰉋"; onClicked: { actionProc.command=["xdg-open", Quickshell.env("HOME")+"/Pictures/Wallpapers/StylishShell"]; actionProc.running=true } }
                        ActionBtn { label: "Matugen"; icon: "󰏘"; onClicked: { if (win.selected) { actionProc.command=[Quickshell.env("HOME")+"/.local/bin/stylishshell-matugen", win.selected]; actionProc.running=true } } }
                    }
                }
            }

            // Grid
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout { Layout.fillWidth: true; spacing: 1
                        Text { text: "Wallpapers"; color: Style.text; font.pixelSize: 24; font.weight: Font.DemiBold }
                        Text { text: win.wallpapers.length + " images • ~/Pictures/Wallpapers/StylishShell"; color: Style.textDim; font.pixelSize: 11 }
                    }
                }

                GridView {
                    id: grid
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    cellWidth: 200
                    cellHeight: 132
                    clip: true
                    model: win.wallpapers
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        required property var modelData
                        width: grid.cellWidth - 10
                        height: grid.cellHeight - 10
                        radius: 14
                        clip: true
                        color: Style.c(Style.surfaceAlt, 0.5)
                        border.color: (win.selected === modelData || Config.wallpaperPath === modelData) ? Style.accent : Style.c(Style.outline, 0.12)
                        border.width: (win.selected === modelData || Config.wallpaperPath === modelData) ? 2 : 1

                        Image {
                            anchors.fill: parent
                            source: "file://" + modelData
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 420
                        }
                        Rectangle {
                            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                            height: 30
                            gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: Style.c("#000000", 0.55) } }
                        }
                        Text {
                            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 8
                            text: String(modelData).split("/").pop()
                            color: "white"; font.pixelSize: 10; elide: Text.ElideMiddle
                        }
                        Rectangle {
                            visible: Config.wallpaperPath === modelData
                            anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 8
                            width: 20; height: 20; radius: 10; color: Style.accent
                            Text { anchors.centerIn: parent; text: "󰄬"; color: Style.c(Style.background,0.9); font.pixelSize: 10 }
                        }
                        MouseArea {
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: win.selected = modelData
                            onDoubleClicked: win.applyWall(modelData)
                        }
                    }
                    Text { anchors.centerIn: parent; visible: !win.wallpapers.length; text: "Drop wallpapers into ~/Pictures/Wallpapers/StylishShell"; color: Style.textDim }
                }
            }
        }
    }

    component ActionBtn: Rectangle {
        id: ab
        property string label; property string icon; property bool accent: false
        signal clicked()
        Layout.fillWidth: true; height: 38; radius: 12
        color: abMa.containsMouse ? Style.c(Style.accent, accent ? 0.28 : 0.16) : Style.c(accent ? Style.accent : Style.surfaceAlt, accent ? 0.2 : 0.45)
        border.color: Style.c(Style.accent, accent ? 0.28 : 0.08)
        Row { anchors.centerIn: parent; spacing: 6
            Text { text: ab.icon; color: ab.accent ? Style.accent : Style.text; font.pixelSize: 13 }
            Text { text: ab.label; color: ab.accent ? Style.accent : Style.text; font.pixelSize: 12; font.weight: Font.Medium }
        }
        MouseArea { id: abMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ab.clicked() }
    }
}
