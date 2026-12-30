import QtQuick
import Quickshell.Io
import qs.sdk

// Keeps the letters in letters.json in the plugin's data folder, and brings them when their day has come.
//
// A letter is { id, text, sealed, opens, surprise, delivered, opened, title, artist, weather, stamp }.
// The times are in milliseconds, and `stamp` is a small picture of the wallpaper as a data address.
PluginMain {
    id: root

    readonly property int dayMs: 86400000

    property date now: new Date()
    property var letters: []
    // False until the file was read, and when it cannot be read: then it is never written over.
    property bool usable: false
    // The letter that is in the reading popup
    property string reading: ""

    readonly property var sealed: letters.filter(l => !l.opened).sort((a, b) => a.opens - b.opens)
    readonly property var arrived: sealed.filter(l => l.opens <= root.now.getTime())
    readonly property var opened: letters.filter(l => l.opened).sort((a, b) => b.opened - a.opened)

    function find(id) {
        return letters.find(l => l.id === id) || null;
    }

    function dateText(ms) {
        return new Date(ms).toLocaleDateString(Qt.locale(plugin.shell.locale), Locale.LongFormat);
    }

    function shortDate(ms) {
        return new Date(ms).toLocaleDateString(Qt.locale(plugin.shell.locale), "d MMM yyyy");
    }

    // Whole days between two moments, as people count them
    function days(from, to) {
        let a = new Date(from), b = new Date(to);
        return Math.round((new Date(b.getFullYear(), b.getMonth(), b.getDate()) - new Date(a.getFullYear(), a.getMonth(), a.getDate())) / dayMs);
    }

    function opensText(letter) {
        if (letter.opens <= now.getTime()) return plugin.t("arrived", "It is time. Open me");
        // A surprise does not say when.
        if (letter.surprise) return plugin.t("opens_someday", "Opens when you least expect it");
        let left = days(now, letter.opens);
        if (left <= 0) return plugin.t("opens_today", "Opens today at {time}").replace("{time}", Qt.formatTime(new Date(letter.opens), "HH:mm"));
        if (left === 1) return plugin.t("opens_tomorrow", "Opens tomorrow");
        return plugin.t("opens_days", "Opens in {n} days").replace("{n}", left);
    }

    // The morning a letter arrives, or 0 when `day` is not a day after today.
    function opensAt(when, day) {
        let hour = Number(plugin.setting("hour", 9));
        let t = new Date();
        let on = (y, m, d) => new Date(y, m, d, hour).getTime();
        let y = t.getFullYear(), m = t.getMonth(), d = t.getDate();
        // The 31st plus a month is the last day of that month, not the first days of the next.
        let months = n => on(y, m + n, Math.min(d, new Date(y, m + n + 1, 0).getDate()));
        switch (when) {
        case "tomorrow": return on(y, m, d + 1);
        case "week": return on(y, m, d + 7);
        case "month": return months(1);
        case "half": return months(6);
        case "year": return months(12);
        case "surprise": return on(y, m, d + 14 + Math.floor(Math.random() * 352));
        }
        let p = String(day || "").trim().match(/^(\d{4})-(\d{1,2})-(\d{1,2})$/);
        if (!p) return 0;
        let at = new Date(Number(p[1]), Number(p[2]) - 1, Number(p[3]), hour);
        if (at.getMonth() !== Number(p[2]) - 1 || days(t, at) < 1) return 0;
        return at.getTime();
    }

    // Returns "" or what is wrong.
    function seal(text, when, day, moment) {
        if (!usable) return plugin.t("bad_file", "The letters could not be read, so nothing was changed. See the log");
        let words = String(text || "").trim();
        if (words === "") return plugin.t("bad_text", "Write something first");
        let opens = opensAt(when, day);
        if (opens === 0) return plugin.t("bad_date", "Write a day after today, as 2027-06-21");
        let letter = Object.assign({
            id: Date.now().toString(36) + Math.floor(Math.random() * 1296).toString(36),
            text: words,
            sealed: Date.now(),
            opens: opens,
            surprise: when === "surprise",
            delivered: false,
            opened: 0
        }, moment || {});
        save(letters.concat([letter]));
        return "";
    }

    function open(id) {
        let letter = find(id);
        if (!letter || letter.opens > Date.now()) return false;
        if (!letter.opened) save(letters.map(l => l.id === id ? Object.assign({}, l, { opened: Date.now(), delivered: true }) : l));
        reading = id;
        plugin.popups.open("read");
        return true;
    }

    function burn(id) {
        save(letters.filter(l => l.id !== id));
    }

    function save(list) {
        letters = list;
        if (usable) file.setText(JSON.stringify(list, null, 1));
    }

    function look() {
        now = new Date();
        let fresh = arrived.filter(l => !l.delivered);
        if (fresh.length === 0) return;
        let ids = fresh.map(l => l.id);
        save(letters.map(l => ids.indexOf(l.id) >= 0 ? Object.assign({}, l, { delivered: true }) : l));
        if (!plugin.setting("notify", true)) return;
        for (let letter of fresh) {
            let id = letter.id;
            plugin.notify(plugin.t("notice_title", "A letter from you has arrived"), plugin.t("notice_body", "You wrote it on {date}").replace("{date}", dateText(letter.sealed)), {
                icon: "mail-unread",
                buttons: [{ text: plugin.t("box_open", "Open"), onClicked: () => root.open(id) }]
            });
        }
    }

    FileView {
        id: file

        path: root.plugin ? root.plugin.dataDir + "/letters.json" : ""
        printErrors: false
        atomicWrites: true
        onLoaded: {
            if (root.usable) return;
            try {
                let list = JSON.parse(text());
                if (!Array.isArray(list)) throw new Error("not a list");
                root.letters = list.filter(l => l && l.id && typeof l.text === "string" && l.sealed > 0 && l.opens > 0);
                root.usable = true;
            } catch (e) {
                root.plugin.log.error("letters.json: " + e.message);
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) root.usable = true;
            else root.plugin.log.error("letters.json: " + FileViewError.toString(error));
        }
        onSaveFailed: error => root.plugin.log.error("letters.json: " + FileViewError.toString(error))
    }

    // When the shell has just started, a notification sent at once would be lost.
    Timer {
        interval: 8000
        running: root.plugin !== null
        onTriggered: root.look()
    }

    Timer {
        interval: 60000
        running: root.sealed.length > 0
        repeat: true
        onTriggered: root.look()
    }

    Ipc {
        function write(): string {
            root.plugin.popups.open("write");
            return "ok";
        }

        function status(): string {
            return root.sealed.length + " sealed, " + root.arrived.length + " to open, " + root.opened.length + " read";
        }
    }
}
