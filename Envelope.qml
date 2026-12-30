import QtQuick
import qs.sdk

// The envelope itself. `letter` is one from Main.qml, or null for an empty one.
Item {
    id: root

    property var plugin: null
    property var letter: null
    property string line: ""
    property bool due: false
    // 0 is shut, 1 is open
    property real opening: 0

    readonly property var theme: plugin.theme
    readonly property real unit: Math.min(width / 300, height / 200)
    readonly property color paper: theme.surface0
    readonly property color fold: theme.surface1
    // Writing paper is light in a dark theme and in a light one.
    readonly property color sheet: theme.subtext1.hslLightness > theme.base.hslLightness ? theme.subtext1 : theme.base
    // One value for all the colours that are painted, to paint again when the theme changes
    readonly property string inks: [theme.surface0, theme.surface1, theme.surface2, theme.overlay1, theme.red, theme.blue].join()

    // The back: shown when it is time
    Item {
        anchors.fill: parent
        visible: root.due

        // The letter on its way out
        Rectangle {
            visible: root.opening > 0
            x: root.width * 0.08
            width: root.width * 0.84
            height: root.height * 0.8
            y: root.height * (0.12 - 0.42 * Math.max(0, root.opening - 0.45) / 0.55)
            radius: 3 * root.unit
            color: root.sheet

            Column {
                x: parent.width * 0.1
                y: parent.height * 0.12
                spacing: 9 * root.unit

                Repeater {
                    model: 5
                    Rectangle {
                        required property int index
                        width: root.width * 0.84 * (index === 4 ? 0.4 : 0.8)
                        height: Math.max(1, 2 * root.unit)
                        color: root.theme.overlay1
                    }
                }
            }
        }

        Canvas {
            id: pocket
            anchors.fill: parent
            onPaint: {
                let c = getContext("2d"), w = width, h = height, r = 6 * root.unit;
                c.reset();
                c.beginPath();
                c.roundedRect(0, 0, w, h, r, r);
                c.clip();
                // With the flap up one sees into the pocket.
                c.fillStyle = root.opening > 0 ? Qt.alpha(root.paper, 0) : root.paper;
                c.clearRect(0, 0, w, h);
                c.fillRect(0, 0, w, h);
                c.fillStyle = root.paper;
                c.beginPath();
                c.moveTo(0, 0);
                c.lineTo(w * 0.5, h * 0.56);
                c.lineTo(w, 0);
                c.lineTo(w, h);
                c.lineTo(0, h);
                c.fill();
                c.fillStyle = root.fold;
                c.beginPath();
                c.moveTo(0, h);
                c.lineTo(w * 0.44, h * 0.5);
                c.quadraticCurveTo(w * 0.5, h * 0.44, w * 0.56, h * 0.5);
                c.lineTo(w, h);
                c.fill();
            }
            Connections {
                target: root
                function onInksChanged() { pocket.requestPaint(); }
                function onOpeningChanged() { if (root.opening < 0.2) pocket.requestPaint(); }
            }
        }

        Canvas {
            id: flap
            width: parent.width
            height: parent.height * 0.62
            z: root.opening > 0.5 ? -1 : 1
            onPaint: {
                let c = getContext("2d"), w = width, h = height;
                c.reset();
                c.fillStyle = root.theme.surface2;
                c.beginPath();
                c.moveTo(0, 0);
                c.lineTo(w * 0.44, h * 0.92);
                c.quadraticCurveTo(w * 0.5, h * 1.02, w * 0.56, h * 0.92);
                c.lineTo(w, 0);
                c.fill();
            }
            transform: Scale { yScale: Math.cos(Math.min(1, root.opening * 2) * Math.PI) }
            Connections {
                target: root
                function onInksChanged() { flap.requestPaint(); }
            }
        }

        // The wax
        Item {
            id: wax
            z: 2
            visible: root.opening === 0
            width: 46 * root.unit
            height: width
            x: (parent.width - width) / 2
            y: parent.height * 0.6 - height / 2

            Repeater {
                model: 7
                Rectangle {
                    required property int index
                    width: wax.width * (0.5 + 0.09 * (index % 3))
                    height: width
                    radius: width / 2
                    color: root.theme.red
                    x: wax.width / 2 + Math.cos(index * 0.9) * wax.width * 0.24 - width / 2
                    y: wax.width / 2 + Math.sin(index * 0.9) * wax.width * 0.24 - height / 2
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.68
                height: width
                radius: width / 2
                color: Qt.darker(root.theme.red, 1.18)

                PluginIcon {
                    anchors.centerIn: parent
                    font.pixelSize: Math.max(6, parent.width * 0.6)
                    color: root.theme.crust
                    text: "󰔟"
                }
            }
        }

        PluginText {
            visible: root.opening === 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.8
            width: parent.width * 0.9
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            font.pixelSize: Math.max(8, 14 * root.unit)
            font.bold: true
            text: root.line
        }
    }

    // The front: shown while it is sealed
    Item {
        anchors.fill: parent
        visible: !root.due

        // Paper with the slanted stripes of air mail around it
        Canvas {
            id: front
            anchors.fill: parent
            onPaint: {
                let c = getContext("2d"), w = width, h = height, u = root.unit, r = 6 * u, b = 7 * u;
                c.reset();
                c.beginPath();
                c.roundedRect(0, 0, w, h, r, r);
                c.clip();
                c.fillStyle = root.fold;
                c.fillRect(0, 0, w, h);
                let step = 13 * u, inks = [root.theme.red, null, root.theme.blue, null];
                for (let i = 0, x = -h; x < w + h; x += step, i++) {
                    let ink = inks[i % 4];
                    if (!ink) continue;
                    c.fillStyle = ink;
                    c.beginPath();
                    c.moveTo(x, h);
                    c.lineTo(x + step, h);
                    c.lineTo(x + step + h, 0);
                    c.lineTo(x + h, 0);
                    c.fill();
                }
                c.fillStyle = root.paper;
                c.fillRect(b, b, w - 2 * b, h - 2 * b);

                if (!root.letter) return;
                // The postmark reaches over the stamp's edge from the left.
                let px = w - 122 * u, py = 48 * u;
                c.strokeStyle = root.theme.overlay1;
                c.lineWidth = Math.max(1, 1.5 * u);
                c.beginPath();
                c.arc(px, py, 27 * u, 0, 2 * Math.PI);
                c.stroke();
                c.beginPath();
                c.arc(px, py, 18 * u, 0, 2 * Math.PI);
                c.stroke();
                for (let k = 0; k < 4; k++) {
                    let y = py - 15 * u + k * 10 * u;
                    c.beginPath();
                    c.moveTo(px - 30 * u, y);
                    for (let q = 1; q <= 3; q++) c.quadraticCurveTo(px - (30 + q * 16 - 8) * u, y + (q % 2 ? -6 : 6) * u, px - (30 + q * 16) * u, y);
                    c.stroke();
                }
            }
            Connections {
                target: root
                function onInksChanged() { front.requestPaint(); }
                function onLetterChanged() { front.requestPaint(); }
            }
        }

        PluginText {
            visible: root.letter !== null
            x: parent.width - 122 * root.unit - width / 2
            y: 48 * root.unit - height / 2
            horizontalAlignment: Text.AlignHCenter
            rotation: -12
            font.pixelSize: Math.max(5, 9 * root.unit)
            font.bold: true
            lineHeight: 0.85
            color: root.theme.subtext0
            text: root.letter ? new Date(root.letter.sealed).toLocaleDateString(Qt.locale(root.plugin.shell.locale), "d MMM\nyyyy") : ""
        }

        Stamp {
            visible: root.letter !== null
            plugin: root.plugin
            behind: root.paper
            picture: root.letter && root.letter.stamp ? root.letter.stamp : ""
            width: 66 * root.unit
            height: 52 * root.unit
            x: parent.width - width - 18 * root.unit
            y: 18 * root.unit
        }

        PluginIcon {
            visible: root.letter === null
            x: 22 * root.unit
            y: 22 * root.unit
            font.pixelSize: Math.max(8, 30 * root.unit)
            color: root.theme.mauve
            text: "󰏪"
        }

        Column {
            x: 22 * root.unit
            y: root.height - height - 24 * root.unit
            width: parent.width - 44 * root.unit
            spacing: 5 * root.unit

            PluginText {
                width: parent.width
                elide: Text.ElideRight
                font.pixelSize: Math.max(9, 23 * root.unit)
                font.italic: root.letter !== null
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 8
                text: root.letter ? root.plugin.t("to_me", "To: me") : root.plugin.t("empty_title", "Write to your future self")
            }

            Rectangle {
                visible: root.letter !== null
                width: parent.width * 0.72
                height: Math.max(1, root.unit)
                color: root.theme.surface2
            }

            PluginText {
                width: parent.width
                elide: Text.ElideRight
                font.pixelSize: Math.max(8, 14 * root.unit)
                color: root.theme.subtext0
                text: root.line
            }
        }
    }
}
