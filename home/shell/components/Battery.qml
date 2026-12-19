import QtQuick
import Quickshell.Io

Text {
  id: root
  property var theme: ({ primary: "#f9e2af", error: "#f38ba8" })
  property int capacity: 0
  property string status: ""
  text: "BAT --%"
  color: capacity <= 15 ? root.theme.error : root.theme.primary

  Process {
    id: batProc
    command: ["sh", "-c", "cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1; cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -1"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = this.text.trim().split("\n")
        if (lines.length >= 1) {
          root.capacity = parseInt(lines[0].trim()) || 0
          root.status = lines[1] ? lines[1].trim() : ""
          var icon = root.status === "Charging" ? "⚡" : "🔋"
          root.text = icon + " " + root.capacity + "%"
        }
      }
    }
  }

  Timer {
    interval: 10000; running: true; repeat: true
    onTriggered: batProc.running = true
  }
}
