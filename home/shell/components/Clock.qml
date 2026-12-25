import QtQuick

Row {
  id: root
  property var theme: ({})
  spacing: 6

  Text {
    id: clock
    anchors.verticalCenter: parent.verticalCenter
    text: Qt.formatDateTime(new Date(), "HH:mm")
    color: "#f5f5f7"
    font.family: "Inter"
    font.pixelSize: 12
    font.weight: Font.DemiBold

    Timer {
      interval: 1000; running: true; repeat: true
      onTriggered: clock.text = Qt.formatDateTime(new Date(), "HH:mm")
    }
  }

  Text {
    id: date
    anchors.verticalCenter: parent.verticalCenter
    text: Qt.formatDateTime(new Date(), "dd MMM").toLowerCase()
    color: "#8e8e93"
    font.family: "Inter"
    font.pixelSize: 11
    font.weight: Font.Medium

    Timer {
      interval: 60000; running: true; repeat: true
      onTriggered: date.text = Qt.formatDateTime(new Date(), "dd MMM").toLowerCase()
    }
  }
}
