// Pond.swift — les canetons jaunes qui jouent dans la mare du Dock
import AppKit

enum DuckState { case swim, rest, chase, dive, flap, follow, sleep }

final class Duckling {
    let layer = CALayer()
    var x: CGFloat, hop: CGFloat = 0, vh: CGFloat = 0
    var left = Bool.random()
    var state: DuckState = .swim, t = Int.random(in: 20...90)
    var targetX: CGFloat = 0, buddy = 0, peep = false
    let phase = Int.random(in: 0..<30)
    init(x: CGFloat) { self.x = x; targetX = x }
}

// Caneton vu de profil, tourné vers la droite : y corps, Y reflet, G aile, O bec, D œil, t joue.
private let DUCK_SWIM = ["......yyy...", ".....yYyyy..", ".....yyyDyOO", ".....yytyyO.", "y.....yyyy..",
                         "yyy.yyyyyy..", "yyyGGyyyyyy.", ".yyyGGGyyyy.", "..yyyyyyyy.."]
private let DUCK_PEEP = ["......yyy...", ".....yYyyy.O", ".....yyyDyO.", ".....yytyy..", "y.....yyyyOO",
                         "yyy.yyyyyy..", "yyyGGyyyyyy.", ".yyyGGGyyyy.", "..yyyyyyyy.."]
private let DUCK_FLAP = ["......yyy...", ".GG..yYyyy..", "..GG.yyyDyOO", "...GGyytyyO.", "y...GGyyyy..",
                         "yyy.yyyyyy..", "yyyyyyyyyyy.", ".yyyyyyyyyy.", "..yyyyyyyy.."]
private let DUCK_SLEEP = ["............", "......yyy...", ".....yYyyy..", ".....yyygyOO", "y....yytyyO.",
                          "yyy.yyyyyy..", "yyyGGyyyyyy.", ".yyyGGGyyyy.", "..yyyyyyyy.."]
private let DUCK_DIVE = ["............", "............", "............", "............", ".y..........",
                         "yyy.........", "yyyy........", ".yyyGy......", "..yyyyyy...."]

/// Corps + contour, puis la ligne d'eau par-dessus le bas (le caneton flotte).
private func duckGrid(_ rows: [String], dy: Int, ripple: Int) -> Grid {
    var g = Grid(14, 11)
    g.blit(G(rows), 1, 1 + dy)
    g.outline()
    for x in 0..<14 where (x + ripple) % 5 != 4 { g[x, 10] = (x + ripple) % 2 == 0 ? 0x9AD8F2FF : 0xE4F7FFFF }
    if dy > 0 { for x in [0, 13] { g[x, 9] = 0 } }
    return g
}

/// Images des canetons : "nom" pour la droite, "nom<" pour la gauche.
let DUCK_IMGS: [String: CGImage] = {
    var d: [String: CGImage] = [:]
    let frames: [(String, [String], Int)] = [("swim0", DUCK_SWIM, 0), ("swim1", DUCK_SWIM, 1), ("peep", DUCK_PEEP, 0),
                                             ("flap", DUCK_FLAP, 0), ("sleep", DUCK_SLEEP, 1), ("dive", DUCK_DIVE, 0)]
    for (name, rows, dy) in frames {
        for r in 0..<2 {
            let g = duckGrid(rows, dy: dy, ripple: r * 2)
            d["\(name)\(r)"] = g.image(); d["\(name)\(r)<"] = g.mirrored().image()
        }
    }
    return d
}()

extension PetView {
    func makeDucklings(_ n: Int = 3) {
        for i in 0..<n {
            let d = Duckling(x: yMin + (yMax - yMin) * CGFloat(i + 1) / CGFloat(n + 1) + .random(in: -30...30))
            noAnim(d.layer)
            d.layer.anchorPoint = CGPoint(x: 0.5, y: 0)
            layer!.insertSublayer(d.layer, above: room)    // derrière Bulbul et le bord du nid
            ducklings.append(d)
        }
    }

    func splash(_ px: CGFloat, _ n: Int = 5) {
        for _ in 0..<n {
            spawn(nil, color: nsColor(Bool.random() ? 0x9AD8F2FF : 0xE4F7FFFF), x: px + .random(in: -4...4) * S / 3, y: ground,
                  vx: .random(in: -1.3...1.3), vy: .random(in: 1.5...3.2), g: 0.28, life: 26, size: S * 0.7)
        }
    }

