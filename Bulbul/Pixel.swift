// Pixel.swift — grille de pixels, palette et petits sprites
import AppKit

// MARK: - Couleurs (0xRRGGBBAA)

let OUT: UInt32 = 0x2B2026FF
let FUR: UInt32 = 0xFFFFFFFF, FURSH: UInt32 = 0xE8EAF3FF, PAWLN: UInt32 = 0xC3C7D6FF
let ORA: UInt32 = 0xF7A33CFF, ORASH: UInt32 = 0xE0862CFF
let EARPK: UInt32 = 0xFFB3BEFF, CHEEK: UInt32 = 0xFFA6B2FF, BLUSH: UInt32 = 0xFF7F96FF
let EYE: UInt32 = 0x6B342CFF, EYE2: UInt32 = 0xA0564AFF, EYEDK: UInt32 = 0x1E1414FF, WHITE: UInt32 = 0xFFFFFFFF
let MOUTH: UInt32 = 0x6B342CFF, TONGUE: UInt32 = 0xF07A8EFF
let CREAM: UInt32 = 0xFFF4D6FF, GOLD: UInt32 = 0xF2C230FF, GOLDDK: UInt32 = 0xC9971FFF, GOLDHI: UInt32 = 0xFFE27AFF
let RED: UInt32 = 0xC8202FFF, BLACK: UInt32 = 0x34303FFF, BROWN: UInt32 = 0x8B5A3CFF, BROWNL: UInt32 = 0xC09466FF
let BLUE: UInt32 = 0x3E6FD8FF, SKY: UInt32 = 0x9CC3F2FF, GREEN: UInt32 = 0x3C9A4AFF, PURPLE: UInt32 = 0x6E3FA3FF
let WHITEC: UInt32 = 0xF1EEE6FF, TEAL: UInt32 = 0x2E9C9AFF, PINK: UInt32 = 0xF2A7C3FF
let STEEL: UInt32 = 0xB9C2CFFF, STEELHI: UInt32 = 0xE3E8EFFF, STEELDK: UInt32 = 0x7D8899FF

func shade(_ c: UInt32, _ f: Double) -> UInt32 {
    let r = Double((c >> 24) & 0xFF) * f, g = Double((c >> 16) & 0xFF) * f, b = Double((c >> 8) & 0xFF) * f
    return (UInt32(min(255, r)) << 24) | (UInt32(min(255, g)) << 16) | (UInt32(min(255, b)) << 8) | (c & 0xFF)
}

// MARK: - Grille

struct Grid {
    let w: Int, h: Int
    var c: [UInt32]
    init(_ w: Int, _ h: Int) { self.w = w; self.h = h; c = Array(repeating: 0, count: w * h) }
    subscript(x: Int, y: Int) -> UInt32 {
        get { (x >= 0 && y >= 0 && x < w && y < h) ? c[y * w + x] : 0 }
        set { if x >= 0 && y >= 0 && x < w && y < h { c[y * w + x] = newValue } }
    }
    mutating func outline(_ col: UInt32 = OUT) {
        var o = c
        for y in 0..<h { for x in 0..<w where self[x, y] == 0 {
            if self[x - 1, y] != 0 || self[x + 1, y] != 0 || self[x, y - 1] != 0 || self[x, y + 1] != 0 { o[y * w + x] = col }
        } }
        c = o
    }
    func mirrored() -> Grid {
        var g = Grid(w, h)
        for y in 0..<h { for x in 0..<w { g[w - 1 - x, y] = self[x, y] } }
        return g
    }
    mutating func blit(_ s: Grid, _ ox: Int, _ oy: Int) {
        for y in 0..<s.h { for x in 0..<s.w where s[x, y] != 0 { self[ox + x, oy + y] = s[x, y] } }
    }
    func silhouette(_ col: UInt32) -> Grid {
        var g = self
        for i in 0..<g.c.count where g.c[i] != 0 { g.c[i] = col }
        return g
    }
    static func from(_ rows: [String], _ pal: [Character: UInt32]) -> Grid {
        var g = Grid(rows.map { $0.count }.max() ?? 0, rows.count)
        for (y, r) in rows.enumerated() { for (x, ch) in r.enumerated() { g[x, y] = pal[ch] ?? 0 } }
        return g
    }
    func image() -> CGImage {
        var b = [UInt8](repeating: 0, count: w * h * 4)
        for i in 0..<(w * h) {
            let v = c[i]; if v == 0 { continue }
            let a = Double(v & 0xFF) / 255
            b[i * 4] = UInt8(Double((v >> 24) & 0xFF) * a)
            b[i * 4 + 1] = UInt8(Double((v >> 16) & 0xFF) * a)
            b[i * 4 + 2] = UInt8(Double((v >> 8) & 0xFF) * a)
            b[i * 4 + 3] = UInt8(v & 0xFF)
        }
        let prov = CGDataProvider(data: Data(b) as CFData)!
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: prov, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }
}

