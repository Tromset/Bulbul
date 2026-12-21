// Lines.swift — date, météo et petites phrases
import Foundation

enum Weather { case none, snow, petals, leaves }

struct Cal {
    static var c: DateComponents { Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .weekday], from: Date()) }
    static var month: Int { c.month! }
    static var day: Int { c.day! }
    static var hour: Int { c.hour! }
    static var key: String { let k = c; return "\(k.year!)-\(k.month!)-\(k.day!)" }
    static var night: Bool { hour >= 23 || hour < 6 }
    static var weather: Weather {
        switch month { case 12, 1, 2: return .snow; case 3...5: return .petals; case 9...11: return .leaves; default: return .none }
    }
    static var dateText: String {
        let f = DateFormatter(); f.locale = Locale(identifier: "fr_FR"); f.dateFormat = "EEEE d MMMM"
        return f.string(from: Date())
    }
    /// Saint du jour (mode saints) : sa vraie fête si elle tombe aujourd'hui, sinon un déguisement tiré de la liste.
    static var saint: (index: Int, feastToday: Bool) {
        if let i = SAINTS.firstIndex(where: { $0.m == month && $0.d == day }) { return (i, true) }
        let doy = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return ((doy * 7) % SAINTS.count, false)
    }
    /// Calendriers en cours : (fête, jour 0-based)
    static var active: [(Holiday, Int)] { HOLIDAYS.compactMap { h in h.dayIndex().map { (h, $0) } } }
}

func pick(_ a: [String]) -> String { a.randomElement()! }

struct Lines {
    static func random(saint: Saint?) -> String {
        var a = ["Coin coin 🐾", "Pense à boire un verre d'eau 💧", "Couac... 🐥", "Tu fais du super travail ✨", "Une petite pause ? 🐾",
                 "Je garde ma mare 🦆", "J'adore ma mare 🪷", "Tu me lances la pelote ? 🧶", "Câlin ? 🥺", "Chaque jour est un cadeau 🎁",
                 "Tu as souri aujourd'hui ? 😊", "Mes canetons sont trop mignons 🐣", "Splash ! 💦"]
        if let s = saint { a += ["Que la paix soit avec toi 🕊️", "Tu as dit merci aujourd'hui ? 🙏", s.line] }
        switch Cal.hour {
        case 6...11: a += ["Bien dormi ? ☀️", "Un petit café ? ☕"]
        case 12...13: a += ["Bon appétit ! 🍽️", "Tu me gardes un bout de poisson ? 🐟"]
        case 14...17: a += ["Coup de mou ? On tient bon ! 💪", "Petit goûter bientôt ? 🍪"]
        case 18...22: a += ["Belle journée, hein ?", "Bientôt l'heure du dodo 🌙"]
        default: a += ["Il est tard... au lit ! 🌙", "*bâille*... t'es encore là ?", "Les étoiles sont jolies ce soir ✨"]
        }
        switch Cal.c.weekday! {
        case 2: a.append("Courage pour ce lundi !")
        case 6: a.append("C'est vendredi !! 🎉")
        case 7, 1: a.append("C'est le week-end, profite ! 🌈")
        default: break
        }
        for (h, i) in Cal.active {
            let left = h.accs.count - 1 - i
            a.append(left > 0 ? "\(h.emoji) Plus que \(left) case\(left > 1 ? "s" : "") dans le calendrier \(h.name) !" : "\(h.emoji) Dernière case du calendrier \(h.name) !")
        }
        switch Cal.month {
        case 12, 1, 2: a += ["Brrr, il caille ❄️", "Saison des chocolats chauds ☕"]
        case 3...5: a += ["Ça sent les fleurs ! 🌸", "Le printemps, c'est la vie 🌷"]
        case 6...8: a += ["Il fait chaud... 😎", "Une glace ? 🍦"]
        default: a += ["Les feuilles tombent 🍂", "Saison des plaids et du thé 🍵"]
        }
        return pick(a)
    }
    static let click = ["Coin coin ! 💛", "Couac ! 🐥", "Hihi, ça chatouille !", "Encore !", "🐥💕", "Coin coin ? 🐾", "Couac ! 💕"]
    static let drag = ["Miaaaou !!", "Je vole ! ✨", "Pose-moi !! 😱", "Wiiii !"]
    static let drop = ["Retombé sur mes pattes 🐾", "Ouf !", "On recommence ?", "Hop ! 🦆"]
    static let wake = ["Hein ?! Je dormais pas !", "Mmh... 5 minutes encore...", "*bâille* Coin ?"]
    static let yarn = ["La pelote !! 🧶", "Elle est à moi ! 🦆", "Attrape ! 🧶", "Hihi 🐾", "Encore ! Encore !"]
    static let pray = ["Notre Père, qui es aux cieux... 🙏", "Amen 🙏", "Je prie pour toi 💛", "Je vous salue Marie... 📿"]
    static let bless = ["Je te bénis ✝️", "Que Dieu te garde 🙏", "Paix à toi ✨"]
    static let hymn = ["Alléluia ! 🎶", "Ave Maria... 🎶", "Gloria ! 🎶"]
    static let songs = ["La la la ~ 🎶", "Coin coin coiiin ~ 🎶", "♪ Coin-coin-coin ♪", "Tu connais celle-là ? 🎤"]
    static var hello: String {
        let h = Cal.hour
        return h >= 5 && h < 18 ? "Bonjour !" : (h < 23 && h >= 18 ? "Bonsoir !" : "Coucou, encore debout ?")
    }
}

// MARK: - Bulbul ne parle qu'en canard

/// Traduit une phrase en canard : chaque mot devient « coin » (parfois « couac »), au plus 4 par bulle.
/// Ponctuation, chiffres et emojis restent, pour garder le ton (« Coin coin ? ☕ »).
func quack(_ s: String) -> String {
    let maxWords = 4
    var out: [String] = [], words = 0, capital = true
    for tok in s.split(separator: " ", omittingEmptySubsequences: true).map(String.init) {
        let chars = Array(tok)
        guard let a = chars.firstIndex(where: { $0.isLetter }), let b = chars.lastIndex(where: { $0.isLetter }) else {
            out.append(tok)                                   // emoji, « ... », « 3/24 »...
            if tok.contains(where: { ".!?…".contains($0) }) { capital = true }
            continue
        }
        let pre = String(chars[..<a]), core = Array(chars[a...b]), post = String(chars[(b + 1)...])
        if words >= maxWords {
            // mot de trop : on ne garde que la fin de phrase (! ? emoji), collée au mot d'avant
            let keep = post.filter { !$0.isLetter && !$0.isNumber && $0 != "," && $0 != "'" && $0 != "’" && $0 != "*" }
            if !keep.isEmpty, !out.isEmpty { out[out.count - 1] += keep }
            continue
        }
        words += 1
        let letters = core.filter { $0.isLetter }
        let shout = letters.count >= 2 && letters.allSatisfy { $0.isUppercase }
        let longVowel = core.indices.dropFirst(2).contains { core[$0] == core[$0 - 1] && core[$0] == core[$0 - 2] }   // « Wiiii »
        // un mot composé (« coin-coin-coin ») garde ses tirets
        let parts = core.split(separator: "-").count
        var w = (0..<max(1, parts)).map { _ in Int.random(in: 0..<6) == 0 ? "couac" : (longVowel ? "coiiin" : "coin") }.joined(separator: "-")
        if shout { w = w.uppercased() } else if capital { w = w.prefix(1).uppercased() + w.dropFirst() }
        capital = post.contains { ".!?…".contains($0) }
        out.append(pre + w + post)
    }
    return out.joined(separator: " ")
}
