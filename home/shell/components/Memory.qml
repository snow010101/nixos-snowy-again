import QtQuick
import Quickshell.Io

Text {
  id: root
  property var theme: ({ secondary: "#a6e3a1" })
  text: "MEM --%"
  color: root.theme.secondary

  Process {
    id: memProc
    command: ["sh", "-c", "free -m | awk 'NR==2{printf \"%.0f\", $3/$2*100}'"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: root.text = "MEM " + this.text.trim() + "%"
    }
  }

  Timer {
    interval: 5000; running: true; repeat: true
    onTriggered: memProc.running = true
  }
}
