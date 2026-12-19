import QtQuick
import Quickshell.Io

Text {
  id: root
  property var theme: ({ error: "#f38ba8" })
  text: "CPU --%"
  color: root.theme.error || "#f38ba8"

  Process {
    id: cpuProc
    command: ["sh", "-c", "top -bn1 | grep 'Cpu(s)' | awk '{print $2}' | cut -d'%' -f1"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: root.text = "CPU " + this.text.trim() + "%"
    }
  }

  Timer {
    interval: 5000; running: true; repeat: true
    onTriggered: cpuProc.running = true
  }
}
