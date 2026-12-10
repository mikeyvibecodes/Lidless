// Lidless: close your MacBook lid and keep using your external monitor,
// even when you're not charging.
//
// macOS only stays awake with the lid closed while it's plugged in. On battery,
// the only way is the system setting `pmset -a disablesleep 1`. Changing it
// needs admin rights, so a one-time setup adds a sudoers rule that allows
// exactly these two commands, and nothing else, without a password.
//
// Safety: it turns itself off when the battery gets low, when the monitor is
// unplugged, or when Lidless quits. If the lid is closed at that moment, the
// Mac goes to sleep, just as macOS would normally do.
//
// Single file, no dependencies.

import Cocoa
import ServiceManagement
import IOKit.ps

let repoURL = URL(string: "https://github.com/mikeyvibecodes/Lidless#readme")!
let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"
let sudoersPath = "/etc/sudoers.d/lidless"
let batteryChoices = [5, 10, 15, 20, 30]

// MARK: - System helpers

@discardableResult
func run(_ path: String, _ args: [String]) -> (status: Int32, output: String) {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: path)
    p.arguments = args
    let out = Pipe(); p.standardOutput = out; p.standardError = Pipe()
    do { try p.run() } catch { return (-1, "") }
    let data = out.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    return (p.terminationStatus, String(decoding: data, as: UTF8.self))
}

/// Turns system sleep off/on. Fails (returns false) until the one-time setup is done.
func setSleepDisabled(_ on: Bool) -> Bool {
    run("/usr/bin/sudo", ["-n", "/usr/bin/pmset", "-a", "disablesleep", on ? "1" : "0"]).status == 0
}

