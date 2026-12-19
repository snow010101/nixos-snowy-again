import QtQuick
import Quickshell.Io

Text {
  id: root
  property var theme: ({ onSurface: "#cdd6f4" })
  text: "…"
  color: root.theme.onSurface

  Process {
    id: weatherProc
    command: ["curl", "-s", "wttr.in/?format=1"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: root.text = this.text.trim()
    }
  }

  Timer {
    interval: 1800000; running: true; repeat: true
    onTriggered: weatherProc.running = true
  }
}
