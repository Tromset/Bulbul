// Duck.swift — Bulbul en petit canard. Mêmes repères que l'ancien chat (struct A),
// donc les accessoires et les costumes de saints se posent au même endroit.
import Foundation

let BEAK: UInt32 = 0xF7A23AFF, BEAKSH: UInt32 = 0xDB8320FF, BEAKLN: UInt32 = 0xA45A12FF
let MALLARD_CHEST: UInt32 = 0x8E5B3EFF, SPECULUM: UInt32 = 0x3D63D8FF

func drawCat(_ p: Pose) -> Grid {
    let FUR = COAT.fur, FURSH = COAT.furSh, PAT = COAT.patch, PATSH = COAT.patchSh, pat = COAT.pattern
    let EYE = EYEC.1, EYE2 = EYEC.2
    let WING = shade(FUR, 0.9), WINGLN = shade(FUR, 0.78)
    let PAWC = WING, PAWLN = WINGLN        // « mains » = bouts d'ailes
    let s: Saint? = p.costume >= 0 ? SAINTS[p.costume % SAINTS.count] : (p.costume == -1 ? POPE : nil)
    let accs = s == nil ? p.acc.map { ACCS[$0] } : []
    var g = Grid(32, 32)
    HELD_Y = nil
    let k = p.front ? 0 : 1
    var hcy = 13.5, hrx = 7.6, hry = 6.6
    var bcy = 24.2, brx = 7.4, bry = 4.6
    switch p.body {
    case .normal: break
    case .tall: hcy = 12.5; bcy = 23.6; brx = 6.8; bry = 5.0
    case .squash: hcy = 15.0; hrx = 7.9; hry = 6.3; bcy = 25.6; brx = 8.4; bry = 3.8
    case .loaf: hcy = 16.5; bcy = 26.4; brx = 8.6; bry = 3.7
    case .stand: hcy = 12.5; bcy = 23.4; brx = 6.6; bry = 5.0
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
        for (r, a0, b0) in rows { let col: UInt32 = r % 2 == 0 ? 0xEAF2FFFF : 0xCFDDF3FF; row(r + hd + 2, a0, b0, col); row(r + hd + 2, 31 - b0, 31 - a0, col) }
    }
    // ailes déployées (saut, étirement) : derrière le corps
    let spread = p.paws == 4 || p.paws == 9
    if spread {
        let wy = Int(bcy.rounded()) - 3
        let wing = [(0, 6, 8), (1, 4, 8), (2, 3, 8), (3, 4, 7), (4, 6, 7)]
        for (r, a0, b0) in wing {
            for x in a0...b0 { let c = r == 3 || x == a0 ? WINGLN : WING; g[x, wy + r] = c; g[31 - x, wy + r] = c }
        }
    }
    // queue (petite pointe de plumes relevée à l'arrière)
    let tails: [[(Int, Int)]] = [
        [(7, 24), (6, 23), (7, 23), (5, 22), (6, 22), (5, 21)],
        [(7, 24), (6, 24), (6, 23), (5, 23), (4, 22), (5, 22)],
        [(7, 24), (7, 23), (6, 23), (6, 22), (6, 21), (7, 21)],
    ]
    if p.paws != 5 {
        let dy = Int(bcy.rounded()) - 24
        for (x, y) in tails[p.tail % 3] { g[x, y + dy] = pat == 2 ? 0x3F3A48FF : FURSH }
        if pat == 2 { let t = tails[p.tail % 3].last!; g[t.0 + 1, t.1 + dy - 1] = 0x3F3A48FF }   // la boucle du colvert
    }
    // corps
    for y in 0..<32 { for x in 0..<32 where inBody(x, y) {
        let b = (Double(y) + 0.5 - bcy) / bry, a0 = (Double(x) + 0.5 - cx) / brx
        var col = (b > 0.6 || a0 > 0.85) ? FURSH : FUR
        switch pat {
        case 2: if b < 0.1 && a0 > -0.55 { col = b > -0.2 ? shade(MALLARD_CHEST, 0.88) : MALLARD_CHEST }   // poitrail brun
        case 3: if (x * 7 + y * 3) % 5 == 0 { col = PATSH }                                                   // mouchetures
        case 4: if abs(Double(x) + 0.5 - cx - Double(k)) < 3.5 && b > -0.7 { col = b > 0.6 ? 0xE8EAF3FF : 0xFFFFFFFF }  // ventre blanc
        default: if abs(Double(x) + 0.5 - cx - Double(k)) < 3 && b > -0.3 && b < 0.7 { col = shade(FUR, 0.97) }
        }
        g[x, y] = col
    } }
    // aile repliée sur le flanc
    let folded = !spread && ![6, 7, 9, 10].contains(p.paws)
    if folded {
        let wcx = cx - 1.5 - Double(k), wcy = bcy + 0.2, wrx = 4.4, wry = 2.6
        func inWing(_ x: Int, _ y: Int) -> Bool {
            let u = (Double(x) + 0.5 - wcx) / wrx, v = (Double(y) + 0.5 - wcy + (Double(x) + 0.5 - wcx) * 0.18) / wry
            return u * u + v * v <= 1 && inBody(x, y)
        }
        for y in 0..<32 { for x in 0..<32 where inWing(x, y) {
            let edge = !inWing(x - 1, y) || !inWing(x + 1, y) || !inWing(x, y + 1)
            var c = edge ? WINGLN : WING
            if pat == 2 && !edge && Double(y) + 0.5 > wcy + 0.3 && Double(y) + 0.5 < wcy + 1.6 { c = SPECULUM }
            g[x, y] = c
        } }
    }
    if let s = s { drawGarb(&g, s, a) }
    layer(1)

    // tête ronde
    for y in 0..<32 { for x in 0..<32 where inHead(x, y) {
        let a0 = (Double(x) + 0.5 - cx) / hrx, b = (Double(y) + 0.5 - hcy) / hry
        var col = (b > 0.74 || a0 > 0.88) ? FURSH : FUR
        switch pat {
        case 2: col = (b > 0.74 || a0 > 0.88) ? PATSH : PAT                     // tête verte du colvert
        case 3: if y == ey + 1 && (x < lx || x > rxe + 3) { col = PATSH }      // trait de l'œil de la cane
        default: break
        }
        g[x, y] = col
    } }
    if pat == 2 { for x in 0..<32 where inHead(x, hb) && x > 8 && x < 23 { g[x, hb] = 0xFFFFFFFF } }   // collier blanc
    // petite houppette sur le crâne
    let tuftC = pat == 2 ? PATSH : (pat == 4 ? FURSH : shade(FUR, 0.93))
    g[15, top - 1] = tuftC; g[16, top - 1] = tuftC; g[16, top - 2] = tuftC; g[17, top - 3] = tuftC; g[14, top - 2] = tuftC

    // yeux (grands et ronds, comme avant)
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
    let rc = inHead(rxe + 4, ey + 4) ? rxe + 3 : rxe + 2     // joue droite rentrée si la tête est trop étroite
    for x in [lx - 1, lx, rc, rc + 1] where inHead(x, ey + 4) { g[x, ey + 4] = ck }
    // bec plat et arrondi
    if p.eyes == .stare {
        row(ey + 4, mc - 1, mc + 1, BEAK); row(ey + 5, mc - 1, mc + 1, BEAKSH)
    } else if p.mouthOpen {
        row(ey + 4, mc - 1, mc + 1, BEAK); row(ey + 5, mc - 2, mc + 2, BEAK)
        row(ey + 6, mc - 1, mc + 1, BEAKLN); g[mc, ey + 6] = TONGUE
        row(ey + 7, mc - 1, mc + 1, BEAKSH)
    } else {
        row(ey + 4, mc - 1, mc + 1, BEAK); row(ey + 5, mc - 2, mc + 2, BEAK); row(ey + 6, mc - 1, mc + 1, BEAKSH)
        g[mc - 1, ey + 4] = BEAKSH; g[mc + 1, ey + 4] = BEAKSH        // narines
        g[mc - 2, ey + 5] = BEAKSH
    }

    if let s = s { drawSaintHead(&g, s, a, p.paws) }
    layer(2)

    // objet tenu
    if let s = s, s.item != .none, let rows = ITEMS[s.item], heldPose || (s.item == .lamb && p.paws != 5 && p.showItem) {
        if s.item == .lamb { let ig = G(rows); g.blit(ig, 24, 30 - ig.h + 1) } else { holdItem(&g, rows, a) }
    }
    layer(3)

    // pattes palmées orange
    func foot(_ x: Int, lift: Bool) {
        let legX = x < 16 ? x + 2 : x
        if lift { row(29, x, x + 2, BEAK); g[legX, 28] = BEAKSH; return }
        g[legX, 29] = BEAKSH
        row(30, x, x + 2, BEAK); g[x < 16 ? x : x + 2, 30] = BEAKSH
    }
    func paw(_ x: Int, _ y: Int, _ w: Int = 3) {
        for dx in 0..<w { g[x + dx, y] = PAWC; g[x + dx, y + 1] = PAWC }
        if w == 3 { g[x + 1, y + 1] = PAWLN }
        g[x, y + 1] = shade(PAWC, 0.92)
    }
    switch p.paws {
    case 0, 4, 6, 7, 8, 9, 10: foot(12, lift: false); foot(17, lift: false)
    case 1: foot(12, lift: true); foot(17, lift: false)
    case 2: foot(12, lift: false); foot(17, lift: true)
    case 5: paw(7, hb - 1); paw(22, hb - 1)
    default: break
    }
    switch p.paws {
    case 6:
        row(hb + 1, chestX, chestX + 1, PAWC); row(hb + 2, chestX - 1, chestX + 2, PAWC); row(hb + 3, chestX - 1, chestX + 2, PAWC)
        g[chestX, hb + 2] = PAWLN; g[chestX, hb + 3] = PAWLN
    case 7:   // coucou de l'aile
        let wy = hb - 2
        let w = [(0, 23, 24), (1, 22, 25), (2, 21, 25), (3, 21, 24), (4, 21, 23)]
        for (r, a0, b0) in w { for x in a0...b0 { g[x, wy + r] = x == b0 ? WINGLN : WING } }
    case 8: paw(mc - 4, ey + 5); g[mc - 3, ey + 4] = PAWC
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
