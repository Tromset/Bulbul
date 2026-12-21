// Holidays.swift — les fêtes, leurs « calendriers de l'Avent » et leurs accessoires (un par jour)
import Foundation

// MARK: - Sprites (chiffres = couleurs libres)

let SANTA = [".....111.....", "....111111...", "...111111111.", "...1111111233", "..11111112.33", "..111111111..", "333333333333.", "343334333433."]
let ELF = ["..........3", ".........11", "........112", ".......111.", "......1111.", "....111111.", "..11111112.", "44444444444", "45445445445"]
let BEANIE = ["....33....", "...3333...", "..111111..", ".11111111.", "1111111111", "2121212121", "2121212121"]
let ANTLERS = [".B.B......B.B.", "..BB.B..B.BB..", "...BBB..BBB...", "....B....B...."]
let HOLLY = [".L..L..L..L.", "LlRLlRLlRLlR", ".l..l..l..l."]
let STARBAND = ["....Y....", "...YYY...", "YYYYYYYYY", ".YYYYYYY.", "..YYYYY..", ".YYY.YYY.", ".YY...YY.", "....K....", "..KKKKK.."]
let BOW = ["11...11", "111.111", "1112111", "111.111", "11...11"]
let FLOWERS = [".1..2..1..2..", "131232131232.", ".1l.2l.1l.2l."]
let BANDANA = ["...111111...", "..11W11W11..", ".1111111111.", "11W11W11W112", "222222222222"]
let RAINHAT = ["....yyyyyy....", "...yyyyyyyy...", "..yyyyyyyyyy..", "yyyyyyyyyyyyyy", ".OOOOOOOOOOOO."]
let BUTTERFLY = ["11.11", "11D11", ".1D1."]
let LADYBUG = [".DDD.", "RRDRR", "RDRDR", ".RRR."]
let NEST = ["...uu.uu..", ".kBuuBuukB", "kBkBkBkBkB", ".kBkBkBkB."]
let LEAFHAT = ["...l....", "..LLL...", ".LLlLL..", "LLLlLLLL", "LLLLlLLL"]
let DAISY = [".W.W.", "WWyWW", ".W.W."]
let BUNNY = ["..11....11..", ".1111..1111.", ".1221..1221.", ".1221..1221.", ".1221..1221.", ".1221..1221.", "..121..121..", "333333333333"]
let CHICK = ["...yy...", "..yyyy..", "..yDyyO.", "..yyyy..", ".yyyyyy.", "yyyyyyyy"]
let EGGSHELL = ["...WWWW...", "..WWWWWW..", ".WWWwWWWW.", "WWWWWWwWWW", "W.WW.WW.WW"]
let TOQUE = ["..WW.WWW..", ".WWWWWWWW.", "WWWWwWWWWW", "WWWWWWWwWW", ".WWWWWWWW.", "..WWWWWW..", "..wwwwww..", "..WWWWWW.."]
let CREPE = ["..qqqqqqq..", ".qqcqqWqcq.", "cqqWqcqqqqc"]
let PARTY = ["...W....", "..WWW...", "...1....", "..112...", "..211...", ".11221..", ".22112..", "11221122"]
let TOPHAT = ["..DDDDDD..", "..DDDDDD..", "..DKDDDD..", "..DDDDDD..", "..RRRRRR..", "..DDDDDD..", "DDDDDDDDDD"]
let CROWN = ["3...3...3", "11.111.11", "111111111", "141151141", "222222222"]
let JESTER = ["Y............Y", "RR..........UU", ".RRR......UUU.", "..RRRR..UUUU..", "...RRRRUUUU...", "..RRRRRUUUUU..", "YYYYYYYYYYYYYY"]
let FEATHERS = ["V..M..T", "VV.M.TT", ".V.M.T.", ".VVMTT.", "..YYY.."]
let HEADPHONES = ["......1111111111......", "....11..........11....", "...1..............1...", "..1................1..",
                  ".1..................1.", "222................222", "232................232", "222................222"]
let MORTAR = ["..DDDDDDDD..", "DDDDDDDDDDDD", "..DDDDDDDDY.", "...DDDDDD.Y.", "...DDDDDD.Y."]
let BERET = ["....1.....", "..111111..", ".111111111", "111111111."]
let STRAW = ["....CCCCCCCC....", "...CCCCCCCCCC...", "...RRRRRRRRRR...", "CCCCCCCCCCCCCCCC", ".cccccccccccccc."]
let CAP = ["...1111.....", "..111111....", ".11111112222", ".1111111...."]
let HIBISCUS = [".MMM.", "MMMMM", "MMyMM", "MMMMM", ".MMM."]
let NOTECLIP = ["..DD", "..DK", "..D.", "DDD.", "DDD."]
let WITCH = ["........11...", ".......11....", "......111....", ".....1111....", "....111111...", "...2223222...", "...1111111...", "1111111111111", ".11111111111."]
let STARWITCH = ["........11...", ".......14....", "......111....", ".....1411....", "....111141...", "...2223222...", "...1411111...", "1111111111111", ".11111111111."]
let PUMPKINHAT = ["....lL....", "....L.....", "..XXXXXX..", ".XxXXXXxX.", "XXxXXXXxXX", "XxXXXXXXxX"]
let HORNS = ["1..........1", "12........21", ".11......11."]
let SPIDERBAND = ["...DDD...", ".D.DDD.D.", "D.DDDDD.D", ".D.DDD.D.", "....K....", "....K....", "KKKKKKKKK"]
let PIRATEHAT = ["....DDDDDD....", "..DDDDWWDDDD..", ".DDDDDWWDDDDD.", "DDDDDDDDDDDDDD", "..YYYYYYYYYY.."]
let HEARTBAND = ["MM.MM..MM.MM", "MMMMM..MMMMM", ".MMM....MMM.", "..M......M..", "..K......K..", "KKKKKKKKKKKK"]
let BOWTIE = ["11.11", "11211", "11.11"]
let MOUSTACHE = [".DD...DD.", "DDDD.DDDD", "D..DDD..D"]

