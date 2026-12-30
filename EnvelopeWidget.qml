import QtQuick
import qs.sdk

Widget {
    id: root

    readonly property var main: plugin ? plugin.main : null
    // A stand-in for the widget picker
    readonly property var sample: ({ id: "sample", text: "", sealed: Date.now() - 12 * 86400000, opens: Date.now() + 43 * 86400000, surprise: false, stamp: "" })
    readonly property var pile: previewMode ? [sample] : (main ? main.sealed : [])
    readonly property var first: pile.length > 0 ? pile[0] : null
    readonly property bool due: !previewMode && first !== null && main !== null && first.opens <= main.now.getTime()
    property bool asked: false

    minWidth: 150
    minHeight: 100
    minAspect: 1.2
    maxAspect: 2

    function press() {
        if (editing || previewMode || !main || opener.running) return;
        if (!first) {
            plugin.popups.open("write");
        } else if (due) {
            opener.start();
        } else {
            asked = true;
            forget.restart();
            shake.restart();
        }
    }

    // The letters below the first one
    Repeater {
        model: Math.min(2, Math.max(0, root.pile.length - 1))

        Rectangle {
            required property int index
            anchors.centerIn: parent
            width: envelope.width
            height: envelope.height
            radius: 6 * envelope.unit
            color: index === 0 ? root.plugin.theme.surface1 : root.plugin.theme.surface2
            rotation: index === 0 ? 4 : -3
            z: -1 - index
        }
    }

    Loader {
        id: holder
        active: root.plugin !== null
        anchors.fill: parent

        sourceComponent: Item {
            property alias envelope: inner

            Envelope {
                id: inner
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height * 1.5) * 0.93
                height: width / 1.5
                plugin: root.plugin
                letter: root.first
                due: root.due
                line: {
                    if (!root.first) return root.plugin.t("empty_hint", "Click to start a letter");
                    if (root.previewMode) return root.main ? root.main.shortDate(root.first.opens) : "";
                    if (root.due || root.asked) return root.main.opensText(root.first);
                    return root.first.surprise ? root.plugin.t("some_day", "On some day") : root.main.dateText(root.first.opens);
                }
            }
        }
    }

    readonly property var envelope: holder.item ? holder.item.envelope : blank
    Item {
        id: blank
        property real unit: 1
        property real opening: 0
    }

    Timer {
        id: forget
        interval: 4000
        onTriggered: root.asked = false
    }

    // It does not want to be opened yet.
    SequentialAnimation {
        id: shake
        loops: 2
        RotationAnimation { target: root.envelope; property: "rotation"; to: 3; duration: 50 }
        RotationAnimation { target: root.envelope; property: "rotation"; to: -3; duration: 90 }
        RotationAnimation { target: root.envelope; property: "rotation"; to: 0; duration: 50 }
    }

    // A letter that arrived nods now and then, and lies still in between.
    Timer {
        interval: 25000
        repeat: true
        triggeredOnStart: true
        running: root.due && root.visible && !root.editing
        onTriggered: nod.restart()
    }

    SequentialAnimation {
        id: nod
        NumberAnimation { target: root.envelope; property: "scale"; to: 1.04; duration: 160; easing.type: Easing.OutQuad }
        NumberAnimation { target: root.envelope; property: "scale"; to: 1; duration: 420; easing.type: Easing.OutBounce }
    }

    SequentialAnimation {
        id: opener
        property string letterId: ""
        onStarted: letterId = root.first.id
        NumberAnimation { target: root.envelope; property: "opening"; from: 0; to: 1; duration: 900; easing.type: Easing.InOutQuad }
        PauseAnimation { duration: 150 }
        ScriptAction { script: root.main.open(opener.letterId) }
        PropertyAction { target: root.envelope; property: "opening"; value: 0 }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: !root.editing && !root.previewMode
        cursorShape: Qt.PointingHandCursor
        onClicked: root.press()
    }

    // Another letter
    PluginIconButton {
        visible: root.pile.length > 0 && !root.previewMode && !root.editing && (mouse.containsMouse || hover.hovered)
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.width * 0.08
        icon: "󰏪"
        // One level above the front of the envelope, or above the flap when it is turned over
        accentColor: root.due ? root.plugin.theme.surface0 : root.plugin.theme.surface1
        onClicked: root.plugin.popups.open("write")

        HoverHandler { id: hover }
    }
}
