import QtQuick
import Quickshell.Io

Row {
  id: root
  property var theme: ({})
  spacing: 3

  Text {
    anchors.verticalCenter: parent.verticalCenter
    text: "󰻠"
    color: "#8e8e93"
    font.family: "JetBrainsMono Nerd Font"
    font.pixelSize: 16
  }

  Text {
    id: valText
    anchors.verticalCenter: parent.verticalCenter
    text: " --%"
    color: "#d1d1d6"
    font.family: "Inter"
    font.pixelSize: 11
    font.weight: Font.Medium
  }

  Process {
    id: cpuProc
    command: ["sh", "-c", "top -bn1 | grep 'Cpu(s)' | awk '{print $2}' | cut -d'%' -f1"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: valText.text = this.text.trim() + "%"
    }
  }

  Timer {
    interval: 5000; running: true; repeat: true
    onTriggered: cpuProc.running = true
  }
}
