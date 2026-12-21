// Scene.swift — Bulbul vit ici : salle de jeu, pelote, cadeaux des calendriers, animations
import AppKit
import QuartzCore

@_silgen_name("CGSMainConnectionID") func CGSMainConnectionID() -> Int32
@_silgen_name("CGSCopyManagedDisplaySpaces") func CGSCopyManagedDisplaySpaces(_ cid: Int32) -> CFArray?

final class Particle {
    let layer = CALayer()
    var x: CGFloat, y: CGFloat, vx: CGFloat, vy: CGFloat, g: CGFloat
    var life: Int, maxLife: Int
    var sway: CGFloat = 0, phase = CGFloat.random(in: 0...6)
    var frames: [CGImage] = []
    init(x: CGFloat, y: CGFloat, vx: CGFloat, vy: CGFloat, g: CGFloat, life: Int) {
        self.x = x; self.y = y; self.vx = vx; self.vy = vy; self.g = g; self.life = life; self.maxLife = life
    }
}

final class Gift {
    var x: CGFloat, y: CGFloat, vy: CGFloat = 0
    var landed = false, opened = false, fade = 0
    let layer = CALayer()
    init(x: CGFloat, y: CGFloat) { self.x = x; self.y = y }
}

enum Act { case idle, walk, run, pounce, loaf, sleep, dance, look, sing, pray, bless, raise, groom, stretch, peek, wink, stare,
           dragged, fall, happy, toGift, openGift, transform, chase, bat, climb, perched, toBed }

func noAnim(_ l: CALayer) {
    l.actions = ["position": NSNull(), "bounds": NSNull(), "contents": NSNull(), "opacity": NSNull(), "hidden": NSNull(), "frame": NSNull(), "path": NSNull()]
    l.magnificationFilter = .nearest
}

let decoFor: [String: [String]] = ["noel": TREE, "halloween": PUMPKINPAIL, "paques": BASKET, "valentin": BALLOON, "nouvelan": SPARKLER,
    "epiphanie": GALETTE, "chandeleur": JAM, "carnaval": DONUT, "careme": TULIP, "avril": FISH, "musique": GUITAR, "ete": MELON,
    "chat": FISH, "rentree": BOOK]
let PLANT = [".B...B.", ".B..BB.", ".BB.BB.", ".BB..B.", "..L.L..", "L.L.L.L", ".LLLLL.", "..LLL.."]   // touffe de quenouilles

final class PetView: NSView {
    var S: CGFloat = CGFloat(UserDefaults.standard.object(forKey: "catScale") as? Double ?? 3)
    let room = CALayer(), roomFront = CALayer(), stage = CALayer(), cat = CALayer(), bubble = CALayer()
    let yarn = CALayer(), thread = CAShapeLayer()
    var cache: [Pose: CGImage] = [:]
    var wearing: [Int] = Store.equippedIdx

    var x: CGFloat = 300, y: CGFloat = 2000, vy: CGFloat = 0, vx: CGFloat = 0, peekDy: CGFloat = 0
    var left = false
    var act: Act = .fall, actT = 0, actLen = 0, t = 0
    var targetX: CGFloat = 0
    var landSquash = 0, blinkIn = 90, hops = 0
    var entered = false, wasDropped = false
    var bubbleT = 0, queue: [(String, Int)] = []
    var talkIn = 30 * 120, weatherIn = 30 * 25, weatherT = 0, weather: Weather = .none, doveIn = 30 * 60 * 4
    var fireworksT = 0
    var particles: [Particle] = []
    var gift: Gift?
    var pendingGift = false, pendingTransform = Store.saintMode
    var costume = Store.saintMode ? -1 : -2, targetCostume = -1
    var lastDay = Cal.key, lastCheck = -10000, lastEnv = -10000
    var downAt: NSPoint?, dragOff = CGPoint.zero, grabbing = 0   // 1 chat, 2 pelote
    var menuProvider: (() -> NSMenu)?

    // pelote
    var yx: CGFloat = 0, yy: CGFloat = 0, yvx: CGFloat = 0, yvy: CGFloat = 0, yrot: CGFloat = 0, tailX: CGFloat = 0
    var lastMouse = CGPoint.zero, mouseV = CGPoint.zero
    let yarnImgs: [CGImage] = yarnFrames().map { $0.image() }
    var playCount = 0
    var sleepForever = false