/// What macOS currently has. Another app could have changed it.
func sleepIsDisabled() -> Bool {
    run("/usr/bin/pmset", ["-g"]).output.range(of: #"SleepDisabled\s+1"#, options: .regularExpression) != nil
}

/// One-time setup: shows the standard macOS password prompt and installs the sudoers rule.
func installHelper() -> Bool {
    let user = NSUserName()
    guard user.range(of: #"^[A-Za-z0-9._-]+$"#, options: .regularExpression) != nil else { return false }
    let rule = "\(user) ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1"
    let sh = """
    t=$(/usr/bin/mktemp) && printf '%s\\n' '# Added by Lidless. Remove this file to undo.' '\(rule)' > "$t" \
    && /usr/sbin/visudo -cf "$t" >/dev/null && /usr/bin/install -m 0440 -o root -g wheel "$t" \(sudoersPath); r=$?; rm -f "$t"; exit $r
    """
    let esc = sh.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
    let src = "do shell script \"\(esc)\" with administrator privileges with prompt \"Lidless needs your password once to finish setting up.\""
    var err: NSDictionary?
    NSAppleScript(source: src)?.executeAndReturnError(&err)
    return err == nil
}

/// Battery level (0–100) and whether the Mac is running on battery. nil on desktops.
func battery() -> (percent: Int, onBattery: Bool)? {
    let info = IOPSCopyPowerSourcesInfo().takeRetainedValue()
    let list = IOPSCopyPowerSourcesList(info).takeRetainedValue() as NSArray
    for ps in list {
        guard let d = IOPSGetPowerSourceDescription(info, ps as CFTypeRef)?.takeUnretainedValue() as NSDictionary?,
              let cur = d[kIOPSCurrentCapacityKey] as? Int, let cap = d[kIOPSMaxCapacityKey] as? Int, cap > 0 else { continue }
        return (cur * 100 / cap, (d[kIOPSPowerSourceStateKey] as? String) == kIOPSBatteryPowerValue)
    }
    return nil
}

/// True when the MacBook lid is closed.
func lidIsClosed() -> Bool {
    let root = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
    guard root != 0 else { return false }
    defer { IOObjectRelease(root) }
    let v = IORegistryEntryCreateCFProperty(root, "AppleClamshellState" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
    return (v as? Bool) ?? false
}

func isBuiltin(_ s: NSScreen) -> Bool {
    let id = (s.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
    return CGDisplayIsBuiltin(id) != 0
}
var hasExternalMonitor: Bool { NSScreen.screens.contains { !isBuiltin($0) } }

/// macOS only decides to sleep at the moment the lid closes. So when Lidless
/// turns off while the lid is already shut, do what macOS would have done:
/// sleep, unless the Mac is charging with a monitor attached (normal clamshell use).
func sleepIfLidClosed() {
    guard lidIsClosed() else { return }
    let charging = battery().map { !$0.onBattery } ?? true
    if charging && hasExternalMonitor { return }
    run("/usr/bin/pmset", ["sleepnow"])
}

// MARK: - Menu-bar icon (outline = off, filled screen = on)

func menuBarIcon(on: Bool) -> NSImage {
    let img = NSImage(size: NSSize(width: 22, height: 18), flipped: true) { _ in
        NSColor.black.set()
        let mon = NSBezierPath(roundedRect: NSRect(x: 4.7, y: 1.2, width: 12.6, height: 8.8), xRadius: 1.6, yRadius: 1.6)
        mon.lineWidth = 1.4; mon.stroke()
        if on { NSBezierPath(roundedRect: NSRect(x: 7, y: 3.5, width: 8, height: 4.2), xRadius: 0.8, yRadius: 0.8).fill() }
        let stand = NSBezierPath()
        stand.move(to: NSPoint(x: 11, y: 10.4)); stand.line(to: NSPoint(x: 11, y: 12.6))
        stand.lineWidth = 1.4; stand.stroke()
        // closed laptop: a thin slab
        NSBezierPath(roundedRect: NSRect(x: 1.5, y: 13, width: 19, height: 3.2), xRadius: 1.2, yRadius: 1.2).fill()
        return true
    }
    img.isTemplate = true
    img.accessibilityDescription = on ? "Lidless: on" : "Lidless: off"
    return img
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    var batteryTimer: Timer?
    var note: String?            // why Lidless last turned itself off
    var resumeWhenMonitorAppears = false   // at login the monitor can show up a moment late

    let defaults = UserDefaults.standard
    /// Whether Lidless is keeping the Mac awake right now.
    var isOn = false { didSet { statusItem.button?.image = menuBarIcon(on: isOn) } }
    /// The user's choice, remembered across restarts (if they want).
    var wantsOn: Bool {
        get { defaults.bool(forKey: "wantsOn") }
        set { defaults.set(newValue, forKey: "wantsOn") }
    }
    var rememberOn: Bool {
        get { defaults.object(forKey: "rememberOn") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "rememberOn") }
    }
    var batteryLimit: Int {
        get { defaults.object(forKey: "batteryLimit") as? Int ?? 10 }
        set { defaults.set(newValue, forKey: "batteryLimit") }
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        statusItem.button?.image = menuBarIcon(on: false)
        statusItem.button?.toolTip = "Lidless"
        menu.delegate = self
        statusItem.menu = menu

        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
                                               name: NSApplication.didChangeScreenParametersNotification, object: nil)

        // First run: start with the Mac by default, and say hello.
        if !defaults.bool(forKey: "setupDone") {
            try? SMAppService.mainApp.register()
            defaults.set(true, forKey: "setupDone")
            welcome()
        } else if wantsOn && rememberOn {
            if hasExternalMonitor { resume() } else {
                // The setting survives a crash or power loss: don't stay awake while waiting.
                if sleepIsDisabled() { _ = setSleepDisabled(false) }
                resumeWhenMonitorAppears = true
            }
        }
    }

    func applicationWillTerminate(_ n: Notification) {
        // Never leave the Mac unable to sleep after Lidless quits.
        if isOn { _ = setSleepDisabled(false); sleepIfLidClosed() }
    }

    func welcome() {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.icon = NSApp.applicationIconImage
        a.messageText = "Welcome to Lidless"
        a.informativeText = """
        Close your MacBook and keep using your monitor, even on battery.

        Lidless lives in your menu bar (top right):
        an outline icon means off, a filled screen means on.

        You'll need an external keyboard and mouse.
        """
        a.addButton(withTitle: "Turn On Now")
        a.addButton(withTitle: "Later")
        if a.runModal() == .alertFirstButtonReturn { turnOn() }
    }

    // MARK: on / off

    /// Turns back on after a restart, quietly (no alerts).
    func resume() {
        resumeWhenMonitorAppears = false
        guard !batteryTooLow, setSleepDisabled(true) else { return }
        isOn = true
        startBatteryWatch()
    }

    var batteryTooLow: Bool { battery().map { $0.onBattery && $0.percent <= batteryLimit } ?? false }

    @objc func toggle() { isOn ? turnOff(nil) : turnOn() }

    func turnOn() {
        guard hasExternalMonitor else {
            info("Connect your monitor first", "Lidless only works while an external monitor is connected.")
            return
        }
        if batteryTooLow, let b = battery() {
            info("Battery too low", "Your battery is at \(b.percent)%. Lidless turns off at \(batteryLimit)% so your Mac doesn't run flat. Plug in, or lower the limit in the menu.")
            return
        }
        if !setSleepDisabled(true) {
            guard installHelper(), setSleepDisabled(true) else {
                info("Couldn't turn on", "Lidless needs your Mac password once to finish setting up. Please try again.")
                return
            }
        }
        isOn = true
        wantsOn = true
        note = nil
        startBatteryWatch()
    }

    /// `reason` is set when Lidless turns itself off; it's shown in the menu.
    func turnOff(_ reason: String?) {
        resumeWhenMonitorAppears = false
        _ = setSleepDisabled(false)
        isOn = false
        if reason == nil { wantsOn = false }   // user's choice; safety stops keep the wish for next time
        note = reason
        batteryTimer?.invalidate(); batteryTimer = nil
        sleepIfLidClosed()
    }

    // MARK: safety checks

    /// Checks the battery once a minute, only while on.
    func startBatteryWatch() {
        batteryTimer?.invalidate()
        batteryTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in self?.checkBattery() }
        checkBattery()
    }

    func checkBattery() {
        guard isOn, let b = battery(), b.onBattery, b.percent <= batteryLimit else { return }
        turnOff("battery was low (\(b.percent)%)")
    }

    @objc func screensChanged() {
        if resumeWhenMonitorAppears, hasExternalMonitor { resume() }
        guard isOn, !hasExternalMonitor else { return }
        // Screens can blink off for a moment while waking up, so wait before deciding.
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            if self.isOn && !hasExternalMonitor { self.turnOff("the monitor was unplugged") }
        }
    }

    // MARK: menu (rebuilt every time it opens)

    func menuNeedsUpdate(_ menu: NSMenu) {
        // Another app may have switched the setting off behind our back.
        if isOn && !sleepIsDisabled() { turnOff("another app changed the sleep setting") }

        menu.removeAllItems()
        let b = battery()
        let power = b.map { $0.onBattery ? "battery \($0.percent)%" : "charging" }

        let status: String
        if resumeWhenMonitorAppears && !isOn { status = "Waiting for your monitor (turns on when it's connected)" }
        else if isOn { status = "On — you can close the lid" + (power.map { " · \($0)" } ?? "") }
        else if let note { status = "Off — turned off because \(note)" }
        else if !hasExternalMonitor { status = "Off — connect a monitor to use it" }
        else { status = "Off" }
        header("Lidless", status)

        menu.addItem(.separator())
        item(isOn ? "Turn Off" : "Turn On",
                        isOn ? "Your Mac will sleep normally again" : "Then close the lid and keep working",
                        #selector(toggle), symbol: isOn ? "power.circle.fill" : "power.circle")

        menu.addItem(.separator())
        section("Turns off by itself")
        let batMenu = NSMenu()
        for p in batteryChoices {
            let mi = NSMenuItem(title: "At \(p)% battery", action: #selector(setBatteryLimit(_:)), keyEquivalent: "")
            mi.target = self; mi.tag = p; mi.state = p == batteryLimit ? .on : .off
            batMenu.addItem(mi)
        }
        let bat = item("When Battery Hits \(batteryLimit)%", "So your Mac doesn't run flat", nil, symbol: "battery.25")
        bat.submenu = batMenu
        disabledInfo("When the Monitor Is Unplugged", "So your Mac doesn't get hot in a bag", symbol: "cable.connector")
        disabledInfo("When You Quit Lidless", "So nothing is left on behind your back", symbol: "xmark.circle")

        menu.addItem(.separator())
        section("Settings")
        item("Remember After Restart", "Turn back on if it was on before", #selector(toggleRemember),
             symbol: "arrow.clockwise").state = rememberOn ? .on : .off
        item("Start When Mac Starts", "Open Lidless when you log in", #selector(toggleLogin),
             symbol: "power").state = SMAppService.mainApp.status == .enabled ? .on : .off

        menu.addItem(.separator())
        item("Help", nil, #selector(openHelp), symbol: "questionmark.circle")
        let q = item("Quit Lidless", nil, #selector(NSApplication.terminate(_:)), symbol: "xmark.square")
        q.target = NSApp; q.keyEquivalent = "q"
    }

    func header(_ title: String, _ sub: String) {
        let mi = NSMenuItem()
        let t = NSMutableAttributedString(string: title + "  ", attributes: [.font: NSFont.boldSystemFont(ofSize: 13)])
        t.append(NSAttributedString(string: "v\(appVersion)", attributes: [
            .font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.tertiaryLabelColor]))
        mi.attributedTitle = t
        mi.image = NSApp.applicationIconImage.map { i in let c = i.copy() as! NSImage; c.size = NSSize(width: 28, height: 28); return c }
        if #available(macOS 14.4, *) { mi.subtitle = sub }
        mi.isEnabled = false
        menu.addItem(mi)
        if #unavailable(macOS 14.4) { section(sub) }
    }

    func section(_ title: String) {
        if #available(macOS 14, *) { menu.addItem(.sectionHeader(title: title)) }
        else { let mi = NSMenuItem(title: title, action: nil, keyEquivalent: ""); mi.isEnabled = false; menu.addItem(mi) }
    }

    @discardableResult
    func item(_ title: String, _ sub: String?, _ sel: Selector?, symbol: String? = nil) -> NSMenuItem {
        let mi = NSMenuItem(title: title, action: sel, keyEquivalent: "")
        mi.target = self
        if let sub, #available(macOS 14.4, *) { mi.subtitle = sub }
        if let symbol { mi.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil) }
        menu.addItem(mi)
        return mi
    }

    /// An always-on safety rule: shown for information, not clickable.
    func disabledInfo(_ title: String, _ sub: String, symbol: String) {
        let mi = item(title, sub, nil, symbol: symbol)
        mi.isEnabled = false
    }

    // MARK: actions

    @objc func setBatteryLimit(_ sender: NSMenuItem) { batteryLimit = sender.tag; checkBattery() }
    @objc func toggleRemember() { rememberOn.toggle() }
    @objc func toggleLogin() {
        let s = SMAppService.mainApp
        do { if s.status == .enabled { try s.unregister() } else { try s.register() } }
        catch { NSLog("Lidless: login item error: \(error)") }
    }
    @objc func openHelp() { NSWorkspace.shared.open(repoURL) }

    func info(_ title: String, _ text: String) {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert(); a.icon = NSApp.applicationIconImage
        a.messageText = title; a.informativeText = text; a.runModal()
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate

// If Lidless is stopped with a kill signal (e.g. `pkill`), quit properly so
// the Mac isn't left unable to sleep.
signal(SIGTERM, SIG_IGN)
let sigterm = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
sigterm.setEventHandler { NSApp.terminate(nil) }
sigterm.resume()

app.run()
