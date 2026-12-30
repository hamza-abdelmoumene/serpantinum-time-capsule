# Time Capsule for Serpantinum

Write a letter to your future self. It lies on your desktop, stamped and sealed, until its day comes. Then it opens, and brings back the song, the weather and the wallpaper of the day you wrote it.

![A sealed letter, a letter whose day has come, an open envelope and the letter inside](preview.png)

## Install

You need Serpantinum 2.8.3 or newer, and no other programs.

```sh
serpantinum plugin install Hamza-Abdelmoumene/serpantinum-time-capsule
```

Then right click the desktop and add **Sealed letter**. There is also a mailbox for the bar, in **Settings → Bar → General**.

## Use

1. Click the empty envelope and write.
2. Choose when it opens: tomorrow, in a week, a month, six months or a year, on a date, or **Surprise me**, which picks a day in the next year and does not tell you which.
3. Press **Seal it**.

A click on a sealed letter only shows how long it still has to wait. When the day comes, the envelope turns over and shows its wax seal, and you get a notification. Click it to read.

The stamp is a small picture of the wallpaper you had when you wrote the letter. Switch **Enclose this moment** off to send only the words and the date.

The mailbox in the bar lists all letters, keeps the ones you have read, and can burn any of them. Burned letters cannot be brought back.

## Permissions

- **Media**: the song that plays when you seal a letter.
- **Weather**: the weather at that moment.
- **Wallpaper**: the picture on the stamp.

## Privacy

The letters stay on this computer, in `~/.local/share/serpantinum/plugin-data/hamza-abdelmoumene.time-capsule/letters.json`. They are **not encrypted**: the seal is a promise to yourself, not a lock. Anyone who can read your files can read them, so do not put passwords in them. Copy that file to take your letters to a new computer.

## Good to know

- Letters arrive at 9 in the morning. The hour can be changed in the settings.
- A video wallpaper has no picture for the stamp, so it shows an hourglass.

From a terminal or a key: `serpantinum plugin ipc hamza-abdelmoumene.time-capsule write`
