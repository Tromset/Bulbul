// Cat.swift — dessin de Bulbul (chat calico) avec accessoires ou costume de saint
import Foundation

enum Eyes { case open, blink, happy, closed, wink, wide, stare }
enum Body { case normal, tall, squash, loaf, stand }

struct Pose: Hashable {
    var eyes: Eyes = .open
    var body: Body = .normal
    var paws = 0          // 0 debout, 1/2 marche, 3 rentrées, 4 pendouillent, 5 cachette, 6 prière, 7 patte levée, 8 toilette, 9 étirement, 10 regard
    var tail = 0
    var blush = false
    var mouthOpen = false
    var front = false
    var left = false
    var itemUp = false
    var showItem = true
    var costume = -2      // -2 aucun, -1 pape, >= 0 saint
    var acc: [Int] = []   // indices dans ACCS
}

/// Repères du visage et du corps, passés aux accessoires.
struct A {
    let t: Int, hc: Int, ey: Int, lx: Int, rxe: Int, mc: Int, hb: Int, chestX: Int, hd: Int
    let held: Bool, itemUp: Bool
    let inBody: (Int, Int) -> Bool
    let inHead: (Int, Int) -> Bool
    let bv: (Int, Int) -> Double
}

// MARK: - Pelages & yeux

struct Coat { let name: String; let fur, furSh, patch, patchSh: UInt32; let pattern: Int }  // 0 calico, 1 uni, 2 tigré, 3 siamois, 4 smoking
let COATS: [Coat] = [
    Coat(name: "Calico (Bulbul)", fur: 0xFFFFFFFF, furSh: 0xE8EAF3FF, patch: 0xF7A33CFF, patchSh: 0xE0862CFF, pattern: 0),
    Coat(name: "Roux", fur: 0xFBB45AFF, furSh: 0xE89740FF, patch: 0xE0862CFF, patchSh: 0xC86F20FF, pattern: 2),
    Coat(name: "Gris tigré", fur: 0xB9BCC8FF, furSh: 0x9EA2B2FF, patch: 0x7D8192FF, patchSh: 0x6A6E80FF, pattern: 2),
    Coat(name: "Siamois", fur: 0xFBF1DFFF, furSh: 0xE9DCC4FF, patch: 0x6E5244FF, patchSh: 0x5A4136FF, pattern: 3),
    Coat(name: "Smoking", fur: 0x4A4452FF, furSh: 0x3C3744FF, patch: 0xFFFFFFFF, patchSh: 0xE8EAF3FF, pattern: 4),
    Coat(name: "Tout blanc", fur: 0xFFFFFFFF, furSh: 0xE8EAF3FF, patch: 0xFFFFFFFF, patchSh: 0xE8EAF3FF, pattern: 1),
    Coat(name: "Crème", fur: 0xFFE9C4FF, furSh: 0xF2D5A6FF, patch: 0xF7C27AFF, patchSh: 0xE8AE62FF, pattern: 0),
    Coat(name: "Noir de jais", fur: 0x3F3A48FF, furSh: 0x332F3BFF, patch: 0x3F3A48FF, patchSh: 0x332F3BFF, pattern: 1),
]
let EYECOLS: [(String, UInt32, UInt32)] = [("Chocolat", 0x6B342CFF, 0xA0564AFF), ("Bleu ciel", 0x2F5FA8FF, 0x6FA0E0FF),
    ("Vert", 0x2F7A3AFF, 0x6CBF6AFF), ("Ambre", 0xB0701AFF, 0xE8A93AFF), ("Violet", 0x5B3A9AFF, 0x9C7BDDFF)]
nonisolated(unsafe) var COAT = COATS[0]
nonisolated(unsafe) var EYEC = EYECOLS[0]
/// hauteur de la main qui tient un objet (posée par holdItem pendant drawCat)
nonisolated(unsafe) var HELD_Y: Int? = nil

