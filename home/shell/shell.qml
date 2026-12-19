import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "components"

PanelWindow {
  id: root

  property var theme: ({
    primary: "#89b4fa",
    onPrimary: "#1e1e2e",
    surface: "#1e1e2e",
    onSurface: "#cdd6f4",
    secondary: "#a6e3a1",
    background: "#1e1e2e",
    error: "#f38ba8"
  })

  anchors { top: true; left: true; right: true }
  implicitHeight: 30
  color: root.theme.background

  FileView {
    id: themeFile
    path: Quickshell.env("HOME") + "/.cache/quickshell/theme.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      const raw = text()
      if (!raw) return
        try {
          root.theme = JSON.parse(raw)
        } catch (e) {
          console.warn("Не удалось прочитать theme.json:", e)
        }
    }
  }


  RowLayout {
    anchors.fill: parent
    anchors.leftMargin: 10
    anchors.rightMargin: 10
    spacing: 12

    Workspaces { theme: root.theme }
    WindowTitle { Layout.fillWidth: true; Layout.maximumWidth: 300; theme: root.theme }
    Item { Layout.fillWidth: true }

    Clock { theme: root.theme }
    Weather { theme: root.theme }
    Memory { theme: root.theme }
    Cpu { theme: root.theme }
    Volume { theme: root.theme }
    Battery { theme: root.theme }
    Tray { Layout.alignment: Qt.AlignVCenter; theme: root.theme }
  }
}
