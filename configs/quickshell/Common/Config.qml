pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Saved weather town (blank = auto-detect).
Singleton {
    id: root
    property string weatherTown: ""
    property bool ready: false
    readonly property string file: Quickshell.env("HOME") + "/.config/island-shell/weather-town"

    function setWeatherTown(name) {
        weatherTown = name.trim()
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf %s "$2" > "$1"', "sh", file, weatherTown])
    }
    FileView {
        path: root.file
        printErrors: false
        onLoaded: { root.weatherTown = text().trim(); root.ready = true }
        onLoadFailed: root.ready = true
    }
}