// objets tenus
let CANE = [".WR.", "R..W", "W..R", "R...", "W...", "R...", "W...", "R...", "W..."]
let SNOWMAN = ["..DD..", ".DDDD.", ".WWWW.", ".WDWD.", ".WWOW.", "..RR..", ".WWWW.", "WWWWWW", "WWWWWW", ".WWWW."]
let ORNAMENT = ["..Y..", ".GGG.", ".RRR.", "RWRRR", "RRRRR", "RRRRR", ".RRR."]
let MISTLETOE = ["..l..", ".lLl.", "LLlLL", ".LWL.", "..W.."]
let GINGER = [".BBB.", ".WBW.", "BBRBB", ".BRB.", ".B.B.", "BB.BB"]
let MUG = ["..w.w.", ".w.w..", "RRRRR.", "RWRRRR", "RRRRR.", ".RRR.."]
let TREE = ["...Y...", "..YYY..", "...L...", "..LLL..", "..LRL..", ".LLLLL.", ".LyLLU.", "LLLLRLL", "...B...", "..RRR.."]
let BLOWER = ["MyMyMy.", ".....yM", ".....My"]
let SPARKLER = ["Y.W.Y", ".YWY.", "WWYWW", ".YWY.", "Y.W.Y", "..K..", "..K..", "..K..", "..K..", "..K.."]
let GALETTE = [".....G", "...GGy", ".GGyyy", "GGyyyy", "cccccc"]
let SCEPTER = [".Y.", "YRY", ".Y.", ".G.", ".G.", ".G.", ".G.", ".G.", ".G.", ".G.", ".g."]
let PAN = ["....qqqq", "DDDSSSSS", "....SSS."]
let JAM = ["RWRWR", ".www.", "wRRRw", "wRWRw", "wRRRw", ".www."]
let ROSE = [".RR.", "RrRR", "RRrR", ".RR.", "..l.", ".Ll.", "..lL", "..l.", ".l..", ".l.."]
let BOWARC = ["BB...", "W.B..", "W..B.", "W..B.", "W..B.", "W..B.", "W.B..", "BB..."]
let LETTER = ["CCCCCC", "cCCCCc", "CcCCcC", "CCcRCC", "CCCCCC"]
let BALLOON = ["MM.MM", "MWMMM", "MMMMM", ".MMM.", "..M..", "..K..", "...K.", "..K..", "...K.", "..K..", "..K.."]
let CHOCBOX = ["RRRRRR", "RbRbRR", "RRbRbR", "RRRRRR"]
let DONUT = [".PPPP.", "PyPPMP", "PP..PP", "PMPPyP", ".PPPP."]
let UMBRELLA = ["...111...", ".1111111.", "111111111", "2.2.2.2.2", "....K....", "....K....", "....K....", "....K....", "....K....", "....K....", "....K....", "..K.K....", "...K....."]
let POLKA = ["...1W1...", ".1W111W1.", "11111W111", "2.2.2.2.2", "....K....", "....K....", "....K....", "....K....", "....K....", "....K....", "....K....", "..K.K....", "...K....."]
let TULIP = ["R.R", "RRR", "RRR", ".l.", ".lL", "Ll.", ".l.", ".l.", ".l."]
let DAFFODIL = [".y.y.", "yyOyy", ".yOy.", "..l..", "..l..", ".Ll..", "..l..", "..l..", "..l.."]
let FLOWERH = [".1.1.", "11y11", ".1.1.", "..l..", "..lL.", "..l..", ".Ll..", "..l..", "..l.."]
let KITE = ["...M...", "..MMy..", ".MMMyy.", "MMMMyyy", ".UUUAA.", "..UUA..", "...U...", "...K...", "....K..", "...K...", "..K....", "...K..."]
let CAN = ["..UUUU...A", ".U....U.A.", "UUUUUUUUA.", "UUUUUUUU..", "UUUUUUUU..", ".UUUUUU..."]
let DANDELION = [".W.W.", "W.W.W", ".WWW.", "W.W.W", ".W.W.", "..l..", "..l..", "..l..", "..l.."]
let BASKET = ["..kkkk..", ".k....k.", "k.PuyM.k", "BBBBBBBB", "BkBkBkBk", ".BBBBBB."]
let GOLDEGG = [".YY.", "YYGY", "GYYG", "YGYY", ".GG."]
let CHOCBUNNY = ["B.B..", "B.B..", "BBB..", "BWBB.", "BBBB.", "RRRR.", "BBBBB", "BBBBB", ".BBB."]
let EASTERBELL = ["M.GG.M", "MMGGMM", ".GYGG.", ".GGGG.", "GGGGGG", "..g..."]
let CARROT = [".L.L", "..LL", "..X.", ".XX.", ".XX.", ".Xx.", ".X..", "X...", "X..."]
let FISHBACK = [".uuuu.u", "uDuuuuu", ".uuuu.u"]
let GUITAR = ["....kk", "...kk.", "..B...", "..B...", "..B...", ".XXXX.", "XXbXXX", "XXXXXX", ".XXXX.", "XXXXXX", "XXXXXX", ".XXXX."]
let MIC = [".KK.", "KEEK", "KEEK", ".KK.", "..D.", "..D.", "..D.", "..D."]
let MARACA = [".MM.", "MyMM", "MMyM", ".MM.", "..K.", "..K.", "..K."]
let ICECREAM = [".PP.", "PPPP", "WWWW", "WWWW", "cCcC", ".cC.", ".Cc.", "..c.", "..C."]
let BAGUETTE = [".c.", "ccc", "cCc", "ccc", "Ccc", "ccc", "cCc", "ccc", "ccC", "ccc", "cCc", "ccc", ".c."]
let MELON = ["RDRRDR", "RRRDRR", ".RRRR.", ".LLLL.", "..ll.."]
let BUCKET = ["..KK...S", ".K..K..S", "XXXXXX.S", "XyXXyX.S", ".XXXX.SS", ".XXXX.SS"]
let FLAG = ["KUUWWRR", "KUUWWRR", "KUUWWRR", "KUUWWRR", "K......", "K......", "K......", "K......", "K......"]
let FISH = [".AAAA.A", "AADAAAA", ".AAAA.A"]
let MOUSE = ["...EE.", "EEEEEE", "EEEEDE", "p.....", ".p...."]
let WAND = ["MM.TT", ".MVT.", "..V..", "..K..", "..K..", "..K..", "..K..", "..K..", "..K..", "..K..", "..K.."]
let BACKPACK = [".kkkkk.", "kRRRRRk", "RRRRRRR", "RRYYYRR", "RRRRRRR", "RRRRRRR", "rrrrrrr"]
let PENCIL = [".D.", ".q.", "qqq", "yyy", "yOy", "yyy", "yOy", "yyy", "SSS", "PPP"]
let APPLE = ["..l.", ".RlR", "RWRR", "RRRR", ".RR."]
let BOOK = ["UUUUU", "UUUUW", "UYYUW", "UUUUW", "UUUUW", "NNNNW"]
let RULER = ["yy", "yK", "yy", "yK", "yy", "yK", "yy", "yK", "yy", "yK", "yy", "yy"]
let BROOM = ["..B...", "..B...", "..B...", "..B...", "..B...", "..B...", "..B...", ".bBb..", "cCcCc.", "CcCcCc", "cCcCcC", "Cc.cC."]
let PUMPKINPAIL = [".KKKK.", "K....K", "XXXXXX", "XDXXDX", "XXDDXX", ".XXXX."]
let LOLLIPOP = [".PPP.", "PMPMP", "PPMPP", "PMPMP", ".PPP.", "..W..", "..W..", "..W..", "..W.."]
let GHOST = [".WWW.", "WWWWW", "WDWDW", "WWWWW", "WWWWW", "W.W.W"]
let MAGICWAND = [".Y.", "YYY", ".Y.", ".D.", ".D.", ".D.", ".D.", ".D.", ".D.", ".W."]
let LANTERN = ["..K..", ".KKK.", "KyOyK", "KyyyK", ".KKK."]
let CANDYAPPLE = ["..b..", "..b..", ".RRR.", "RWRRR", "RRRRR", ".RRR."]
let CANDY = ["X.OOO.X", "XXOWOXX", "X.OOO.X"]
let CAULDRON = ["..a.a..", ".a.a...", "DDDDDDD", ".DDDDD.", ".DDDDD.", "..D.D.."]