func drawCat(_ p: Pose) -> Grid {
    let FUR = COAT.fur, FURSH = COAT.furSh, ORA = COAT.patch, ORASH = COAT.patchSh, pat = COAT.pattern
    let EYE = EYEC.1, EYE2 = EYEC.2
    let PAWC = pat == 4 ? 0xFFFFFFFF : (pat == 3 ? ORA : FUR)
    let PAWLN = shade(PAWC, 0.8)
    let s: Saint? = p.costume >= 0 ? SAINTS[p.costume % SAINTS.count] : (p.costume == -1 ? POPE : nil)
    let accs = s == nil ? p.acc.map { ACCS[$0] } : []
    var g = Grid(32, 32)
    HELD_Y = nil
    let k = p.front ? 0 : 1
    var hcy = 15.5, hrx = 9.2, hry = 6.9
    // debout comme un petit personnage : torse étroit sous la tête, bras, jambes et pieds
    let upright = p.body == .normal || p.body == .tall || p.body == .stand
    var bcy = 25.2, brx = 6.8, bry = 4.4
    switch p.body {
    case .normal: hcy = 14.5; bcy = 23.6; brx = 4.3; bry = 3.8
    case .tall: hcy = 13.5; bcy = 23.6; brx = 4.3; bry = 3.8
    case .squash: hcy = 16.5; hrx = 9.6; hry = 6.5; bcy = 26.0; brx = 7.8; bry = 3.6
    case .loaf: hcy = 17.5; bcy = 26.6; brx = 8.4; bry = 3.5
    case .stand: hcy = 13.5; bcy = 23.6; brx = 4.3; bry = 3.8
    }
    let hd = Int((hcy - 15.5).rounded())
    let cx = 15.5
    let inHead: (Int, Int) -> Bool = { x, y in let a = (Double(x) + 0.5 - cx) / hrx, b = (Double(y) + 0.5 - hcy) / hry; return a * a + b * b <= 1 }
    let inBody: (Int, Int) -> Bool = { x, y in let a = (Double(x) + 0.5 - cx) / brx, b = (Double(y) + 0.5 - bcy) / bry; return a * a + b * b <= 1 }
    let bv: (Int, Int) -> Double = { _, y in (Double(y) + 0.5 - bcy) / bry }
    func row(_ r: Int, _ a: Int, _ b: Int, _ col: UInt32) { if a <= b { for x in a...b { g[x, r] = col } } }

    var hb = 0
    for y in 0..<32 { for x in 0..<32 where inHead(x, y) { hb = max(hb, y) } }
    var top = 0; while top < 32 && !inHead(15, top) { top += 1 }
    let lx = 11 + k, rxe = lx + 7, ey = 14 + hd, mc = lx + 5, chestX = 15 + k
    let heldPose = [0, 1, 2, 4].contains(p.paws) && p.showItem
    let a = A(t: top, hc: 16, ey: ey, lx: lx, rxe: rxe, mc: mc, hb: hb, chestX: chestX, hd: hd, held: heldPose, itemUp: p.itemUp,
              inBody: inBody, inHead: inHead, bv: bv)
    func layer(_ n: Int) {
        for acc in accs.sorted(by: { $0.slot.rawValue < $1.slot.rawValue }) where acc.layer == n {
            var ag = Grid(32, 32)
            acc.draw(&ag, a)
            if n > 0 && acc.slot != .face {
                // petit contour sombre là où l'accessoire touche le chat
                var o = g
                for y in 0..<32 { for x in 0..<32 where ag[x, y] == 0 && g[x, y] != 0 {
                    if ag[x - 1, y] != 0 || ag[x + 1, y] != 0 || ag[x, y - 1] != 0 || ag[x, y + 1] != 0 { o[x, y] = OUT }
                } }
                g = o
            }
            g.blit(ag, 0, 0)
        }
    }

    // 0. derrière le corps
    layer(0)
    if let s = s, s.wings {
        let rows = [(15, 6, 8), (16, 4, 8), (17, 3, 8), (18, 2, 8), (19, 2, 8), (20, 3, 8), (21, 3, 8), (22, 4, 8), (23, 5, 8)]
        for (r, a0, b0) in rows { let col: UInt32 = r % 2 == 0 ? 0xEAF2FFFF : 0xCFDDF3FF; row(r + hd, a0, b0, col); row(r + hd, 31 - b0, 31 - a0, col) }
    }
    // queue
    // debout : la queue part du bas du dos et remonte en S à côté du bras
    let tails: [[(Int, Int)]] = upright ? [
        [(10, 28), (9, 28), (8, 28), (7, 28), (6, 28), (5, 27), (5, 26), (4, 25), (4, 24), (5, 23)],
        [(10, 28), (9, 28), (8, 28), (7, 28), (6, 28), (5, 28), (4, 27), (3, 26), (3, 25), (3, 24)],
        [(10, 28), (9, 28), (8, 28), (7, 28), (6, 28), (5, 27), (5, 26), (5, 25), (4, 24), (4, 23)],
    ] : [
        [(8, 26), (7, 25), (6, 24), (6, 23), (6, 22), (7, 21)],
        [(8, 26), (7, 26), (6, 25), (5, 24), (5, 23), (5, 22)],
        [(8, 26), (7, 25), (7, 24), (7, 23), (8, 22), (8, 21)],
    ]
    if p.paws != 5 {
        let tl = tails[p.tail % 3]
        for (i, (x, y)) in tl.enumerated() {
            let tip = i >= tl.count - 2
            g[x, y] = pat == 2 ? (i % 2 == 1 ? ORA : FUR) : (tip && pat != 1 && pat != 4 ? ORA : FUR)
        }
    }
    // corps
    for y in 0..<32 { for x in 0..<32 where inBody(x, y) {
        let b = (Double(y) + 0.5 - bcy) / bry, a0 = (Double(x) + 0.5 - cx) / brx
        g[x, y] = (b > 0.6 || a0 > 0.85) ? FURSH : FUR
        if pat == 4 && abs(Double(x) + 0.5 - cx) < 3 && b < 0.3 { g[x, y] = 0xFFFFFFFF }
        if pat == 2 && (x == (upright ? 13 : 12) || x == (upright ? 18 : 19)) && b > -0.6 && b < 0.4 { g[x, y] = ORA }
        if upright && pat != 4 && pat != 3 && abs(Double(x) + 0.5 - cx) < 2 && b > -0.4 && b < 0.6 { g[x, y] = shade(FUR, 0.97) }
    } }
    if let s = s { drawGarb(&g, s, a) }
    layer(1)

    // tête
    for y in 0..<32 { for x in 0..<32 where inHead(x, y) {
        let a0 = (Double(x) + 0.5 - cx) / hrx, b = (Double(y) + 0.5 - hcy) / hry
        var col = (b > 0.74 || a0 > 0.88) ? FURSH : FUR
        switch pat {
        case 0: if Double(x - 6) + Double(y - 9 - hd) * 1.3 < 7.5 { col = (a0 < -0.85 || b < -0.85) ? ORASH : ORA }
        case 2: if b < -0.55 && (x == 13 || x == 16 || x == 19) { col = ORA }
                if (abs(a0) > 0.78) && (y - hd == 15 || y - hd == 17) { col = ORA }
        case 3: let mx = (Double(x) + 0.5 - Double(mc) - 0.5) / 3.3, my = (Double(y) - Double(ey) - 4.6) / 2.0
                if mx * mx + my * my <= 1 { col = ORA }
        case 4: let mx = (Double(x) + 0.5 - Double(mc) - 0.5) / 4.6, my = (Double(y) - Double(ey) - 5) / 3.2
                if mx * mx + my * my <= 1 { col = 0xFFFFFFFF }
        default: break
        }
        g[x, y] = col
    } }
    // oreilles
    let ear = [(5, 8, 9), (6, 7, 10), (7, 7, 11), (8, 7, 12), (9, 6, 13), (10, 6, 13)]
    let inner = [(7, 8, 9), (8, 8, 10), (9, 8, 11)]
    for (r, a0, b0) in ear {
        let le = (pat == 0 || pat == 3) ? ORA : FUR, re = pat == 3 ? ORA : FUR
        for x in a0...b0 where !inHead(x, r + hd) || r < 9 { g[x, r + hd] = le }
        for x in (31 - b0)...(31 - a0) where !inHead(x, r + hd) || r < 9 { g[x, r + hd] = x > 23 && pat != 3 ? FURSH : re }
    }
    for (r, a0, b0) in inner { row(r + hd, a0, b0, EARPK); row(r + hd, 31 - b0, 31 - a0, EARPK) }

    // yeux (grands et ronds)
    func eye(_ x0: Int, _ kind: Eyes) {
        switch kind {
        case .open:
            row(ey, x0 + 1, x0 + 2, EYE); row(ey + 1, x0, x0 + 3, EYE); row(ey + 2, x0, x0 + 3, EYE); row(ey + 3, x0 + 1, x0 + 2, EYE)
            g[x0 + 1, ey + 1] = WHITE; g[x0 + 2, ey] = WHITE; g[x0 + 2, ey + 2] = EYE2
        case .blink: row(ey + 2, x0, x0 + 3, EYE)
        case .happy: g[x0, ey + 2] = EYE; g[x0 + 1, ey + 1] = EYE; g[x0 + 2, ey + 1] = EYE; g[x0 + 3, ey + 2] = EYE
        case .closed: g[x0, ey + 1] = EYE; g[x0 + 1, ey + 2] = EYE; g[x0 + 2, ey + 2] = EYE; g[x0 + 3, ey + 1] = EYE
        case .wide, .stare:
            let xs = x0 - (kind == .stare ? 1 : 0), ys = ey - (kind == .stare ? 1 : 0)
            let n = kind == .stare ? 5 : 4
            for yy in 0..<n { for xx in 0..<n {
                let corner = (yy == 0 || yy == n - 1) && (xx == 0 || xx == n - 1)
                if !corner { g[xs + xx, ys + yy] = EYEDK }
            } }
            g[xs + 1, ys + 1] = WHITE; g[xs + 2, ys + 1] = WHITE; g[xs + 1, ys + 2] = WHITE
            g[xs + n - 2, ys + n - 2] = 0x8C8CA0FF
        case .wink: break
        }
    }
    switch p.eyes {
    case .wink: eye(lx, .open); eye(rxe, .happy)
    default: eye(lx, p.eyes); eye(rxe, p.eyes)
    }
    let ck = p.blush ? BLUSH : CHEEK
    row(ey + 4, lx - 1, lx, ck); row(ey + 4, rxe + 3, rxe + 4, ck)
    if p.blush { g[lx - 1, ey + 5] = CHEEK; g[rxe + 4, ey + 5] = CHEEK }
    if p.eyes == .stare {
        g[mc, ey + 4] = PINK; g[mc - 1, ey + 5] = MOUTH; g[mc + 1, ey + 5] = MOUTH
    } else if p.mouthOpen {
        row(ey + 4, mc - 1, mc + 1, MOUTH); g[mc - 1, ey + 5] = MOUTH; g[mc, ey + 5] = TONGUE; g[mc + 1, ey + 5] = MOUTH
    } else {
        g[mc - 2, ey + 4] = MOUTH; g[mc, ey + 4] = MOUTH; g[mc + 2, ey + 4] = MOUTH; g[mc - 1, ey + 5] = MOUTH; g[mc + 1, ey + 5] = MOUTH
    }

    if let s = s { drawSaintHead(&g, s, a, p.paws) }
    layer(2)

    // objet tenu
    if let s = s, s.item != .none, let rows = ITEMS[s.item], heldPose || (s.item == .lamb && p.paws != 5 && p.showItem) {
        if s.item == .lamb { let ig = G(rows); g.blit(ig, 24, 30 - ig.h + 1) } else { holdItem(&g, rows, a) }
    }
    layer(3)

    // pattes
    func paw(_ x: Int, _ y: Int, _ w: Int = 3) {
        for dx in 0..<w { g[x + dx, y] = PAWC; g[x + dx, y + 1] = PAWC }
        if w == 3 { g[x + 1, y + 1] = PAWLN }
        g[x, y + 1] = shade(PAWC, 0.92)
    }
    let LEG = pat == 3 ? ORA : FUR
    // jambe (3 px) + pied (4 px, orteil vers l'extérieur) ; bottom = dernière ligne du pied
    func leg(_ x: Int, _ bottom: Int, out: Int) {
        if bottom - 2 >= 24 {
            for y in 24...(bottom - 2) { for dx in 0..<3 where !inBody(x + dx, y) {
                g[x + dx, y] = dx == (out < 0 ? 2 : 0) ? shade(LEG, 0.9) : LEG
            } }
        }
        let fx = out < 0 ? x - 1 : x
        for dx in 0..<4 { g[fx + dx, bottom - 1] = PAWC; g[fx + dx, bottom] = PAWC }
        g[fx + (out < 0 ? 1 : 2), bottom] = PAWLN
        g[fx + (out < 0 ? 3 : 0), bottom] = shade(PAWC, 0.9)
    }
    // bras le long du corps : épaule, bras (2 px) puis main ronde ; right = côté droit de l'image
    func arm(right: Bool, hand: Int, to: Int? = nil) {
        func px(_ x: Int, _ y: Int, _ c: UInt32) { g[right ? 31 - x : x, y] = c }
        let sy = hb + 1
        for x in 9...11 { px(x, sy, LEG) }
        let end = to ?? hand - 1
        if end >= sy + 1 { for y in (sy + 1)...end { px(8, y, LEG); px(9, y, shade(LEG, 0.92)) } }
        if to == nil {
            for x in 7...9 { px(x, hand, PAWC); px(x, hand + 1, PAWC) }
            px(8, hand + 1, PAWLN); px(7, hand, shade(PAWC, 0.92))
        }
    }
    if upright {
        switch p.paws {
        case 0, 4, 6, 7, 8, 10: leg(11, 30, out: -1); leg(18, 30, out: 1)
        case 1: leg(11, 29, out: -1); leg(18, 30, out: 1)
        case 2: leg(11, 30, out: -1); leg(18, 29, out: 1)
        default: break
        }
        let h0 = hb + 5
        switch p.paws {
        case 0, 4:
            arm(right: false, hand: h0)
            if let py = HELD_Y { arm(right: true, hand: h0, to: py - 1) } else { arm(right: true, hand: h0) }
        case 1, 2:
            let sw = p.paws == 1 ? -1 : 1
            arm(right: false, hand: h0 + sw)
            if let py = HELD_Y { arm(right: true, hand: h0, to: py - 1) } else { arm(right: true, hand: h0 - sw) }
        case 7, 8: arm(right: false, hand: h0)
        default: break
        }
    }
    switch p.paws {
    case 0, 6, 7, 8, 10 where !upright: paw(11, 29); paw(18, 29)
    case 1 where !upright: paw(11, 28); paw(18, 29)
    case 2 where !upright: paw(11, 29); paw(18, 28)
    case 4 where !upright: paw(12, 29, 2); paw(18, 29, 2)
    case 5: paw(7, hb - 1); paw(22, hb - 1)
    case 9: paw(10, 29); paw(21, 29); paw(24, 29)
    default: break
    }
    switch p.paws {
    case 6:
        row(hb + 1, chestX, chestX + 1, PAWC); row(hb + 2, chestX - 1, chestX + 2, PAWC); row(hb + 3, chestX - 1, chestX + 2, PAWC)
        g[chestX, hb + 2] = PAWLN; g[chestX, hb + 3] = PAWLN
    case 7: paw(24, 12 + hd); g[23, 15 + hd] = PAWC; g[23, 16 + hd] = PAWC
        if upright { for y in (16 + hd)...(hb + 1) { g[22, y] = LEG; g[23, y] = shade(LEG, 0.92) }; g[20, hb + 1] = LEG; g[21, hb + 1] = LEG }
    case 8: paw(mc, ey + 4); g[mc, ey + 3] = PAWC
    case 10: paw(12, hb + 1, 2); paw(18, hb + 1, 2)
    default: break
    }

    g.outline()

    if let s = s, s.halo {
        var tp = 0; outer: while tp < 32 { for x in 10...21 where g[x, tp] != 0 { break outer }; tp += 1 }
        if tp >= 3 {
            row(tp - 3, 12, 19, GOLDHI); row(tp - 1, 12, 19, GOLD)
            g[11, tp - 2] = GOLD; g[10, tp - 2] = GOLD; g[20, tp - 2] = GOLD; g[21, tp - 2] = GOLD
        }
    }
    return p.left ? g.mirrored() : g
}

