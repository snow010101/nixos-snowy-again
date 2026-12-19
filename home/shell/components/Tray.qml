import QtQuick
import Quickshell.Services.SystemTray

Row {
  id: root
  property var theme: ({ onSurface: "#cdd6f4" })
  spacing: 6

  Repeater {
    model: SystemTray.items
    delegate: Image {
      source: modelData.icon
      width: 18; height: 18
      sourceSize.width: width
      sourceSize.height: height
      smooth: true
      MouseArea {
        anchors.fill: parent
        onClicked: modelData.activate()
      }
    }
  }
}