    // environnement
    var fullscreen = false, dockVisible = true
    var dockTop: CGFloat = 80, dockWidth: CGFloat = 800
    var ground: CGFloat = 80, perchY: CGFloat?
    var minX: CGFloat = 0, maxX: CGFloat = 1000, yMin: CGFloat = 0, yMax: CGFloat = 1000
    var treeTop = CGPoint.zero, treeMid = CGPoint.zero, bed = CGPoint.zero
    var roomKey = ""
    var playroom: Playroom?
    var ducklings: [Duckling] = []
    let debug = ProcessInfo.processInfo.environment["BULBUL_DEBUG"] != nil
    var onDock: Bool { dockVisible && !fullscreen }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer = CALayer()
        for l in [room, roomFront, stage, cat, bubble, yarn, thread] { noAnim(l) }
        room.anchorPoint = .zero; roomFront.anchorPoint = .zero
        layer!.addSublayer(room)
        stage.masksToBounds = true
        layer!.addSublayer(stage)
        thread.fillColor = nil
        thread.strokeColor = nsColor(0xF06C8FFF).cgColor
        thread.lineCap = .round
        stage.addSublayer(thread)
        stage.addSublayer(cat)
        stage.addSublayer(yarn)
        layer!.addSublayer(roomFront)
        layer!.addSublayer(bubble)
        cat.anchorPoint = CGPoint(x: 0.5, y: 0)
        yarn.anchorPoint = CGPoint(x: 0.5, y: 0)
        bubble.anchorPoint = CGPoint(x: 0.5, y: 0)
        bubble.magnificationFilter = .linear
        bubble.zPosition = 10
        refreshEnv(force: true)
        makeDucklings()
        x = (minX + maxX) / 2 + CGFloat.random(in: -100...100)
        y = frame.height + 50
        yx = (minX + maxX) / 2 + 180; yy = ground; tailX = yx - 40
        pendingGift = !Store.pending().isEmpty
    }
    required init?(coder: NSCoder) { fatalError() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    var saint: Saint? { Store.saintMode ? (costume >= 0 ? SAINTS[costume % SAINTS.count] : POPE) : nil }
    var yarnOn: Bool { Store.yarn && !fullscreen }

    func reloadLook() {
        Store.applyLook()
        wearing = Store.equippedIdx
        if !Store.saintMode { costume = -2 } else if costume == -2 { costume = -1 }
        cache.removeAll()
        roomKey = ""
        refreshEnv()
    }

    // MARK: Dock & plein écran
    /// Plein écran = l'espace (Space) affiché sur l'écran principal est un espace plein écran (type 4).
    /// On ne regarde plus les fenêtres : Discord & co ont des calques invisibles qui trompaient la détection.
    func detectFullscreen() -> Bool {
        guard let spaces = CGSCopyManagedDisplaySpaces(CGSMainConnectionID()) as? [[String: Any]] else { return false }
        let main = CGDisplayCreateUUIDFromDisplayID(CGMainDisplayID())?.takeRetainedValue()
        let mainID = main.map { CFUUIDCreateString(nil, $0) as String } ?? ""
        for d in spaces {
            let id = d["Display Identifier"] as? String ?? ""
            guard id == "Main" || id == mainID || spaces.count == 1 else { continue }
            if let cur = d["Current Space"] as? [String: Any], (cur["type"] as? Int) == 4 { return true }
        }
        return false
    }
    func measureDock() {
        guard let s = NSScreen.screens.first else { return }
        CFPreferencesAppSynchronize("com.apple.dock" as CFString)
        let d = UserDefaults(suiteName: "com.apple.dock")
        let orient = d?.string(forKey: "orientation") ?? "bottom"
        let top = s.visibleFrame.minY - s.frame.minY
        dockVisible = orient == "bottom" && top > 20
        dockTop = top
        let tile = CGFloat((d?.object(forKey: "tilesize") as? Double) ?? 48)
        let pa = (d?.array(forKey: "persistent-apps") as? [[String: Any]]) ?? []
        let ids = Set(pa.compactMap { (($0["tile-data"] as? [String: Any])?["bundle-identifier"] as? String) })
        let others = (d?.array(forKey: "persistent-others") ?? []).count
        var extra = Set(NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular && $0.bundleIdentifier != "com.apple.finder" && !ids.contains($0.bundleIdentifier ?? "") }
            .compactMap { $0.bundleIdentifier })
        if (d?.object(forKey: "show-recents") as? Bool) ?? true {
            let rec = (d?.array(forKey: "recent-apps") as? [[String: Any]]) ?? []
            for r in rec.prefix(3) { if let b = (r["tile-data"] as? [String: Any])?["bundle-identifier"] as? String, !ids.contains(b) { extra.insert(b) } }
        }
        let n = CGFloat(1 + pa.count + extra.count + others + 1)
        let seps: CGFloat = extra.isEmpty ? 1 : 2
        dockWidth = min(n * tile * 1.07 + seps * 16 + 16, s.frame.width - 20)
    }
    func refreshEnv(force: Bool = false) {
        let wasFull = fullscreen
        fullscreen = detectFullscreen()
        measureDock()
        let W = bounds.width
        if onDock {
            let pillTop = dockTop - 3, pillBottom: CGFloat = 4
            let dw = Int(dockWidth / S), dh = Int((pillTop - pillBottom) / S), r = Int(26 / S)
            let deco = Cal.active.first.flatMap { decoFor[$0.0.id] } ?? PLANT
            let key = "\(dw)-\(dh)-\(S)-\(Store.saintMode)-\(Cal.active.first?.0.id ?? "")"
            if key != roomKey || playroom == nil {
                roomKey = key
                playroom = makePlayroom(dw: dw, dh: dh, r: r, deco: deco, saint: Store.saintMode)
                room.contents = playroom!.back.image(); roomFront.contents = playroom!.front.image()
            }
            let pr = playroom!
            let rx = ((W - CGFloat(dw) * S) / 2 - CGFloat(pr.margin) * S).rounded(), ry = pillBottom
            let size = CGSize(width: CGFloat(pr.back.w) * S, height: CGFloat(pr.back.h) * S)
            room.frame = CGRect(origin: CGPoint(x: rx, y: ry), size: size)
            roomFront.frame = room.frame
            roomFront.zPosition = 3
            let H = CGFloat(pr.back.h)
            func py(_ row: Int) -> CGFloat { ry + (H - CGFloat(row)) * S }
            func px(_ col: Int) -> CGFloat { rx + (CGFloat(col) + 0.5) * S }
            ground = py(pr.groundRow)
            treeTop = CGPoint(x: px(pr.treeX), y: py(pr.treeTopRow))
            treeMid = CGPoint(x: px(pr.treeMidX), y: py(pr.treeMidRow))
            bed = CGPoint(x: px(pr.bedX), y: ground)
            minX = px(pr.flatFrom + 3); maxX = px(pr.flatTo - 3)
            yMin = px(pr.flatFrom); yMax = px(pr.flatTo)
        } else {
            ground = 0; perchY = nil
            minX = 16 * S; maxX = W - 16 * S; yMin = minX; yMax = maxX
        }
        room.isHidden = !onDock; roomFront.isHidden = !onDock
        stage.frame = CGRect(x: 0, y: ground, width: W, height: bounds.height - ground)
        thread.lineWidth = max(2, S * 0.7)
        if !force && wasFull != fullscreen && act != .dragged && act != .fall {
            perchY = nil
            if fullscreen { act = .fall; vy = 0 } else { y = ground; vy = 5; begin(.idle) }
            if !fullscreen { x = min(max(x, minX), maxX) }
        }
        if !force && perchY == nil && ![.dragged, .fall, .peek, .climb, .toBed, .sleep].contains(act) && (x < minX - 2 || x > maxX + 2) {
            targetX = min(max(x, minX), maxX); act = .walk; actT = 30 * 10
        }
        yx = min(max(yx, yMin), yMax)
        if yy < ground { yy = ground }
    }

    // MARK: parole
    /// Tout ce que Bulbul dit passe par quack() ; raw: true garde le texte tel quel (aide pour l'utilisateur).
    func say(_ s0: String, _ secs: Double = 0, raw: Bool = false) {
        let s = raw ? s0 : quack(s0)
        let d = Int((secs > 0 ? secs : 2.5 + Double(s.count) * 0.06) * 30)
        queue.append((s, d))
        if bubbleT <= 0 { nextBubble() }
    }
    func sayNow(_ s: String) { queue.removeAll(); bubbleT = 0; say(s) }
    func nextBubble() {
        guard !queue.isEmpty else { bubble.isHidden = true; return }
        let (s, d) = queue.removeFirst()
        let (img, size) = bubbleImage(s)
        bubble.contents = img
        bubble.contentsScale = 2
        bubble.bounds = CGRect(origin: .zero, size: size)
        bubble.isHidden = false
        bubbleT = d
    }

    // MARK: particules
    @discardableResult
    func spawn(_ img: CGImage?, color: NSColor? = nil, x: CGFloat, y: CGFloat, vx: CGFloat, vy: CGFloat, g: CGFloat, life: Int, size: CGFloat? = nil, sway: CGFloat = 0) -> Particle? {
        if particles.count > 450 { return nil }
        let p = Particle(x: x, y: y, vx: vx, vy: vy, g: g, life: life)
        p.sway = sway
        noAnim(p.layer)
        if let img = img {
            p.layer.contents = img
            let k = size ?? max(2, S - 1)
            p.layer.bounds = CGRect(x: 0, y: 0, width: CGFloat(img.width) * k, height: CGFloat(img.height) * k)
        } else {
            p.layer.backgroundColor = color?.cgColor
            let k = size ?? S
            p.layer.bounds = CGRect(x: 0, y: 0, width: k * 1.5, height: k)
        }
        p.layer.position = CGPoint(x: x, y: y)
        p.layer.zPosition = 5
        layer!.addSublayer(p.layer)
        particles.append(p)
        return p
    }
    var headY: CGFloat { y + peekDy + 24 * S }
    func hearts(_ n: Int = 3) {
        for _ in 0..<n { spawn(heartImg, x: x + .random(in: -20...20), y: headY, vx: .random(in: -0.6...0.6), vy: .random(in: 1.2...2.2), g: 0, life: 50) }
    }
    func crosses(_ n: Int = 2) {
        for _ in 0..<n { spawn(crossImg, x: x + .random(in: -30...30), y: headY, vx: .random(in: -0.4...0.4), vy: .random(in: 0.8...1.6), g: 0, life: 60) }
    }
    func sparkles(_ n: Int) {
        for _ in 0..<n { spawn(sparkleImg, x: x + .random(in: -40...40), y: y + .random(in: 6...30) * S, vx: .random(in: -1.5...1.5), vy: .random(in: -1...2), g: 0, life: 45) }
    }
    func confetti(at px: CGFloat, _ py: CGFloat, _ n: Int = 60) {
        let cols: [NSColor] = [.systemPink, .systemYellow, .systemTeal, .systemGreen, .systemOrange, .systemPurple, .systemRed]
        for _ in 0..<n {
            let a = CGFloat.random(in: 0.25...(CGFloat.pi - 0.25)), v = CGFloat.random(in: 4...10)
            spawn(nil, color: cols.randomElement(), x: px, y: py, vx: cos(a) * v, vy: sin(a) * v, g: 0.28, life: .random(in: 60...110))
        }
        for _ in 0..<10 { spawn(sparkleImg, x: px + .random(in: -40...40), y: py + .random(in: 0...60), vx: 0, vy: 0.5, g: 0, life: 40) }
    }
    func firework() {
        let px = CGFloat.random(in: 100...(bounds.width - 100)), py = CGFloat.random(in: bounds.height * 0.45...bounds.height * 0.85)
        let col: NSColor = [.systemPink, .systemYellow, .systemTeal, .systemGreen, .systemOrange, .systemPurple, .white].randomElement()!
        for i in 0..<36 {
            let a = CGFloat(i) / 36 * .pi * 2, v = CGFloat.random(in: 3...5.5)
            spawn(nil, color: col, x: px, y: py, vx: cos(a) * v, vy: sin(a) * v, g: 0.07, life: .random(in: 50...80), size: S * 0.9)
        }
    }
    func dove() {
        let fromLeft = Bool.random()
        let py = CGFloat.random(in: bounds.height * 0.45...bounds.height * 0.8)
        if let p = spawn(doveA, x: fromLeft ? -30 : bounds.width + 30, y: py, vx: fromLeft ? 2.6 : -2.6, vy: 0, g: 0, life: Int(bounds.width / 2.6) + 40, size: S) {
            p.frames = [doveA, doveB]; p.sway = 0.6
            if !fromLeft { p.layer.transform = CATransform3DMakeScale(-1, 1, 1) }
        }
    }
    func lightPillar() {
        let gl = CAGradientLayer()
        noAnim(gl)
        let w = 26 * S
        gl.frame = CGRect(x: x - w / 2, y: y, width: w, height: bounds.height - y)
        gl.colors = [NSColor(srgbRed: 1, green: 0.9, blue: 0.5, alpha: 0.65).cgColor, NSColor(srgbRed: 1, green: 0.95, blue: 0.7, alpha: 0).cgColor]
        gl.startPoint = CGPoint(x: 0.5, y: 0); gl.endPoint = CGPoint(x: 0.5, y: 1)
        gl.zPosition = 4
        layer!.addSublayer(gl)
        let a = CABasicAnimation(keyPath: "opacity")
        a.fromValue = 0; a.toValue = 1; a.duration = 0.6; a.autoreverses = true
        a.repeatCount = 1.5; a.isRemovedOnCompletion = false; a.fillMode = .forwards
        gl.opacity = 0
        gl.add(a, forKey: "glow")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { gl.removeFromSuperlayer() }
    }
    func startWeather(_ w: Weather, secs: Int = 40) { guard w != .none else { return }; weather = w; weatherT = secs * 30 }

    // MARK: mode saints
    func startTransform(to idx: Int) {
        guard Store.saintMode else { return }
        pendingTransform = false
        perchY = nil
        targetCostume = idx
        act = .transform; actT = 75; actLen = 75
        lightPillar()
    }

    // MARK: cadeaux des calendriers
    func startGift() {
        let p = Store.pending()
        guard gift == nil, !p.isEmpty else { pendingGift = false; return }
        pendingGift = false
        perchY = nil
        let a = p.last!, h = ACC_HOLIDAY[a.id]!
        sayNow("🎁 Une case du calendrier \(h.name) \(h.emoji) !")
        let gx = min(max(x + (left ? -1 : 1) * (Store.calm ? 50 : 150), minX), maxX)
        let g = Gift(x: gx, y: bounds.height + 40)
        noAnim(g.layer)
        g.layer.contents = giftClosed
        g.layer.anchorPoint = CGPoint(x: 0.5, y: 0)
        g.layer.bounds = CGRect(x: 0, y: 0, width: 14 * S, height: 14 * S)
        g.layer.zPosition = 2
        layer!.addSublayer(g.layer)
        gift = g
        act = .toGift; actT = 30 * 30
        if h.id == "noel" && (h.dayIndex() ?? 0) >= 23 { startWeather(.snow, secs: 60) }
    }
    func openGift() {
        guard let g = gift, !g.opened else { return }
        g.opened = true; g.fade = 30 * 9
        g.layer.contents = giftOpen
        confetti(at: g.x, g.y + 10 * S)
        let p = Store.pending()
        var u = Store.unlocked
        for a in p { u.insert(a.id) }
        Store.unlocked = u
        if let a = p.last, let h = ACC_HOLIDAY[a.id] {
            let day = (h.accs.firstIndex { $0.id == a.id } ?? 0) + 1
            Store.wear(a.id)
            reloadLook()
            sayNow("\(h.emoji) Case \(day) : \(a.name) !")
            bubbleT = 30 * 6
            if p.count > 1 { say("+\(p.count - 1) case\(p.count > 2 ? "s" : "") rattrapée\(p.count > 2 ? "s" : "") ! Tout est dans ma garde-robe 🎀", 5) }
            NotificationCenter.default.post(name: .bulbulUnlocked, object: nil)
        }
        act = .dance; actT = 30 * 4
    }

    // MARK: choix d'actions
    func choose() {
        if pendingTransform && Store.saintMode && bubbleT <= 0 { startTransform(to: Cal.saint.index); return }
        if pendingGift && gift == nil && bubbleT <= 0 { startGift(); return }
        if perchY != nil {
            let r = Int.random(in: 0..<10)
            begin(r < 3 ? .loaf : (r < 5 ? .groom : (r < 7 ? .idle : .perched)))
            if act == .perched { actT = 1 }
            return
        }
        let saintOn = Store.saintMode
        var opts: [(Act, Int)]
        if Store.calm {
            // mode calme : il reste assis à sa place, petites animations tranquilles seulement
            opts = [(.idle, 40), (.loaf, 30), (.groom, 8), (.look, 8), (.wink, 4), (.sleep, Cal.night ? 30 : 8)]
            if fullscreen { opts.append((.stare, 10)) }
        } else if fullscreen {
            opts = Cal.night ? [(.sleep, 40), (.stare, 25), (.loaf, 20), (.idle, 15)]
                : [(.stare, 25), (.idle, 25), (.loaf, 25), (.groom, 10), (.wink, 8), (.sleep, 7)]
        } else if Cal.night {
            opts = [(.toBed, onDock ? 45 : 0), (.sleep, onDock ? 0 : 45), (.loaf, 15), (.idle, 12), (.walk, 10), (.groom, 6)]
            if saintOn { opts.append((.pray, 12)) }
        } else {
            opts = [(.walk, 20), (.idle, 12), (.run, 5), (.pounce, 7), (.loaf, 7), (.peek, 8), (.wink, 5), (.groom, 6),
                    (.stretch, 4), (.look, 6), (.sing, 4), (.raise, wearing.isEmpty ? 0 : 4), (.dance, 3), (.bless, 4)]
            if yarnOn { opts.append((.chase, 12)) }
            if onDock { opts += [(.climb, 8), (.toBed, 4)] }
            if saintOn { opts += [(.pray, 7), (.bless, 4)] }
            if Cal.hour >= 20 { opts += [(.toBed, onDock ? 6 : 0), (.sleep, onDock ? 0 : 6)] }
        }
        var r = Int.random(in: 0..<max(1, opts.reduce(0) { $0 + $1.1 }))
        var next = Act.idle
        for (a, w) in opts { if r < w { next = a; break }; r -= w }
        begin(next)
    }
    func begin(_ a0: Act) {
        var a = a0
        if sleepForever && ![.sleep, .dragged, .fall, .toBed].contains(a) { a = .sleep }
        act = a
        peekDy = 0
        switch a {
        case .idle: actT = Store.calm ? .random(in: 150...400) : .random(in: 50...140)
        case .walk:
            targetX = min(max(x + CGFloat.random(in: 80...400) * (Bool.random() ? 1 : -1), minX), maxX)
            actT = 30 * 20
        case .run:
            targetX = x < (minX + maxX) / 2 ? CGFloat.random(in: (minX + maxX) / 2...maxX) : CGFloat.random(in: minX...(minX + maxX) / 2)
            actT = 30 * 15
        case .pounce: actT = 30 * 3; hops = 1
        case .loaf: actT = .random(in: 150...400)
        case .sleep: actT = sleepForever ? Int.max / 2 : (Cal.night ? .random(in: 600...1500) : .random(in: 300...600))
        case .dance: actT = .random(in: 110...170)
        case .look: actT = .random(in: 60...100)
        case .sing: actT = .random(in: 100...160); say(Store.saintMode && Bool.random() ? pick(Lines.hymn) : pick(Lines.songs))
        case .pray: actT = .random(in: 150...260); say(pick(Lines.pray))
        case .bless: actT = 80; say(Store.saintMode ? pick(Lines.bless) : pick(["Bisou ! 😘", "Pour toi ! 💕", "Mwah ! 💋"]))
        case .raise: actT = 70
        case .groom: actT = .random(in: 80...130)
        case .stretch: actT = 60
        case .wink: actT = 45; if Bool.random() { say("😉") }
        case .peek: actT = 210; actLen = 210
        case .stare: actT = .random(in: 120...220); if Int.random(in: 0..<3) == 0 { say(pick(["...", "🥺", "Coin coin ?", "Tu travailles bien ? 👀"])) }
        case .happy: actT = 26; vy = 6; hearts(3); if Store.saintMode { crosses(1) }
        case .chase: actT = 30 * 12; playCount = .random(in: 2...4)
        case .climb: actT = 30 * 20; hops = 0; targetX = treeTop.x
        case .perched: actT = .random(in: 200...500)
        case .toBed: actT = 30 * 25; targetX = bed.x
        default: break
        }
        actLen = actT
    }

    // MARK: boucle
    @objc func tick() {
        t += 1
        if debug && t % 60 == 0 { FileHandle.standardError.write("t=\(t) act=\(act) x=\(Int(x)) y=\(Int(y)) ground=\(Int(ground)) onDock=\(onDock) full=\(fullscreen) dockVis=\(dockVisible) dockTop=\(dockTop) room=\(room.frame) hidden=\(cat.isHidden) stage=\(stage.frame)\n".data(using: .utf8)!) }
        let W = bounds.width
        if t - lastEnv > 60 { lastEnv = t; refreshEnv() }
        let gnd = perchY ?? ground
        updateHover()

        if t - lastCheck > 30 * 20 {
            lastCheck = t
            if Cal.key != lastDay {
                lastDay = Cal.key
                if Cal.month == 1 && Cal.day == 1 && Cal.hour == 0 { fireworksT = 30 * 25; say("🎆 BONNE ANNÉE !!! 🎆", 6) }
                greet()
                pendingTransform = Store.saintMode
                roomKey = ""
            }
            if !Store.pending().isEmpty { pendingGift = true }
        }

        var pose = Pose()
        pose.costume = Store.saintMode ? costume : -2
        pose.acc = wearing
        var dy: CGFloat = 0
        blinkIn -= 1
        if blinkIn < 0 { blinkIn = .random(in: 60...160) }
        let blinking = blinkIn < 4
        pose.eyes = blinking ? .blink : .open
        pose.tail = (t / 20) % 3 == 2 ? 1 : ((t / 20) % 3 == 1 ? 2 : 0)
        actT -= 1
        let el = actLen - actT

        switch act {
        case .idle, .perched:
            if let m = mouseLocal(), abs(m.x - x) < 260 { left = m.x < x }
            if yarnOn && !Store.calm && perchY == nil && abs(yvx) > 2.5 && yy <= ground + 2 * S && act == .idle { begin(.chase); break }
            if actT <= 0 {
                if perchY != nil && act == .perched || (perchY != nil && Int.random(in: 0..<3) == 0) { jumpDown() } else { choose() }
            }
        case .walk, .run, .toGift, .chase, .climb, .toBed:
            var tx = targetX
            var fast = act == .run
            if act == .toGift {
                guard let g = gift else { act = .idle; break }
                if !g.landed { left = g.x < x; pose.eyes = .wide; break }
                tx = g.x + (g.x > x ? -14 * S : 14 * S)
            }
            if act == .chase {
                guard yarnOn else { begin(.idle); break }
                tx = yx + (yx > x ? -12 * S : 12 * S); fast = true
                pose.eyes = .wide
            }
            if act == .climb && hops > 0 { break }
            let sp: CGFloat = fast ? 4.0 : (act == .toGift ? 2.6 : 1.6)
            left = tx < x
            x += left ? -sp : sp
            pose.paws = [1, 0, 2, 0][(t / (fast ? 3 : 5)) % 4]
            pose.tail = (t / 6) % 3
            if fast && act != .chase { pose.eyes = blinking ? .blink : .happy }
            if abs(tx - x) <= sp + 0.5 || (act != .toGift && act != .chase && (x < minX - 30 || x > maxX + 30)) {
                if act != .climb && act != .toBed { x = min(max(x, minX), maxX) }
                switch act {
                case .toGift: if let g = gift { left = g.x < x }; act = .openGift; actT = 40; hops = 2; vy = 0
                case .chase:
                    left = yx < x
                    if abs(yx - x) < 18 * S && yy < ground + 8 * S { act = .bat; actT = 18; actLen = 18 } else if actT <= 0 { begin(.idle) }
                case .climb:
                    // saut sur l'arbre à chat
                    x = treeTop.x; hops = 1
                    let h = treeTop.y - y
                    vy = sqrt(2 * 0.55 * max(10, h)) + 1.5
                    perchY = treeTop.y
                    say(pick(["Hop ! 🏠", "Tout là-haut ! 🦆", "Je suis le roi du monde ! 👑"]))
                case .toBed:
                    x = bed.x; left = Bool.random()
                    say(pick(["Dodo dans mon nid... 💤", "Petite sieste ! 😴", "Mon nid tout doux 🌾"]))
                    begin(.sleep); if !sleepForever { actT = Cal.night ? .random(in: 900...2000) : .random(in: 400...800) }
                default: begin(.idle)
                }
            } else if actT <= 0 { begin(.idle) }
        case .bat:
            pose.paws = 7; pose.eyes = .happy; pose.blush = true
            if el == 6 {
                let dir: CGFloat = yx >= x ? 1 : -1
                yvx = dir * .random(in: 4...8); yvy = .random(in: 3...7)
                if Int.random(in: 0..<3) == 0 { say(pick(Lines.yarn)) }
                hearts(1)
            }
            if actT <= 0 { playCount -= 1; if playCount > 0 { let pc = playCount; begin(.chase); playCount = pc } else { begin(.happy) } }
        case .pounce:
            if hops > 0 && y <= gnd + 0.1 {
                if el < 35 { pose.body = (t / 3) % 2 == 0 ? .squash : .normal; pose.eyes = .wide; pose.tail = (t / 2) % 3 }
                else { hops = 0; vy = 8; vx = left ? -4.5 : 4.5 }
            } else if y > gnd {
                pose.body = .tall; pose.paws = 4; pose.eyes = .happy
                x = min(max(x + vx, minX), maxX)
            } else if actT <= 0 || hops == 0 { vx = 0; begin(.idle) }
        case .openGift, .happy:
            if y <= gnd + 0.1 && vy <= 0 {
                if landSquash > 0 { pose.body = .squash }
                else if act == .happy && actT < 20 { begin(.idle) }
                else if hops > 0 { hops -= 1; vy = 7.5 }
                else if act == .openGift { openGift() } else { begin(.idle) }
            }
            if y > gnd { pose.paws = 4; pose.body = .tall }
            pose.eyes = .happy; pose.blush = true
        case .loaf:
            pose.body = .loaf; pose.paws = 3
            if t % 200 < 70 { pose.eyes = .closed }
            if actT <= 0 { begin(perchY != nil ? .perched : .idle) }
        case .sleep:
            pose.body = .loaf; pose.paws = 3; pose.eyes = .closed; pose.tail = 0
            if t % 50 == 0 { spawn(zImg, x: x + (left ? -8 : 8) * S, y: y + 20 * S, vx: left ? -0.4 : 0.4, vy: 0.9, g: 0, life: 60) }
            if actT <= 0 && !sleepForever { say("*bâille* 🥱"); begin(.stretch) }
        case .dance:
            if t % 10 == 0 { left.toggle() }
            dy = (t / 5) % 2 == 0 ? 2 * S : 0
            pose.eyes = .happy; pose.blush = true
            pose.paws = (t / 5) % 2 == 0 ? 4 : 0
            pose.tail = (t / 5) % 3
            if t % 22 == 0 { spawn(noteImg, x: x + .random(in: -30...30), y: headY, vx: .random(in: -0.5...0.5), vy: 1.3, g: 0, life: 55) }
            if actT <= 0 { begin(.idle) }
        case .look:
            if t % 25 == 0 { left.toggle() }
            if actT <= 0 { begin(.idle) }
        case .sing:
            pose.mouthOpen = (t / 8) % 2 == 0
            pose.eyes = .closed
            pose.body = (t / 16) % 2 == 0 ? .tall : .normal
            if t % 18 == 0 { spawn(noteImg, x: x + (left ? -10 : 10) * S, y: headY, vx: (left ? -1 : 1) * .random(in: 0.3...1), vy: 1.2, g: 0, life: 55) }
            if actT <= 0 { begin(.idle) }
        case .pray:
            pose.paws = 6; pose.eyes = .closed; pose.showItem = false
            if t % 28 == 0 { crosses(1) }
            if t % 12 == 0 { spawn(sparkleImg, x: x + .random(in: -40...40), y: y + .random(in: 10...30) * S, vx: 0, vy: 0.4, g: 0, life: 35) }
            if actT <= 0 { say("Amen 🙏"); begin(.idle) }
        case .bless:
            pose.paws = 7; pose.eyes = el > 20 && el < 60 ? .closed : .happy; pose.showItem = false
            if el == 22 {
                let px = x + (left ? -11 : 11) * S
                if Store.saintMode { spawn(bigCrossImg, x: px, y: y + 26 * S, vx: 0, vy: 0.6, g: 0, life: 55, size: S) }
                else { for _ in 0..<3 { spawn(heartImg, x: px, y: y + 22 * S, vx: (left ? -1 : 1) * .random(in: 1...2.5), vy: .random(in: 0.5...1.5), g: 0, life: 55, size: S) } }
                for _ in 0..<8 { spawn(sparkleImg, x: px + .random(in: -20...20), y: y + .random(in: 18...32) * S, vx: 0, vy: 0.5, g: 0, life: 40) }
            }
            if actT <= 0 { begin(.idle) }
        case .raise:
            pose.itemUp = true; pose.eyes = .happy; pose.blush = true
            if t % 6 == 0 { spawn(sparkleImg, x: x + (left ? -12 : 12) * S + .random(in: -12...12), y: y + .random(in: 14...28) * S, vx: 0, vy: 0.6, g: 0, life: 30) }
            if el == 10 { say(pick(["Regarde ! ✨", "Ta-daa ! ✨", "Il est beau, hein ? 🐥"])) }
            if actT <= 0 { begin(.idle) }
        case .groom:
            pose.paws = 8; pose.eyes = .closed; pose.showItem = false
            pose.body = (t / 8) % 2 == 0 ? .normal : .tall
            if actT <= 0 { begin(perchY != nil ? .perched : .idle) }
        case .stretch:
            pose.body = .squash; pose.paws = 9; pose.eyes = .closed; pose.mouthOpen = el > 15 && el < 45; pose.showItem = false
            pose.tail = 2
            if actT <= 0 { begin(.idle) }
        case .wink:
            pose.eyes = .wink; pose.blush = true
            if actT <= 0 { begin(.idle) }
        case .stare:
            pose.front = true; pose.body = .stand; pose.paws = 10; pose.showItem = false
            pose.eyes = blinking ? .blink : .stare
            if let m = mouseLocal() { left = m.x < x }
            if actT <= 0 { begin(.idle) }
        case .peek:
            let hide = -28 * S, peekLvl = -10 * S
            pose.paws = 5; pose.showItem = false
            if el < 15 { peekDy = hide * CGFloat(el) / 15; pose.eyes = .wide; pose.paws = 0 }
            else if el < 45 {
                peekDy = hide
                if el == 30 { x = CGFloat.random(in: minX...maxX); left = Bool.random() }
            } else if el < 60 { peekDy = hide + (peekLvl - hide) * CGFloat(el - 45) / 15 }
            else if el < 185 {
                peekDy = peekLvl
                if el == 70 { say(pick(["Coucou ! 😜", "Tu m'as vu ? 👀", "Hihi 🐾"])) }
                if el % 40 == 0 { left.toggle() }
                if el > 120 && el < 150 { pose.eyes = .wink; pose.blush = true }
            } else if el == 185 { peekDy = 0; vy = 7; pose.paws = 4 }
            else { peekDy = 0; pose.paws = 4; if y <= gnd + 0.1 { begin(.idle) } }
            if actT <= -40 { begin(.idle) }
        case .transform:
            pose.eyes = .closed; pose.blush = true; pose.paws = 6; pose.showItem = false
            dy = CGFloat(sin(Double(el) / 75 * .pi)) * 6 * S
            if el % 3 == 0 { spawn(sparkleImg, x: x + .random(in: -45...45), y: y + .random(in: 0...34) * S, vx: 0, vy: .random(in: 0.3...1.2), g: 0, life: 35) }
            if el == 38 { costume = targetCostume; cache.removeAll(); crosses(4); sparkles(12) }
            if actT <= 0 {
                if let s = saint { say(costume < 0 ? "⛪ Me revoilà Pape !" : "✨ Pouf ! Je suis \(s.who) !"); if costume >= 0 { say(s.line) } }
                begin(.raise); actT = 60
            }
        case .dragged:
            pose.paws = 4; pose.eyes = .wide; pose.mouthOpen = true; pose.tail = (t / 3) % 3
        case .fall:
            pose.paws = 4; pose.eyes = .wide; pose.tail = (t / 3) % 3
            let cx = min(max(x, minX), maxX)
            x += (cx - x) * 0.08
        }
        if act == .climb && hops > 0 { pose.paws = 4; pose.body = .tall; pose.eyes = .happy }

        // physique du chat
        let g2 = perchY ?? ground
        if act != .dragged {
            if y > g2 + 0.01 || vy > 0 {
                vy -= 0.55
                y += vy
                if y <= g2 && vy <= 0 {
                    y = g2
                    if act == .fall && vy < -9 { vy = -vy * 0.33; landSquash = 4 }
                    else {
                        if vy < -2 { landSquash = 5 }
                        vy = 0
                        if act == .fall { landed() }
                        if act == .climb { begin(.perched); actT = .random(in: 60...120); say(pick(["🦆", "La vue est belle d'ici ✨", "Coin coin !"])) }
                    }
                }
            } else { y = g2 }
        }
        if landSquash > 0 { landSquash -= 1; if y <= g2 + 0.1 && act != .peek { pose.body = .squash } }
        if bubbleT > 0 && [.idle, .walk, .look, .loaf, .perched].contains(act) && (t / 6) % 2 == 0 { pose.mouthOpen = true }
        pose.left = left

        let img: CGImage
        if let c = cache[pose] { img = c } else { img = drawCat(pose).image(); if cache.count > 400 { cache.removeAll() }; cache[pose] = img }
        cat.contents = img
        cat.bounds = CGRect(x: 0, y: 0, width: 32 * S, height: 32 * S)
        let inStage = act != .dragged && act != .fall && perchY == nil
        stage.masksToBounds = inStage
        cat.position = CGPoint(x: x.rounded(), y: (y - ground + dy + peekDy).rounded())

        tickYarn()
        tickDucklings()

        // bulle
        if bubbleT > 0 { bubbleT -= 1; if bubbleT == 0 { nextBubble() } }
        if !bubble.isHidden {
            let bw = bubble.bounds.width
            let bx = min(max(x, bw / 2 + 6), W - bw / 2 - 6)
            let headTop: CGFloat = pose.body == .loaf ? 22 : 28
            bubble.position = CGPoint(x: bx.rounded(), y: max(ground + 8 * S, y + dy + peekDy + headTop * S).rounded())
        }

        // bavardage
        talkIn -= 1
        if talkIn <= 0 {
            talkIn = 30 * .random(in: 100...260)
            if ![.sleep, .dragged, .peek, .transform].contains(act) && bubbleT <= 0 { say(Lines.random(saint: saint)) }
        }

        // météo & colombe (mode saints)
        weatherIn -= 1
        if weatherIn <= 0 { weatherIn = 30 * 60 * .random(in: 8...15); startWeather(Cal.weather) }
        if weatherT > 0 {
            weatherT -= 1
            let rate = weather == .snow ? 4 : 9
            if t % rate == 0 {
                let img = weather == .snow ? flakeImg : (weather == .petals ? petalImg : leafImg)
                spawn(img, x: .random(in: 0...W), y: bounds.height + 10, vx: .random(in: -0.3...0.3), vy: -.random(in: 1.0...2.2), g: 0,
                      life: 30 * 40, size: weather == .snow ? .random(in: 2...3.5) : S * 0.8, sway: weather == .snow ? 0.5 : 1.2)
            }
        }
        doveIn -= 1
        if doveIn <= 0 { doveIn = 30 * 60 * .random(in: 6...12); if !fullscreen && Store.saintMode { dove() } }
        if fireworksT > 0 { fireworksT -= 1; if fireworksT % 18 == 0 { firework() } }

        // cadeau
        if let g = gift {
            if !g.landed {
                g.vy -= 0.45; g.y += g.vy
                if g.y <= ground { g.y = ground; if g.vy < -6 { g.vy = -g.vy * 0.35 } else { g.vy = 0; g.landed = true } }
            } else { g.y = ground }
            if g.opened {
                g.fade -= 1
                if g.fade < 30 { g.layer.opacity = Float(max(0, g.fade)) / 30 }
                if g.fade <= 0 { g.layer.removeFromSuperlayer(); gift = nil }
            }
            g.layer.position = CGPoint(x: g.x.rounded(), y: g.y.rounded())
        }

        // particules
        var keep: [Particle] = []
        for p in particles {
            p.life -= 1
            p.vy -= p.g
            p.x += p.vx + (p.sway > 0 ? sin(CGFloat(t) * 0.05 + p.phase) * p.sway : 0)
            p.y += p.vy
            if p.life <= 0 || p.y < -20 { p.layer.removeFromSuperlayer(); continue }
            if !p.frames.isEmpty { p.layer.contents = p.frames[(t / 7) % p.frames.count] }
            else if p.life < 20 && p.maxLife < 400 { p.layer.opacity = Float(p.life) / 20 }
            p.layer.position = CGPoint(x: p.x.rounded(), y: p.y.rounded())
            keep.append(p)
        }
        particles = keep
    }

    // MARK: pelote de laine
    var yarnR: CGFloat { 5.5 * S }
    func tickYarn() {
        yarn.isHidden = !yarnOn; thread.isHidden = !yarnOn
        guard yarnOn else { return }
        if grabbing != 2 {
            yvy -= 0.5
            yx += yvx; yy += yvy
            if yy <= ground {
                yy = ground
                if yvy < -3 { yvy = -yvy * 0.45 } else { yvy = 0 }
                yvx *= 0.965
                if abs(yvx) < 0.05 { yvx = 0 }
            }
            if yx < yMin { yx = yMin; yvx = abs(yvx) * 0.6 }
            if yx > yMax { yx = yMax; yvx = -abs(yvx) * 0.6 }
            yrot += yvx / yarnR
        }
        let frame = ((Int((yrot / (.pi / 8)).rounded()) % 8) + 8) % 8
        yarn.contents = yarnImgs[frame]
        yarn.bounds = CGRect(x: 0, y: 0, width: 11 * S, height: 11 * S)
        yarn.position = CGPoint(x: yx.rounded(), y: (yy - ground).rounded())
        yarn.zPosition = 2
        // le fil qui traîne derrière
        tailX += (yx - tailX) * 0.02
        if abs(yx - tailX) > 70 * S / 3 { tailX = yx - (yx > tailX ? 1 : -1) * 70 * S / 3 }
        tailX = min(max(tailX, yMin - 10), yMax + 10)
        let p = CGMutablePath()
        let start = CGPoint(x: yx + (tailX < yx ? -3 : 3) * S, y: yy - ground + 3 * S)
        let end = CGPoint(x: tailX, y: S * 0.5)
        p.move(to: start)
        p.addQuadCurve(to: end, control: CGPoint(x: (start.x + end.x) / 2, y: S * 0.3))
        thread.path = p
    }
    var yarnRect: CGRect { CGRect(x: yx - yarnR - 4, y: yy - 4, width: 2 * yarnR + 8, height: 2 * yarnR + 8) }

    // MARK: retour au sol depuis l'arbre
    func jumpDown() {
        perchY = nil
        vy = 6; vx = 0
        x += left ? -10 * S : 10 * S
        x = min(max(x, minX), maxX)
        begin(.fall); wasDropped = false
    }

    func greet() {
        say("\(Lines.hello) On est \(Cal.dateText) ✨")
        for (h, i) in Cal.active { say("\(h.emoji) Calendrier \(h.name) : case \(i + 1)/\(h.accs.count) !") }
        if Store.saintMode {
            let (i, feast) = Cal.saint
            let s = SAINTS[i]
            say(feast ? "Aujourd'hui, c'est \(s.feast ?? "la fête de \(s.who)") ! 🙏" : "Aujourd'hui, je me déguise en \(s.who) ! 😇")
        }
        let m = Cal.month, d = Cal.day
        if m == 12 && d < 24 { say("Plus que \(25 - d) dodo\(25 - d > 1 ? "s" : "") avant Noël ! 🎄") }
        if m == 12 && d == 31 { say("Dernier jour de l'année ! 🥳") }
        if m == 1 && d == 1 { say("BONNE ANNÉE !! 🥳") }
    }
    func landed() {
        if !entered {
            entered = true
            say("Coin coin ! C'est moi, Bulbul 🐥💕")
            greet()
            begin(.idle); actT = 60
        } else if wasDropped {
            wasDropped = false
            say(pick(Lines.drop))
            begin(.idle)
        } else { begin(.idle) }
    }

    // MARK: souris
    func mouseLocal() -> CGPoint? {
        guard let w = window else { return nil }
        let m = NSEvent.mouseLocation
        return CGPoint(x: m.x - w.frame.minX, y: m.y - w.frame.minY)
    }
    var catRect: CGRect {
        let bottom = max(perchY == nil ? ground : 0, y + peekDy)
        return CGRect(x: x - 11 * S, y: bottom, width: 22 * S, height: max(4 * S, y + peekDy + 27 * S - bottom))
    }
    func updateHover() {
        guard let w = window, let m = mouseLocal() else { return }
        mouseV = CGPoint(x: m.x - lastMouse.x, y: m.y - lastMouse.y); lastMouse = m
        var hit = catRect.contains(m) || grabbing != 0
        if let g = gift, !g.opened, g.layer.frame.insetBy(dx: -6, dy: -6).contains(m) { hit = true }
        if yarnOn && yarnRect.contains(m) { hit = true }
        if peekDy <= -20 * S && catRect.contains(m) && !(yarnOn && yarnRect.contains(m)) { hit = false }
        if w.ignoresMouseEvents == hit { w.ignoresMouseEvents = !hit }
    }
    override func mouseDown(with e: NSEvent) {
        let p = convert(e.locationInWindow, from: nil)
        if let g = gift, !g.opened, g.layer.frame.insetBy(dx: -6, dy: -6).contains(p) { openGift(); return }
        downAt = p
        if yarnOn && yarnRect.contains(p) && !catRect.contains(p) { grabbing = 2; dragOff = CGPoint(x: yx - p.x, y: yy - p.y); return }
        grabbing = 1
        dragOff = CGPoint(x: x - p.x, y: y + peekDy - p.y)
    }
    override func mouseDragged(with e: NSEvent) {
        guard let d = downAt, act != .transform else { return }
        let p = convert(e.locationInWindow, from: nil)
        if grabbing == 2 {
            yx = p.x + dragOff.x; yy = max(p.y + dragOff.y, ground); yvx = 0; yvy = 0
            return
        }
        if act != .dragged && hypot(p.x - d.x, p.y - d.y) > 4 {
            sleepForever = false
            sayNow(act == .sleep ? pick(Lines.wake) : pick(Lines.drag))
            act = .dragged; peekDy = 0; perchY = nil
        }
        if act == .dragged {
            let nx = p.x + dragOff.x
            if abs(nx - x) > 1 { left = nx < x }
            x = min(max(nx, 20), bounds.width - 20); y = max(p.y + dragOff.y, ground); vy = 0
        }
    }
    override func mouseUp(with e: NSEvent) {
        defer { downAt = nil; grabbing = 0 }
        if grabbing == 2 {
            let p = convert(e.locationInWindow, from: nil)
            if let d = downAt, hypot(p.x - d.x, p.y - d.y) < 4 {
                yvx = (yx < x ? -1 : 1) * .random(in: 3...7); yvy = .random(in: 4...8)
            } else {
                yvx = min(max(mouseV.x * 0.9, -18), 18); yvy = min(max(mouseV.y * 0.9, -10), 16)
            }
            if [.idle, .walk, .loaf, .look, .groom, .wink].contains(act) && perchY == nil && !sleepForever { begin(.chase); say(pick(Lines.yarn)) }
            return
        }
        if act == .dragged {
            act = .fall; wasDropped = true; vy = 0
            if y <= ground + 1 && x >= minX && x <= maxX { landed() }
            return
        }
        guard downAt != nil, act != .transform else { return }
        if act == .sleep { sleepForever = false; sayNow(pick(Lines.wake)); begin(.idle); return }
        if act == .peek { sayNow("Trouvé ! 🐥"); begin(.happy); return }
        if perchY != nil { sayNow(pick(Lines.click)); hearts(2); return }
        if e.clickCount >= 2 { begin(.bless); return }
        sayNow(pick(Lines.click))
        begin(.happy)
    }
    override func rightMouseDown(with e: NSEvent) {
        if let m = menuProvider?() { NSMenu.popUpContextMenu(m, with: e, for: self) }
    }

    func setScale(_ s: CGFloat) {
        S = s; UserDefaults.standard.set(Double(s), forKey: "catScale")
        gift?.layer.bounds = CGRect(x: 0, y: 0, width: 14 * S, height: 14 * S)
        roomKey = ""
        perchY = nil
        refreshEnv()
    }
    func comeHere() {
        guard let m = mouseLocal() else { return }
        if act == .sleep { say(pick(Lines.wake)) }
        sleepForever = false
        perchY = nil
        targetX = min(max(m.x, minX), maxX)
        act = .run; actT = 30 * 15
        say("J'arrive !! 🐾")
    }
    func throwYarn() {
        guard yarnOn else { return }
        sleepForever = false
        yx = min(max(x + (left ? -60 : 60) * S / 3, yMin), yMax); yy = ground + 60
        yvx = (left ? -1 : 1) * .random(in: 4...9); yvy = 6
        if perchY == nil { begin(.chase) }
    }
}

extension Notification.Name {
    static let bulbulUnlocked = Notification.Name("bulbulUnlocked")
    static let bulbulLook = Notification.Name("bulbulLook")
}

extension PetView {
    /// Dodo jusqu'à ce qu'on le réveille (clic, menu ou en le prenant).
    func sleepUntilWoken() {
        sayNow(pick(["Bonne nuit... 💤", "Je fais un gros dodo, réveille-moi quand tu veux 😴"]))
        if onDock && perchY == nil && !Store.calm && !fullscreen { begin(.toBed); sleepForever = true }
        else { sleepForever = true; begin(.sleep) }
    }
    func wakeUp() { sleepForever = false; sayNow(pick(Lines.wake)); begin(.idle) }
}
