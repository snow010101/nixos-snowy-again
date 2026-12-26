import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import QtQuick.Effects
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

  property string mode: "auto"

  property real pointerX: 0
  property real pointerY: 0
  property bool pointerActive: false
  property bool winHeld: false

  property bool lingering: false
  property bool mediaPeek: false
  property bool pinned: false
  property bool fullscreen: false
  property int activeClients: 0

  readonly property bool emptyDesktop: activeClients === 0
  readonly property bool inBig: pointerActive
  readonly property bool inSmall: pointerActive && pointerY < 12 && Math.abs(pointerX - width / 2) < 160
  readonly property bool shown: !fullscreen && (mode !== "auto"
  || (emptyDesktop || lingering || mediaPeek || pinned))
  readonly property bool expanded: shown && (inBig || pinned || mediaPeek || winHeld)
  readonly property bool tucked: mode === "auto" && !shown
  readonly property bool hasMedia: activePlayer !== null && (activePlayer.trackTitle || "").length > 0
  readonly property bool isPlaying: activePlayer !== null && activePlayer.playbackState === MprisPlaybackState.Playing

  function over(item) {
    if (!pointerActive || !item) return false
      const p = item.mapFromItem(null, pointerX, pointerY)
      return item.contains(p)
  }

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

  Timer { id: peekTimer; interval: 2800; onTriggered: root.mediaPeek = false }
  Timer { id: revealTimer; interval: 90; onTriggered: root.lingering = true }
  Timer { id: tuckTimer; interval: 600; onTriggered: root.lingering = false }

  Timer {
    interval: 1000
    repeat: true
    running: root.isPlaying
    onTriggered: if (root.activePlayer) root.activePlayer.positionChanged()
  }

  Process {
    command: ["mmsg", "watch", "all-tags"]
    running: true
    stdout: SplitParser {
      onRead: function(data) {
        try {
          const p = JSON.parse(data)
          if (!p.all_tags || !p.all_tags[0]) return
            const tags = p.all_tags[0].tags
            for (let i = 0; i < tags.length; i++) {
              if (tags[i].is_active) {
                root.activeClients = tags[i].client_count || 0
                break
              }
            }
        } catch (e) {}
      }
    }
  }

  Process {
    command: ["mmsg", "watch", "focusing-client"]
    running: true
    stdout: SplitParser {
      onRead: function(data) {
        try {
          const p = JSON.parse(data)
          root.fullscreen = !!(p.is_fullscreen || p.fullscreen || p.state === "fullscreen")
        } catch (e) {}
      }
    }
  }

  IpcHandler {
    target: "island"
    function expand() { if (!root.fullscreen) root.pinned = true }
    function collapse() { root.pinned = false; root.mediaPeek = false; root.lingering = false }
    function toggle() { if (!root.fullscreen) root.pinned = !root.pinned }
    function dock() { root.mode = "dock" }
    function float() { root.mode = "float" }
    function autoHide() { root.mode = "auto" }
  }

  anchors { top: true }
  margins { top: 0 }
  implicitWidth: 1080
  implicitHeight: 84
  color: "transparent"
  focusable: true

  exclusiveZone: root.mode === "dock" ? 44 : 0
  WlrLayershell.layer: root.mode === "dock" ? WlrLayer.Top : WlrLayer.Overlay
  WlrLayershell.namespace: "quickshell:island"

  Keys.onPressed: function(event) {
    if (event.key === Qt.Key_Meta) {
      root.winHeld = true
      event.accepted = true
    }
  }

  Keys.onReleased: function(event) {
    if (event.key === Qt.Key_Meta) {
      root.winHeld = false
      event.accepted = true
    }
  }

  mask: Region {
    x: root.shown ? 2 : (root.width / 2 - 160)
    y: 0
    width: root.fullscreen ? 0 : (root.shown ? 1076 : 320)
    height: root.shown ? 80 : 12
  }

  Item {
    id: hotzone
    x: 2
    y: 0
    width: 1076
    height: 80
    z: 100
    visible: !root.fullscreen

    HoverHandler {
      id: zoneHover
      onHoveredChanged: {
        root.pointerActive = hovered
        if (hovered) {
          root.forceActiveFocus()
          tuckTimer.stop()
          if (root.inSmall) revealTimer.restart()
        } else {
          revealTimer.stop()
          tuckTimer.restart()
        }
      }
      onPointChanged: {
        const sp = hotzone.mapToItem(null, point.position.x, point.position.y)
        root.pointerX = sp.x
        root.pointerY = sp.y
        if (hovered) {
          if (root.inSmall) revealTimer.restart()
            if (root.shown) {
              tuckTimer.stop()
              root.lingering = true
            }
        }
      }
    }
  }

  Rectangle {
    id: pill
    anchors.horizontalCenter: parent.horizontalCenter
    y: root.shown ? 8 : (5 - height)
    width: root.expanded ? 1020 : (root.tucked ? 56 : (root.isPlaying ? 126 : 94))
    height: root.expanded ? 52 : 32
    radius: height / 2
    color: "#000000"
    border.width: root.expanded ? 1 : 0
    border.color: "#1c1c1e"
    clip: true
    visible: !root.fullscreen

    Behavior on width  { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on y {
      NumberAnimation { duration: root.shown ? 220 : 200; easing.type: Easing.OutCubic }
    }

    Rectangle {
      anchors.horizontalCenter: parent.horizontalCenter
      y: parent.height - 4
      width: 24
      height: 2
      radius: 1
      color: root.theme.primary
      opacity: root.tucked ? 1 : 0
      Behavior on opacity { NumberAnimation { duration: 140 } }
    }

    Row {
      anchors.centerIn: parent
      spacing: 8
      visible: root.shown && !root.expanded

      Row {
        spacing: 3
        anchors.verticalCenter: parent.verticalCenter
        visible: root.isPlaying

        Repeater {
          model: 3
          delegate: Rectangle {
            width: 3
            height: 6
            radius: 1.5
            color: root.theme.primary
            anchors.verticalCenter: parent.verticalCenter

            SequentialAnimation on height {
              running: root.isPlaying
              loops: Animation.Infinite
              PauseAnimation { duration: index * 130 }
              NumberAnimation { from: 5; to: 13; duration: 380; easing.type: Easing.InOutSine }
              NumberAnimation { from: 13; to: 5; duration: 380; easing.type: Easing.InOutSine }
            }
          }
        }
      }

      Text {
        id: collapsedClock
        anchors.verticalCenter: parent.verticalCenter
        color: "#f5f5f7"
        font.family: "Inter"
        font.pixelSize: 14
        font.weight: Font.DemiBold
        text: Qt.formatDateTime(new Date(), "HH:mm")
      }

      Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: collapsedClock.text = Qt.formatDateTime(new Date(), "HH:mm")
      }
    }

    Item {
      width: 1020 - 36
      height: 52
      anchors.centerIn: parent
      visible: root.expanded

      RowLayout {
        anchors.fill: parent
        spacing: 12

        Workspaces { theme: root.theme; island: root }

        Rectangle {
          Layout.preferredWidth: 1
          Layout.preferredHeight: 22
          color: "#2c2c2e"
        }

        Item {
          Layout.fillWidth: true
          Layout.preferredHeight: 38
          Layout.alignment: Qt.AlignVCenter

          RowLayout {
            anchors.fill: parent
            spacing: 12
            visible: root.hasMedia

            Item {
              Layout.preferredWidth: 38
              Layout.preferredHeight: 38
              Layout.alignment: Qt.AlignVCenter

              Image {
                id: coverImg
                anchors.fill: parent
                source: root.trackArt
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 76
                sourceSize.height: 76
                asynchronous: true
                visible: false
              }

              ShaderEffectSource {
                id: coverMask
                width: 38
                height: 38
                visible: false
                smooth: true
                textureSize: Qt.size(76, 76)
                sourceItem: Rectangle {
                  width: 38
                  height: 38
                  radius: 10
                  color: "white"
                }
              }

              MultiEffect {
                anchors.fill: parent
                source: coverImg
                maskEnabled: true
                maskSource: coverMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
                visible: coverImg.status === Image.Ready
              }

              Text {
                anchors.centerIn: parent
                visible: coverImg.status !== Image.Ready
                text: "󰝚"
                color: "#8e8e93"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 18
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
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
              }

              Text {
                Layout.fillWidth: true
                text: root.trackArtist
                color: "#8e8e93"
                font.family: "Inter"
                font.pixelSize: 11
                elide: Text.ElideRight
              }

              Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 3
                Layout.topMargin: 2
                radius: 1.5
                color: "#2c2c2e"

                Rectangle {
                  width: parent.width * root.progress
                  height: parent.height
                  radius: 1.5
                  color: root.theme.primary
                  Behavior on width { NumberAnimation { duration: 950; easing.type: Easing.Linear } }
                }
              }
            }

            Row {
              spacing: 14
              Layout.alignment: Qt.AlignVCenter

              Item {
                id: prevBtn
                width: 18; height: 18
                anchors.verticalCenter: parent.verticalCenter
                opacity: root.canPrev ? (root.over(prevBtn) ? 1.0 : 0.85) : 0.3
                scale: prevArea.pressed ? 0.85 : 1.0
                Behavior on opacity { NumberAnimation { duration: 120 } }
                Behavior on scale {
                  NumberAnimation {
                    duration: prevArea.pressed ? 80 : 300
                    easing.type: prevArea.pressed ? Easing.OutQuad : Easing.OutBack
                    easing.overshoot: 1.7
                  }
                }

                Rectangle {
                  x: 1.5
                  width: 2.5; height: 13; radius: 1.25
                  color: "#f5f5f7"
                  anchors.verticalCenter: parent.verticalCenter
                }
                Shape {
                  x: 5
                  width: 12; height: 15
                  anchors.verticalCenter: parent.verticalCenter
                  preferredRendererType: Shape.CurveRenderer
                  ShapePath {
                    fillColor: "#f5f5f7"
                    strokeColor: "#f5f5f7"
                    strokeWidth: 2.5
                    joinStyle: ShapePath.RoundJoin
                    startX: 10; startY: 2
                    PathLine { x: 2.5; y: 7.5 }
                    PathLine { x: 10; y: 13 }
                    PathLine { x: 10; y: 2 }
                  }
                }

                MouseArea {
                  id: prevArea
                  anchors.fill: parent
                  anchors.margins: -6
                  enabled: root.canPrev
                  cursorShape: Qt.PointingHandCursor
                  onClicked: if (root.activePlayer) root.activePlayer.previous()
                }
              }

              Item {
                id: playBtn
                width: 30; height: 30
                anchors.verticalCenter: parent.verticalCenter

                scale: playArea.pressed ? 0.82 : (root.over(playBtn) ? 1.06 : 1.0)
                Behavior on scale {
                  NumberAnimation {
                    duration: playArea.pressed ? 80 : 320
                    easing.type: playArea.pressed ? Easing.OutQuad : Easing.OutBack
                    easing.overshoot: 1.8
                  }
                }

                Rectangle {
                  anchors.fill: parent
                  radius: width / 2
                  color: "#ffffff"
                  opacity: playArea.pressed ? 0.12 : (root.over(playBtn) ? 0.06 : 0.0)
                  Behavior on opacity { NumberAnimation { duration: 120 } }
                }

                Row {
                  id: pauseIcon
                  anchors.centerIn: parent
                  spacing: 4
                  opacity: root.isPlaying ? 1 : 0
                  scale: root.isPlaying ? 1 : 0.5
                  visible: opacity > 0.01
                  Behavior on opacity { NumberAnimation { duration: 150 } }
                  Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

                  Rectangle { width: 3.5; height: 14; radius: 1.75; color: root.theme.primary }
                  Rectangle { width: 3.5; height: 14; radius: 1.75; color: root.theme.primary }
                }

                Shape {
                  id: playIcon
                  width: 15; height: 16
                  anchors.centerIn: parent
                  anchors.horizontalCenterOffset: 1
                  opacity: root.isPlaying ? 0 : 1
                  scale: root.isPlaying ? 0.5 : 1
                  visible: opacity > 0.01
                  Behavior on opacity { NumberAnimation { duration: 150 } }
                  Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }
                  preferredRendererType: Shape.CurveRenderer
                  ShapePath {
                    fillColor: root.theme.primary
                    strokeColor: root.theme.primary
                    strokeWidth: 2.5
                    joinStyle: ShapePath.RoundJoin
                    startX: 2; startY: 2
                    PathLine { x: 12; y: 8 }
                    PathLine { x: 2; y: 14 }
                    PathLine { x: 2; y: 2 }
                  }
                }

                MouseArea {
                  id: playArea
                  anchors.fill: parent
                  anchors.margins: -4
                  cursorShape: Qt.PointingHandCursor
                  onClicked: if (root.activePlayer) root.activePlayer.togglePlaying()
                }
              }

              Item {
                id: nextBtn
                width: 18; height: 18
                anchors.verticalCenter: parent.verticalCenter
                opacity: root.canNext ? (root.over(nextBtn) ? 1.0 : 0.85) : 0.3
                scale: nextArea.pressed ? 0.85 : 1.0
                Behavior on opacity { NumberAnimation { duration: 120 } }
                Behavior on scale {
                  NumberAnimation {
                    duration: nextArea.pressed ? 80 : 300
                    easing.type: nextArea.pressed ? Easing.OutQuad : Easing.OutBack
                    easing.overshoot: 1.7
                  }
                }

                Shape {
                  x: 1
                  width: 12; height: 15
                  anchors.verticalCenter: parent.verticalCenter
                  preferredRendererType: Shape.CurveRenderer
                  ShapePath {
                    fillColor: "#f5f5f7"
                    strokeColor: "#f5f5f7"
                    strokeWidth: 2.5
                    joinStyle: ShapePath.RoundJoin
                    startX: 2; startY: 2
                    PathLine { x: 9.5; y: 7.5 }
                    PathLine { x: 2; y: 13 }
                    PathLine { x: 2; y: 2 }
                  }
                }
                Rectangle {
                  x: 13.5
                  width: 2.5; height: 13; radius: 1.25
                  color: "#f5f5f7"
                  anchors.verticalCenter: parent.verticalCenter
                }

                MouseArea {
                  id: nextArea
                  anchors.fill: parent
                  anchors.margins: -6
                  enabled: root.canNext
                  cursorShape: Qt.PointingHandCursor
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
          Layout.preferredHeight: 22
          color: "#2c2c2e"
        }

        RowLayout {
          spacing: 12
          Layout.alignment: Qt.AlignVCenter

          Row {
            spacing: 14
            Layout.alignment: Qt.AlignVCenter
            Weather { theme: root.theme }
            Cpu { theme: root.theme }
            Memory { theme: root.theme }
            Volume { theme: root.theme }
          }

          Tray { Layout.alignment: Qt.AlignVCenter }
          Clock { theme: root.theme; Layout.alignment: Qt.AlignVCenter }
        }
      }
    }
  }
}
