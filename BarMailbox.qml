import QtQuick
import qs.sdk

BarFace {
    id: root

    readonly property var main: plugin ? plugin.main : null
    readonly property int waiting: main ? main.arrived.length : 0

    tooltip: plugin ? plugin.t("bar_tip", "Letters to yourself: {n} sealed").replace("{n}", main ? main.sealed.length : 0) : ""
    onClicked: root.togglePopup("box")

    PluginIcon {
        text: root.waiting > 0 ? "󰇮" : "󰇰"
        font.pixelSize: root.s(16)
        color: !root.plugin ? "white" : (root.waiting > 0 ? root.plugin.theme.red : root.plugin.theme.text)
    }
}