// MARK: - Accessoires dessinés en code

func earmuffs(_ c: UInt32, _ band: UInt32) -> Draw { { g, a in
    let t = a.t
    for x in 11...20 { g[x, t - 1] = band }
    g[10, t] = band; g[21, t] = band; g[9, t + 1] = band; g[22, t + 1] = band
    for (cx, cy) in [(7, t + 3), (24, t + 3)] { for dy in -2...1 { for dx in -2...1 where !((dy == -2 || dy == 1) && (dx == -2 || dx == 1)) {
        g[cx + dx, cy + dy] = (dx == -1 && dy == -1) ? WHITE : c
    } } }
} }
let redNose: Draw = onFace(["RWR", "RRR"], dy: 2)
let fangs: Draw = { g, a in
    for x in (a.mc - 1)...(a.mc + 1) { g[x, a.ey + 4] = MOUTH; g[x, a.ey + 5] = MOUTH }
    g[a.mc - 1, a.ey + 5] = WHITE; g[a.mc + 1, a.ey + 5] = WHITE; g[a.mc - 1, a.ey + 6] = WHITE; g[a.mc + 1, a.ey + 6] = WHITE
}
let eyepatch: Draw = { g, a in
    for y in a.ey...(a.ey + 3) { for x in (a.rxe - 1)...(a.rxe + 4) { g[x, y] = C("D") } }
    var x = a.rxe - 1, y = a.ey - 1
    while y >= a.t { g[x, y] = C("D"); x -= 1; y -= 1 }
    for xx in (a.rxe + 4)...(a.rxe + 6) { g[xx, a.ey + 1] = C("D") }
}
let divingMask: Draw = { g, a in
    let c = C("T")
    for x in (a.lx - 2)...(a.rxe + 5) { g[x, a.ey - 2] = c; g[x, a.ey + 4] = c }
    for y in (a.ey - 2)...(a.ey + 4) { g[a.lx - 2, y] = c; g[a.rxe + 5, y] = c; g[a.lx + 5, y] = c }
    for y in (a.ey - 8)...(a.ey + 1) { g[a.lx - 4, y] = C("X") }
    g[a.lx - 3, a.ey + 1] = C("X")
}
let mummy: Draw = { g, a in
    for y in a.t...(a.ey - 1) where (y - a.t) % 2 == 0 { for x in 0..<32 where a.inHead(x, y) { g[x, y] = (x + y) % 5 == 0 ? C("w") : WHITE } }
    for x in 4...9 { g[x + 15, a.t - 1 - (x - 4) / 2] = WHITE }
}
let bolts: Draw = { g, a in
    for (x0, x1) in [(5, 6), (25, 26)] { for y in (a.ey + 1)...(a.ey + 2) { g[x0, y] = STEEL; g[x1, y] = STEELDK } }
}
let ruff: Draw = { g, a in
    for x in 8...23 { g[x, a.hb] = WHITE; g[x, a.hb + 1] = x % 2 == 0 ? WHITE : C("w"); if x % 2 == 0 { g[x, a.hb + 2] = WHITE } }
}
let lightGarland: Draw = { g, a in
    let y = a.hb + 1
    var i = 0
    for x in 0..<32 where a.inBody(x, y) || a.inHead(x, y) {
        g[x, y] = C("l")
        if i % 2 == 1 { g[x, y + 1] = [C("R"), C("y"), C("U"), C("L"), C("M")][(i / 2) % 5] }
        i += 1
    }
}
let sweaterXmas = garment { x, dy, b, _ in
    if dy == 3 { return x % 2 == 0 ? WHITE : C("R") }
    if dy == 5 && x % 3 == 0 { return C("L") }
    return b > 0.6 ? C("r") : C("R")
}
let sweaterGreen = garment { x, dy, b, _ in
    if dy == 3 || dy == 6 { return WHITE }
    if dy == 4 && x % 4 == 1 { return C("R") }
    return b > 0.6 ? C("l") : C("L")
}
let apron = garment { x, dy, _, a in
    if abs(x - a.chestX) <= 3 { return (dy == 5 && abs(x - a.chestX) <= 1) ? C("w") : WHITE }
    if dy == 3 { return WHITE }
    return nil
}
let mariniere = garment { _, dy, _, _ in dy % 2 == 0 ? C("N") : WHITE }
let floatRing: Draw = { g, a in
    for x in 6...25 { for y in 25...27 {
        if (y == 25 || y == 27) && (x == 6 || x == 25) { continue }
        g[x, y + a.hd / 2] = (x / 3) % 2 == 0 ? C("R") : WHITE
    } }
}

