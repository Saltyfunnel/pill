import QtQuick
import Quickshell
import Quickshell.Io
import "../Common"

// Compact weather readout for the expanded island header (data from wttr.in).
// Self-contained: no singleton or qmldir entry needed.
Item {
    id: root

    // Leave empty to auto-detect by IP, or set a town, e.g. "Edinburgh".
    property string town: ""
    property bool editing: false
    property bool pending: false
    readonly property string townFile: Quickshell.env("HOME") + "/.config/island-shell/weather-town"

    function save(name) {
        editing = false
        town = name.trim()
        temp = ""; desc = ""
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" > "$1"', "sh", townFile, town])
        refetch()
    }
    function refetch() { if (fetcher.running) pending = true; else fetcher.running = true }

    FileView {
        path: root.townFile
        printErrors: false
        onLoaded: { root.town = text().trim(); root.refetch() }
    }

    property string temp: ""
    property string desc: ""
    property string icon: ""
    readonly property bool ready: temp !== ""
    readonly property string url: "https://wttr.in/" + encodeURIComponent(town) + "?format=j1"

    implicitWidth: editing ? 160 : row.implicitWidth
    implicitHeight: row.implicitHeight

    // Map wttr.in weather codes to a Font Awesome glyph (Hack Nerd Font),
    // so the icon can be tinted with the matugen accent.
    function iconFor(code) {
        if (code === 113) return "\uf185"                         // sun
        if ([200, 386, 389, 392, 395].indexOf(code) >= 0) return "\uf0e7"   // bolt
        if ([179, 227, 230, 323, 326, 329, 332, 335, 338, 368, 371,
             182, 185, 281, 284, 311, 314, 317, 320, 350, 362, 365, 374, 377].indexOf(code) >= 0) return "\uf2dc"   // snow / sleet
        if ([176, 263, 266, 293, 296, 299, 302, 305, 308, 353, 356, 359].indexOf(code) >= 0) return "\uf043"       // rain drop
        return "\uf0c2"                                           // cloud (cloudy, fog, default)
    }

    function parse(raw) {
        try {
            const c = JSON.parse(raw).current_condition[0]
            temp = c.temp_C + "°"
            desc = c.weatherDesc[0].value
            icon = iconFor(parseInt(c.weatherCode))
        } catch (e) {
            // Keep the previous values if the request or parsing fails.
        }
    }

    Process {
        id: fetcher
        command: ["curl", "-sf", "--max-time", "10", root.url]
        running: true
        onExited: if (root.pending) { root.pending = false; fetcher.running = true }
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    // Refresh every 30 min; retry every minute until the first success.
    Timer {
        interval: root.ready ? 1800000 : 60000
        running: true
        repeat: true
        onTriggered: if (!fetcher.running) fetcher.running = true
    }

    // Click to type a town. Enter saves (empty = auto), Escape cancels.
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: { root.editing = true; input.text = root.town; input.forceActiveFocus(); input.selectAll() }
    }
    Rectangle {
        visible: root.editing
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 160; height: 32; radius: 16
        color: Theme.field
        TextInput {
            id: input
            anchors.fill: parent
            anchors.margins: 8
            clip: true
            color: Theme.textPrimary; font.family: Theme.font; font.pixelSize: Theme.fontCaption
            onAccepted: root.save(text)
            Keys.onEscapePressed: root.editing = false
        }
    }

    Row {
        id: row
        visible: !root.editing
        spacing: Theme.space4

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: Theme.fill
            font.family: Theme.font
            font.pixelSize: 24
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            Text {
                text: root.temp
                color: Theme.textPrimary
                font.family: Theme.font
                font.pixelSize: Theme.fontTitle
                font.weight: Font.Medium
            }
            Text {
                text: root.ready ? root.desc : "Click to set town"
                width: Math.min(implicitWidth, 130)
                elide: Text.ElideRight
                color: Theme.textSecondary
                font.family: Theme.font
                font.pixelSize: Theme.fontCaption
            }
        }
    }
}
