import QtQuick
import Quickshell.Io

Row {
  id: root
  property var theme: ({})
  spacing: 3

  Text {
    anchors.verticalCenter: parent.verticalCenter
    text: " 󰖐"
    color: "#8e8e93"
    font.family: "JetBrainsMono Nerd Font"
    font.pixelSize: 16
  }

  Text {
    id: tempText
    anchors.verticalCenter: parent.verticalCenter
    text: "--°"
    color: "#d1d1d6"
    font.family: "Inter"
    font.pixelSize: 11
    font.weight: Font.Medium
  }

  Process {
    id: weatherProc
    command: ["curl", "-s", "wttr.in/?format=%t"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        const t = this.text.trim()
        if (t.length > 0) tempText.text = t.replace("+", "")
      }
    }
  }

  Timer {
    interval: 1800000; running: true; repeat: true
    onTriggered: weatherProc.running = true
  }
}
