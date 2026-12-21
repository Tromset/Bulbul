// main.swift — Bulbul, le petit canard qui vit sur ton Dock
import AppKit

final class Panel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var window: Panel!
    var view: PetView!
    var status: NSStatusItem!
    var timer: Timer?
    let closet = Closet()
    let agentPath = (NSHomeDirectory() as NSString).appendingPathComponent("Library/LaunchAgents/com.bulbul.desktoppet.plist")

    func applicationDidFinishLaunching(_ n: Notification) {
        Store.applyLook()
        let screen = NSScreen.screens.first!
        window = Panel(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        window.ignoresMouseEvents = true
        window.isReleasedWhenClosed = false
        view = PetView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.menuProvider = { [unowned self] in self.buildMenu() }
        window.contentView = view
        window.setFrame(screen.frame, display: true)
        window.orderFrontRegardless()

        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        var p = Pose(); p.eyes = .happy
        let full = drawCat(p)
        var head = Grid(26, 26)
        for y in 0..<26 { for x in 0..<26 { head[x, y] = full[x + 3, y] } }
        status.button?.image = NSImage(cgImage: head.image(), size: NSSize(width: 20, height: 20))
        status.menu = NSMenu()
        status.menu?.delegate = self

        closet.onChange = { [unowned self] in self.view.reloadLook() }
        closet.onScale = { [unowned self] s in self.view.setScale(s) }
        closet.scale = { [unowned self] in self.view.S }
        closet.login = { [unowned self] in FileManager.default.fileExists(atPath: self.agentPath) }
        closet.setLogin = { [unowned self] on in if on != FileManager.default.fileExists(atPath: self.agentPath) { self.toggleLogin() } }
        closet.openGifts = { [unowned self] in self.gifts() }
        closet.onCalm = { [unowned self] in Store.calm.toggle(); self.toggleCalm() }

        timer = Timer(timeInterval: 1.0 / 30.0, target: view!, selector: #selector(PetView.tick), userInfo: nil, repeats: true)
        RunLoop.main.add(timer!, forMode: .common)
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(spaceChanged), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        if CommandLine.arguments.contains("--closet") { DispatchQueue.main.asyncAfter(deadline: .now() + 1) { self.closet.show() } }
        if !UserDefaults.standard.bool(forKey: "closetShown") {
            UserDefaults.standard.set(true, forKey: "closetShown")
            DispatchQueue.main.asyncAfter(deadline: .now() + 12) { self.view.say("Clic droit sur moi → 🎨 Personnaliser ! 🎀", 5, raw: true) }
        }
    }

    @objc func screensChanged() {
        let screen = NSScreen.screens.first!
        window.setFrame(screen.frame, display: true)
        view.frame = NSRect(origin: .zero, size: screen.frame.size)
        view.roomKey = ""
        view.refreshEnv()
    }
    @objc func spaceChanged() { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { self.view.refreshEnv() } }

    func item(_ title: String, _ sel: Selector, _ key: String = "") -> NSMenuItem {
        let i = NSMenuItem(title: title, action: sel, keyEquivalent: key); i.target = self; return i
    }
    func buildMenu() -> NSMenu {
        let m = NSMenu()
        let head = NSMenuItem(title: "Bulbul 🐥 — \(Cal.dateText)", action: nil, keyEquivalent: ""); head.isEnabled = false
        m.addItem(head)
        for (h, i) in Cal.active {
            let it = NSMenuItem(title: "\(h.emoji) Calendrier \(h.name) : case \(i + 1)/\(h.accs.count)", action: nil, keyEquivalent: ""); it.isEnabled = false
            m.addItem(it)
        }
        m.addItem(.separator())
        m.addItem(item("🎨 Personnaliser Bulbul…", #selector(openCloset), ","))
        let pending = Store.pending().count
        if pending > 0 { m.addItem(item("🎁 Ouvrir \(pending > 1 ? "les \(pending) cases" : "la case") du jour", #selector(gifts))) }
        m.addItem(.separator())
        if Store.yarn { m.addItem(item("🧶 Lance la pelote", #selector(yarn))) }
        m.addItem(item("🏠 Monte sur la cabane", #selector(climb)))
        m.addItem(item("🙈 Cache-cache", #selector(peek)))
        m.addItem(item("🐾 Viens me voir", #selector(come)))
        m.addItem(item("💃 Danse", #selector(dance)))
        m.addItem(item("🎤 Chante", #selector(sing)))
        m.addItem(item("😘 Fais-moi un bisou", #selector(bless)))
        m.addItem(item("💬 Dis-moi un truc", #selector(talk)))
        m.addItem(item(view.act == .sleep ? "☀️ Réveille-toi" : "💤 Fais dodo (jusqu'à ce que je te réveille)", #selector(sleep)))
        let calm = item("🪑 Reste assis (mode calme)", #selector(toggleCalm)); calm.state = Store.calm ? .on : .off
        m.addItem(calm)
        m.addItem(item("❄️ Fais neiger", #selector(snow)))
        m.addItem(item("🎆 Feu d'artifice", #selector(fireworks)))
        if Store.saintMode {
            m.addItem(.separator())
            let (i, feast) = Cal.saint
            let st = NSMenuItem(title: (feast ? "Fête du jour : " : "Saint du jour : ") + SAINTS[i].who, action: nil, keyEquivalent: ""); st.isEnabled = false
            m.addItem(st)
            m.addItem(item("✨ Transformation en saint du jour", #selector(transform)))
            m.addItem(item("⛪ Redevenir Pape", #selector(pope)))
            m.addItem(item("🙏 Prie", #selector(pray)))
            m.addItem(item("🕊️ Colombe", #selector(dove)))
        }
        m.addItem(.separator())
        m.addItem(item(window.isVisible ? "🙈 Cacher Bulbul" : "🐥 Montrer Bulbul", #selector(toggleVisible)))
        m.addItem(item("Au revoir Bulbul", #selector(quit), "q"))
        return m
    }
    func menuNeedsUpdate(_ menu: NSMenu) {
        let fresh = buildMenu()
        menu.removeAllItems()
        for it in fresh.items { fresh.removeItem(it); menu.addItem(it) }
    }

    @objc func openCloset() { closet.show() }
    @objc func gifts() { view.pendingGift = true; if view.gift == nil { view.startGift() } }
    @objc func yarn() { view.throwYarn() }
    @objc func climb() { if view.onDock && view.perchY == nil { view.begin(.climb) } }
    @objc func transform() { view.startTransform(to: Cal.saint.index) }
    @objc func pope() { view.startTransform(to: -1) }
    @objc func pray() { view.perchY = nil; view.begin(.pray) }
    @objc func bless() { view.begin(.bless) }
    @objc func sing() { view.begin(.sing) }
    @objc func dance() { view.begin(.dance) }
    @objc func peek() { view.perchY = nil; if view.ground > 0 { view.begin(.peek) } else { view.begin(.stare) } }
    @objc func come() { view.comeHere() }
    @objc func talk() { view.sayNow(Lines.random(saint: view.saint)) }
    @objc func sleep() { if view.act == .sleep { view.wakeUp() } else { view.sleepUntilWoken() } }
    @objc func toggleCalm() {
        Store.calm.toggle()
        view.sayNow(Store.calm ? "D'accord, je reste sage ici 🪑" : "Youpi, je peux rejouer ! 🐾")
        if Store.calm && [.walk, .run, .chase, .pounce, .dance, .toBed, .climb].contains(view.act) { view.begin(.idle) }
        closet.refreshIfOpen()
    }
    @objc func dove() { view.dove() }
    @objc func snow() { view.startWeather(.snow, secs: 45); view.say("Il neige !! ❄️") }
    @objc func fireworks() { view.fireworksT = 30 * 12; view.say("Ooooh ! 🎆") }
    @objc func toggleVisible() { if window.isVisible { window.orderOut(nil) } else { window.orderFrontRegardless() } }
    @objc func toggleLogin() {
        let fm = FileManager.default
        if fm.fileExists(atPath: agentPath) { try? fm.removeItem(atPath: agentPath); return }
        let exe = Bundle.main.executablePath ?? CommandLine.arguments[0]
        let plist: [String: Any] = ["Label": "com.bulbul.desktoppet", "ProgramArguments": [exe], "RunAtLoad": true, "ProcessType": "Interactive"]
        try? fm.createDirectory(atPath: (agentPath as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
        (plist as NSDictionary).write(toFile: agentPath, atomically: true)
    }
    @objc func quit() {
        view.sayNow("Bye bye ! À demain 👋")
        view.begin(.bless)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { NSApp.terminate(nil) }
    }
}

if runTool(CommandLine.arguments) { exit(0) }
let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
