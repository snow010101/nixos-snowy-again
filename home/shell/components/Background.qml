import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
  id: root

  property real parallaxRatio: 1.2
  property int imgWidth: 1920
  property int imgHeight: 1080
  property real scrW: root.screen ? root.screen.width : 1920
  property real scrH: root.screen ? root.screen.height : 1080
  property real scaleFactor: Math.max(scrW / imgWidth, scrH / imgHeight) * parallaxRatio
  property real scaledW: imgWidth * scaleFactor
  property real scaledH: imgHeight * scaleFactor
  property real overflowX: Math.max(0, scaledW - scrW)
  property real overflowY: Math.max(0, scaledH - scrH)

  property int activeTag: 1
  property int totalTags: 9
  property string wallpaperPath: ""
  property bool pendingFade: false

  property real fracX: totalTags <= 1 ? 0.5 : (activeTag - 1) / (totalTags - 1)
  property real fracY: 0.5

  FileView {
    id: wpFile
    path: Quickshell.env("HOME") + "/.config/quickshell/wallpaper"
    preload: true
    watchChanges: true
    onFileChanged: reload()
    onTextChanged: {
      const raw = wpFile.text()
      if (raw && raw.trim().length > 0) root.wallpaperPath = raw.trim()
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    onTriggered: wpFile.reload()
  }

  Process {
    id: idProc
    command: ["identify", "-format", "%w %h", root.wallpaperPath]
    running: false
    stdout: StdioCollector {
      id: idOut
      onStreamFinished: {
        const parts = idOut.text.trim().split(" ")
        const w = parseInt(parts[0])
        const h = parseInt(parts[1])
        if (w > 0 && h > 0) {
          root.imgWidth = w
          root.imgHeight = h
        }
      }
    }
  }

  onWallpaperPathChanged: {
    if (!wallpaperPath || wallpaperPath.length === 0) return
    const newSrc = "file://" + wallpaperPath

    if (currImg.source.toString() !== "" && currImg.status === Image.Ready) {
      prevImg.source = currImg.source
      prevImg.opacity = 1
    }

    currImg.source = newSrc
    idProc.running = true

    if (currImg.status === Image.Ready) {
      fadeAnim.restart()
    } else {
      pendingFade = true
    }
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
          let act = 1
          for (let i = 0; i < tags.length; i++) {
            if (tags[i].is_active) { act = tags[i].index; break }
          }
          root.activeTag = act
          root.totalTags = tags.length
        } catch (e) {}
      }
    }
  }

  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Background
  WlrLayershell.namespace: "quickshell:background"
  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"

  // Новое изображение (снизу)
  Image {
    id: currImg
    z: 1
    source: ""
    width: root.scaledW
    height: root.scaledH
    fillMode: Image.PreserveAspectCrop
    asynchronous: true

    x: -root.overflowX * root.fracX
    y: -root.overflowY * root.fracY

    Behavior on x {
      NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
    }
    Behavior on y {
      NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
    }

    onStatusChanged: {
      if (status === Image.Ready && root.pendingFade) {
        root.pendingFade = false
        fadeAnim.restart()
      }
    }
  }

  // Старое изображение (сверху), плавно растворяется
  Image {
    id: prevImg
    z: 2
    source: ""
    opacity: 0
    width: root.scaledW
    height: root.scaledH
    fillMode: Image.PreserveAspectCrop
    asynchronous: true

    x: -root.overflowX * root.fracX
    y: -root.overflowY * root.fracY

    Behavior on x {
      NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
    }
    Behavior on y {
      NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
    }
  }

  NumberAnimation {
    id: fadeAnim
    target: prevImg
    property: "opacity"
    from: 1
    to: 0
    duration: 650
    easing.type: Easing.OutCubic
    onFinished: prevImg.source = ""
  }
}
