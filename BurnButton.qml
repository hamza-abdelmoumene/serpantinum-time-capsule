import QtQuick
import qs.sdk

// Asks once more before a letter is gone.
PluginButton {
    id: root

    property var plugin: null
    property bool sure: false

    signal burned()

    icon: "󰈸"
    text: sure ? plugin.t("burn_sure", "Really burn it?") : plugin.t("burn", "Burn")
    textColor: sure ? plugin.theme.crust : plugin.theme.text
    accentColor: sure ? plugin.theme.red : plugin.theme.surface1
    onClicked: {
        if (sure) burned();
        else sure = true;
    }

    Timer {
        running: root.sure
        interval: 4000
        onTriggered: root.sure = false
    }
}