func holdItem(_ g: inout Grid, _ rows: [String], _ a: A, dx: Int = 0) {
    let ig = G(rows)
    let bottom = a.itemUp ? 23 : 29
    g.blit(ig, 24 + dx, bottom - ig.h + 1)
    let py = bottom - min(5, ig.h / 2)
    let pc = COAT.pattern == 4 ? 0xFFFFFFFF : (COAT.pattern == 3 ? COAT.patch : COAT.fur)
    HELD_Y = py
    g[23, py] = pc; g[24, py] = pc; g[23, py + 1] = pc; g[24, py + 1] = shade(pc, 0.9)
}

// MARK: - Costumes de saints (mode saints)

func drawGarb(_ g: inout Grid, _ s: Saint, _ a: A) {
    let hb = a.hb, chestX = a.chestX
    func row(_ r: Int, _ x0: Int, _ x1: Int, _ col: UInt32) { if x0 <= x1 { for x in x0...x1 { g[x, r] = col } } }
    func onBody(_ f: (Int, Int, Double) -> UInt32?) {
        for y in (hb + 1)..<32 { for x in 0..<32 where a.inBody(x, y) { if let c = f(x, y, a.bv(x, y)) { g[x, y] = c } } }
    }
    switch s.garb {
    case .none: break
    case .cape(let c, let cross):
        onBody { _, y, _ in y <= hb + 3 ? (y == hb + 3 ? shade(c, 0.8) : c) : nil }
        if cross { for y in (hb + 3)...(hb + 6) { g[chestX, y] = GOLD }; row(hb + 4, chestX - 1, chestX + 1, GOLD); g[chestX, hb + 2] = GOLDDK }
    case .habit(let c, let belt):
        onBody { _, y, b in y == hb + 5 ? belt : (y == hb + 1 ? shade(c, 0.85) : (b > 0.55 ? shade(c, 0.82) : c)) }
    case .dominican:
        onBody { _, y, b in y <= hb + 3 ? (y == hb + 3 ? 0x24212CFF : BLACK) : (b > 0.55 ? 0xDCD6C8FF : WHITEC) }
    case .carmelite:
        onBody { x, y, b in y <= hb + 2 ? (y == hb + 2 ? 0xE3D9C2FF : CREAM) : (abs(x - chestX) <= 1 ? 0x6E4528FF : (b > 0.55 ? shade(BROWN, 0.82) : BROWN)) }
    case .robe(let c, let m):
        onBody { x, y, b in let col = x < chestX - 2 + (y - hb - 1) ? m : c; return b > 0.55 ? shade(col, 0.82) : col }
    case .dalmatic(let c):
        onBody { x, y, b in (x == chestX - 3 || x == chestX + 3 || y == hb + 2) ? GOLD : (b > 0.55 ? shade(c, 0.82) : c) }
    case .chasuble(let c):
        onBody { x, y, b in (x == chestX || y == hb + 2) ? GOLD : (b > 0.55 ? shade(c, 0.82) : c) }
    case .cassock(let c):
        onBody { x, y, b in
            if y == hb + 1 && x == chestX { return WHITE }
            if x == chestX && y > hb + 2 && (y - hb) % 2 == 1 { return 0x8A1E2EFF }
            return b > 0.55 ? shade(c, 0.82) : c
        }
    case .armor:
        onBody { x, _, b in x < chestX - 3 ? STEELHI : (b > 0.55 ? STEELDK : STEEL) }
    case .royal(let c):
        onBody { x, y, _ in y <= hb + 2 ? c : (y == hb + 3 ? (x % 3 == 0 ? BLACK : WHITE) : nil) }
        g[chestX, hb + 1] = GOLD
    }
}

