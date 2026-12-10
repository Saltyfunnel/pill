import QtQuick
import "../Common"

// Shader light drawn over the pill. It only animates for a moment after burst().
ShaderEffect {
    id: fx
    property Item target
    property real pad: 36
    property real radius: target.radius
    property real energy: 0
    property vector2d size: Qt.vector2d(width, height)
    property color accent: Theme.fill

    x: target.x - pad
    y: target.y - pad
    width: target.width + pad * 2
    height: target.height + pad * 2
    fragmentShader: Qt.resolvedUrl("shaders/pillfx.frag.qsb")

    function burst() { if (!Theme.reduceMotion) anim.restart() }
    NumberAnimation { id: anim; target: fx; property: "energy"; from: 1; to: 0; duration: 1100; easing.type: Easing.OutQuad }
}