// MARK: - Fêtes

struct Holiday {
    let id: String
    let name: String
    let emoji: String
    let start: (Int) -> Date
    var accs: [Acc]
}
func it(_ name: String, _ slot: Slot, _ draw: @escaping Draw, layer: Int? = nil) -> Acc { Acc(id: "", name: name, slot: slot, layerOverride: layer, draw: draw) }
func D(_ y: Int, _ m: Int, _ d: Int) -> Date { Calendar.current.date(from: DateComponents(year: y, month: m, day: d, hour: 12))! }
func plus(_ d: Date, _ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: d)! }
func easter(_ Y: Int) -> Date {
    let a = Y % 19, b = Y / 100, c = Y % 100, d = b / 4, e = b % 4, f = (b + 8) / 25, g = (b - f + 1) / 3
    let h = (19 * a + b - d - g + 15) % 30, i = c / 4, k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7, m = (a + 11 * h + 22 * l) / 451
    return D(Y, (h + l - 7 * m + 114) / 31, (h + l - 7 * m + 114) % 31 + 1)
}

func makeHolidays() -> [Holiday] {
    let c: (Character) -> UInt32 = C
    let R = c("R"), r = c("r"), W = WHITE, w = c("w"), P = c("P"), M = c("M"), U = c("U"), N = c("N"), L = c("L"), l = c("l")
    let V = c("V"), Q = c("Q"), y = c("y"), O = c("O"), Dk = c("D"), K = c("K"), X = c("X"), A = c("A"), a = c("a"), v = c("v"), q = c("q"), T = c("T")
    func hat(_ s: [String], _ m: [Character: UInt32], dx: Int = 0, dy: Int = 0) -> Draw { onHeadC(s, m, dx: dx, dy: dy) }
    func flowers(_ p1: UInt32, _ p2: UInt32, _ ctr: UInt32 = c("y")) -> Draw { hat(FLOWERS, ["1": p1, "2": p2, "3": ctr], dy: 0) }
    func bow(_ m: UInt32, _ k: UInt32) -> Draw { hat(BOW, ["1": m, "2": k], dx: 5, dy: -1) }
    func beanie(_ m: UInt32, _ d: UInt32, _ pom: UInt32 = WHITE) -> Draw { hat(BEANIE, ["1": m, "2": d, "3": pom], dy: 1) }
    func bandana(_ m: UInt32, _ d: UInt32) -> Draw { hat(BANDANA, ["1": m, "2": d], dy: 1) }
    func umbrella(_ m: UInt32, _ d: UInt32) -> Draw { inPawC(UMBRELLA, ["1": m, "2": d], dx: -4) }
    func bowtie(_ m: UInt32, _ k: UInt32) -> Draw { onNeckC(BOWTIE, ["1": m, "2": k], dy: 0) }
    func crown(_ m: UInt32, _ d: UInt32, _ tip: UInt32, _ g1: UInt32, _ g2: UInt32) -> Draw { hat(CROWN, ["1": m, "2": d, "3": tip, "4": g1, "5": g2], dy: 0) }
    func held(_ s: [String], dx: Int = 0) -> Draw { inPaw(s, dx: dx) }
    func butterfly(_ m: UInt32) -> Draw { hat(BUTTERFLY, ["1": m], dx: 6, dy: -2) }
    let santa = hat(SANTA, ["1": R, "2": r, "3": W, "4": w])

    return [
        Holiday(id: "noel", name: "Noël", emoji: "🎄", start: { D($0, 12, 1) }, accs: [
            it("Bonnet de Noël", .head, santa),
            it("Écharpe sucre d'orge", .neck, scarf(R, W)),
            it("Bois de renne", .head, onHead(ANTLERS)),
            it("Nez rouge de renne", .face, redNose),
            it("Pull de Noël", .body, sweaterXmas),
            it("Sucre d'orge", .held, held(CANE)),
            it("Bonnet de lutin", .head, hat(ELF, ["1": L, "2": l, "3": c("Y"), "4": R, "5": r])),
            it("Collier à grelot", .neck, collar(R)),
            it("Couronne de houx", .head, onHead(HOLLY)),
            it("Cache-oreilles", .head, earmuffs(P, W)),
            it("Bonhomme de neige", .held, held(SNOWMAN)),
            it("Écharpe de sapin", .neck, scarf(L, W)),
            it("Serre-tête étoile", .head, onHead(STARBAND)),
            it("Boule de Noël", .held, held(ORNAMENT)),
            it("Bonnet bleu à pompon", .head, beanie(U, N)),
            it("Brin de gui", .held, held(MISTLETOE)),
            it("Lunettes étoiles", .face, specs(GOLD, lens: c("Y"), shape: STARS, shine: false)),
            it("Bonhomme pain d'épice", .held, held(GINGER)),
            it("Chocolat chaud", .held, held(MUG)),
            it("Nœud de cadeau", .head, bow(R, GOLD)),
            it("Guirlande lumineuse", .neck, lightGarland),
            it("Cape du Père Noël", .back, cape(R, W, trim: W)),
            it("Pull vert rayé", .body, sweaterGreen),
            it("Mini sapin", .held, held(TREE)),
            it("Bonnet de Noël doré", .head, hat(SANTA, ["1": GOLD, "2": GOLDDK, "3": W, "4": c("Y")])),
        ]),
        Holiday(id: "nouvelan", name: "Nouvel An", emoji: "🥳", start: { D($0, 12, 26) }, accs: [
            it("Chapeau de fête", .head, hat(PARTY, ["1": M, "2": y], dx: 1)),
            it("Nœud papillon noir", .neck, bowtie(Dk, K)),
            it("Langue de belle-mère", .held, held(BLOWER, dx: -1)),
            it("Haut-de-forme", .head, onHead(TOPHAT)),
            it("Lunettes dorées", .face, specs(GOLD, lens: Dk)),
            it("Couronne de paillettes", .head, crown(STEEL, STEELDK, W, A, M)),
            it("Cierge magique", .held, held(SPARKLER, dx: -2)),
        ]),
        Holiday(id: "epiphanie", name: "Épiphanie", emoji: "👑", start: { D($0, 1, 2) }, accs: [
            it("Couronne des rois", .head, crown(GOLD, GOLDDK, c("Y"), R, U)),
            it("Part de galette", .held, held(GALETTE, dx: -1)),
            it("Cape royale", .back, cape(V, W, trim: W)),
            it("Sceptre", .held, held(SCEPTER)),
            it("Couronne d'argent", .head, crown(STEEL, STEELDK, W, M, T)),
        ]),
        Holiday(id: "chandeleur", name: "Chandeleur", emoji: "🥞", start: { D($0, 1, 29) }, accs: [
            it("Toque de chef", .head, onHead(TOQUE)),
            it("Crêpe sur la tête", .head, onHead(CREPE, dy: 1)),
            it("Poêle à crêpes", .held, held(PAN, dx: -3)),
            it("Tablier", .body, apron),
            it("Pot de confiture", .held, held(JAM, dx: -1)),
        ]),
        Holiday(id: "valentin", name: "Saint-Valentin", emoji: "💘", start: { D($0, 2, 1) }, accs: [
            it("Serre-tête cœurs", .head, onHead(HEARTBAND)),
            it("Lunettes cœur", .face, specs(M, lens: M, shape: HEARTS, shine: false)),
            it("Rose rouge", .held, held(ROSE, dx: -1)),
            it("Nœud rose", .head, bow(P, M)),
            it("Ailes de Cupidon", .back, wings(W, c("t"), bat: false)),
            it("Arc de Cupidon", .held, held(BOWARC)),
            it("Lettre d'amour", .held, held(LETTER, dx: -1)),
            it("Ballon cœur", .held, held(BALLOON, dx: -2)),
            it("Collier cœur", .neck, beads([GOLD], pendant: ["R.R", "RRR", ".R."])),
            it("Écharpe rose", .neck, scarf(P, c("p"))),
            it("Bonnet rose", .head, beanie(P, M)),
            it("Boîte de chocolats", .held, held(CHOCBOX, dx: -1)),
            it("Couronne de roses", .head, flowers(R, P)),
            it("Nœud papillon rouge", .neck, bowtie(R, r)),
        ]),
        Holiday(id: "carnaval", name: "Carnaval", emoji: "🎭", start: { plus(easter($0), -53) }, accs: [
            it("Masque vénitien", .face, mask(V, trim: GOLD, feather: true)),
            it("Chapeau de bouffon", .head, onHead(JESTER)),
            it("Plumes de carnaval", .head, onHead(FEATHERS, dx: -3)),
            it("Collerette", .neck, ruff),
            it("Moustache", .face, onFace(MOUSTACHE, dy: 3)),
            it("Lunettes rigolotes", .face, both(specs(Dk), both(onFace(["qqq", "qqq", ".q."], dy: 1), onFace(MOUSTACHE, dy: 4)))),
            it("Beignet", .held, held(DONUT, dx: -1)),
        ]),
        Holiday(id: "careme", name: "Carême & printemps", emoji: "🌷", start: { plus(easter($0), -46) }, accs: [
            it("Couronne de fleurs roses", .head, flowers(P, c("p"))),
            it("Couronne de jonquilles", .head, flowers(y, W, O)),
            it("Couronne de violettes", .head, flowers(V, v)),
            it("Couronne de pâquerettes", .head, flowers(W, W)),
            it("Couronne de bleuets", .head, flowers(U, c("u"))),
            it("Couronne arc-en-ciel", .head, flowers(R, U)),
            it("Foulard rouge", .head, bandana(R, r)),
            it("Foulard bleu", .head, bandana(U, N)),
            it("Foulard vert", .head, bandana(L, l)),
            it("Foulard jaune", .head, bandana(y, O)),
            it("Foulard violet", .head, bandana(V, Q)),
            it("Parapluie rouge", .held, umbrella(R, r)),
            it("Parapluie jaune", .held, umbrella(y, O)),
            it("Parapluie bleu", .held, umbrella(U, N)),
            it("Parapluie à pois", .held, inPawC(POLKA, ["1": M, "2": c("Q")], dx: -4)),
            it("Chapeau de pluie", .head, onHead(RAINHAT)),
            it("Nœud rouge", .head, bow(R, r)),
            it("Nœud bleu", .head, bow(U, N)),
            it("Nœud jaune", .head, bow(y, O)),
            it("Nœud vert", .head, bow(L, l)),
            it("Nœud lilas", .head, bow(v, V)),
            it("Nœud blanc", .head, bow(W, w)),
            it("Tulipe", .held, held(TULIP, dx: -1)),
            it("Jonquille", .held, held(DAFFODIL, dx: -2)),
            it("Marguerite", .held, inPawC(FLOWERH, ["1": W], dx: -2)),
            it("Violette", .held, inPawC(FLOWERH, ["1": V], dx: -2)),
            it("Barrette papillon bleu", .head, butterfly(c("n"))),
            it("Barrette papillon jaune", .head, butterfly(y)),
            it("Barrette papillon rose", .head, butterfly(P)),
            it("Coccinelle", .head, onHead(LADYBUG, dx: -4)),
            it("Cerf-volant", .held, held(KITE, dx: -3)),
            it("Arrosoir", .held, held(CAN, dx: -3)),
            it("Nid d'oiseau", .head, onHead(NEST, dy: 1)),
            it("Chapeau-feuille", .head, onHead(LEAFHAT)),
            it("Écharpe lilas", .neck, scarf(v, W)),
            it("Écharpe menthe", .neck, scarf(a, W)),
            it("Écharpe pêche", .neck, scarf(q, W)),
            it("Pâquerette à l'oreille", .head, onHead(DAISY, dx: -6, dy: -2)),
            it("Pissenlit", .held, held(DANDELION, dx: -2)),
        ]),
        Holiday(id: "paques", name: "Pâques", emoji: "🐣", start: { plus(easter($0), -7) }, accs: [
            it("Oreilles de lapin", .head, hat(BUNNY, ["1": W, "2": c("p"), "3": P])),
            it("Oreilles de lapin roses", .head, hat(BUNNY, ["1": c("p"), "2": P, "3": W])),
            it("Chapeau poussin", .head, onHead(CHICK)),
            it("Panier d'œufs", .held, held(BASKET, dx: -2)),
            it("Œuf en or", .held, held(GOLDEGG)),
            it("Lapin en chocolat", .held, held(CHOCBUNNY)),
            it("Cloche de Pâques", .held, held(EASTERBELL, dx: -1)),
            it("Coquille d'œuf", .head, onHead(EGGSHELL, dy: 1)),
            it("Carotte", .held, held(CARROT)),
        ]),
        Holiday(id: "avril", name: "Poisson d'avril", emoji: "🐟", start: { D($0, 4, 1) }, accs: [
            it("Poisson dans le dos", .back, at(FISHBACK, 6, 22), layer: 1),
        ]),
        Holiday(id: "musique", name: "Fête de la musique", emoji: "🎸", start: { D($0, 6, 15) }, accs: [
            it("Casque audio", .head, hat(HEADPHONES, ["1": K, "2": M, "3": P], dy: 4)),
            it("Guitare", .held, held(GUITAR, dx: -2)),
            it("Micro", .held, held(MIC)),
            it("Lunettes de star", .face, specs(M, lens: P, shape: STARS, shine: false)),
            it("Bandana rock", .head, bandana(Dk, K)),
            it("Maracas", .held, held(MARACA)),
            it("Barrette note", .head, onHead(NOTECLIP, dx: 6, dy: -1)),
        ]),
        Holiday(id: "ete", name: "Été & 14 juillet", emoji: "☀️", start: { D($0, 7, 1) }, accs: [
            it("Lunettes de soleil", .face, specs(Dk, lens: Dk)),
            it("Chapeau de paille", .head, onHead(STRAW)),
            it("Bouée", .body, floatRing),
            it("Glace à la fraise", .held, held(ICECREAM, dx: -1)),
            it("Béret", .head, hat(BERET, ["1": N])),
            it("Baguette", .held, held(BAGUETTE, dx: -1)),
            it("Marinière", .body, mariniere),
            it("Pastèque", .held, held(MELON, dx: -1)),
            it("Casquette", .head, hat(CAP, ["1": R, "2": r])),
            it("Masque de plongée", .face, divingMask),
            it("Fleur d'hibiscus", .head, onHead(HIBISCUS, dx: -6, dy: -1)),
            it("Collier de fleurs", .neck, beads([M, y, P, W])),
            it("Seau et pelle", .held, held(BUCKET, dx: -1)),
            it("Drapeau tricolore", .held, held(FLAG)),
        ]),
        Holiday(id: "chat", name: "Journée du chat", emoji: "🐱", start: { D($0, 8, 1) }, accs: [
            it("Couronne du roi des chats", .head, crown(GOLD, GOLDDK, c("Y"), A, A)),
            it("Poisson", .held, held(FISH, dx: -1)),
            it("Souris en peluche", .held, held(MOUSE, dx: -1)),
            it("Collier doré", .neck, collar(GOLD, bell: c("Y"))),
            it("Couronne d'herbe à chat", .head, flowers(L, a, l)),
            it("Plumeau", .held, held(WAND, dx: -2)),
            it("Nœud papillon bleu", .neck, bowtie(U, N)),
            it("Cape de super-chat", .back, cape(U, R)),
        ]),
        Holiday(id: "rentree", name: "Rentrée", emoji: "🎒", start: { D($0, 9, 1) }, accs: [
            it("Cartable", .back, at(BACKPACK, 2, 17)),
            it("Lunettes rondes", .face, specs(c("k"))),
            it("Crayon", .held, held(PENCIL, dx: -1)),
            it("Toque de diplômé", .head, onHead(MORTAR, dy: 1)),
            it("Pomme pour la maîtresse", .held, held(APPLE)),
            it("Livre", .held, held(BOOK)),
            it("Règle", .held, held(RULER)),
        ]),
        Holiday(id: "halloween", name: "Halloween", emoji: "🎃", start: { D($0, 10, 1) }, accs: [
            it("Chapeau de sorcière", .head, hat(WITCH, ["1": Dk, "2": V, "3": GOLD])),
            it("Cape de vampire", .back, cape(Dk, R, collar: true)),
            it("Crocs de vampire", .face, fangs),
            it("Cornes de diablotin", .head, hat(HORNS, ["1": R, "2": r], dy: -1)),
            it("Ailes de chauve-souris", .back, wings(Dk, K, bat: true)),
            it("Balai", .held, held(BROOM, dx: -2)),
            it("Seau citrouille", .held, held(PUMPKINPAIL, dx: -2)),
            it("Serre-tête araignée", .head, onHead(SPIDERBAND)),
            it("Bonnet citrouille", .head, onHead(PUMPKINHAT, dy: 1)),
            it("Cache-œil de pirate", .face, eyepatch),
            it("Chapeau de pirate", .head, onHead(PIRATEHAT)),
            it("Sucette", .held, held(LOLLIPOP, dx: -2)),
            it("Fantôme en peluche", .held, held(GHOST)),
            it("Bandages de momie", .head, mummy),
            it("Boulons de Frankenstein", .head, bolts),
            it("Baguette magique", .held, held(MAGICWAND, dx: -1)),
            it("Chapeau de sorcière violet", .head, hat(WITCH, ["1": V, "2": X, "3": GOLD])),
            it("Écharpe citrouille", .neck, scarf(X, Dk)),
            it("Nœud orange", .head, bow(X, Dk)),
            it("Lanterne", .held, held(LANTERN, dx: -2)),
            it("Cornes violettes", .head, hat(HORNS, ["1": V, "2": Q], dy: -1)),
            it("Pomme d'amour", .held, held(CANDYAPPLE, dx: -2)),
            it("Cape violette", .back, cape(V, Dk, collar: true)),
            it("Lunettes violettes", .face, specs(V)),
            it("Chapeau de sorcière vert", .head, hat(WITCH, ["1": c("h"), "2": V, "3": GOLD])),
            it("Collier d'os", .neck, beads([W, w], pendant: ["W.W", ".W.", "W.W"])),
            it("Bonbon", .held, held(CANDY, dx: -2)),
            it("Chaudron", .held, held(CAULDRON, dx: -3)),
            it("Loup noir", .face, mask(Dk)),
            it("Ailes de chauve-souris violettes", .back, wings(V, Q, bat: true)),
            it("Chapeau de sorcière étoilé", .head, hat(STARWITCH, ["1": c("N"), "2": V, "3": GOLD, "4": y])),
        ]),
    ].map { h in
        var h = h
        h.accs = h.accs.enumerated().map { i, a in Acc(id: "\(h.id).\(i + 1)", name: a.name, slot: a.slot, layerOverride: a.layerOverride, draw: a.draw) }
        return h
    }
}

