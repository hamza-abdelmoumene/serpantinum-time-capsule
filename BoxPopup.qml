import QtQuick
import QtQuick.Layouts
import qs.sdk

Popup {
    id: root

    readonly property var main: plugin ? plugin.main : null

    PluginCard {
        anchors.fill: parent
        baseColor: root.plugin.theme.base

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.plugin.s(16)
            spacing: root.plugin.s(10)

            PluginText {
                text: root.plugin.t("box_title", "Letters")
                font.pixelSize: root.plugin.s(16)
                font.bold: true
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: root.plugin.s(6)
                boundsBehavior: Flickable.StopAtBounds
                model: root.main ? root.main.sealed.concat(root.main.opened) : []

                delegate: PluginCard {
                    id: entry

                    required property var modelData
                    readonly property bool open: modelData.opened > 0 || modelData.opens <= root.main.now.getTime()

                    width: list.width
                    height: root.plugin.s(54)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: root.plugin.s(12)
                        anchors.rightMargin: root.plugin.s(10)
                        spacing: root.plugin.s(10)

                        PluginIcon {
                            text: entry.modelData.opened > 0 ? "󰇯" : (entry.open ? "󰇮" : "󰌾")
                            font.pixelSize: root.plugin.s(17)
                            color: entry.open ? root.plugin.theme.mauve : root.plugin.theme.subtext0
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            PluginText {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                                text: entry.modelData.opened > 0 ? entry.modelData.text.replace(/\s+/g, " ") : root.main.opensText(entry.modelData)
                            }

                            PluginText {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                font.pixelSize: root.plugin.s(11)
                                color: root.plugin.theme.subtext0
                                text: root.plugin.t("box_written", "Written {date}").replace("{date}", root.main.shortDate(entry.modelData.sealed))
                            }
                        }

                        PluginButton {
                            visible: entry.open
                            text: root.plugin.t("box_open", "Open")
                            onClicked: {
                                root.main.open(entry.modelData.id);
                                root.close();
                            }
                        }

                        BurnButton {
                            visible: !entry.open
                            plugin: root.plugin
                            onBurned: root.main.burn(entry.modelData.id)
                        }
                    }
                }

                PluginText {
                    anchors.centerIn: parent
                    visible: list.count === 0
                    color: root.plugin.theme.subtext0
                    text: root.plugin.t("box_empty", "No letters yet")
                }
            }

            PluginButton {
                Layout.fillWidth: true
                text: root.plugin.t("box_write", "Write a letter")
                icon: "󰏪"
                accentColor: root.plugin.theme.mauve
                textColor: root.plugin.theme.crust
                onClicked: {
                    root.close();
                    root.plugin.popups.open("write");
                }
            }
        }
    }
}
