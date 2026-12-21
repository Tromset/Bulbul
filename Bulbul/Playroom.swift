// Playroom.swift — la mare qui épouse la forme du Dock (eau, cabane sur pilotis, nid, nénuphars, roseaux)
import Foundation

struct Playroom {
    var back: Grid          // derrière le canard
    var front: Grid         // devant le canard (bord du nid)
    let margin: Int         // cellules de décor de chaque côté du Dock
    let groundRow: Int      // ligne (depuis le haut) de la surface de l'eau
    let flatFrom: Int, flatTo: Int   // partie plate de la mare (colonnes)
    let treeX: Int, treeTopRow: Int, treeMidRow: Int, treeMidX: Int   // cabane (on grimpe dessus)
    let bedX: Int           // centre du nid
    let bandFrom: Int, bandTo: Int   // limites extérieures de la mare
}

private let WATDK: UInt32 = 0x3F7FC4FF, WAT1: UInt32 = 0x5AA9E3FF, WAT2: UInt32 = 0x6CB9EBFF
private let WATLT: UInt32 = 0x9AD8F2FF, FOAM: UInt32 = 0xE4F7FFFF, FOAM2: UInt32 = 0xC4ECFAFF
private let WOOD: UInt32 = 0xC9915EFF, WOODDK: UInt32 = 0xA87346FF, PLANK: UInt32 = 0xE0B27AFF
private let ROOF: UInt32 = 0xD9655BFF, ROOFDK: UInt32 = 0xB54A42FF, MOSS: UInt32 = 0x8CCB6AFF, MOSSDK: UInt32 = 0x6AAE4DFF
private let NESTC: UInt32 = 0xE6C77EFF, NESTDK: UInt32 = 0xC9A257FF, DOWN: UInt32 = 0xFBF0D2FF
private let REED: UInt32 = 0x5FA84AFF, REEDDK: UInt32 = 0x3F8236FF, CATTAIL: UInt32 = 0x8B5A3CFF, CATTAILDK: UInt32 = 0x6B4230FF