let HOLIDAYS = makeHolidays()
let ACCS: [Acc] = HOLIDAYS.flatMap { $0.accs }
let ACC_INDEX: [String: Int] = Dictionary(uniqueKeysWithValues: ACCS.enumerated().map { ($1.id, $0) })
let ACC_HOLIDAY: [String: Holiday] = Dictionary(uniqueKeysWithValues: HOLIDAYS.flatMap { h in h.accs.map { ($0.id, h) } })

extension Holiday {
    /// Jour (0 = premier) du calendrier en cours pour `date`, s'il y en a un.
    func dayIndex(_ date: Date = Date()) -> Int? {
        let cal = Calendar.current
        let y = cal.component(.year, from: date)
        for yy in [y - 1, y] {
            let n = cal.dateComponents([.day], from: cal.startOfDay(for: start(yy)), to: cal.startOfDay(for: date)).day ?? -1
            if n >= 0 && n < accs.count { return n }
        }
        return nil
    }
    /// Prochain début de ce calendrier (ou celui en cours).
    func nextStart(_ date: Date = Date()) -> Date {
        let cal = Calendar.current, y = cal.component(.year, from: date)
        for yy in [y - 1, y, y + 1] {
            let s = start(yy)
            if cal.startOfDay(for: plus(s, accs.count - 1)) >= cal.startOfDay(for: date) { return s }
        }
        return start(y + 1)
    }
    var periodText: String {
        let f = DateFormatter(); f.locale = Locale(identifier: "fr_FR"); f.dateFormat = "d MMMM"
        let s = nextStart()
        return accs.count == 1 ? "le \(f.string(from: s))" : "du \(f.string(from: s)) au \(f.string(from: plus(s, accs.count - 1)))"
    }
}

