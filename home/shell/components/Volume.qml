import QtQuick
import Quickshell
import Quickshell.Io

Item {
  id: root
  property var theme: ({ primary: "#89b4fa" })
  property bool muted: false
  property int volume: 0

  implicitWidth: content.implicitWidth
  implicitHeight: content.implicitHeight

  Row {
    id: content
    anchors.verticalCenter: parent.verticalCenter
    spacing: 3

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.muted ? "󰝟" : "󰕾"
      color: "#8e8e93"
      font.family: "JetBrainsMono Nerd Font"
      font.pixelSize: 16
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.muted ? "mute" : root.volume + " %"
      color: root.muted ? "#636366" : "#d1d1d6"
      font.family: "Inter"
      font.pixelSize: 11
      font.weight: Font.Medium
    }
  }

  Process {
    id: volProc
    command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        var line = this.text.trim()
        var match = /Volume:\s+([\d.]+)/.exec(line)
        if (match) root.volume = Math.round(parseFloat(match[1]) * 100)
        root.muted = line.includes("MUTED")
      }
    }
  }

  Timer {
    interval: 2000; running: true; repeat: true
    onTriggered: volProc.running = true
  }

  MouseArea {
    anchors.fill: parent
    onClicked: Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
    onWheel: function(wheel) {
      if (wheel.angleDelta.y > 0)
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%+"])
      else
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%-"])
    }
  }
}
