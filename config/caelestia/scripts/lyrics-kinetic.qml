import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: root
    anchors { bottom: true; left: true; right: true }
    margins { bottom: 18; left: 500; right: 480 }
    implicitHeight: 130
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    mask: Region {}

    property var lines: ["", "", ""]
    property bool isDarkTheme: true

    Process {
        id: themeProc
        command: ["sh", "-c", "gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null; cat ~/.local/state/caelestia/scheme.json 2>/dev/null"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const out = text.toLowerCase()
                if (out.includes("light")) root.isDarkTheme = false
                else if (out.includes("dark")) root.isDarkTheme = true
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: themeProc.running = true
    }

    Process {
        id: lyricProc
        command: ["sh", "-c", "python3 "$HOME/.config/caelestia/scripts/lrc-feeder.py""]
        running: true
        stdout: SplitParser {
            onRead: data => {
                const parts = data.trim().split("|||")
                if (parts.length !== 3) return
                if (parts[0] === root.lines[0] && parts[1] === root.lines[1] && parts[2] === root.lines[2]) return
                root.lines = parts
                slideAnim.restart()
            }
        }
    }

    Item {
        anchors.fill: parent
        clip: true

        Column {
            id: ticker
            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            spacing: 6

            NumberAnimation {
                id: slideAnim
                target: ticker
                property: "y"
                from: 26
                to: 0
                duration: 240
                easing.type: Easing.OutCubic
            }

            Repeater {
                model: 3
                Text {
                    width: 920
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: root.lines[index]
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: index === 1 ? 24 : 16
                    font.weight: index === 1 ? Font.Bold : Font.Normal
                    font.italic: index === 1
                    color: root.isDarkTheme ? (index === 1 ? "#f8fafc" : "#94a3b8") : (index === 1 ? "#0f172a" : "#475569")
                    opacity: index === 1 ? 1.0 : (index === 0 ? 0.35 : 0.60)
                    scale: index === 1 ? 1.04 : 0.96
                    Behavior on color { ColorAnimation { duration: 250 } }
                    Behavior on opacity { NumberAnimation { duration: 240 } }
                    Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    Behavior on font.pixelSize { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}
