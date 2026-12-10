<div align="center">

<img src="docs/logo-1024.png" width="160" alt="Lidless logo: a closed MacBook in front of a monitor that's still on, with a battery">

# Lidless

**Close your MacBook lid and keep using your monitor, even on battery.**

A tiny, free menu-bar app for macOS. One click to turn on, and it switches itself off before anything can go wrong.

[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-black?logo=apple)](#requirements)
[![Swift](https://img.shields.io/badge/Swift-single%20file-F05138?logo=swift&logoColor=white)](Sources/main.swift)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Download](https://img.shields.io/github/v/release/mikeyvibecodes/Lidless?label=Download&color=0d9488)](https://github.com/mikeyvibecodes/Lidless/releases/latest)

[Download](https://github.com/mikeyvibecodes/Lidless/releases/latest) · [How to use](#how-to-use) · [Safety](#-it-turns-itself-off-to-keep-your-mac-safe) · [Help](#troubleshooting)

</div>

---

## The problem

You work on an external monitor and want the MacBook closed and out of the way.

macOS allows that **only while the Mac is charging**. On battery, closing the lid puts the Mac to sleep, and your monitor goes black.

## The fix

Click the Lidless icon in your menu bar, click **Turn On**, and close the lid. Your monitor stays on and your Mac keeps running, even on battery.

- **One click** to turn on or off
- **Turns itself off** when the battery gets low, the monitor is unplugged, or you quit
- **Puts your Mac to sleep** if it turns off while the lid is closed, just like macOS normally would
- **Tiny:** about 1 MB, no CPU while idle, no internet, no tracking

---

## Install

### 1. Download

1. Go to the [**latest release**](https://github.com/mikeyvibecodes/Lidless/releases/latest) and download **`Lidless.dmg`**.
2. Double-click it. A window opens.
3. Drag **Lidless** onto the **Applications** folder in that window.
4. Eject the disk image. You can delete the `.dmg` now.

> Prefer a zip? `Lidless.zip` is on the same page. Unzip it and drag **Lidless.app** into Applications.

### 2. Open it the first time

Lidless is free and not sold through the App Store, so macOS asks you to confirm the first time you open it:

1. Double-click **Lidless** in Applications. macOS says it can't verify the app. Click **Done** (or **Cancel**).
2. Open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to Lidless.
3. Click **Open Anyway** again to confirm.

<details>
<summary>Prefer Terminal? One command does the same thing</summary>

```sh
xattr -dr com.apple.quarantine /Applications/Lidless.app && open /Applications/Lidless.app
```
</details>

### 3. Turn it on

1. A **"Welcome to Lidless"** window appears. Click **Turn On Now**.
2. macOS asks for your **password once**. This lets Lidless change one power setting (details in [Privacy & security](#privacy--security)).
3. Close the lid. Done. 🎉

---

## How to use

Click the icon in your menu bar (top right):

| Icon | Meaning |
|:---:|---|
| Monitor with an **empty** screen | **Off**: your Mac sleeps normally when you close the lid |
| Monitor with a **filled** screen | **On**: you can close the lid and keep working |

The menu:

| Menu item | What it does |
|---|---|
| **Lidless** (top line) | Shows what's happening, e.g. *"On — you can close the lid · battery 64%"*. |
| **Turn On / Turn Off** | The main switch. |
| **When Battery Hits 10%** | Pick when it turns off by itself: 5%, 10%, 15%, 20% or 30%. |
| **When the Monitor Is Unplugged** | Always on. Shown so you know it's there. |
| **When You Quit Lidless** | Always on. Shown so you know it's there. |
| **Remember After Restart** ✓ | If Lidless was on when your Mac restarted, it turns back on by itself. |
| **Start When Mac Starts** ✓ | Opens Lidless when you log in. |
| **Help** | Opens this page. |
| **Quit Lidless** | Turns it off and closes the app. |

**You'll need:** an external keyboard and mouse (or trackpad), because the built-in ones are under the lid.

---

## 🛡️ It turns itself off to keep your Mac safe

While Lidless is on, your Mac can't go to sleep. So it switches off by itself when:

| When | Why |
|---|---|
| 🔋 Battery reaches **10%** (you can change this) | So your Mac doesn't run flat |
| 🔌 The monitor is **unplugged** for 10 seconds | So your Mac never stays awake and gets hot in a bag |
| ❌ You **quit** Lidless (even if it's force-closed) | So nothing is left on behind your back |

If the lid is **closed** when it turns off, your Mac goes to sleep, just as macOS normally would.

The menu tells you if it turned itself off, e.g. *"Off — turned off because battery was low (10%)"*.

---

## Requirements

- A MacBook (any Apple silicon or Intel model)
- macOS 13 Ventura or newer (the nicest menu style needs macOS 14.4+)
- An external monitor, keyboard and mouse
- An admin account (for the one-time password)

## Troubleshooting

<details>
<summary><b>My Mac went to sleep when I closed the lid</b></summary>

- Check the menu-bar icon has a **filled** screen. If the menu says *"turned off because…"*, it switched off for safety. Click **Turn On** again.
- Make sure the monitor was connected **before** you closed the lid.
</details>

<details>
<summary><b>My Mac won't go to sleep anymore</b></summary>

Lidless is probably still on. Click **Turn Off**. If Lidless isn't running, run this in Terminal:

```sh
sudo pmset -a disablesleep 0
```
</details>

<details>
<summary><b>It says "Couldn't turn on"</b></summary>

Lidless needs your Mac password once. Click **Turn On** again and enter it. Your account must be an **administrator** (System Settings → Users & Groups).
</details>

<details>
<summary><b>It turned off and says "another app changed the sleep setting"</b></summary>

Another app (for example [BringHere](https://github.com/mikeyvibecodes/BringHere)'s Lid Closed Mode, or Amphetamine) changed the same macOS setting. Use only one of them for this.
</details>

<details>
<summary><b>Is it bad for my MacBook to run with the lid closed?</b></summary>

No. Apple supports closed-lid use ("clamshell mode") while charging. Lidless only removes the charging requirement. Like any laptop, don't run it closed inside a bag or on a soft surface. That's why Lidless turns off when the monitor is unplugged.
</details>

## Uninstall

1. Click **Turn Off**, untick **Start When Mac Starts**, then click **Quit Lidless**.
2. Drag **Lidless** from Applications to the Trash.
3. Optional cleanup in Terminal:
   ```sh
   sudo rm -f /etc/sudoers.d/lidless
   defaults delete com.mikeyvibecodes.lidless
   ```

## Privacy & security

Lidless works **only on your Mac**: no internet, no analytics, no accounts.

To change the power setting, it asks for your password **once** (standard macOS prompt) and adds a small rule file, `/etc/sudoers.d/lidless`, that lets your user run **exactly these two commands** without a password:

```
/usr/bin/pmset -a disablesleep 1
/usr/bin/pmset -a disablesleep 0
```

Nothing else is allowed. Lidless never sees or stores your password. Full details: [SECURITY.md](SECURITY.md).

---

## Build from source

You need the Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/mikeyvibecodes/Lidless.git
cd Lidless
./scripts/build.sh --install   # build, copy to /Applications, open
```

| Command | Result |
|---|---|
| `./scripts/build.sh` | Builds `build/Lidless.app` |
| `./scripts/build.sh --install` | Builds, installs to `/Applications`, opens it |
| `./scripts/build.sh --zip` | Builds `build/Lidless.zip` |
| `./scripts/build.sh --release` | Builds `build/Lidless.dmg` and `build/Lidless.zip` for a release |

### How it works

| Part | How |
|---|---|
| Stay awake with the lid closed | `pmset -a disablesleep 1`, run through a two-command sudoers rule (`sudo -n`) |
| One-time setup | `NSAppleScript` `do shell script … with administrator privileges`; the rule is checked with `visudo -c` before install |
| Battery | `IOPowerSources`, checked once a minute, only while on |
| Monitor unplugged | `NSApplication.didChangeScreenParametersNotification` + `CGDisplayIsBuiltin`, with a 10-second grace period |
| Lid state | `AppleClamshellState` on `IOPMrootDomain`; if it turns off while closed and on battery, `pmset sleepnow` |
| Force-quit safety | `SIGTERM` handler that quits properly |
| Start at login | `SMAppService.mainApp` |
| Icons | Drawn in code: [`scripts/make-icon.swift`](scripts/make-icon.swift) for the app icon, `menuBarIcon(on:)` in [`Sources/main.swift`](Sources/main.swift) for the menu bar |

### Project layout

```
Lidless/
├── Sources/main.swift        # the whole app
├── Resources/Info.plist      # app bundle info
├── scripts/
│   ├── build.sh              # build / install / release
│   └── make-icon.swift       # draws the logo and app icon
└── docs/logo-1024.png
```

## Related

- **[BringHere](https://github.com/mikeyvibecodes/BringHere)**: keeps apps off your MacBook screen and on your monitor. It has Lid Closed Mode built in too. Use **one** of the two for the lid, not both.

## Roadmap

- [ ] Keyboard shortcut to turn on/off
- [ ] Optional notification when it turns itself off
- [ ] Signed and notarized builds (no "Open Anyway" step)

## Contributing

Ideas, bug reports and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). Free to use, change and share.
