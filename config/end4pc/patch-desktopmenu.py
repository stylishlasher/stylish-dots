#!/usr/bin/env python3
"""Apply the pC desktop-menu close-order fix to a cloned end4-pC tree.

The upstream menu lets submenuCloseTimer fire after the menu is destroyed,
which crashes Qt Quick in a Repeater teardown. Idempotent: a patched file is
left alone. Usage: patch-desktopmenu.py <DesktopMenu.qml>
"""
import sys

if len(sys.argv) != 2:
    print("usage: patch-desktopmenu.py <DesktopMenu.qml>", file=sys.stderr)
    sys.exit(1)

path = sys.argv[1]
src = open(path).read()

if "Component.onDestruction: submenuCloseTimer.stop()" in src:
    print("desktop menu already patched")
    sys.exit(0)

out = src
out = out.replace(
    "onTriggered: menuWindow.openSubmenuComponent = null",
    "onTriggered: if (GlobalStates.desktopMenuOpen) menuWindow.openSubmenuComponent = null",
)
out = out.replace(
    "onClicked: GlobalStates.desktopMenuOpen = false\n            }",
    "onClicked: { submenuCloseTimer.stop(); GlobalStates.desktopMenuOpen = false; }\n            }",
    1,
)
out = out.replace(
    """onWallpaperSelected: (path) => {
                                Wallpapers.select(path, Appearance.m3colors.darkmode)
                                GlobalStates.desktopMenuOpen = false
                            }""",
    """onWallpaperSelected: (path) => {
                                submenuCloseTimer.stop();
                                menuWindow.openSubmenuComponent = null;
                                Wallpapers.select(path, Appearance.m3colors.darkmode)
                                GlobalStates.desktopMenuOpen = false
                            }""",
)
out = out.replace(
    "property real submenuWidth: 284",
    "property real submenuWidth: 284\n            Component.onDestruction: submenuCloseTimer.stop()",
)

if out == src:
    print("desktop menu anchors not found; left unchanged")
    sys.exit(0)

open(path, "w").write(out)
print("desktop menu patched")