// MARK: - Sauvegarde

enum Store {
    static let d = UserDefaults.standard
    static var unlocked: Set<String> {
        get { Set(d.stringArray(forKey: "unlockedAccs") ?? []) }
        set { d.set(Array(newValue).sorted(), forKey: "unlockedAccs") }
    }
    static var equipped: [String] {
        get { d.stringArray(forKey: "equippedAccs") ?? [] }
        set { d.set(newValue, forKey: "equippedAccs") }
    }
    static var cheat: Bool { get { d.bool(forKey: "unlockAll") } set { d.set(newValue, forKey: "unlockAll") } }
    static var saintMode: Bool { get { d.bool(forKey: "saintMode") } set { d.set(newValue, forKey: "saintMode") } }
    static var coat: Int { get { d.integer(forKey: "coat") } set { d.set(newValue, forKey: "coat") } }
    static var eyes: Int { get { d.integer(forKey: "eyes") } set { d.set(newValue, forKey: "eyes") } }
    static var calm: Bool { get { d.bool(forKey: "calm") } set { d.set(newValue, forKey: "calm") } }
    static var theme: Int { get { d.integer(forKey: "theme") } set { d.set(newValue, forKey: "theme") } }   // 0 système, 1 clair, 2 sombre
    static var yarn: Bool { get { d.object(forKey: "yarn") as? Bool ?? true } set { d.set(newValue, forKey: "yarn") } }

