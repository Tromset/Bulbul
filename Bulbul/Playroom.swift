// Playroom.swift — la salle de jeu qui épouse la forme du Dock (tapis tricoté, arbre à chat, panier, jouets)
import Foundation

struct Playroom {
    var back: Grid          // derrière le chat
    var front: Grid         // devant le chat (bord du panier)
    let margin: Int         // cellules de décor de chaque côté du Dock
    let groundRow: Int      // ligne (depuis le haut) du dessus du tapis
    let flatFrom: Int, flatTo: Int   // partie plate du tapis (colonnes)
    let treeX: Int, treeTopRow: Int, treeMidRow: Int, treeMidX: Int
    let bedX: Int           // centre du panier
    let bandFrom: Int, bandTo: Int   // limites extérieures du tapis
}

private let PINK1: UInt32 = 0xF7B6C8FF, PINK2: UInt32 = 0xF29BB4FF, PINKDK: UInt32 = 0xD97C98FF
private let MINT: UInt32 = 0xB9E6D3FF, MINTDK: UInt32 = 0x93D0B9FF, CREAMR: UInt32 = 0xFFF3DEFF, CREAMDK: UInt32 = 0xF1DFC2FF
private let WOOD: UInt32 = 0xC9915EFF, WOODDK: UInt32 = 0xA87346FF, SISAL: UInt32 = 0xE8D3A6FF, SISALDK: UInt32 = 0xCDB37FFF
private let WICK: UInt32 = 0xD9A35FFF, WICKDK: UInt32 = 0xB98242FF, LAV: UInt32 = 0xCDB8F0FF, LAVDK: UInt32 = 0xB49DE0FF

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
    let cut = H - Int(Double(dh) * 0.42)
    var bandFrom = W, bandTo = 0
    for y in 0..<cut { for x in 0..<W {
        let d = sd(x, y)
        guard d >= -1, d < Double(band) else { continue }
        bandFrom = min(bandFrom, x); bandTo = max(bandTo, x)
        let k = Int(d + 1)
        var col: UInt32
        switch k {
        case 0: col = PINKDK
        case 1, 2: col = (x + y) % 2 == 0 ? PINK1 : PINK2
        case 3: col = (x / 2 + y) % 2 == 0 ? MINT : MINTDK
        default: col = x % 2 == 0 ? CREAMR : CREAMDK
        }
        if k >= 5 && (x % 3 == 0) { continue }   // bord festonné
        g[x, y] = col
    } }
    // pompons au bout du tapis
    for side in [0, 1] {
        let x0 = side == 0 ? bandFrom : bandTo - 4
        for (i, col) in [PINK2, MINT, CREAMR].enumerated() {
            let px = x0 + i * 2
            for yy in cut..<(cut + 3 + i % 2) { g[px, yy] = WICKDK }
            g[px - 1, cut + 3 + i % 2] = col; g[px, cut + 3 + i % 2] = col; g[px + 1, cut + 3 + i % 2] = col
            g[px - 1, cut + 4 + i % 2] = col; g[px, cut + 4 + i % 2] = col; g[px + 1, cut + 4 + i % 2] = col
        }
    }
    let groundRow = H - dh - band          // dessus du tapis
    func rect(_ x0: Int, _ y0: Int, _ w: Int, _ h: Int, _ c: UInt32, _ grid: inout Grid) {
        for y in y0..<(y0 + h) { for x in x0..<(x0 + w) { grid[x, y] = c } }
    }
    // arbre à chat (à gauche, sur le tapis)
    let treeX = m + Int(rr) + 9
    let base = groundRow
    rect(treeX - 8, base - 2, 17, 2, WOOD, &g); rect(treeX - 8, base - 1, 17, 1, WOODDK, &g)
    let topRow = base - 30, midRow = base - 16
    for y in (topRow + 2)..<(base - 2) { for x in (treeX - 1)...(treeX + 1) { g[x, y] = (y % 2 == 0) ? SISAL : SISALDK } }
    let midX = treeX + 7
    for y in (midRow + 2)..<(base - 2) { for x in (midX - 1)...midX { g[x, y] = (y % 2 == 0) ? SISAL : SISALDK } }
    rect(midX - 5, midRow, 11, 2, WOOD, &g); rect(midX - 5, midRow + 1, 11, 1, WOODDK, &g)
    rect(midX - 4, midRow - 1, 9, 1, LAV, &g)
    rect(treeX - 7, topRow, 15, 2, WOOD, &g); rect(treeX - 7, topRow + 1, 15, 1, WOODDK, &g)
    rect(treeX - 6, topRow - 2, 13, 2, LAV, &g); rect(treeX - 6, topRow - 1, 13, 1, LAVDK, &g)
    // pompon qui pend
    for y in (topRow + 2)...(topRow + 7) { g[treeX - 6, y] = 0x8A8A99FF }
    rect(treeX - 7, topRow + 8, 3, 3, PINK2, &g); g[treeX - 7, topRow + 8] = PINK1
    // panier (à droite) : fond derrière le chat, bord devant
    let bedX = m + dw - Int(rr) - 13
    for y in (base - 6)..<base { for x in (bedX - 10)...(bedX + 10) {
        let a = (Double(x) + 0.5 - Double(bedX) - 0.5) / 10.5, b = (Double(y) + 0.5 - Double(base)) / 6.5
        if a * a + b * b <= 1 { g[x, y] = y < base - 4 ? WICKDK : PINK1 }
    } }
    for y in (base - 4)..<base { for x in (bedX - 10)...(bedX + 10) {
        let a = (Double(x) + 0.5 - Double(bedX) - 0.5) / 10.5
        if abs(a) <= 1 - Double(base - 1 - y) * 0.06 { f[x, y] = (x + y) % 2 == 0 ? WICK : WICKDK }
    } }
    for x in (bedX - 9)...(bedX + 9) { f[x, base - 4] = WICK }
    // petits jouets sur le tapis
    let toys: [([String], Int)] = [
        (["....EE.", "EEEEEEp", "EEEEDE.", ".....p."], m + dw / 2 - 20),         // souris
        ([".R.", "RWR", ".R.", "GGG"], m + dw / 2 + 14),                        // balle à grelot
        (["M....", ".M...", "..VT.", "...TT", "....K"], m + dw / 2 - 2),         // plume
    ]
    for (s, x) in toys { let sp = G(s); g.blit(sp, x, base - sp.h) }
    // déco de saison
    if let d = deco { let sp = G(d); g.blit(sp, treeX + 14, base - sp.h) }
    // cierges si le mode saints est activé
    if saint {
        for x in [bandFrom + 3, bandTo - 6] {
            let c = G([".W.", "WWW", "WWW", "WWw", "WWw", "WWw", "GGG", "gGg"]); g.blit(c, x, base - c.h)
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
