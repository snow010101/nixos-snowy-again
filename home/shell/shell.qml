// shell.qml
import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Wayland
import "components"

ShellRoot {
  id: root

  property var theme: ({
    primary: "#89b4fa", onPrimary: "#1e1e2e", surface: "#1e1e2e",
    onSurface: "#cdd6f4", secondary: "#a6e3a1", background: "#1e1e2e", error: "#f38ba8"
  })

  FileView {
    id: themeFile
    path: Quickshell.env("HOME") + "/.cache/quickshell/theme.json"
    preload: true
    watchChanges: true
    onFileChanged: reload()
    onTextChanged: {
      const raw = themeFile.text()
      if (!raw || raw.trim().length === 0) return
        try {
          const parsed = JSON.parse(raw)
          if (parsed && typeof parsed === "object") root.theme = parsed
        } catch (e) {}
    }
  }

  Timer {
    interval: 1000
    running: true
    repeat: true
    onTriggered: themeFile.reload()
  }

  Background {}
  DynamicIsland { theme: root.theme }
  EmojiPicker { theme: root.theme }
  Clipboard { theme: root.theme }
}
