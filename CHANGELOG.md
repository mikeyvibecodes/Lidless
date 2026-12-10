# Changelog

All notable changes to Lidless are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [1.0.1] - 2026-12-10

### Fixed
- **Remember After Restart** now also works when the monitor shows up a few seconds after login ("waiting for your monitor" in the menu).
- While waiting, the Mac can sleep normally, even after a crash or power loss left the setting on.
- Turning on with low battery now explains why it can't, instead of silently switching back off.

## [1.0.0] - 2026-12-10

### Added
- **Turn On / Turn Off**: close the MacBook lid and keep using your external monitor, even on battery.
- **Safety**: turns itself off when the battery hits your chosen level (5–30%, default 10%), when the monitor is unplugged for 10 seconds, or when Lidless quits (even if force-closed).
- If it turns off while the lid is closed, the Mac goes to sleep, just as macOS normally would.
- **Remember After Restart** and **Start When Mac Starts**, both on by default.
- Detects when another app changes the same sleep setting.
- One-time password setup with a minimal sudoers rule (two `pmset` commands only).
- App icon and an on/off menu-bar icon, drawn in code.
- Universal build (Apple silicon + Intel). Download as `.dmg` or `.zip`.

[1.0.1]: https://github.com/mikeyvibecodes/Lidless/releases/tag/v1.0.1
[1.0.0]: https://github.com/mikeyvibecodes/Lidless/releases/tag/v1.0.0