// MARK: - Palette des sprites dessinés en texte

let pal: [Character: UInt32] = [
    "G": GOLD, "g": GOLDDK, "Y": GOLDHI, "W": WHITE, "w": 0xD7DCE6FF, "S": STEEL, "s": STEELDK, "B": BROWN, "b": 0x5E3A24FF,
    "R": 0xD7263DFF, "r": 0xA11A2EFF, "P": 0xFF8FB0FF, "p": 0xFFC2D3FF, "L": 0x4CAF50FF, "l": 0x2E7D32FF, "C": 0xF4E9D2FF,
    "c": 0xD9C7A3FF, "K": 0x55555FFF, "O": 0xFF9F1CFF, "U": BLUE, "u": 0xCFE6FFFF,
    "N": 0x2B3A67FF, "n": 0x5C7ACFFF, "T": 0x3FB8AFFF, "A": 0x7FD3F0FF, "a": 0xA8E6CFFF, "V": 0x8E5BD8FF, "v": 0xC7A8F0FF,
    "Q": 0x4B2A6BFF, "M": 0xE0457BFF, "D": 0x2A2433FF, "E": 0x9A9AA6FF, "Z": 0xD9DDE6FF, "X": 0xF27A1AFF, "x": 0xC2560FFF,
    "H": 0x2F8F46FF, "h": 0x1F6B33FF, "y": 0xFFD84AFF, "k": 0x6B4A3AFF, "q": 0xFFC9A0FF, "t": 0xF9C6D3FF,
]
func G(_ rows: [String]) -> Grid { Grid.from(rows, pal) }
func C(_ ch: Character) -> UInt32 { pal[ch] ?? 0 }
func sprite(_ rows: [String], outline: Bool = true) -> CGImage {
    var g = G(rows)
    if outline { var big = Grid(g.w + 2, g.h + 2); big.blit(g, 1, 1); big.outline(); g = big }
    return g.image()
}

