import QtQuick
import Quickshell.Services.SystemTray

Row {
  id: root
  property var theme: ({})
  spacing: 6

  Repeater {
    model: SystemTray.items
    delegate: Image {
      source: modelData.icon
      width: 14; height: 14
      sourceSize.width: width
      sourceSize.height: height
      smooth: true
      opacity: 0.85
      MouseArea {
        anchors.fill: parent
        onClicked: modelData.activate()
      }
    }
  }
}
