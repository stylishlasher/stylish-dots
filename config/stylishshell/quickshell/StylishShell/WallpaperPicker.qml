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
    screen: win.screen
    ns: "stylish-wallpaper"
    show: Config.wallpaperOpen
    anchors { top: true; bottom: true; left: true; right: true }

    function refresh() { scan.running = true }
    onShowChanged: if (show) refresh()

    Process {
        id: scan
        command: ["python3", "-c", "import glob,os,json\npaths=[os.path.expanduser('~/Pictures/Wallpapers/StylishShell'),os.path.expanduser('~/.local/share/stylishshell/wallpapers')]\nfiles=[]\nfor p in paths:\n  os.makedirs(p,exist_ok=True)\n  for ext in ('*.jpg','*.jpeg','*.png','*.webp'):\n    files+=glob.glob(os.path.join(p,ext))\nfiles=sorted(set(files))[-120:]\nprint(json.dumps(files))"]
        stdout: StdioCollector { onStreamFinished: { try { win.wallpapers = JSON.parse(text||"[]") } catch(e){ win.wallpapers=[] } } }
    }
    Process { id: setProc }

    Rectangle { anchors.fill: parent; color: Style.c("#000000", 0.22 * win.anim); MouseArea { anchors.fill: parent; onClicked: Config.wallpaperOpen = false } }
    Rectangle {
        width: Math.min(900, parent.width - 80); height: Math.min(620, parent.height - 100)
        anchors.centerIn: parent; radius: Style.radius + 6
        color: Style.c(Style.surface, Style.panelAlpha)
        border.color: Style.c(Style.outline, 0.35)
        opacity: win.anim; scale: 0.97 + 0.03 * win.anim
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 22; spacing: 14
            RowLayout { Layout.fillWidth: true
                ColumnLayout { Layout.fillWidth: true; spacing: 2
                    Text { text: "Wallpapers & Matugen"; color: Style.text; font.pixelSize: 24; font.weight: Font.DemiBold }
                    Text { text: "Pick a wallpaper to apply it and regenerate StylishShell colors."; color: Style.textDim; font.pixelSize: 12 }
                }
                Rectangle { width: 110; height: 34; radius: 10; color: openMa.containsMouse ? Style.c(Style.accent,0.2) : Style.c(Style.surfaceAlt,0.8)
                    Text { anchors.centerIn: parent; text: "Open folder"; color: Style.text; font.pixelSize: 12 }
                    MouseArea { id: openMa; anchors.fill: parent; hoverEnabled: true; onClicked: { setProc.command=["xdg-open", Quickshell.env("HOME")+"/Pictures/Wallpapers/StylishShell"]; setProc.running=true } }
                }
            }
            GridView {
                Layout.fillWidth: true; Layout.fillHeight: true
                cellWidth: 200; cellHeight: 130
                clip: true; model: win.wallpapers
                delegate: Rectangle {
                    required property var modelData
                    width: 190; height: 120; radius: 14; clip: true
                    color: Style.c(Style.surfaceAlt, 0.6)
                    border.color: Config.wallpaperPath === modelData ? Style.accent : Style.c(Style.outline, 0.2)
                    border.width: Config.wallpaperPath === modelData ? 2 : 1
                    Image { anchors.fill: parent; source: "file://" + modelData; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 400 }
                    Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 28; color: Style.c("#000000", 0.35) }
                    Text { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 8; text: String(modelData).split("/").pop(); color: "white"; font.pixelSize: 11; elide: Text.ElideMiddle }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true
                        onClicked: {
                            setProc.command = [Quickshell.env("HOME")+"/.local/bin/stylishshell-wallpaper", "set", modelData]
                            setProc.running = true
                            Config.wallpaperPath = modelData
                            Config.wallpaperOpen = false
                        }
                    }
                }
                Text { anchors.centerIn: parent; visible: !win.wallpapers.length; text: "Drop wallpapers into ~/Pictures/Wallpapers/StylishShell"; color: Style.textDim }
            }
        }
    }
}
