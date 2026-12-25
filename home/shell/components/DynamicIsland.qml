import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris

PanelWindow {
  id: root

  property var theme: ({
    primary: "#89b4fa", onPrimary: "#000000",
    surface: "#000000", onSurface: "#f5f5f7",
    secondary: "#a6e3a1", error: "#ff453a"
  })

  property bool hovered: false
  property bool mediaPeek: false
  readonly property bool expanded: hovered || mediaPeek
  readonly property bool hasMedia: activePlayer !== null && (activePlayer.trackTitle || "").length > 0
  readonly property bool isPlaying: activePlayer !== null && activePlayer.playbackState === MprisPlaybackState.Playing

  property var activePlayer: {
    if (typeof Mpris === "undefined" || !Mpris.players) return null
    const vals = Mpris.players.values || []
    let playing = null, paused = null
    for (let i = 0; i < vals.length; i++) {
      const p = vals[i]
      if (p.playbackState === MprisPlaybackState.Playing) { playing = p; break }
      if (p.playbackState === MprisPlaybackState.Paused && !paused) paused = p
    }
    return playing || paused
  }

  readonly property string trackTitle: activePlayer ? (activePlayer.trackTitle || "") : ""
  readonly property string trackArtist: activePlayer ? (activePlayer.trackArtist || "") : ""
  readonly property string trackArt: activePlayer ? (activePlayer.trackArtUrl || "") : ""
  readonly property bool canPrev: activePlayer ? (activePlayer.canGoPrevious || false) : false
  readonly property bool canNext: activePlayer ? (activePlayer.canGoNext || false) : false
  readonly property real progress: {
    if (!activePlayer || !activePlayer.length || activePlayer.length <= 0) return 0
    const pos = activePlayer.position || 0
    return Math.min(1, Math.max(0, pos / activePlayer.length))
  }

  property string lastTrackKey: ""
  readonly property string trackKey: trackTitle + "|" + trackArtist

  onTrackKeyChanged: {
    if (trackKey.length > 1 && trackKey !== lastTrackKey) {
      lastTrackKey = trackKey
      mediaPeek = true
      peekTimer.restart()
    }
  }

  Timer {
    id: peekTimer
    interval: 2800
    onTriggered: root.mediaPeek = false
  }

  IpcHandler {
    target: "island"
    function expand() { root.hovered = true }
    function collapse() { root.hovered = false; root.mediaPeek = false }
    function toggle() { root.hovered = !root.hovered }
  }

  anchors { top: true }
  margins { top: 8 }
  implicitWidth: 960
  implicitHeight: 76
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "quickshell:island"

  mask: Region {
    x: pill.x
    y: pill.y
    width: pill.width
    height: pill.height
  }

  // Мягкая тень
  Rectangle {
    anchors.centerIn: pill
    anchors.verticalCenterOffset: 5
    width: pill.width + 12
    height: pill.height + 4
    radius: pill.radius + 6
    color: "#000000"
    opacity: 0.35
  }
  Rectangle {
    anchors.centerIn: pill
    anchors.verticalCenterOffset: 2
    width: pill.width + 4
    height: pill.height + 2
    radius: pill.radius + 2
    color: "#000000"
    opacity: 0.7
  }

  // ── Пилюля ──
  Rectangle {
    id: pill
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
    width: root.expanded ? 910 : (root.isPlaying ? 118 : 88)
    height: root.expanded ? 48 : 30
    radius: height / 2
    color: "#000000"
    border.width: root.expanded ? 1 : 0
    border.color: "#1c1c1e"
    clip: true

    Behavior on width  { NumberAnimation { duration: 260; easing.type: Easing.OutQuint } }
    Behavior on height { NumberAnimation { duration: 260; easing.type: Easing.OutQuint } }
    Behavior on radius { NumberAnimation { duration: 260; easing.type: Easing.OutQuint } }

    HoverHandler {
      onHoveredChanged: {
        root.hovered = hovered
        if (hovered) peekTimer.stop()
      }
    }

    // ══════════ Свёрнутый вид ══════════
    Row {
      anchors.centerIn: parent
      spacing: 7
      opacity: root.expanded ? 0 : 1
      Behavior on opacity { NumberAnimation { duration: 120 } }

      Row {
        spacing: 2.5
        anchors.verticalCenter: parent.verticalCenter
        visible: root.isPlaying

        Repeater {
          model: 3
          delegate: Rectangle {
            width: 2.5
            height: 5
            radius: 1.25
            color: root.theme.primary
            anchors.verticalCenter: parent.verticalCenter

            SequentialAnimation on height {
              running: root.isPlaying
              loops: Animation.Infinite
              PauseAnimation { duration: index * 130 }
              NumberAnimation { from: 4; to: 11; duration: 380; easing.type: Easing.InOutSine }
              NumberAnimation { from: 11; to: 4; duration: 380; easing.type: Easing.InOutSine }
            }
          }
        }
      }

      Text {
        id: collapsedClock
        anchors.verticalCenter: parent.verticalCenter
        color: "#f5f5f7"
        font.family: "Inter"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        text: Qt.formatDateTime(new Date(), "HH:mm")
      }

      Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: collapsedClock.text = Qt.formatDateTime(new Date(), "HH:mm")
      }
    }

    // ══════════ Раскрытый вид ══════════
    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: 12
      anchors.rightMargin: 14
      spacing: 10
      opacity: root.expanded ? 1 : 0
      visible: opacity > 0.01
      Behavior on opacity { NumberAnimation { duration: 160 } }

      // Воркспейсы
      Workspaces { theme: root.theme }

      Rectangle {
        Layout.preferredWidth: 1
        Layout.preferredHeight: 18
        color: "#2c2c2e"
      }

      // Центр: медиа / заголовок окна
      Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 34
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
          anchors.fill: parent
          spacing: 10
          visible: root.hasMedia

          Rectangle {
            Layout.preferredWidth: 34
            Layout.preferredHeight: 34
            radius: 8
            color: "#1c1c1e"
            clip: true
            border.width: 1
            border.color: "#2c2c2e"

            Image {
              id: coverImg
              anchors.fill: parent
              source: root.trackArt
              fillMode: Image.PreserveAspectCrop
              sourceSize.width: 34
              sourceSize.height: 34
              visible: status === Image.Ready
            }

            Text {
              anchors.centerIn: parent
              visible: !coverImg.visible
              text: "󰝚"
              color: root.theme.primary
              font.family: "JetBrainsMono Nerd Font"
              font.pixelSize: 14
            }
          }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
              Layout.fillWidth: true
              text: root.trackTitle || "Unknown"
              color: "#f5f5f7"
              font.family: "Inter"
              font.pixelSize: 12
              font.weight: Font.DemiBold
              elide: Text.ElideRight
            }

            Text {
              Layout.fillWidth: true
              text: root.trackArtist
              color: "#8e8e93"
              font.family: "Inter"
              font.pixelSize: 10
              elide: Text.ElideRight
            }

            Rectangle {
              Layout.fillWidth: true
              Layout.preferredHeight: 2
              Layout.topMargin: 2
              radius: 1
              color: "#2c2c2e"

              Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: 1
                color: root.theme.primary
                Behavior on width { NumberAnimation { duration: 180 } }
              }
            }
          }

          // Векторные кнопки
          Row {
            spacing: 10
            Layout.alignment: Qt.AlignVCenter

            // Prev
            Item {
              width: 14; height: 14
              opacity: root.canPrev ? 1.0 : 0.3
              anchors.verticalCenter: parent.verticalCenter

              Rectangle {
                width: 2; height: 9; radius: 1
                color: "#f5f5f7"
                anchors.verticalCenter: parent.verticalCenter
                x: 1
              }
              Rectangle {
                width: 7.5; height: 7.5; radius: 1.5
                color: "#f5f5f7"
                rotation: 45
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.horizontalCenterOffset: -1
              }

              MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                enabled: root.canPrev
                onClicked: if (root.activePlayer) root.activePlayer.previous()
              }
            }

            // Play / Pause
            Rectangle {
              width: 26; height: 26; radius: 13
              color: "#1c1c1e"
              border.width: 1
              border.color: root.theme.primary
              anchors.verticalCenter: parent.verticalCenter

              Row {
                visible: root.isPlaying
                anchors.centerIn: parent
                spacing: 3
                Rectangle { width: 2.5; height: 9; radius: 1.25; color: root.theme.primary }
                Rectangle { width: 2.5; height: 9; radius: 1.25; color: root.theme.primary }
              }

              Rectangle {
                visible: !root.isPlaying
                width: 8; height: 8; radius: 1.5
                color: root.theme.primary
                rotation: 45
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 1
              }

              MouseArea {
                anchors.fill: parent
                onClicked: if (root.activePlayer) root.activePlayer.togglePlaying()
              }
            }

            // Next
            Item {
              width: 14; height: 14
              opacity: root.canNext ? 1.0 : 0.3
              anchors.verticalCenter: parent.verticalCenter

              Rectangle {
                width: 2; height: 9; radius: 1
                color: "#f5f5f7"
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 1
              }
              Rectangle {
                width: 7.5; height: 7.5; radius: 1.5
                color: "#f5f5f7"
                rotation: 45
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.horizontalCenterOffset: 1
              }

              MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                enabled: root.canNext
                onClicked: if (root.activePlayer) root.activePlayer.next()
              }
            }
          }
        }

        WindowTitle {
          anchors.fill: parent
          visible: !root.hasMedia
          theme: root.theme
        }
      }

      Rectangle {
        Layout.preferredWidth: 1
        Layout.preferredHeight: 18
        color: "#2c2c2e"
      }

      // Правая часть: капсула с метриками + часы
      RowLayout {
        spacing: 10
        Layout.alignment: Qt.AlignVCenter

        Rectangle {
          id: metricsCapsule
          Layout.alignment: Qt.AlignVCenter
          implicitWidth: metricsRow.implicitWidth + 20
          implicitHeight: 26
          radius: 13
          color: "#1c1c1e"
          border.width: 1
          border.color: "#2c2c2e"

          Row {
            id: metricsRow
            anchors.centerIn: parent
            spacing: 8

            Weather { theme: root.theme }
            Cpu { theme: root.theme }
            Memory { theme: root.theme }
            Volume { theme: root.theme }
          }
        }

        Tray { Layout.alignment: Qt.AlignVCenter }
        Clock { theme: root.theme; Layout.alignment: Qt.AlignVCenter }
      }
    }
  }
}
