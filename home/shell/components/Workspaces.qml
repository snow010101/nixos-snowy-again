import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Rectangle {
  id: root
  property var theme: ({ primary: "#89b4fa", onPrimary: "#000000", onSurface: "#f5f5f7", error: "#ff453a" })
  property var tags: ({})
  Layout.alignment: Qt.AlignVCenter
  height: 26
  radius: 9
  color: "#1c1c1e"
  border.width: 1
  border.color: "#2c2c2e"

  implicitWidth: wsRow.implicitWidth + 8

  Process {
    command: ["mmsg", "watch", "all-tags"]
    running: true
    stdout: SplitParser {
      onRead: function(data) {
        try {
          const parsed = JSON.parse(data)
          if (!parsed.all_tags || parsed.all_tags.length === 0) return
          const monitorTags = parsed.all_tags[0].tags
          const map = {}
          for (const t of monitorTags) {
            map[t.index] = {
              is_active: t.is_active,
              is_urgent: t.is_urgent,
              client_count: t.client_count
            }
          }
          root.tags = map
        } catch (e) {}
      }
    }
  }

  Row {
    id: wsRow
    anchors.centerIn: parent
    spacing: 2

    Repeater {
      model: 9
      delegate: Item {
        id: tagItem
        property var info: root.tags[index + 1] || ({ is_active: false, is_urgent: false, client_count: 0 })
        property bool isActive: info.is_active
        property bool isUrgent: info.is_urgent
        property int clientCount: info.client_count

        width: 20
        height: 20

        Rectangle {
          anchors.fill: parent
          radius: 6
          color: tagItem.isActive ? root.theme.primary : (hovered.hovered ? "#2c2c2e" : "transparent")
          border.width: tagItem.isUrgent && !tagItem.isActive ? 1 : 0
          border.color: root.theme.error
          Behavior on color { ColorAnimation { duration: 150 } }
        }

        Text {
          anchors.centerIn: parent
          text: index + 1
          color: tagItem.isActive ? root.theme.onPrimary : (tagItem.clientCount > 0 ? "#f5f5f7" : "#636366")
          font.family: "Inter"
          font.pixelSize: 10
          font.weight: tagItem.isActive ? Font.Bold : Font.Medium
        }

        HoverHandler { id: hovered }

        MouseArea {
          anchors.fill: parent
          onClicked: Quickshell.execDetached(["mmsg", "dispatch", "view," + (index + 1) + ",0"])
        }
      }
    }
  }
}
