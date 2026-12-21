// Preview.swift — planches d'aperçu (outils en ligne de commande)
import AppKit

func writePNG(_ img: CGImage, _ path: String) {
    try? NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
}
func scaled(_ g: Grid, _ k: Int) -> CGImage {
    var big = Grid(g.w * k, g.h * k)
    for y in 0..<big.h { for x in 0..<big.w { big[x, y] = g[x / k, y / k] } }
    return big.image()
}
/// Relit une image de caneton en grille (pour la planche --room).
func gridFrom(_ img: CGImage) -> Grid {
    var g = Grid(img.width, img.height)
    let rep = NSBitmapImageRep(cgImage: img)
    for y in 0..<img.height { for x in 0..<img.width {
        guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB), c.alphaComponent > 0.5 else { continue }
        g[x, y] = (UInt32(c.redComponent * 255) << 24) | (UInt32(c.greenComponent * 255) << 16) | (UInt32(c.blueComponent * 255) << 8) | 0xFF
    } }
    return g
}
func checker(_ g: inout Grid) {
    for y in 0..<g.h { for x in 0..<g.w where g[x, y] == 0 { g[x, y] = ((x / 4 + y / 4) % 2 == 0) ? 0xF4E6EEFF : 0xEADAE4FF } }
}
func sheet(_ poses: [Pose], cols: Int, _ k: Int, _ path: String) {
    let rows = (poses.count + cols - 1) / cols
    var s = Grid(32 * cols, 32 * rows)
    for (i, p) in poses.enumerated() { s.blit(drawCat(p), (i % cols) * 32, (i / cols) * 32) }
    checker(&s); writePNG(scaled(s, k), path)
}
/// Gère --icon / --poses / --accs / --coats / --saints ; renvoie true si un outil a tourné.
func runTool(_ args: [String]) -> Bool {
    guard args.count >= 3 else { return false }
    let out = args[2]
    switch args[1] {
    case "--icon":
        var p = Pose(); p.eyes = .wink; p.blush = true
        var g = Grid(36, 36); g.blit(drawCat(p), 2, 2)
        writePNG(scaled(g, 28), out)
    case "--poses":
        let poses: [Pose] = [Pose(), Pose(eyes: .wink, blush: true), Pose(eyes: .happy, paws: 1), Pose(paws: 2, tail: 1),
                             Pose(eyes: .closed, body: .loaf, paws: 3), Pose(eyes: .happy, paws: 7), Pose(eyes: .stare, body: .stand, paws: 10, front: true),
                             Pose(eyes: .wink, paws: 5), Pose(eyes: .closed, body: .squash, paws: 9, mouthOpen: true), Pose(eyes: .closed, paws: 8),
                             Pose(eyes: .wide, body: .tall, paws: 4, mouthOpen: true), Pose(eyes: .happy, itemUp: true)]
        sheet(poses, cols: 12, 4, out)
    case "--accs":
        let from = args.count > 3 ? Int(args[3])! : 0, n = args.count > 4 ? Int(args[4])! : ACCS.count
        sheet((from..<min(ACCS.count, from + n)).map { var p = Pose(); p.acc = [$0]; return p }, cols: args.count > 4 ? 10 : 16, args.count > 4 ? 5 : 3, out)
    case "--coats":
        var s = Grid(32 * COATS.count, 32)
        for i in COATS.indices { COAT = COATS[i]; EYEC = EYECOLS[i % EYECOLS.count]; s.blit(drawCat(Pose(eyes: i % 2 == 0 ? .open : .happy)), i * 32, 0) }
        checker(&s); writePNG(scaled(s, 4), out)
    case "--saints":
        sheet((-1..<SAINTS.count).map { i in var p = Pose(); p.costume = i; return p }, cols: 12, 3, out)
    case "--room":
        let pr = makePlayroom(dw: 440, dh: 26, r: 9, deco: TREE, saint: false)
        var g = pr.back
        // le Dock (gris) pour voir l'ajustement
        for y in (g.h - 26)..<g.h { for x in pr.margin..<(pr.margin + 440) where g[x, y] == 0 {
            let qx = abs(Double(x) + 0.5 - Double(pr.margin) - 220) - 211, qy = abs(Double(y) + 0.5 - Double(g.h) + 13) - 4
            if hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - 9 < 0 { g[x, y] = 0x7A7F8CFF } } }
        var cat = drawCat(Pose(eyes: .closed, body: .loaf, paws: 3)); _ = cat
        g.blit(cat, pr.bedX - 16, pr.groundRow - 32 + 1)
        g.blit(pr.front, 0, 0)
        cat = drawCat(Pose()); g.blit(cat, pr.treeX - 16, pr.treeTopRow - 31)
        g.blit(drawCat(Pose(eyes: .happy, paws: 7)), pr.margin + 200, pr.groundRow - 31)
        g.blit(yarnFrames()[0], pr.margin + 230, pr.groundRow - 11)
        // canetons (mêmes images que dans la mare)
        for (i, name) in ["swim00", "peep0<", "dive1", "flap0", "sleep0"].enumerated() {
            if let img = DUCK_IMGS[name] { g.blit(gridFrom(img), pr.margin + 60 + i * 30, pr.groundRow - 10) }
        }
        checker(&g); writePNG(scaled(g, 3), out)
    default: return false
    }
    return true
}
