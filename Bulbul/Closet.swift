// Closet.swift — la fenêtre principale : personnaliser Bulbul, garde-robe et calendriers des fêtes
import AppKit

final class FlippedView: NSView { override var isFlipped: Bool { true } }
/// Vue qui prévient quand le thème clair/sombre change.
final class ThemedView: NSView {
    var onAppearance: () -> Void = {}
    override func viewDidChangeEffectiveAppearance() { super.viewDidChangeEffectiveAppearance(); onAppearance() }
}

final class Closet: NSObject, NSWindowDelegate {
    var window: NSWindow!
    let preview = NSImageView()
    var buttons: [Int: NSButton] = [:]
    var coatPop = NSPopUpButton(), eyePop = NSPopUpButton(), sizePop = NSPopUpButton()
    var themePop = NSPopUpButton()
    var card: NSView!
    var calmBox: NSButton!, yarnBox: NSButton!, saintBox: NSButton!, loginBox: NSButton!, cheatBox: NSButton!, giftBtn: NSButton!
    let doc = FlippedView()
    var onChange: () -> Void = {}
    var onScale: (CGFloat) -> Void = { _ in }
    var scale: () -> CGFloat = { 3 }
    var login: () -> Bool = { false }
    var setLogin: (Bool) -> Void = { _ in }
    var openGifts: () -> Void = {}
    var onCalm: () -> Void = {}
    let pink = NSColor(srgbRed: 0.95, green: 0.42, blue: 0.56, alpha: 1)

