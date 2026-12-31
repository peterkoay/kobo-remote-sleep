# Kobo Remote Sleep

Put a Kobo Libra Colour to sleep with a long press on a Bluetooth page turner.

Made for the **Smart 1** remote (智联纵维 Smart 1, Bluetooth name `Smart 1-E`).
Page turning already works on this remote without any add-on. Only the long
press for sleep does nothing, because the Kobo ignores that key. This package
fixes that one thing.

Unofficial. Not connected with Kobo, NickelMenu or the maker of the remote.

## What has been tested

| Kobo software | Status |
|---|---|
| 6.1.286258, Libra Colour (N428) | **Tested, works** |
| Other 6.x | Not tested. Likely to work. |
| 5.18 | Not tested. The NickelMenu fork supports it, so it may work. |
| Other 5.x | Not tested. The NickelMenu fork does not list it. |
| 4.x | Not tested. The autostart part may refuse to install. |

Only one device has been tested. Reports from others are welcome.

## Before starting

1. Check the version: **More > Settings > Device information**.
2. Back up books and notes.
3. Set the switches on the remote:
   - First switch: **E**
   - Second switch: **up/down** (third position, not the middle)
4. Pair `Smart 1-E` in the Kobo's Bluetooth settings and check that pages turn.

## Download

1. Open the [latest release](https://github.com/peterkoay/kobo-remote-sleep/releases/latest)
   and download `kobo-remote-sleep.zip`.
2. Unzip it on the computer.

No release there? Use the green **Code** button at the top of this page, then
**Download ZIP**.

## Step 1: install NickelMenu

NickelMenu adds the menu buttons. It is not included here.

| Kobo software | Download | File |
|---|---|---|
| 5.18, 6.0, 6.1 | [NickelMenu fork by Nico Verbruggen](https://github.com/nicoverbruggen/NickelMenu/releases) | `Kobo.tgz` |
| 4.x | [Official NickelMenu](https://pgaskin.net/NickelMenu/) | `KoboRoot.tgz` |

1. Connect the Kobo to a computer. Show hidden files if `.kobo` is not visible.
   On a Mac, press Cmd + Shift + . (full stop). On Windows 11, use
   View > Show > Hidden items.
2. Copy the file into the hidden `.kobo` folder. Do not unzip or rename it.
3. Eject safely and let the Kobo restart. If it does not, restart it by hand.
4. Check that **NickelMenu** shows at the bottom right.

Some browsers unpack `.tgz` files by themselves. If that happens, use another
browser.

## Step 2: install Remote Sleep

1. Connect the Kobo again.
2. In the unzipped package, open `copy-to-kobo`, then `.adds`. Copy these two
   items. They have the same name, but one is a folder and one is a file:

   | Copy this | Into this folder on the Kobo |
   |---|---|
   | `remote-sleep` (the folder) | `.adds` |
   | `nm/remote-sleep` (the file) | `.adds/nm` |

   **Do not replace the whole `.adds` folder.** That could delete NickelMenu
   settings or other add-ons such as KOReader. Existing NickelMenu files can
   stay as they are.
3. Eject safely.
4. Tap **NickelMenu > Sleep Autostart On/Off** once. It should say
   **Sleep autostart: ON**.
5. Restart the Kobo and wait about a minute.
6. Long press the round button. The Kobo should sleep.

If step 4 says **NOT CHANGED**, nothing was changed in the system. Use
**Sleep On/Off** by hand after each restart instead.

## Buttons

| Press | Result |
|---|---|
| Button 1 (far end) | Next page |
| Button 2 (middle) | Previous page |
| Round button, single or double | Home |
| Round button, long | Sleep |

Wake the Kobo with its power button.

## Menu

| Item | What it does |
|---|---|
| Sleep now | Sleeps right away. Also in the ... menu inside a book. |
| Sleep On/Off | Turns the long press on or off until the next restart |
| Sleep Autostart On/Off | Starts it at every boot, or not |
| Log On/Off | Records button presses. Off by default. |
| Remote log | Shows the status and the log |

Each tap on an On/Off item flips it. The message shows the new state.

## If something does not work

| Problem | Try this |
|---|---|
| Long press does nothing | Open **Remote log**. If it says `Sleep: OFF`, tap **Sleep On/Off** once. |
| Only the long press works | The second switch is not on up/down |
| **Sleep autostart: ERROR** | Restart the Kobo and tap **Sleep Autostart On/Off** again. If it repeats, open an issue with a photo. |
| Message says "process exited with status" | A file is missing or damaged. Copy the two items from step 2 again. |
| No button works | Turn the Kobo's Bluetooth off and on |
| Menu gone after a Kobo update | Do step 1 again, then tap **Sleep Autostart On/Off** once |

## Remove it

1. Tap **Sleep Autostart On/Off** until it says **OFF**.
2. Restart the Kobo.
3. Delete `.adds/remote-sleep` and `.adds/nm/remote-sleep`.
4. To remove NickelMenu too, put an empty file named `uninstall` in `.adds/nm`
   and restart.

If the menu cannot be reached, put an empty file named `disabled` in
`.adds/remote-sleep` and restart. The script then stays off.

## How it works

The Kobo sees the long press but ignores it. The script waits for that key,
then sends the same signal as the Kobo's own power button.

| Second switch | Single | Long |
|---|---|---|
| Up/down | Home (102) | Esc (1) |
| Left/right | Back (158) | Power (116) |

Esc and Power both trigger sleep. No other key does.

**System change:** Sleep Autostart adds one file, `/etc/init.d/remote-sleep`,
and one link, `/etc/rcN.d/S99remote-sleep`. It changes no existing file, and
turning it off removes both.

**Privacy:** nothing is sent anywhere. The log stays in temporary memory and is
wiped at every restart.

## Other remotes

This may work with other remotes, but none has been tested.

1. Find the remote's exact name in the Kobo's Bluetooth settings.
2. In `remote-sleep.sh`, change `Smart 1-E` on the `REMOTE=` line.
3. Turn the log on, press the button, and read the key in **Remote log**.
   Esc and Power do not show a number. They show "Long press, sleep sent".
4. If the key is not Esc or Power, the script needs that key added.

On Windows, edit with an editor that keeps Unix line endings (LF), such as
Notepad++.

## Known limits

- The round button cannot go "back one level". The Kobo ignored every key tried
  for it: Back, Alt + Left, Backspace, Menu and Home page.
- Battery use has not been measured. It should be small.

## Risk

This runs as root and adds a startup file. It has worked on one device. Use it
at your own risk.

## Credits

- [NickelMenu](https://github.com/pgaskin/NickelMenu) by Patrick Gaskin
- [NickelMenu fork for 5.x and 6.x](https://github.com/nicoverbruggen/NickelMenu)
  by Nico Verbruggen
- Scripts written with the help of Claude (Anthropic) and tested on a real
  Libra Colour

License: MIT