/// dw, dh : taille de la pilule du Dock en cellules ; r : rayon des coins.
func makePlayroom(dw: Int, dh: Int, r: Int, deco: [String]?, saint: Bool) -> Playroom {
    let m = 26, top = 40, band = 5
    let W = dw + 2 * m, H = dh + top
    var g = Grid(W, H)
    var f = Grid(W, H)
    let cx = Double(m) + Double(dw) / 2, cy = Double(H) - Double(dh) / 2
    let rr = Double(min(r, dh / 2))
    func sd(_ x: Int, _ y: Int) -> Double {
        let qx = abs(Double(x) + 0.5 - cx) - (Double(dw) / 2 - rr), qy = abs(Double(y) + 0.5 - cy) - (Double(dh) / 2 - rr)
        return hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - rr
    }
    // l'eau : sombre contre le Dock, claire en surface, crête de vagues et petits reflets
    let cut = H - Int(Double(dh) * 0.42)
    var bandFrom = W, bandTo = 0
    for y in 0..<cut { for x in 0..<W {
        let d = sd(x, y)
        guard d >= -1, d < Double(band) else { continue }
        bandFrom = min(bandFrom, x); bandTo = max(bandTo, x)
        let k = Int(d + 1)
        var col: UInt32
        switch k {
        case 0: col = WATDK
        case 1, 2: col = ((x + 2 * y) / 5) % 3 == 0 ? WAT2 : WAT1
        case 3: col = ((x + y) / 4) % 4 == 0 ? FOAM2 : WATLT
        default: col = x % 2 == 0 ? FOAM : FOAM2
        }
        if k >= 5 && (x / 2) % 3 == 0 { continue }       // crêtes des vaguelettes
        if (1...2).contains(k) && (x * 7 + y * 13) % 41 == 0 { col = FOAM }   // reflets
        g[x, y] = col
    } }
    // gouttes au bout de la mare
    for side in [0, 1] {
        let x0 = side == 0 ? bandFrom + 1 : bandTo - 3
        for (i, len) in [2, 4].enumerated() {
            let px = x0 + i * 2
            for yy in cut..<(cut + len) { g[px, yy] = WAT1 }
            g[px - 1, cut + len] = WATLT; g[px, cut + len] = WAT2; g[px + 1, cut + len] = WAT1
            g[px, cut + len + 1] = WAT1
        }
    }
    let groundRow = H - dh - band          // surface de l'eau
    func rect(_ x0: Int, _ y0: Int, _ w: Int, _ h: Int, _ c: UInt32, _ grid: inout Grid) {
        for y in y0..<(y0 + h) { for x in x0..<(x0 + w) { grid[x, y] = c } }
    }
    func surface(_ x: Int) -> Int { var y = 0; while y < H && g[x, y] == 0 { y += 1 }; return y }
    // roseaux dans les coins de la mare
    for (x0, dir) in [(bandFrom + 8, 1), (bandTo - 8, -1)] {
        for (i, h) in [11, 15, 9].enumerated() {
            let x = x0 + dir * i * 2, sy = surface(x)
            for y in (sy - h)..<sy { g[x, y] = i == 1 ? REEDDK : REED }
            if i != 2 { rect(x - (i == 1 ? 0 : 1), sy - h - 1, 2, 4, i == 1 ? CATTAILDK : CATTAIL, &g); g[x, sy - h - 2] = REEDDK }
            else { g[x + dir, sy - h + 1] = REED; g[x + 2 * dir, sy - h] = REED }   // feuille penchée
        }
    }
    // cabane à canard sur pilotis (à gauche) : même gabarit que l'ancien arbre, on grimpe sur le toit
    let treeX = m + Int(rr) + 9
    let base = groundRow
    rect(treeX - 8, base - 2, 17, 2, PLANK, &g); rect(treeX - 8, base - 1, 17, 1, WOODDK, &g)   // ponton
    let topRow = base - 30, midRow = base - 16
    for y in (topRow + 2)..<(base - 2) { for x in (treeX - 1)...(treeX + 1) { g[x, y] = x == treeX + 1 ? WOODDK : WOOD } }
    let midX = treeX + 7
    for y in (midRow + 2)..<(base - 2) { for x in (midX - 1)...midX { g[x, y] = x == midX ? WOODDK : WOOD } }
    rect(midX - 5, midRow, 11, 2, PLANK, &g); rect(midX - 5, midRow + 1, 11, 1, WOODDK, &g)
    rect(midX - 4, midRow - 1, 9, 1, MOSS, &g)
    // la maisonnette, avec sa porte ronde
    for y in (topRow + 2)..<(topRow + 11) { for x in (treeX - 6)...(treeX + 6) { g[x, y] = (y - topRow) % 3 == 1 ? WOODDK : PLANK } }
    for (dy, half) in [(4, 1), (5, 2), (6, 2), (7, 2), (8, 2), (9, 2), (10, 2)] { for x in (treeX - half)...(treeX + half) { g[x, topRow + dy] = 0x3A2A2AFF } }
    rect(treeX - 7, topRow, 15, 2, ROOF, &g); rect(treeX - 7, topRow + 1, 15, 1, ROOFDK, &g)
    rect(treeX - 6, topRow - 2, 13, 2, MOSS, &g); rect(treeX - 6, topRow - 1, 13, 1, MOSSDK, &g)
    for (dx, dy) in [(-1, 0), (1, 0), (0, -1)] { g[treeX - 5 + dx, topRow - 3 + dy] = 0xFFFFFFFF }
    g[treeX - 5, topRow - 3] = 0xF2C230FF            // pâquerette sur le toit
    // nid de paille (à droite) : fond derrière le canard, bord devant
    let bedX = m + dw - Int(rr) - 13
    for y in (base - 6)..<base { for x in (bedX - 10)...(bedX + 10) {
        let a = (Double(x) + 0.5 - Double(bedX) - 0.5) / 10.5, b = (Double(y) + 0.5 - Double(base)) / 6.5
        if a * a + b * b <= 1 { g[x, y] = y < base - 4 ? NESTDK : DOWN }
    } }
    for y in (base - 4)..<base { for x in (bedX - 10)...(bedX + 10) {
        let a = (Double(x) + 0.5 - Double(bedX) - 0.5) / 10.5
        if abs(a) <= 1 - Double(base - 1 - y) * 0.06 { f[x, y] = (x * 2 + y) % 3 == 0 ? NESTDK : NESTC }
    } }
    for x in (bedX - 9)...(bedX + 9) { f[x, base - 4] = NESTC }
    for (sx, sy) in [(bedX - 8, base - 5), (bedX - 3, base - 5), (bedX + 5, base - 5), (bedX + 9, base - 5)] { f[sx, sy] = NESTDK }   // brins
    // nénuphars sur l'eau
    let pads: [([String], Int)] = [
        (["..pPp..", ".pPYPp.", "LLLpLLL", ".lLL.L."], m + dw / 2 - 20),
        (["LLL.LL", ".lllL."], m + dw / 2 + 14),
        (["LL.LLL", ".lLll."], m + dw / 2 - 48),
    ]
    for (s, x) in pads { let sp = G(s); g.blit(sp, x, base - sp.h + 1) }
    // déco de saison
    if let d = deco { let sp = G(d); g.blit(sp, treeX + 14, base - sp.h) }
    // cierges si le mode saints est activé
    if saint {
        for x in [bandFrom + 3, bandTo - 6] {
            let c = G([".W.", "WWW", "WWW", "WWw", "WWw", "WWw", "GGG", "gGg"]); g.blit(c, x, surface(x + 1) - c.h)
        }
    }
    g.outline(); f.outline()
    return Playroom(back: g, front: f, margin: m, groundRow: groundRow, flatFrom: m + Int(rr), flatTo: m + dw - Int(rr),
                    treeX: treeX, treeTopRow: topRow - 2, treeMidRow: midRow - 1, treeMidX: midX, bedX: bedX,
                    bandFrom: bandFrom, bandTo: bandTo)
}

/// Pelote de laine : 8 images qui tournent.
func yarnFrames(_ c1: UInt32 = 0xF06C8FFF, _ c2: UInt32 = 0xF9A6BCFF) -> [Grid] {
    (0..<8).map { i in
        var g = Grid(11, 11)
        let ang = Double(i) / 8 * .pi
        for y in 0..<11 { for x in 0..<11 {
            let dx = Double(x) - 5, dy = Double(y) - 5
            guard dx * dx + dy * dy <= 20.5 else { continue }
            let u = dx * cos(ang) + dy * sin(ang)
            let v = -dx * sin(ang) + dy * cos(ang)
            var col = Int((u + 10) * 0.75) % 2 == 0 ? c1 : c2
            if abs(v) < 0.8 && Int(u + 10) % 3 == 0 { col = c2 }
            if dx < -1 && dy < -1 && dx * dx + dy * dy < 9 && (x + y) % 3 == 0 { col = 0xFFD9E3FF }
            g[x, y] = col
        } }
        g.outline()
        return g
    }
}
