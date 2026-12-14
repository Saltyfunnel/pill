pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../Common"

// Wallpaper picker page: a big preview of the selected wallpaper and a coverflow
// strip of thumbnails underneath.
//   Left / Right or mouse wheel  move along the strip
//   Up / Down or click a tab  switch between All, Images and Live
//   Enter or click on the selected one  apply it (setwall.sh: wallpaper + matugen colours)
//   Type  filter by file name (Backspace edits, Esc clears, then goes back)
//   Tab  jump to a random wallpaper
// Keys arrive through the pill's Keys.forwardTo (see Island.qml), so this item
// does not need active focus itself.
Item {
    id: root
    signal back()
    signal applied()
    implicitWidth: col.implicitWidth
    implicitHeight: col.implicitHeight + 6

    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: home + "/Pictures/Wallpapers"
    readonly property string setwall: home + "/.config/scripts/setwall.sh"
    readonly property int thumbW: 132
    readonly property int thumbH: 80
    // Same hairline as the search bar and the card border.
    readonly property color hairline: Qt.rgba(Theme.textPrimary.r, Theme.textPrimary.g, Theme.textPrimary.b, 0.20)
    // Reserve space for header (34), tabs (28 + 12), strip (thumbH + 24), hint (~20), and Column spacing + outer island padding (108).
    readonly property int reservedH: 34 + 40 + (root.thumbH + 24) + 20 + 108
    readonly property int maxPreviewH: Math.max(120, Theme.maxExpandedH - root.reservedH)

    property var all: []                 // [{ path, still, name, live }]
    property string query: ""
    property string current: ""          // wallpaper currently applied
    readonly property var kinds: ["All", "Images", "Live"]
    property int kind: 0                 // index into kinds
    readonly property var shown: {
        const q = query.toLowerCase()
        const k = kind
        return all.filter(w => (k === 0 || w.live === (k === 2)) && w.name.toLowerCase().indexOf(q) >= 0)
    }
    readonly property var selected: strip.currentIndex >= 0 && strip.currentIndex < shown.length ? shown[strip.currentIndex] : null

    function reset() { query = "" }
    function refresh() {
        query = ""
        cur.reload()
        if (!lister.running) lister.running = true
    }
    // Put the strip on the wallpaper that is applied right now.
    function syncCurrent() {
        const i = shown.findIndex(w => w.path === current)
        strip.currentIndex = i >= 0 ? i : 0
        strip.positionViewAtIndex(strip.currentIndex, ListView.Center)
    }
    function step(d) {
        if (shown.length === 0) return
        strip.currentIndex = Math.max(0, Math.min(shown.length - 1, strip.currentIndex + d))
    }
    function cycleKind(d) {
        kind = (kind + d + kinds.length) % kinds.length
    }
    function random() {
        if (shown.length > 1) strip.currentIndex = Math.floor(Math.random() * shown.length)
    }
    function apply() {
        if (!selected) return
        Quickshell.execDetached([setwall, selected.path])
        current = selected.path
        applied()
    }
    onQueryChanged: Qt.callLater(() => { strip.currentIndex = 0; strip.positionViewAtIndex(0, ListView.Center) })
    onKindChanged: Qt.callLater(root.syncCurrent)

    FileView {
        id: cur
        path: root.home + "/.cache/current_wallpaper"
        printErrors: false
        onLoaded: { root.current = text().trim(); root.syncCurrent() }
    }
    Process {
        id: lister
        // Prints "path<TAB>still", making a thumbnail frame for videos and GIFs.
        command: ["bash", "-c", `
            mkdir -p "$HOME/.cache/wallframes"
            find "$1" -type f | while IFS= read -r f; do
                case "\${f,,}" in
                    *.jpg|*.jpeg|*.png|*.webp) t="$f" ;;
                    *.mp4|*.webm|*.mkv|*.mov|*.gif)
                        t="$HOME/.cache/wallframes/\${f##*/}.jpg"
                        [ -s "$t" ] || ffmpeg -nostdin -loglevel error -y -i "$f" -frames:v 1 -vf scale=960:-2 "$t" ;;
                    *) continue ;;
                esac
                printf '%s\\t%s\\n' "$f" "$t"
            done`, "bash", root.dir]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n").filter(l => l !== "").sort()
                root.all = lines.map(l => {
                    const [p, still] = l.split("\t")
                    // Videos and GIFs get a separate still frame, so they count as live.
                    return { path: p, still: still, name: p.substring(p.lastIndexOf("/") + 1), live: still !== p }
                })
                root.syncCurrent()
            }
        }
    }

    Keys.onPressed: e => {
        if (e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return
        if (e.key === Qt.Key_Left) { root.step(-1); e.accepted = true }
        else if (e.key === Qt.Key_Right) { root.step(1); e.accepted = true }
        else if (e.key === Qt.Key_Up) { root.cycleKind(-1); e.accepted = true }
        else if (e.key === Qt.Key_Down) { root.cycleKind(1); e.accepted = true }
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { root.apply(); e.accepted = true }
        else if (e.key === Qt.Key_Tab) { root.random(); e.accepted = true }
        else if (e.key === Qt.Key_Backspace) { if (root.query.length > 0) root.query = root.query.slice(0, -1); e.accepted = true }
        // Esc clears the search first; with an empty search it falls through and the pill goes back to the menu.
        else if (e.key === Qt.Key_Escape && root.query !== "") { root.query = ""; e.accepted = true }
        else if (e.text.length === 1 && e.text >= " " && e.text !== "\x7f") { root.query += e.text; e.accepted = true }
    }

    // Image with rounded corners (mask effect).
    component RoundImage: Item {
        id: ri
        property alias source: img.source
        property alias sourceSize: img.sourceSize
        property int radius: 16
        Rectangle { anchors.fill: parent; radius: ri.radius; color: Theme.field }
        Image { id: img; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; smooth: true; visible: false }
        Item {
            id: mask
            anchors.fill: parent; visible: false; layer.enabled: true
            Rectangle { anchors.fill: parent; radius: ri.radius }
        }
        MultiEffect { anchors.fill: parent; source: img; maskEnabled: true; maskSource: mask; opacity: img.status === Image.Ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durFast } } }
    }

    // Borderless like the grid buttons: accent icon, circle only on hover.
    component RoundButton: Rectangle {
        id: rb
        property string icon
        signal clicked()
        width: 32; height: 32; radius: 16
        color: rbm.containsMouse ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.durMicro } }
        Icon { anchors.centerIn: parent; name: rb.icon; size: 18; tone: "accent" }
        MouseArea { id: rbm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: rb.clicked() }
    }

    // Small glass chip over the preview (file name, counter).
    component Chip: Rectangle {
        height: 26; radius: 13
        color: Theme.scrim
        border.width: 1; border.color: root.hairline
    }

    Column {
        id: col
        width: parent.width
        spacing: 12

        // Header: back button on left, centered title.
        Item {
            id: header
            width: parent.width; height: 34
            RoundButton { id: backBtn; anchors.verticalCenter: parent.verticalCenter; icon: "back"; onClicked: root.back() }
            Text {
                id: headerTitle
                anchors.centerIn: parent
                text: I18n.tr("Wallpaper")
                color: Theme.textPrimary; font.family: Theme.font; font.pixelSize: Theme.fontClock; font.weight: Font.DemiBold
            }
        }

        // All / Images / Live switch.
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            Repeater {
                model: root.kinds
                delegate: Rectangle {
                    id: tab
                    required property string modelData
                    required property int index
                    readonly property bool on: root.kind === index
                    width: 76; height: 28; radius: 14
                    color: on ? Theme.field : tabMouse.containsMouse ? Theme.hover : "transparent"
                    border.width: 1; border.color: on ? root.hairline : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.durMicro } }
                    Text {
                        anchors.centerIn: parent
                        text: I18n.tr(tab.modelData)
                        color: tab.on ? Theme.textPrimary : Theme.textSecondary
                        font.family: Theme.font; font.pixelSize: Theme.fontCaption
                    }
                    MouseArea {
                        id: tabMouse
                        anchors.fill: parent; hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.kind = tab.index
                    }
                }
            }
        }

        // Slices: the selected wallpaper opens wide, the rest stay as thin strips.
        ListView {
            id: strip
            readonly property int bigW: Math.round(width * 0.62)
            width: parent.width; height: Math.min(280, root.maxPreviewH)
            orientation: ListView.Horizontal
            model: root.shown
            spacing: 6
            clip: true
            interactive: false
            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: (width - bigW) / 2
            preferredHighlightEnd: (width + bigW) / 2
            highlightMoveDuration: 380
            cacheBuffer: 600

            delegate: Item {
                id: d
                required property var modelData
                required property int index
                readonly property bool sel: ListView.isCurrentItem
                width: sel ? strip.bigW : 44; height: strip.height
                Behavior on width { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }

                RoundImage {
                    anchors.fill: parent
                    radius: d.sel ? 22 : 16
                    source: "file://" + d.modelData.still
                    sourceSize: Qt.size(1040, 560)
                    opacity: d.sel || hover.containsMouse ? 1 : 0.55
                    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                }
                Chip {
                    visible: d.sel
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 10
                    width: Math.min(name.implicitWidth + 22, parent.width - 20)
                    Text {
                        id: name
                        anchors.centerIn: parent
                        width: parent.width - 16
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                        text: (d.modelData.live ? "▶ " : "") + d.modelData.name + (d.modelData.path === root.current ? "  ·  current" : "")
                        color: Theme.textPrimary; font.family: Theme.font; font.pixelSize: Theme.fontCaption
                    }
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent; hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { if (d.sel) root.apply(); else strip.currentIndex = d.index }
                }
            }
        }
        Text {
            visible: root.selected === null
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            text: root.all.length === 0 ? "No wallpapers in ~/Pictures/Wallpapers"
                : root.query !== "" ? "No matches"
                : root.kind === 2 ? "No live wallpapers yet (add a video or GIF)"
                : "No image wallpapers yet"
            color: Theme.textSecondary; font.family: Theme.font; font.pixelSize: Theme.fontLabel
        }

        Text {
            width: parent.width
            leftPadding: 8
            rightPadding: 8
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: "← → browse · ↑ ↓ type · Enter apply · Tab random"
            color: Theme.textSecondary; font.family: Theme.font; font.pixelSize: Theme.fontTiny
        }
    }

    // Mouse wheel / touchpad over the page moves along the strip (clicks pass through).
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        property real last: 0
        onWheel: w => {
            const now = Date.now()
            if (now - last < 70) return
            last = now
            const d = Math.abs(w.angleDelta.x) > Math.abs(w.angleDelta.y) ? w.angleDelta.x : w.angleDelta.y
            if (d !== 0) root.step(d > 0 ? -1 : 1)
        }
    }
}
