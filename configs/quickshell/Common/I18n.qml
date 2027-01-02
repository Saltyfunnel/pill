pragma Singleton
import QtQuick
import Quickshell

// Text formatting helpers. Usage: I18n.tr("Volume %1%", value)
Singleton {
    id: root
    readonly property var locale: Qt.locale("en_GB")

    // Replaces %1…%9, highest first so %1 does not clash with %10
    function tr(s) {
        let t = s
        for (let i = arguments.length - 1; i >= 1; i--) t = t.split("%" + i).join(String(arguments[i]))
        return t
    }
    // "Thursday, 15 October"
    function longDate(d) { return d.toLocaleDateString(root.locale, "dddd, d MMMM") }
}
