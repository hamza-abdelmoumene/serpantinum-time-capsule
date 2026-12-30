import QtQuick
import QtQuick.Layouts
import qs.sdk

Popup {
    id: root

    readonly property var main: plugin ? plugin.main : null
    readonly property var whens: ["tomorrow", "week", "month", "half", "year", "surprise", "date"]
    readonly property string when: whens[whenPick.currentIndex] || "month"
    readonly property string picture: {
        let path = shown && plugin && plugin.wallpaper ? plugin.wallpaper.current : "";
        return /\.(jpe?g|png|webp)$/i.test(path) ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
    }
    readonly property string song: plugin && plugin.media && plugin.media.title ? plugin.media.title : ""
    readonly property string artist: song !== "" ? plugin.media.artist : ""
    // Without a connection the shell has only placeholders, and still says that the weather is ready.
    readonly property bool outside: plugin !== null && plugin.weather !== null && plugin.weather.ready && !(plugin.weather.data && plugin.weather.data.offline)
    readonly property string weather: outside ? plugin.weather.temperature + ", " + plugin.weather.condition : ""
    property string problem: ""

    onShownChanged: {
        problem = "";
        if (shown) words.forceInputFocus();
    }

    function submit() {
        let moment = {};
        if (enclose.checked) {
            moment.title = song;
            moment.artist = artist;
            moment.weather = weather;
            moment.stamp = stampSource.ready ? stampSource.toDataURL("image/jpeg") : "";
        }
        problem = main.seal(words.text, when, day.text, moment);
        if (problem !== "") return;
        words.clear();
        day.clear();
        root.close();
    }

    PluginCard {
        anchors.fill: parent
        baseColor: root.plugin.theme.base

        // Where the stamp is drawn, as large as it is kept
        Canvas {
            id: stampSource

            property bool ready: false
            readonly property string source: root.picture

            width: 384
            height: 288
            opacity: 0
            z: -1
            onSourceChanged: {
                ready = false;
                if (source === "") return;
                loadImage(source);
                if (isImageLoaded(source)) requestPaint();
            }
            onImageLoaded: requestPaint()
            onPaint: {
                if (source === "" || !isImageLoaded(source)) return;
                let c = getContext("2d");
                let img = c.createImageData(source);
                let scale = Math.max(width / img.width, height / img.height);
                c.drawImage(source, (width - img.width * scale) / 2, (height - img.height * scale) / 2, img.width * scale, img.height * scale);
                ready = true;
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.plugin.s(18)
            spacing: root.plugin.s(12)

            PluginText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: root.plugin.t("write_title", "Dear future me")
                font.pixelSize: root.plugin.s(20)
                font.bold: true
            }

            PluginInput {
                id: words
                Layout.fillWidth: true
                Layout.fillHeight: true
                multiLine: true
                baseColor: root.plugin.theme.surface0
                horizontalPadding: root.plugin.s(12)
                verticalPadding: root.plugin.s(12)
                fontPixelSize: root.plugin.s(14)
                placeholderText: root.plugin.t("write_hint", "What do you want to remember?")
            }

            PluginCard {
                Layout.fillWidth: true
                Layout.preferredHeight: root.plugin.s(76)

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: root.plugin.s(10)
                    spacing: root.plugin.s(12)

                    Stamp {
                        Layout.preferredWidth: root.plugin.s(72)
                        Layout.preferredHeight: root.plugin.s(56)
                        plugin: root.plugin
                        behind: root.plugin.theme.surface0
                        picture: enclose.checked ? root.picture : ""
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: root.plugin.s(2)

                        PluginText {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            font.bold: true
                            text: root.plugin.t("enclose", "Enclose this moment")
                        }

                        PluginText {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            font.pixelSize: root.plugin.s(12)
                            color: root.plugin.theme.subtext0
                            text: {
                                let parts = enclose.checked ? [root.song, root.weather].filter(p => p !== "") : [];
                                return parts.length > 0 ? parts.join(" · ") : root.plugin.t("enclose_nothing", "Only the date");
                            }
                        }
                    }

                    PluginSwitch {
                        id: enclose
                        checked: true
                        onToggled: on => checked = on
                    }
                }
            }

            RowLayout {
                spacing: root.plugin.s(8)

                PluginText {
                    text: root.plugin.t("when", "Open it")
                }

                PluginDropdown {
                    id: whenPick
                    Layout.preferredWidth: root.plugin.s(150)
                    currentIndex: 2
                    options: [
                        root.plugin.t("when_tomorrow", "Tomorrow"), root.plugin.t("when_week", "In a week"), root.plugin.t("when_month", "In a month"),
                        root.plugin.t("when_half", "In six months"), root.plugin.t("when_year", "In a year"), root.plugin.t("when_surprise", "Surprise me"),
                        root.plugin.t("when_date", "On a date")
                    ]
                }

                PluginInput {
                    id: day
                    visible: root.when === "date"
                    Layout.preferredWidth: root.plugin.s(110)
                    placeholderText: root.plugin.t("ph_date", "2027-06-21")
                    onAccepted: root.submit()
                }

                Item { Layout.fillWidth: true }

                PluginButton {
                    text: root.plugin.t("seal", "Seal it")
                    icon: "󰇰"
                    accentColor: root.plugin.theme.mauve
                    textColor: root.plugin.theme.crust
                    onClicked: root.submit()
                }
            }

            PluginText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                font.pixelSize: root.plugin.s(11)
                color: root.problem !== "" ? root.plugin.theme.red : root.plugin.theme.subtext0
                text: root.problem !== "" ? root.problem : root.plugin.t("seal_warning", "You cannot read it again until then")
            }
        }
    }
}
