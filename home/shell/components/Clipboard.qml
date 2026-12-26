// components/Clipboard.qml — стиль как у rofi theme.rasi
// IPC: qs ipc call clip toggle | open | close
// Требует: cliphist, wl-clipboard
import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    property var theme: ({})

    // токены 1:1 из rofi theme.rasi / colors.rasi
    readonly property color selBg:  root.theme.primary   || "#a6e3a1"
    readonly property color selFg:  root.theme.onPrimary || "#000000"
    readonly property color fg:     "#8e8e93"
    readonly property color muted:  "#8e8e93"
    readonly property color input:  "#0fffffff"
    readonly property color hover:  "#0fffffff"
    readonly property color cardBg: "#000000"
    readonly property color err:    root.theme.error     || "#ff453a"
    readonly property string uiFont: "Inter"

    property bool opened: false
    visible: opened

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:clip"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    focusable: true

    property var entries: []
    property var filtered: []
    property int selIndex: 0
    property bool confirmClear: false

    function refresh() { listProc.running = true }

    function applyFilter() {
        const q = search.text.trim().toLowerCase()
        filtered = q.length ? entries.filter(e => e.text.toLowerCase().includes(q)) : entries
        selIndex = Math.min(selIndex, Math.max(0, filtered.length - 1))
    }

    function copyEntry(e) {
        if (!e) return
            copyProc.line = e.raw
            copyProc.running = true
            root.opened = false
    }

    function deleteEntry(e) {
        if (!e) return
            delProc.id_ = String(e.id)
            delProc.running = true
    }

    Process {
        id: listProc
        command: ["cliphist", "list"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const ln of this.text.split("\n")) {
                    if (!ln.length) continue
                        const tab = ln.indexOf("\t")
                        out.push({
                            id: tab > 0 ? (parseInt(ln.slice(0, tab), 10) || 0) : 0,
                                 text: tab > 0 ? ln.slice(tab + 1) : ln,
                                 raw: ln
                        })
                }
                root.entries = out
                root.applyFilter()
            }
        }
    }

    Process {
        id: copyProc
        property string line: ""
        command: ["sh", "-c", "cliphist decode \"$0\" | wl-copy", line]
        running: false
    }

    Process {
        id: delProc
        property int id_: 0
        command: ["cliphist", "delete", String(id_)]
        running: false
        onRunningChanged: if (!running) root.refresh()
    }

    Process {
        id: wipeProc
        command: ["cliphist", "wipe"]
        running: false
        onRunningChanged: if (!running) root.refresh()
    }

    Timer { interval: 2500; repeat: true; running: root.opened; onTriggered: root.refresh() }
    Timer { id: clearGuard; interval: 2500; onTriggered: root.confirmClear = false }

    IpcHandler {
        target: "clip"
        function toggle() { root.opened = !root.opened }
        function open() { root.opened = true }
        function close() { root.opened = false }
    }

    onOpenedChanged: {
        if (opened) {
            search.text = ""
            selIndex = 0
            confirmClear = false
            refresh()
            search.forceActiveFocus()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.opened ? 0.45 : 0
        Behavior on opacity { NumberAnimation { duration: 160 } }
        MouseArea { anchors.fill: parent; onClicked: root.opened = false }
    }

    // window { } из theme.rasi
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 520
        height: 470
        radius: 22
        color: root.cardBg
        border.width: 1
        border.color: root.cardBg
        opacity: root.opened ? 1 : 0
        scale: root.opened ? 1 : 0.97
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            // inputbar { }
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: root.input
                }
                Text {
                    id: prompt
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: ""
                    color: root.muted
                    font.family: root.uiFont
                    font.pixelSize: 13
                }
                Text {
                    anchors.left: prompt.right
                    anchors.leftMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    text: ":"
                    color: root.muted
                    font.family: root.uiFont
                    font.pixelSize: 13
                }
                TextField {
                    id: search
                    anchors.left: prompt.right
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    color: root.fg
                    font.family: root.uiFont
                    font.pixelSize: 13
                    background: null
                    verticalAlignment: TextInput.AlignVCenter
                    onTextChanged: { root.selIndex = 0; root.applyFilter() }
                    Keys.onUpPressed: root.selIndex = Math.max(0, root.selIndex - 1)
                    Keys.onDownPressed: root.selIndex = Math.min(root.filtered.length - 1, root.selIndex + 1)
                    Keys.onReturnPressed: root.copyEntry(root.filtered[root.selIndex])
                    Keys.onEscapePressed: root.opened = false
                }
            }

            // listview { } — 8 строк, без скроллбара
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 8 * 40
                clip: true

                Text {
                    anchors.centerIn: parent
                    visible: root.filtered.length === 0
                    text: root.entries.length === 0 ? "История пуста — скопируй что-нибудь" : "Ничего не найдено"
                    color: root.muted
                    font.family: root.uiFont
                    font.pixelSize: 13
                }

                ListView {
                    id: list
                    anchors.fill: parent
                    clip: true
                    spacing: 4
                    model: root.filtered.length
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AlwaysOff }

                    delegate: Item {
                        width: list.width
                        height: 36

                        Rectangle {
                            anchors.fill: parent
                            radius: 10
                            color: index === root.selIndex ? root.selBg
                            : (rowHover.hovered ? root.hover : "transparent")
                            Behavior on color { ColorAnimation { duration: 90 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 10
                                spacing: 10

                                Text {
                                    text: root.filtered[index] ? root.filtered[index].text : ""
                                    color: index === root.selIndex ? root.selFg : root.fg
                                    font.family: root.uiFont
                                    font.pixelSize: 13
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Text {
                                    text: "✕"
                                    color: index === root.selIndex ? root.selFg : root.muted
                                    font.pixelSize: 11
                                    visible: delHover.hovered
                                    Layout.alignment: Qt.AlignVCenter
                                    HoverHandler { id: delHover }
                                    MouseArea {
                                        anchors.fill: parent
                                        anchors.margins: -6
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.deleteEntry(root.filtered[index])
                                    }
                                }
                            }

                            HoverHandler { id: rowHover }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.copyEntry(root.filtered[index])
                            }
                        }
                    }
                }
            }

            // sidebar { } — счётчик + кнопка очистки
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: root.filtered.length
                    color: root.muted
                    font.family: root.uiFont
                    font.pixelSize: 11
                }
                Text {
                    text: "/"
                    color: root.muted
                    font.family: root.uiFont
                    font.pixelSize: 11
                }
                Text {
                    text: root.entries.length
                    color: root.muted
                    font.family: root.uiFont
                    font.pixelSize: 11
                }
                Item { Layout.fillWidth: true }
                Rectangle {
                    Layout.preferredWidth: clearRow.width + 16
                    Layout.preferredHeight: 26
                    radius: 10
                    color: root.confirmClear ? root.err : (clearHover.hovered ? root.selBg : "transparent")
                    Behavior on color { ColorAnimation { duration: 100 } }
                    Row {
                        id: clearRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: root.confirmClear ? "Точно?" : "Очистить"
                            color: root.confirmClear ? "#ffffff" : (clearHover.hovered ? root.selFg : root.muted)
                            font.family: root.uiFont
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    HoverHandler { id: clearHover }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.confirmClear) {
                                wipeProc.running = true
                                root.confirmClear = false
                            } else {
                                root.confirmClear = true
                                clearGuard.restart()
                            }
                        }
                    }
                }
            }

            // message { }
            Text {
                Layout.fillWidth: true
                text: "↑↓ навигация · Enter / клик — копировать · ✕ — удалить · Esc — закрыть"
                color: root.muted
                font.family: root.uiFont
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }
    }
}