func drawSaintHead(_ g: inout Grid, _ s: Saint, _ a: A, _ paws: Int) {
    let t = a.t, hb = a.hb, chestX = a.chestX
    func row(_ r: Int, _ x0: Int, _ x1: Int, _ col: UInt32) { if x0 <= x1 { for x in x0...x1 { g[x, r] = col } } }
    switch s.head {
    case .none: break
    case .mitre(let c, let trim):
        let rows = [(t - 8, 15, 16), (t - 7, 14, 17), (t - 6, 14, 17), (t - 5, 13, 18), (t - 4, 13, 18), (t - 3, 13, 18), (t - 2, 13, 18), (t - 1, 13, 18)]
        for (r, x0, x1) in rows { row(r, x0, x1, c); g[x1, r] = shade(c, 0.86) }
        row(t, 12, 19, trim); row(t - 1, 13, 18, trim)
        for y in (t - 6)...(t - 2) { g[15, y] = trim; g[16, y] = trim }
        row(t - 5, 14, 17, trim)
        g[15, t - 8] = trim; g[16, t - 8] = trim
    case .tiara:
        row(t - 7, 15, 16, GOLD); row(t - 6, 14, 17, WHITEC); row(t - 5, 13, 18, GOLD); row(t - 4, 13, 18, WHITEC)
        row(t - 3, 12, 19, GOLD); row(t - 2, 12, 19, WHITEC); row(t - 1, 12, 19, GOLD); row(t, 12, 19, WHITEC)
        g[15, t - 8] = GOLD; g[15, t - 9] = GOLD; g[14, t - 8] = GOLD; g[16, t - 8] = GOLD
        g[14, t - 3] = RED; g[17, t - 3] = BLUE; g[15, t - 1] = RED
    case .crown:
        for x in [11, 13, 15, 16, 18, 20] { g[x, t - 3] = GOLD }
        row(t - 2, 11, 20, GOLD); row(t - 1, 11, 20, GOLDDK); row(t, 11, 20, GOLD)
        g[13, t - 1] = RED; g[15, t - 1] = BLUE; g[16, t - 1] = BLUE; g[18, t - 1] = RED; g[11, t - 2] = GOLDHI
    case .veil(let c), .hood(let c):
        let d = shade(c, 0.85)
        row(t - 2, 10, 21, c); row(t - 1, 8, 23, c); row(t, 7, 24, c); row(t + 1, 6, 25, c)
        for y in (t + 2)...(hb + 2) { g[5, y] = d; g[6, y] = c; g[7, y] = c; g[24, y] = c; g[25, y] = c; g[26, y] = d }
        if case .veil = s.head { row(t + 2, 8, 23, CREAM) }
    case .helmet:
        row(t - 2, 11, 20, STEEL); row(t - 1, 9, 22, STEEL); row(t, 8, 23, STEEL); row(t + 1, 8, 23, STEELDK)
        row(t - 2, 11, 13, STEELHI); g[9, t - 1] = STEELHI; g[10, t - 1] = STEELHI
        row(t - 5, 15, 17, RED); row(t - 4, 14, 16, RED); row(t - 3, 15, 16, RED)
    case .pilgrim:
        row(t - 4, 11, 20, BROWN); row(t - 3, 10, 21, BROWN); row(t - 2, 10, 21, BROWN); row(t - 1, 4, 27, shade(BROWN, 0.8))
        g[15, t - 3] = CREAM; g[16, t - 3] = CREAM; g[15, t - 2] = 0xD9C7A3FF; g[16, t - 2] = CREAM
    case .candles:
        row(t, 9, 22, GREEN); row(t - 1, 10, 21, 0x2E7D32FF)
        for x in [12, 18] { g[x, t] = RED }
        for x in [10, 13, 18, 21] { for y in (t - 4)...(t - 2) { g[x, y] = WHITE }; g[x, t - 5] = 0xFF9F1CFF }
    case .roses:
        for x in 8...23 { g[x, t] = [RED, 0x2E7D32FF, PINK][x % 3] }
        for x in stride(from: 9, through: 22, by: 3) { g[x, t - 1] = x % 2 == 0 ? RED : PINK }
    case .zucchetto(let c):
        row(t - 1, 12, 19, c); row(t, 11, 20, c)
    }
    if paws != 6 {
        switch s.emblem {
        case .none: break
        case .sun: g.blit(G(["G.G.G", ".YYY.", "GYYYG", ".YYY.", "G.G.G"]), chestX - 2, hb + 2)
        case .heart: g.blit(G(["R.R", "RRR", ".R."]), chestX - 1, hb + 3)
        case .redCross: g.blit(G([".R.", "RRR", ".R.", ".R."]), chestX - 1, hb + 2)
        case .star: g.blit(G([".Y.", "YYY", ".Y."]), chestX - 1, hb + 3)
        }
    }
}
