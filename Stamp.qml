import QtQuick
import qs.sdk

// A postage stamp with the wallpaper of the day on it.
Item {
    id: root

    property var plugin: null
    property string picture: ""
    property color behind: "black"

    readonly property real tooth: Math.max(2, width / 11)

    Rectangle {
        anchors.fill: parent
        // The paper, light in a dark theme and in a light one
        color: root.plugin.theme.subtext1.hslLightness > root.plugin.theme.base.hslLightness ? root.plugin.theme.subtext1 : Qt.lighter(root.plugin.theme.base, 1.08)
    }

    // The holes along the edge
    Repeater {
        model: 4

        Item {
            id: side

            required property int index
            readonly property bool level: index < 2
            readonly property real length: level ? root.width : root.height
            readonly property int count: Math.max(2, Math.round(length / root.tooth))

            Repeater {
                model: side.count + 1

                Rectangle {
                    required property int index
                    readonly property real along: index * side.length / side.count

                    width: root.tooth * 0.56
                    height: width
                    radius: width / 2
                    color: root.behind
                    x: (side.level ? along : (side.index === 2 ? 0 : root.width)) - width / 2
                    y: (side.level ? (side.index === 0 ? 0 : root.height) : along) - height / 2
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: root.tooth * 0.9
        color: root.plugin.theme.surface2

        PluginIcon {
            anchors.centerIn: parent
            visible: photo.status !== Image.Ready
            font.pixelSize: Math.max(6, parent.width * 0.5)
            color: root.plugin.theme.mauve
            text: "󰔟"
        }

        Image {
            id: photo
            anchors.fill: parent
            source: root.picture
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
        }
    }
}