    static func isUnlocked(_ id: String) -> Bool { cheat || unlocked.contains(id) }
    /// Cases du calendrier pas encore ouvertes (jour en cours et jours ratés des calendriers en cours).
    static func pending(_ date: Date = Date()) -> [Acc] {
        let u = unlocked
        var out: [Acc] = []
        for h in HOLIDAYS { if let i = h.dayIndex(date) { for k in 0...i where !u.contains(h.accs[k].id) { out.append(h.accs[k]) } } }
        return out
    }
    static func toggle(_ id: String) {
        guard let acc = ACC_INDEX[id].map({ ACCS[$0] }) else { return }
        var e = equipped
        if e.contains(id) { e.removeAll { $0 == id } } else {
            e.removeAll { ACC_INDEX[$0].map { ACCS[$0].slot } == acc.slot }
            e.append(id)
        }
        equipped = e
    }
    static func wear(_ id: String) { if !equipped.contains(id) { toggle(id) } }
    static var equippedIdx: [Int] { equipped.compactMap { ACC_INDEX[$0] }.filter { isUnlocked(ACCS[$0].id) } }
    static func applyLook() {
        COAT = COATS[min(max(coat, 0), COATS.count - 1)]
        EYEC = EYECOLS[min(max(eyes, 0), EYECOLS.count - 1)]
    }
}