    private func chooseDuck(_ d: Duckling, _ i: Int) {
        let n = ducklings.count
        d.peep = false
        if act == .sleep || (Cal.night && act == .toBed) {
            d.state = .sleep; d.t = 30 * 10
            d.targetX = (act == .toBed ? bed.x : x) + CGFloat(i - 1) * 13 * S + 4 * S
            return
        }
        if [.walk, .run, .toBed, .toGift].contains(act) && perchY == nil && Int.random(in: 0..<10) < 6 {
            d.state = .follow; d.t = .random(in: 90...200); return
        }
        let r = Int.random(in: 0..<100)
        if Store.calm || r < 35 {
            d.state = Store.calm && r % 2 == 0 ? .rest : .swim
            d.targetX = .random(in: (yMin + 8 * S)...max(yMin + 9 * S, yMax - 8 * S)); d.t = .random(in: 120...260)
        } else if r < 57 && n > 1 {
            d.state = .chase; d.buddy = (i + Int.random(in: 1..<n)) % n; d.t = .random(in: 60...150)
        } else if r < 72 {
            d.state = .dive; d.t = .random(in: 30...60); splash(d.x)
        } else if r < 84 {
            d.state = .flap; d.t = 36; d.vh = 4.5
        } else {
            d.state = .rest; d.t = .random(in: 60...160); d.peep = Bool.random()
        }
    }

    func tickDucklings() {
        let show = onDock
        for d in ducklings { d.layer.isHidden = !show }
        guard show, maxX > minX else { return }
        let lo = yMin + 5 * S, hi = max(lo + S, yMax - 5 * S)
        for (i, d) in ducklings.enumerated() {
            d.t -= 1
            if d.t <= 0 {
                if d.state == .dive { splash(d.x, 3) }
                chooseDuck(d, i)
            }
            if act == .sleep && d.state != .sleep { chooseDuck(d, i) }
            var sp: CGFloat = 0, frame = ((t + d.phase) / 14) % 2 == 0 ? "swim0" : "swim1"
            switch d.state {
            case .swim: sp = 0.6
            case .rest: frame = d.peep && ((t + d.phase) / 8) % 4 == 0 ? "peep" : frame
            case .chase:
                let b = ducklings[d.buddy]
                d.targetX = b.x; sp = 2.0
                if abs(b.x - d.x) < 7 * S {
                    // touché ! l'autre s'envole un peu et c'est son tour de courir
                    d.state = .flap; d.t = 30; d.vh = 3.5; splash(d.x, 3)
                    if b.state != .sleep { b.state = .chase; b.buddy = i; b.t = .random(in: 60...150); b.vh = 4; b.left = b.x < d.x }
                }
            case .follow:
                // à la queue leu leu derrière Bulbul
                d.targetX = x + (left ? 1 : -1) * CGFloat(16 + 13 * i) * S
                sp = abs(d.targetX - d.x) > 40 * S ? 2.4 : 1.3
            case .dive: frame = "dive"
            case .flap: frame = (t / 4) % 2 == 0 ? "flap" : "swim0"
            case .sleep: frame = "sleep"; sp = 1.0
            }
            d.targetX = min(max(d.targetX, lo), hi)
            if sp > 0 && abs(d.targetX - d.x) > sp {
                d.left = d.targetX < d.x
                d.x += d.left ? -sp : sp
            } else if d.state == .swim && sp > 0 {
                d.state = .rest; d.t = .random(in: 40...120); d.peep = Int.random(in: 0..<3) == 0
            }
            d.x = min(max(d.x, lo), hi)
            if d.vh > 0 || d.hop > 0 {
                d.vh -= 0.45; d.hop += d.vh
                if d.hop <= 0 { d.hop = 0; d.vh = 0; splash(d.x, 3) }
            }
            if d.hop > 0 && frame != "dive" { frame = "flap" }
            let ripple = ((t + d.phase * 3) / 20) % 2
            d.layer.contents = DUCK_IMGS["\(frame)\(ripple)\(d.left ? "<" : "")"]
            d.layer.bounds = CGRect(x: 0, y: 0, width: 14 * S, height: 11 * S)
            d.layer.position = CGPoint(x: d.x.rounded(), y: (ground - S + d.hop).rounded())
        }
    }
}
