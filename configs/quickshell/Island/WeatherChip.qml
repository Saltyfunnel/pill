import QtQuick
import "../Common"

// Small weather summary; click for the full pop-down with calendar.
Item {
    id: root
    signal clicked()
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: 8
        Text { text: Weather.loaded ? Weather.icon : ""; color: Theme.fill; font.family: Theme.font; font.pixelSize: 22; anchors.verticalCenter: parent.verticalCenter }
        Column {
            Text { text: Weather.loaded ? Weather.tempC + "°" : "Weather"; color: Theme.textPrimary; font.family: Theme.font; font.pixelSize: 18 }
            Text { text: Weather.loaded ? Weather.desc : ""; color: Theme.textSecondary; font.family: Theme.font; font.pixelSize: Theme.fontCaption }
        }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
