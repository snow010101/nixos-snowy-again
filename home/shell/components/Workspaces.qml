import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
  id: root
  property var theme: ({ primary: "#89b4fa", onPrimary: "#000000", onSurface: "#f5f5f7", error: "#ff453a" })
  property var tags: ({})
  property var island: null

  Layout.alignment: Qt.AlignVCenter
  implicitWidth: wsRow.implicitWidth
  implicitHeight: 26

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
    spacing: 4

    Repeater {
      model: 9
      delegate: Item {
        id: tagItem
        property var info: root.tags[index + 1] || ({ is_active: false, is_urgent: false, client_count: 0 })
        property bool isActive: info.is_active
        property bool isUrgent: info.is_urgent
        property int clientCount: info.client_count
        property bool hov: root.island ? root.island.over(tagItem) : false

        width: 26
        height: 26

        scale: wsArea.pressed ? 0.88 : 1.0
        Behavior on scale {
          NumberAnimation {
            duration: wsArea.pressed ? 70 : 280
            easing.type: wsArea.pressed ? Easing.OutQuad : Easing.OutBack
            easing.overshoot: 1.7
          }
        }

        Rectangle {
          anchors.fill: parent
          radius: width / 2
          color: tagItem.isActive ? root.theme.primary : "#ffffff"
          opacity: tagItem.isActive ? 1.0 : (tagItem.hov ? 0.08 : 0.0)
          Behavior on color   { ColorAnimation { duration: 150 } }
          Behavior on opacity { NumberAnimation { duration: 150 } }
        }

        Text {
          anchors.centerIn: parent
          text: index + 1
          color: tagItem.isActive ? root.theme.onPrimary
          : tagItem.isUrgent ? root.theme.error
          : (tagItem.clientCount > 0 ? "#f5f5f7" : "#636366")
          font.family: "Inter"
          font.pixelSize: 12
          font.weight: tagItem.isActive ? Font.Bold : Font.Medium
          Behavior on color { ColorAnimation { duration: 150 } }
        }

        MouseArea {
          id: wsArea
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: Quickshell.execDetached(["mmsg", "dispatch", "view," + (index + 1) + ",0"])
        }
      }
    }
  }
}
