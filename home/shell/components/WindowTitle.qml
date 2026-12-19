import QtQuick
import Quickshell
import Quickshell.Io

Text {
  id: root
  property var theme: ({ onSurface: "#cdd6f4" })
  text: ""
  color: root.theme.onSurface
  elide: Text.ElideRight

  Process {
    command: ["mmsg", "watch", "focusing-client"]
    running: true
    stdout: SplitParser {
      onRead: function(data) {
        try {
          const parsed = JSON.parse(data)
          root.text = parsed.title || ""
        } catch (e) {}
      }
    }
  }
}
