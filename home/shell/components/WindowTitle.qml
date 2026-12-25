import QtQuick
import Quickshell
import Quickshell.Io

Text {
  id: root
  property var theme: ({ onSurface: "#f5f5f7" })
  text: ""
  color: "#f5f5f7"
  elide: Text.ElideRight
  font.family: "Inter"
  font.pixelSize: 12
  font.weight: Font.DemiBold
  verticalAlignment: Text.AlignVCenter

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
