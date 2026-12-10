# Security & Privacy

## What Lidless can do

Lidless changes **one macOS power setting**: whether the Mac is allowed to sleep (`pmset disablesleep`).

To do that, it asks for your admin password **once**, through the standard macOS prompt. It uses it only to install `/etc/sudoers.d/lidless`, a rule that lets your user run exactly two commands without a password:

```
/usr/bin/pmset -a disablesleep 1
/usr/bin/pmset -a disablesleep 0
```

- Nothing else is allowed. Not other `pmset` options, and not other commands.
- The rule is checked with `visudo -c` before it's installed, and it's owned by root with mode `0440`.
- Lidless never sees, stores or sends your password. macOS handles the prompt.

To remove the rule: `sudo rm /etc/sudoers.d/lidless`

## What Lidless does not do

- No internet access (there's no networking code at all)
- No analytics, crash reports or accounts
- It doesn't read your windows, files or keystrokes

It reads only the battery level, whether the lid is closed, and which screens are connected.

Its settings (a few switches and the battery level) are stored locally under `com.mikeyvibecodes.lidless`.

All of this can be checked in one file: [`Sources/main.swift`](Sources/main.swift).

## Safety design

While on, the Mac can't sleep, so Lidless switches off automatically on low battery, when the monitor is unplugged, and on quit (including `SIGTERM`). If the lid is closed at that moment and the Mac is on battery, it runs `pmset sleepnow`.

## Reporting a security issue

Please **don't** open a public issue for security problems. Use GitHub's
[private vulnerability reporting](https://github.com/mikeyvibecodes/Lidless/security/advisories/new) instead.