    func show() {
        if window == nil { build() }
        refreshAll()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func label(_ s: String, _ f: NSRect, size: CGFloat = 13, bold: Bool = false, color: NSColor = .labelColor) -> NSTextField {
        let l = NSTextField(labelWithString: s)
        var font = NSFont.systemFont(ofSize: size, weight: bold ? .bold : .regular)
        if let d = font.fontDescriptor.withDesign(.rounded), let r = NSFont(descriptor: d, size: size) { font = r }
        l.font = font; l.textColor = color; l.frame = f
        l.lineBreakMode = .byTruncatingTail
        return l
    }
    private func check(_ title: String, _ y: CGFloat, _ sel: Selector, _ c: NSView) -> NSButton {
        let b = NSButton(checkboxWithTitle: title, target: self, action: sel)
        b.frame = NSRect(x: 24, y: y, width: 260, height: 20)
        c.addSubview(b); return b
    }

    func build() {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 930, height: 660), styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "Bulbul — Personnalisation"
        window.isReleasedWhenClosed = false
        window.delegate = self
        let tv = ThemedView(frame: NSRect(x: 0, y: 0, width: 930, height: 660))
        window.contentView = tv
        window.center()
        let c = tv
        c.wantsLayer = true
        tv.onAppearance = { [weak self] in self?.applyColors() }

        card = NSView(frame: NSRect(x: 14, y: 14, width: 290, height: 632))
        card.wantsLayer = true
        card.layer?.cornerRadius = 16
        c.addSubview(card)
        preview.frame = NSRect(x: 45, y: 414, width: 200, height: 200)
        preview.imageScaling = .scaleProportionallyUpOrDown
        card.addSubview(preview)
        card.addSubview(label("Bulbul", NSRect(x: 24, y: 378, width: 240, height: 30), size: 24, bold: true, color: pink))

        card.addSubview(label("Plumage", NSRect(x: 24, y: 348, width: 70, height: 20)))
        coatPop.frame = NSRect(x: 100, y: 344, width: 170, height: 26)
        coatPop.addItems(withTitles: COATS.map { $0.name }); coatPop.target = self; coatPop.action = #selector(coatChanged)
        card.addSubview(coatPop)
        card.addSubview(label("Yeux", NSRect(x: 24, y: 316, width: 70, height: 20)))
        eyePop.frame = NSRect(x: 100, y: 312, width: 170, height: 26)
        eyePop.addItems(withTitles: EYECOLS.map { $0.0 }); eyePop.target = self; eyePop.action = #selector(eyesChanged)
        card.addSubview(eyePop)
        card.addSubview(label("Taille", NSRect(x: 24, y: 284, width: 70, height: 20)))
        sizePop.frame = NSRect(x: 100, y: 280, width: 170, height: 26)
        sizePop.addItems(withTitles: ["Petit", "Moyen", "Grand"]); sizePop.target = self; sizePop.action = #selector(sizeChanged)
        card.addSubview(sizePop)
        card.addSubview(label("Thème", NSRect(x: 24, y: 252, width: 70, height: 20)))
        themePop.frame = NSRect(x: 100, y: 248, width: 170, height: 26)
        themePop.addItems(withTitles: ["Comme le Mac", "☀️ Clair", "🌙 Sombre"]); themePop.target = self; themePop.action = #selector(themeChanged)
        card.addSubview(themePop)

        calmBox = check("🪑 Reste assis (mode calme)", 214, #selector(calmToggled), card)
        yarnBox = check("🧶 Pelote de laine", 190, #selector(yarnToggled), card)
        saintBox = check("✝️ Mode saints (pape & saint du jour)", 166, #selector(saintToggled), card)
        loginBox = check("Lancer au démarrage du Mac", 142, #selector(loginToggled), card)
        cheatBox = check("🔓 Tout débloquer (triche)", 118, #selector(cheatToggled), card)

        let strip = NSButton(title: "Tout enlever", target: self, action: #selector(stripAll))
        strip.frame = NSRect(x: 20, y: 76, width: 250, height: 30); strip.bezelStyle = .rounded
        card.addSubview(strip)
        giftBtn = NSButton(title: "🎁 Ouvrir les cases du jour", target: self, action: #selector(openToday))
        giftBtn.frame = NSRect(x: 20, y: 40, width: 250, height: 30); giftBtn.bezelStyle = .rounded
        card.addSubview(giftBtn)
        card.addSubview(label("Clique sur un accessoire pour le mettre ou l'enlever.", NSRect(x: 20, y: 12, width: 260, height: 18), size: 11, color: .secondaryLabelColor))

        let scroll = NSScrollView(frame: NSRect(x: 318, y: 14, width: 598, height: 632))
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false
        scroll.documentView = doc
        c.addSubview(scroll)
        applyTheme()
        layoutCloset()
        NotificationCenter.default.addObserver(self, selector: #selector(unlockedElsewhere), name: .bulbulUnlocked, object: nil)
    }

    func thumb(_ i: Int, locked: Bool) -> NSImage {
        var p = Pose(); p.acc = [i]
        var g = drawCat(p)
        if locked {
            let base = drawCat(Pose())
            for k in 0..<g.c.count where g.c[k] != base.c[k] { g.c[k] = g.c[k] == 0 ? 0 : 0xB8B4C4FF }
        }
        var big = Grid(34, 34); big.blit(g, 1, 1)
        return NSImage(cgImage: scaled(big, 3), size: NSSize(width: 62, height: 62))
    }

    func layoutCloset() {
        doc.subviews.forEach { $0.removeFromSuperview() }
        buttons.removeAll()
        let W: CGFloat = 580, cell: CGFloat = 70
        let perRow = Int(W / cell)
        var y: CGFloat = 10
        let active = Dictionary(uniqueKeysWithValues: Cal.active.map { ($0.0.id, $0.1) })
        // les calendriers en cours d'abord
        let order = HOLIDAYS.sorted { (active[$0.id] != nil ? 0 : 1, $0.nextStart()) < (active[$1.id] != nil ? 0 : 1, $1.nextStart()) }
        for h in order {
            let got = h.accs.filter { Store.isUnlocked($0.id) }.count
            doc.addSubview(label("\(h.emoji)  \(h.name)", NSRect(x: 8, y: y, width: 360, height: 24), size: 17, bold: true))
            var sub = "\(h.periodText) · \(got)/\(h.accs.count) accessoires"
            if let d = active[h.id] { sub = "En cours ! Case \(d + 1) aujourd'hui · " + sub }
            doc.addSubview(label(sub, NSRect(x: 8, y: y + 24, width: 560, height: 18), size: 12, color: active[h.id] != nil ? pink : .secondaryLabelColor))
            y += 48
            for (k, a) in h.accs.enumerated() {
                let i = ACC_INDEX[a.id]!
                let b = NSButton(frame: NSRect(x: 8 + CGFloat(k % perRow) * cell, y: y + CGFloat(k / perRow) * cell, width: 64, height: 64))
                b.isBordered = false
                b.imageScaling = .scaleProportionallyUpOrDown
                b.wantsLayer = true
                b.layer?.cornerRadius = 12
                b.tag = i
                b.target = self; b.action = #selector(tapped(_:))
                doc.addSubview(b)
                buttons[i] = b
            }
            y += CGFloat((h.accs.count + perRow - 1) / perRow) * cell + 18
        }
        doc.frame = NSRect(x: 0, y: 0, width: W, height: y)
        refreshButtons()
    }

    func refreshButtons() {
        let eq = Set(Store.equipped)
        for (i, b) in buttons {
            let a = ACCS[i], h = ACC_HOLIDAY[a.id]!
            let unlocked = Store.isUnlocked(a.id)
            b.image = thumb(i, locked: !unlocked)
            b.isEnabled = unlocked
            let on = eq.contains(a.id) && unlocked
            b.layer?.backgroundColor = (on ? (dark ? NSColor(srgbRed: 0.36, green: 0.17, blue: 0.24, alpha: 1) : NSColor(srgbRed: 1, green: 0.9, blue: 0.93, alpha: 1))
                                           : (dark ? NSColor(srgbRed: 0.22, green: 0.18, blue: 0.24, alpha: 1) : NSColor(white: 0.97, alpha: 1))).cgColor
            b.layer?.borderWidth = on ? 3 : 1
            b.layer?.borderColor = (on ? pink : (dark ? NSColor(srgbRed: 0.33, green: 0.28, blue: 0.36, alpha: 1) : NSColor(white: 0.88, alpha: 1))).cgColor
            let day = (h.accs.firstIndex { $0.id == a.id } ?? 0) + 1
            b.toolTip = unlocked ? "\(a.name) (\(a.slot.label))" : "🔒 \(a.name) — case \(day) du calendrier \(h.name)"
        }
    }

    var dark: Bool { window?.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua }
    func applyTheme() {
        window.appearance = Store.theme == 1 ? NSAppearance(named: .aqua) : (Store.theme == 2 ? NSAppearance(named: .darkAqua) : nil)
        applyColors()
    }
    func applyColors() {
        guard let c = window?.contentView else { return }
        c.layer?.backgroundColor = (dark ? NSColor(srgbRed: 0.12, green: 0.09, blue: 0.13, alpha: 1) : NSColor(srgbRed: 1, green: 0.96, blue: 0.97, alpha: 1)).cgColor
        card.layer?.backgroundColor = (dark ? NSColor(srgbRed: 0.18, green: 0.14, blue: 0.19, alpha: 1) : NSColor.white).cgColor
        refreshButtons()
    }
    func refreshIfOpen() { if window?.isVisible == true { refreshAll() } }
    func refreshAll() {
        themePop.selectItem(at: Store.theme)
        calmBox.state = Store.calm ? .on : .off
        coatPop.selectItem(at: Store.coat); eyePop.selectItem(at: Store.eyes)
        sizePop.selectItem(at: max(0, min(2, Int(scale()) - 2)))
        yarnBox.state = Store.yarn ? .on : .off
        saintBox.state = Store.saintMode ? .on : .off
        loginBox.state = login() ? .on : .off
        cheatBox.state = Store.cheat ? .on : .off
        giftBtn.isEnabled = !Store.pending().isEmpty
        refreshPreview()
        layoutCloset()
    }
    func refreshPreview() {
        var p = Pose(); p.eyes = .happy; p.blush = true; p.acc = Store.equippedIdx
        if Store.saintMode { p.costume = Cal.saint.index }
        var g = Grid(34, 34); g.blit(drawCat(p), 1, 1)
        preview.image = NSImage(cgImage: scaled(g, 7), size: NSSize(width: 224, height: 224))
    }
    func changed() { onChange(); refreshPreview(); refreshButtons() }

    @objc func tapped(_ b: NSButton) { Store.toggle(ACCS[b.tag].id); changed() }
    @objc func coatChanged() { Store.coat = coatPop.indexOfSelectedItem; Store.applyLook(); changed() }
    @objc func eyesChanged() { Store.eyes = eyePop.indexOfSelectedItem; Store.applyLook(); changed() }
    @objc func sizeChanged() { onScale(CGFloat(sizePop.indexOfSelectedItem + 2)) }
    @objc func themeChanged() { Store.theme = themePop.indexOfSelectedItem; applyTheme() }
    @objc func calmToggled() { Store.calm = calmBox.state == .on; onCalm() }
    @objc func yarnToggled() { Store.yarn = yarnBox.state == .on; changed() }
    @objc func saintToggled() { Store.saintMode = saintBox.state == .on; changed() }
    @objc func loginToggled() { setLogin(loginBox.state == .on) }
    @objc func cheatToggled() { Store.cheat = cheatBox.state == .on; layoutCloset(); changed() }
    @objc func stripAll() { Store.equipped = []; changed() }
    @objc func openToday() { openGifts(); giftBtn.isEnabled = false }
    @objc func unlockedElsewhere() { if window?.isVisible == true { refreshAll() } }
}