let giftClosed = sprite([
    "...GG..GG...", "..G..GG..G..", "...GGGGGG...", "RRRRRGGRRRRR", "RRRRRGGRRRRR", "rrrrrggrrrrr",
    ".RRRRGGRRRR.", ".RRRRGGRRRR.", ".RRRRGGRRRR.", ".RRRRGGRRRR.", ".RRRRGGRRRR.", ".rrrrggrrrr.",
])
let giftOpen = sprite([
    "............", "............", "............", "............", "............", ".rrrrggrrrr.",
    ".RRRRGGRRRR.", ".RRRRGGRRRR.", ".RRRRGGRRRR.", ".RRRRGGRRRR.", ".RRRRGGRRRR.", ".rrrrggrrrr.",
])
let heartImg = sprite([".PP.PP.", "PWPPPPP", "PPPPPPP", ".PPPPP.", "..PPP..", "...P..."])
let crossImg = sprite([".Y.", "YYY", ".Y.", ".Y."])
let bigCrossImg = sprite(["..Y..", "..Y..", "YYYYY", "..Y..", "..Y..", "..Y..", "..G.."])
let zImg = sprite(["WWWW", "..W.", ".W..", "WWWW"])
let noteImg = sprite(["..KK", "..KW", "..K.", "KKK.", "KKK."], outline: false)
let sparkleImg = sprite([".Y.", "YWY", ".Y."], outline: false)
let flakeImg = sprite([".u.", "uWu", ".u."], outline: false)
let petalImg = sprite(["pP", "Pp"], outline: false)
let leafImg = sprite([".O", "Oo", "o."], outline: false)
let doveA = sprite(["...WW...", "....WW..", "WWWWWWWO", ".WWWWW..", "........"])
let doveB = sprite(["........", "WWWWWWWO", ".WWWWW..", "...WW...", "...W...."])
let candleImg = sprite([".W.", "WWW", "WWW", "WWw", "WWw", "WWw", "GGG", "gGg"])
let flameA = sprite([".O.", "OYO", ".O."], outline: false)
let flameB = sprite(["..O", "OY.", ".O."], outline: false)

// MARK: - Bulle de dialogue

func nsColor(_ v: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((v >> 24) & 0xFF) / 255, green: CGFloat((v >> 16) & 0xFF) / 255, blue: CGFloat((v >> 8) & 0xFF) / 255, alpha: CGFloat(v & 0xFF) / 255)
}
func notched(_ r: NSRect, _ b: CGFloat) -> NSBezierPath {
    let p = NSBezierPath()
    p.move(to: NSPoint(x: r.minX + b, y: r.minY))
    for pt in [(r.maxX - b, r.minY), (r.maxX - b, r.minY + b), (r.maxX, r.minY + b), (r.maxX, r.maxY - b), (r.maxX - b, r.maxY - b),
               (r.maxX - b, r.maxY), (r.minX + b, r.maxY), (r.minX + b, r.maxY - b), (r.minX, r.maxY - b), (r.minX, r.minY + b), (r.minX + b, r.minY + b)] {
        p.line(to: NSPoint(x: pt.0, y: pt.1))
    }
    p.close(); return p
}
func bubbleImage(_ text: String) -> (CGImage, CGSize) {
    var font = NSFont.systemFont(ofSize: 13, weight: .bold)
    if let d = font.fontDescriptor.withDesign(.rounded), let f = NSFont(descriptor: d, size: 13) { font = f }
    let para = NSMutableParagraphStyle(); para.alignment = .center
    let str = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: nsColor(OUT), .paragraphStyle: para])
    let r = str.boundingRect(with: NSSize(width: 230, height: 1000), options: [.usesLineFragmentOrigin, .usesFontLeading])
    let tw = ceil(r.width), th = ceil(r.height)
    let b: CGFloat = 3, pad: CGFloat = 11, tail: CGFloat = 9
    let W = tw + pad * 2, H = th + pad * 2 - 4 + tail
    let sc: CGFloat = 2
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * sc), pixelsHigh: Int(H * sc), bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: W, height: H)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let box = NSRect(x: 0, y: tail, width: W, height: H - tail)
    let tx = (W / 2).rounded()
    nsColor(OUT).setFill()
    notched(box, b).fill()
    NSRect(x: tx - 2 * b, y: tail - b, width: 4 * b, height: 2 * b).fill()
    NSRect(x: tx - b, y: tail - 3 * b, width: 2 * b, height: 2 * b).fill()
    NSColor.white.setFill()
    notched(box.insetBy(dx: b, dy: b), b).fill()
    NSRect(x: tx - b, y: tail - b, width: 2 * b, height: 2 * b + 1).fill()
    str.draw(with: NSRect(x: pad, y: tail + (H - tail - th) / 2, width: tw, height: th), options: [.usesLineFragmentOrigin, .usesFontLeading])
    NSGraphicsContext.restoreGraphicsState()
    return (rep.cgImage!, CGSize(width: W, height: H))
}
