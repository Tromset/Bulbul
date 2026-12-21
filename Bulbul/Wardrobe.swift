// Wardrobe.swift — tous les accessoires, rangés par fête (préparés à l'avance, c'est open source !)
import Foundation

enum Slot: Int, CaseIterable {
    case back, body, neck, face, head, held
    var label: String { ["Dos", "Corps", "Cou", "Visage", "Tête", "Patte"][rawValue] }
}
typealias Draw = (inout Grid, A) -> Void

struct Acc {
    let id: String
    let name: String
    let slot: Slot
    var layerOverride: Int? = nil
    let draw: Draw
    var layer: Int { layerOverride ?? [0, 1, 2, 2, 2, 3][slot.rawValue] }
}

// MARK: - Aides de dessin

func rc(_ rows: [String], _ m: [Character: Character]) -> [String] { rows.map { String($0.map { m[$0] ?? $0 }) } }

/// Chapeau posé sur la tête : la dernière ligne du sprite tombe sur la ligne t+1+dy.
func onHead(_ rows: [String], dx: Int = 0, dy: Int = 0) -> Draw {
    let s = G(rows); return { g, a in g.blit(s, 16 - s.w / 2 + dx, a.t + 2 + dy - s.h) }
}
func onFace(_ rows: [String], dx: Int = 0, dy: Int = 0) -> Draw {
    let s = G(rows); return { g, a in g.blit(s, a.mc - s.w / 2 + dx, a.ey + dy) }
}
func onNeck(_ rows: [String], dx: Int = 0, dy: Int = 0) -> Draw {
    let s = G(rows); return { g, a in g.blit(s, a.chestX - s.w / 2 + dx, a.hb + dy) }
}
func inPaw(_ rows: [String], dx: Int = 0) -> Draw { { g, a in if a.held { holdItem(&g, rows, a, dx: dx) } } }
func at(_ rows: [String], _ x: Int, _ y: Int) -> Draw { let s = G(rows); return { g, a in g.blit(s, x, y + a.hd) } }
func both(_ d1: @escaping Draw, _ d2: @escaping Draw) -> Draw { { g, a in d1(&g, a); d2(&g, a) } }

