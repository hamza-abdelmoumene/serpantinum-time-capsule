import QtQuick
import QtQuick.Layouts
import qs.sdk

Popup {
    id: root

    readonly property var main: plugin ? plugin.main : null
    readonly property var letter: main ? main.find(main.reading) : null
    readonly property int age: letter ? main.days(letter.sealed, main.now) : 0

    PluginCard {
        anchors.fill: parent
        baseColor: root.plugin.theme.base

        PluginText {
            anchors.centerIn: parent
            visible: root.shown && root.letter === null
            color: root.plugin.theme.subtext0
            text: root.plugin.t("read_empty", "No letter to read")
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.plugin.s(20)
            spacing: root.plugin.s(14)
            visible: root.letter !== null

            RowLayout {
                spacing: root.plugin.s(14)

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    spacing: root.plugin.s(4)

                    PluginText {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        font.pixelSize: root.plugin.s(20)
                        font.bold: true
                        text: root.letter ? root.plugin.t("read_title", "A letter from {date}").replace("{date}", root.main.shortDate(root.letter.sealed)) : ""
                    }

                    PluginText {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        color: root.plugin.theme.subtext0
                        text: root.age > 1 ? root.plugin.t("ago_days", "You wrote this {n} days ago").replace("{n}", root.age) : (root.age === 1 ? root.plugin.t("ago_day", "You wrote this yesterday") : root.plugin.t("ago_today", "You wrote this today"))
                    }
                }

                Stamp {
                    Layout.preferredWidth: root.plugin.s(116)
                    Layout.preferredHeight: root.plugin.s(90)
                    plugin: root.plugin
                    behind: root.plugin.theme.base
                    picture: root.letter && root.letter.stamp ? root.letter.stamp : ""
                    rotation: 3
                }
            }

            PluginCard {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Flickable {
                    id: flick
                    anchors.fill: parent
                    anchors.margins: root.plugin.s(16)
                    contentHeight: body.height
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true

                    PluginText {
                        id: body
                        width: flick.width
                        wrapMode: Text.Wrap
                        textFormat: Text.PlainText
                        font.pixelSize: root.plugin.s(15)
                        lineHeight: 1.35
                        text: root.letter ? root.letter.text : ""
                    }
                }
            }

            component Memory: RowLayout {
                id: memory

                property string icon: ""
                property string label: ""
                property string value: ""

                visible: value !== ""
                spacing: root.plugin.s(10)

                PluginIcon {
                    text: memory.icon
                    color: root.plugin.theme.mauve
                    font.pixelSize: root.plugin.s(17)
                }

                PluginText {
                    text: memory.label
                    color: root.plugin.theme.subtext0
                }

                PluginText {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: memory.value
                }
            }

            Memory {
                icon: "󰝚"
                label: root.plugin.t("that_song", "You were listening to")
                value: root.letter && root.letter.title ? root.letter.title + (root.letter.artist ? " · " + root.letter.artist : "") : ""
            }

            Memory {
                icon: "󰖐"
                label: root.plugin.t("that_weather", "Outside it was")
                value: root.letter && root.letter.weather ? root.letter.weather : ""
            }

            RowLayout {
                spacing: root.plugin.s(8)

                BurnButton {
                    plugin: root.plugin
                    onBurned: {
                        let main = root.main;
                        root.close();
                        main.burn(main.reading);
                    }
                }

                Item { Layout.fillWidth: true }

                PluginButton {
                    text: root.plugin.t("keep", "Keep it")
                    accentColor: root.plugin.theme.mauve
                    textColor: root.plugin.theme.crust
                    onClicked: root.close()
                }
            }
        }
    }
}
