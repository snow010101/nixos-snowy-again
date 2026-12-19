import QtQuick
import Quickshell
import Quickshell.Io

Text {
  id: root
  property var theme: ({ primary: "#89b4fa", onSurface: "#cdd6f4" })
  property bool muted: false
  text: "VOL --%"
  color: root.muted ? "#7f849c" : root.theme.primary

  Process {
    id: volProc
    command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        var line = this.text.trim()
        var match = /Volume:\s+([\d.]+)/.exec(line)
        if (match) {
          var vol = Math.round(parseFloat(match[1]) * 100)
          root.text = "VOL " + vol + "%"
        }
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