func scarf(_ c1: UInt32, _ c2: UInt32) -> Draw { { g, a in
    for y in a.hb...(a.hb + 1) { for x in 0..<32 where a.inBody(x, y) || a.inHead(x, y) { g[x, y] = x % 4 == 1 ? c2 : (y == a.hb + 1 ? shade(c1, 0.85) : c1) } }
    let tx = a.chestX - 4
    for y in (a.hb + 2)...(a.hb + 5) { let col = (y - a.hb) % 2 == 0 ? c1 : c2; g[tx, y] = col; g[tx + 1, y] = shade(col, 0.9) }
    g[tx, a.hb + 6] = c1; g[tx + 1, a.hb + 6] = 0; g[tx + 2, a.hb + 6] = 0
    g[tx - 1, a.hb + 6] = c1
} }
func collar(_ c: UInt32, bell: UInt32? = GOLD) -> Draw { { g, a in
    let y = a.hb + 1
    for x in 0..<32 where a.inBody(x, y) || a.inHead(x, y) { g[x, y] = c }
    if let b = bell { g[a.chestX, y + 1] = b; g[a.chestX + 1, y + 1] = b; g[a.chestX, y + 2] = shade(b, 0.75); g[a.chestX + 1, y + 2] = b }
} }
func beads(_ cols: [UInt32], pendant: [String]? = nil) -> Draw { { g, a in
    let y = a.hb + 1
    var i = 0
    for x in 0..<32 where a.inBody(x, y) || a.inHead(x, y) { g[x, y] = cols[i % cols.count]; i += 1 }
    if let p = pendant { let s = G(p); g.blit(s, a.chestX - s.w / 2 + 1, y + 1) }
} }
func garment(_ f: @escaping (Int, Int, Double, A) -> UInt32?) -> Draw { { g, a in
    for y in (a.hb + 1)..<32 { for x in 0..<32 where a.inBody(x, y) { if let c = f(x, y - a.hb, a.bv(x, y), a) { g[x, y] = c } } }
} }
func cape(_ c: UInt32, _ lining: UInt32, trim: UInt32? = nil, collar: Bool = false) -> Draw { { g, a in
    let top = a.hb - 2
    for y in top...29 {
        let half = 6 + (y - top) / 2
        for x in max(0, 16 - half)...min(31, 15 + half) { g[x, y] = (x == 16 - half || x == 15 + half) ? lining : c }
        if let tr = trim, y >= 28 { for x in max(0, 16 - half)...min(31, 15 + half) { g[x, y] = tr } }
    }
    if collar { for y in (a.hb - 6)...(a.hb - 2) { let w = (y - a.hb + 7) / 2; for d in 0...w { g[7 + d, y] = lining; g[24 - d, y] = lining } } }
} }
func wings(_ c1: UInt32, _ c2: UInt32, bat: Bool) -> Draw { { g, a in
    let rows: [(Int, Int, Int)] = bat
        ? [(14, 6, 8), (15, 3, 8), (16, 1, 8), (17, 0, 8), (18, 0, 8), (19, 1, 2), (19, 4, 5), (19, 7, 8)]
        : [(15, 6, 8), (16, 4, 8), (17, 3, 8), (18, 2, 8), (19, 2, 8), (20, 3, 8), (21, 4, 8), (22, 6, 8)]
    for (r, x0, x1) in rows { for x in x0...x1 {
        let col = bat ? ((x == 3 || x == 6) ? c2 : c1) : (r % 2 == 0 ? c1 : c2)
        g[x, r + a.hd] = col; g[31 - x, r + a.hd] = col
    } }
} }
/// Lunettes : un motif 6x6 posé sur chaque œil ; X = monture, o = verre.
let ROUND = [".XXXX.", "XooooX", "XooooX", "XooooX", "XooooX", ".XXXX."]
let HEARTS = ["XX..XX", "XXXXXX", "XXXXXX", ".XXXX.", "..XX..", "......"]
let STARS = ["..XX..", "..XX..", "XXXXXX", ".XXXX.", "XX..XX", "......"]
func specs(_ fr: UInt32, lens: UInt32? = nil, shape: [String] = ROUND, shine: Bool = true) -> Draw { { g, a in
    for x0 in [a.lx, a.rxe] {
        for (yy, row) in shape.enumerated() { for (xx, ch) in row.enumerated() {
            let px = x0 - 1 + xx, py = a.ey - 1 + yy
            if ch == "X" { g[px, py] = fr } else if ch == "o", let l = lens { g[px, py] = l }
        } }
        if lens != nil && shine { g[x0, a.ey] = WHITE }
    }
    for x in (a.lx + 5)...(a.rxe - 2) { g[x, a.ey] = fr }
    g[a.lx - 2, a.ey] = fr; g[a.rxe + 5, a.ey] = fr
} }
func mask(_ c: UInt32, trim: UInt32? = nil, feather: Bool = false) -> Draw { { g, a in
    for y in (a.ey - 1)...(a.ey + 3) { for x in (a.lx - 2)...(a.rxe + 5) {
        let eye = (x >= a.lx && x <= a.lx + 3 || x >= a.rxe && x <= a.rxe + 3) && y >= a.ey && y <= a.ey + 3
        if !eye { g[x, y] = (trim != nil && (y == a.ey - 1 || y == a.ey + 3)) ? trim! : c }
    } }
    if feather { for (i, y) in ((a.ey - 7)...(a.ey - 2)).enumerated() { g[a.rxe + 5 + i / 3, y] = i % 2 == 0 ? C("M") : C("V"); g[a.rxe + 6 + i / 3, y] = C("v") } }
} }
// Petite astuce : des sprites avec couleurs libres (chiffres 1..4)
func G2(_ rows: [String], _ cols: [Character: UInt32]) -> Grid {
    var p2 = pal; for (k, v) in cols { p2[k] = v }
    return Grid.from(rows, p2)
}
func onHeadC(_ rows: [String], _ cols: [Character: UInt32], dx: Int = 0, dy: Int = 0) -> Draw {
    let s = G2(rows, cols); return { g, a in g.blit(s, 16 - s.w / 2 + dx, a.t + 2 + dy - s.h) }
}
func inPawC(_ rows: [String], _ cols: [Character: UInt32], dx: Int = 0) -> Draw {
    let s = G2(rows, cols)
    return { g, a in
        guard a.held else { return }
        let bottom = a.itemUp ? 23 : 29
        g.blit(s, 24 + dx, bottom - s.h + 1)
        let py = bottom - min(5, s.h / 2)
        let pc = COAT.pattern == 4 ? 0xFFFFFFFF : (COAT.pattern == 3 ? COAT.patch : COAT.fur)
        g[23, py] = pc; g[24, py] = pc; g[23, py + 1] = pc; g[24, py + 1] = shade(pc, 0.9)
    }
}
func onNeckC(_ rows: [String], _ cols: [Character: UInt32], dy: Int = 0) -> Draw {
    let s = G2(rows, cols); return { g, a in g.blit(s, a.chestX - s.w / 2, a.hb + dy) }
}
