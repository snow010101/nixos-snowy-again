import QtQuick

Row {
  id: root
  property var theme: ({ primary: "#f9e2af", onSurface: "#cdd6f4" })
  spacing: 8

  Text {
    id: clock
    text: Qt.formatDateTime(new Date(), "HH:mm")
    color: root.theme.primary
    Timer {
      interval: 1000; running: true; repeat: true
      onTriggered: clock.text = Qt.formatDateTime(new Date(), "HH:mm")
    }
  }

  Text {
    id: date
    text: Qt.formatDateTime(new Date(), "dd.MM.yyyy")
    color: root.theme.onSurface
    Timer {
      interval: 60000; running: true; repeat: true
      onTriggered: date.text = Qt.formatDateTime(new Date(), "dd.MM.yyyy")
    }
  }
}
