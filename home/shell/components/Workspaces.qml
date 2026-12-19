import QtQuick
import Quickshell
import Quickshell.Io

Row {
  id: root
  property var theme: ({ primary: "#89b4fa", onPrimary: "#1e1e2e", onSurface: "#cdd6f4", error: "#f38ba8" })
  // Храним данные о тегах первого монитора: index -> {is_active, is_urgent, client_count}
  property var tags: ({})
  spacing: 6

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
            // Присваиваем новый объект — привязки обновятся, а Repeater не пересоздаст элементы,
            // потому что модель = 9 (фиксированное число)
            root.tags = map
        } catch (e) {}
      }
    }
  }

  Repeater {
    // Модель фиксированная — элементы не пересоздаются
    model: 9
    delegate: Rectangle {
      id: tagItem

      // Достаём состояние текущего тега из root.tags
      property var info: root.tags[index + 1] || ({ is_active: false, is_urgent: false, client_count: 0 })
      property bool isActive: info.is_active
      property bool isUrgent: info.is_urgent
      property int clientCount: info.client_count

      width: isActive ? 32 : 24
      height: 24
      radius: isActive ? 12 : 4
      color: isActive
      ? (isUrgent ? root.theme.error : root.theme.primary)
      : "transparent"
      border.color: isUrgent ? root.theme.error : "transparent"
      border.width: isUrgent ? 1 : 0

      Behavior on color {
        ColorAnimation { duration: 200; easing.type: Easing.OutCubic }
      }
      Behavior on width {
        NumberAnimation { duration: 200; easing.type: Easing.OutExpo }
      }
      Behavior on radius {
        NumberAnimation { duration: 200; easing.type: Easing.OutExpo }
      }

      scale: hovered ? 1.1 : 1.0
      Behavior on scale {
        NumberAnimation { duration: 100; easing.type: Easing.OutQuad }
      }

      HoverHandler { id: hovered }

      Text {
        anchors.centerIn: parent
        text: index + 1
        color: isActive ? root.theme.onPrimary : root.theme.onSurface
        font.bold: isActive
        Behavior on color {
          ColorAnimation { duration: 200 }
        }
      }

      Rectangle {
        width: 4
        height: 4
        radius: 2
        color: isActive ? root.theme.onPrimary : root.theme.onSurface
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 2

        opacity: clientCount > 0 ? 1 : 0
        Behavior on opacity {
          NumberAnimation { duration: 150 }
        }
      }

      MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["mmsg", "dispatch", "view," + (index + 1) + ",0"])
      }
    }
  }
}
