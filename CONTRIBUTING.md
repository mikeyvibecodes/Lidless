# Contributing to Lidless

Thanks for helping! Lidless is meant to stay **small, simple and safe**, so please keep that in mind.

## Reporting a bug

Open an [issue](https://github.com/mikeyvibecodes/Lidless/issues/new/choose) and include:

- Your macOS version and MacBook model
- Whether you were on battery or charging
- What the menu's top line said (e.g. *"Off — turned off because…"*)
- What you expected to happen

## Suggesting an idea

Open an issue describing the problem first and the solution second. Small, focused ideas are the easiest to accept.

## Making a change

1. Fork the repo and create a branch: `git checkout -b my-change`
2. Build and try it on your Mac:
   ```sh
   ./scripts/build.sh --install
   ```
3. Test on **battery** and while **charging**, with the lid **open** and **closed**.
4. Check the safety stops still work: low battery, monitor unplugged, quit.
5. Open a pull request saying **what** changed and **why**.

## Ground rules

- **Safety first.** Any change must keep these true: the Mac is never left unable to sleep after Lidless quits, gets low on battery, or loses its monitor.
- **Smallest possible privileges.** The sudoers rule allows exactly two `pmset` commands. Don't widen it.
- The app is a single file, [`Sources/main.swift`](Sources/main.swift), with **no third-party dependencies**.
- **No polling** except the once-a-minute battery check while on.
- **Plain words in the UI.** Write menu text a non-technical person understands at a glance.

## Changing the icons

- App icon and logo: edit [`scripts/make-icon.swift`](scripts/make-icon.swift), then run `swift scripts/make-icon.swift docs` to update `docs/logo-1024.png`.
- Menu-bar icon: edit `menuBarIcon(on:)` in `Sources/main.swift`. Keep it a single-color *template* image so it adapts to light and dark menu bars.

## Releasing (maintainers)

1. Bump `CFBundleShortVersionString` in `Resources/Info.plist`.
2. Add an entry to [`CHANGELOG.md`](CHANGELOG.md).
3. Build and publish:
   ```sh
   ./scripts/build.sh --release
   gh release create vX.Y.Z build/Lidless.dmg build/Lidless.zip --title "Lidless vX.Y.Z" --notes-file <notes>
   ```
