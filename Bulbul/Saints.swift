// Saints.swift — mode saints (option) : costumes du saint du jour
import Foundation

// MARK: - Costumes de saints

enum Head { case none, mitre(UInt32, UInt32), tiara, crown, veil(UInt32), hood(UInt32), helmet, pilgrim, candles, roses, zucchetto(UInt32) }
enum Garb { case none, cape(UInt32, Bool), habit(UInt32, UInt32), dominican, carmelite, robe(UInt32, UInt32), dalmatic(UInt32), chasuble(UInt32), cassock(UInt32), armor, royal(UInt32) }
enum Item { case none, key, book, sword, lily, rose, shell, palm, crosier, ferula, cross, candle, chalice, wheel, arrows, gridiron, banner, shamrock, heart, dove, jar, lamb, hammer, quill, xcross, lyre, rosary, star }
enum Emblem { case none, sun, heart, redCross, star }

struct Saint {
    let m: Int, d: Int
    let who: String
    let feast: String?
    let head: Head, garb: Garb, item: Item
    var emblem: Emblem = .none
    var wings = false
    var halo = true
    let line: String
}

func S(_ m: Int, _ d: Int, _ who: String, _ feast: String? = nil, _ head: Head, _ garb: Garb, _ item: Item,
       emblem: Emblem = .none, wings: Bool = false, halo: Bool = true, _ line: String) -> Saint {
    Saint(m: m, d: d, who: who, feast: feast, head: head, garb: garb, item: item, emblem: emblem, wings: wings, halo: halo, line: line)
}
let MITRE = Head.mitre(CREAM, GOLD)

let POPE = S(0, 0, "le Pape Minou", nil, MITRE, .cape(RED, true), .ferula, halo: false, "Que la paix soit avec toi 🕊️")

let SAINTS: [Saint] = [
    S(1, 1, "la Vierge Marie", "la fête de Marie, Mère de Dieu", .veil(BLUE), .robe(RED, BLUE), .rose, "Bonne année ! Que Marie veille sur toi 💙"),
    S(1, 2, "saint Basile", "la fête de saint Basile et saint Grégoire", MITRE, .chasuble(RED), .book, "Un grand docteur de l'Église 📖"),
    S(1, 3, "sainte Geneviève", nil, .veil(WHITEC), .robe(BLUE, SKY), .candle, "Sainte Geneviève, patronne de Paris 🗼"),
    S(1, 6, "un Roi mage", "l'Épiphanie", .crown, .royal(PURPLE), .star, "On suit l'étoile ! ⭐ Et on mange la galette 👑"),
    S(1, 17, "saint Antoine le Grand", nil, .hood(BROWN), .habit(BROWN, CREAM), .cross, "Le père des moines du désert 🏜️"),
    S(1, 20, "saint Sébastien", nil, .none, .none, .arrows, "Saint Sébastien, patron des sportifs 🏹"),
    S(1, 21, "sainte Agnès", nil, .roses, .robe(PINK, RED), .lamb, "Sainte Agnès et son petit agneau 🐑"),
    S(1, 24, "saint François de Sales", nil, MITRE, .chasuble(PURPLE), .quill, "Patron des journalistes et des écrivains ✍️"),
    S(1, 25, "saint Paul", "la Conversion de saint Paul", .none, .robe(RED, GREEN), .sword, "Sur le chemin de Damas... ✨"),
    S(1, 28, "saint Thomas d'Aquin", nil, .none, .dominican, .book, emblem: .sun, "Le docteur angélique ! Un vrai génie ☀️📖"),
    S(1, 31, "saint Jean Bosco", nil, .none, .cassock(BLACK), .book, "« Soyez toujours joyeux ! » 😸"),
    S(2, 2, "un enfant de chœur", "la Chandeleur", .none, .cassock(RED), .candle, "Chandeleur : des cierges et des crêpes ! 🕯️🥞"),
    S(2, 3, "saint Blaise", nil, MITRE, .chasuble(RED), .candle, "Saint Blaise protège les gorges 🕯️"),
    S(2, 5, "sainte Agathe", nil, .veil(RED), .robe(GREEN, RED), .palm, "Sainte Agathe, courageuse martyre de Sicile 🌿"),
    S(2, 10, "sainte Scholastique", nil, .veil(BLACK), .habit(BLACK, BLACK), .dove, "La sœur jumelle de saint Benoît 🕊️"),
    S(2, 11, "Notre-Dame de Lourdes", nil, .veil(WHITEC), .robe(WHITEC, SKY), .rosary, "« Je suis l'Immaculée Conception » 💙"),
    S(2, 14, "saint Valentin", nil, MITRE, .chasuble(RED), .heart, "Joyeuse Saint-Valentin ! 💘"),
    S(2, 22, "saint Pierre", "la Chaire de saint Pierre", .none, .robe(BLUE, GOLD), .key, "Tu es Pierre, et sur cette pierre... 🗝️"),
    S(3, 7, "sainte Perpétue", "la fête de sainte Perpétue et sainte Félicité", .veil(BROWNL), .robe(BLUE, BROWNL), .palm, "Courageuses jusqu'au bout 🌿"),
    S(3, 17, "saint Patrick", nil, .mitre(GREEN, GOLD), .chasuble(GREEN), .shamrock, "Le trèfle explique la Trinité ☘️"),
    S(3, 19, "saint Joseph", nil, .none, .robe(BROWN, GOLD), .lily, "Saint Joseph, papa de la Sainte Famille 🪚"),
    S(3, 25, "l'ange Gabriel", "l'Annonciation", .none, .robe(WHITEC, SKY), .lily, wings: true, "Je vous salue Marie, pleine de grâce... 👼"),
    S(4, 23, "saint Georges", nil, .helmet, .armor, .sword, emblem: .redCross, "Saint Georges terrasse le dragon ! 🐉⚔️"),
    S(4, 25, "saint Marc", nil, .none, .robe(RED, BLUE), .book, "Saint Marc et son lion 🦁📖"),
    S(4, 29, "sainte Catherine de Sienne", nil, .veil(BLACK), .dominican, .lily, "Patronne de l'Europe 🇪🇺"),
    S(5, 1, "saint Joseph artisan", nil, .none, .robe(BROWN, GOLD), .hammer, "Bonne fête du travail ! 🔨"),
    S(5, 3, "saint Philippe", "la fête de saint Philippe et saint Jacques", .none, .robe(GREEN, RED), .cross, "Deux apôtres pour le prix d'un ✝️"),
    S(5, 14, "saint Matthias", nil, .none, .robe(BLUE, RED), .book, "L'apôtre choisi au tirage au sort 🎲"),
    S(5, 22, "sainte Rita", nil, .veil(BLACK), .habit(BLACK, BLACK), .rose, "La sainte des causes désespérées 🌹"),
    S(5, 26, "saint Philippe Néri", nil, .none, .cassock(BLACK), .heart, "« Soyez bons, si vous le pouvez ! » 😄"),
    S(5, 30, "sainte Jeanne d'Arc", nil, .helmet, .armor, .banner, "Patronne de la France ! ⚔️🇫🇷"),
    S(5, 31, "la Vierge Marie", "la Visitation", .veil(BLUE), .robe(RED, BLUE), .rose, "Marie rend visite à sa cousine Élisabeth 💙"),
    S(6, 13, "saint Antoine de Padoue", nil, .hood(BROWN), .habit(BROWN, CREAM), .lily, "Tu as perdu un truc ? Demande à saint Antoine ! 🔎"),
    S(6, 24, "saint Jean-Baptiste", "la Nativité de saint Jean-Baptiste", .none, .robe(BROWNL, RED), .lamb, "Voici l'Agneau de Dieu ! 🐑"),
    S(6, 29, "saint Pierre", "la fête de saint Pierre et saint Paul", .none, .robe(BLUE, GOLD), .key, "Les deux colonnes de l'Église 🗝️⚔️"),
    S(7, 11, "saint Benoît", nil, .hood(BLACK), .habit(BLACK, BLACK), .book, "« Prie et travaille » 📖"),
    S(7, 22, "sainte Marie-Madeleine", nil, .veil(RED), .robe(GREEN, RED), .jar, "Premier témoin de la Résurrection ✨"),
    S(7, 25, "saint Jacques", nil, .pilgrim, .robe(BROWNL, BLUE), .shell, "Ultreïa ! En route pour Compostelle 🐚"),
    S(7, 26, "sainte Anne", "la fête de sainte Anne et saint Joachim", .veil(GREEN), .robe(RED, GREEN), .book, "Les grands-parents de Jésus 👵👴"),
    S(7, 29, "sainte Marthe", nil, .veil(BROWNL), .robe(BLUE, RED), .key, "La reine de l'hospitalité 🏠"),
    S(7, 31, "saint Ignace de Loyola", nil, .none, .cassock(BLACK), .book, "Pour la plus grande gloire de Dieu ✨"),
    S(8, 4, "saint Jean-Marie Vianney", nil, .none, .cassock(BLACK), .cross, "Le saint curé d'Ars, patron des prêtres ⛪"),
    S(8, 8, "saint Dominique", nil, .none, .dominican, .rosary, emblem: .star, "Le fondateur des Dominicains ⭐"),
    S(8, 10, "saint Laurent", nil, .none, .dalmatic(RED), .gridiron, "« Retourne-moi, ce côté est cuit ! » 🔥"),
    S(8, 11, "sainte Claire", nil, .veil(BLACK), .habit(BROWN, CREAM), .chalice, "Sainte Claire, amie de saint François 🕯️"),
    S(8, 15, "la Vierge Marie", "l'Assomption", .veil(BLUE), .robe(WHITEC, BLUE), .rose, "Marie monte au ciel ! 💙✨"),
    S(8, 20, "saint Bernard", nil, .hood(WHITEC), .habit(WHITEC, BLACK), .book, "Saint Bernard... comme le chien ! 🐕"),
    S(8, 25, "saint Louis", nil, .crown, .royal(BLUE), .cross, "Le roi saint Louis, sous son chêne 👑"),
    S(8, 27, "sainte Monique", nil, .veil(BLACK), .robe(BROWNL, BLACK), .book, "La maman patiente de saint Augustin 💛"),
    S(8, 28, "saint Augustin", nil, MITRE, .chasuble(RED), .book, emblem: .heart, "« Aime, et fais ce que tu veux » ❤️"),
    S(9, 3, "saint Grégoire le Grand", nil, .tiara, .cape(RED, true), .dove, halo: false, "Un pape, comme moi ! Et le chant grégorien 🎶"),
    S(9, 13, "saint Jean Chrysostome", nil, MITRE, .chasuble(GREEN), .book, "« Bouche d'or » : il parlait trop bien 🗣️"),
    S(9, 21, "saint Matthieu", nil, .none, .robe(GREEN, RED), .quill, "Collecteur d'impôts devenu évangéliste ✍️"),
    S(9, 27, "saint Vincent de Paul", nil, .none, .cassock(BLACK), .heart, "Le saint de la charité 🤝"),
    S(9, 29, "saint Michel archange", "la fête des archanges", .helmet, .armor, .sword, wings: true, "Qui est comme Dieu ? Saint Michel ! ⚔️👼"),
    S(9, 30, "saint Jérôme", nil, .zucchetto(RED), .cape(RED, false), .book, "Il a traduit toute la Bible ! 📜"),
    S(10, 1, "sainte Thérèse de Lisieux", nil, .veil(BLACK), .carmelite, .rose, "La petite voie... et une pluie de roses 🌹"),
    S(10, 2, "un ange gardien", "la fête des anges gardiens", .none, .robe(WHITEC, SKY), .star, wings: true, "Je suis ton ange gardien 👼"),
    S(10, 4, "saint François d'Assise", nil, .hood(BROWN), .habit(BROWN, CREAM), .dove, "Il parlait aux oiseaux... et aux chats ? 🐦"),
    S(10, 7, "Notre-Dame du Rosaire", nil, .veil(BLUE), .robe(RED, BLUE), .rosary, "Je vous salue Marie... 📿"),
    S(10, 15, "sainte Thérèse d'Avila", nil, .veil(BLACK), .carmelite, .quill, "« Que rien ne te trouble » 🕊️"),
    S(10, 18, "saint Luc", nil, .none, .robe(RED, GREEN), .book, "Patron des médecins et des peintres 🎨"),
    S(10, 22, "saint Jean-Paul II", nil, MITRE, .cape(RED, true), .ferula, "« N'ayez pas peur ! » 🙌"),
    S(10, 28, "saint Jude", "la fête de saint Simon et saint Jude", .none, .robe(GREEN, RED), .book, "Saint Jude, patron des causes perdues 🙏"),
    S(11, 1, "tous les saints à la fois", "la Toussaint", .none, .robe(WHITEC, GOLD), .palm, "Joyeuse Toussaint à tous les saints ! 😇"),
    S(11, 2, "un petit veilleur", "la commémoration des défunts", .none, .cassock(BLACK), .candle, "On prie pour ceux qu'on aime 🕯️"),
    S(11, 4, "saint Charles Borromée", nil, .zucchetto(RED), .cape(RED, true), .book, "Un cardinal tout dévoué 📖"),
    S(11, 11, "saint Martin", nil, .helmet, .armor, .sword, emblem: .redCross, "Il a partagé son manteau avec un pauvre 🧥"),
    S(11, 17, "sainte Élisabeth de Hongrie", nil, .crown, .royal(GREEN), .rose, "Le pain s'est changé en roses ! 🌹"),
    S(11, 22, "sainte Cécile", nil, .roses, .robe(RED, GOLD), .lyre, "Patronne des musiciens 🎶"),
    S(11, 25, "sainte Catherine d'Alexandrie", nil, .crown, .robe(RED, GREEN), .wheel, "Bonne fête aux Catherinettes ! 🎀"),
    S(11, 30, "saint André", nil, .none, .robe(GREEN, BLUE), .xcross, "Le premier apôtre appelé ✝️"),
    S(12, 3, "saint François-Xavier", nil, .none, .cassock(BLACK), .cross, "Le grand missionnaire, jusqu'au Japon ! 🌏"),
    S(12, 6, "saint Nicolas", nil, .mitre(RED, GOLD), .chasuble(RED), .crosier, "Saint Nicolas, le vrai Père Noël ! 🎅🍊"),
    S(12, 8, "la Vierge Marie", "l'Immaculée Conception", .veil(BLUE), .robe(WHITEC, BLUE), .lily, "Fête des Lumières à Lyon ! 🕯️"),
    S(12, 12, "Notre-Dame de Guadalupe", nil, .veil(TEAL), .robe(PINK, TEAL), .rose, "La Vierge apparue à Juan Diego 🌹"),
    S(12, 13, "sainte Lucie", nil, .candles, .robe(WHITEC, RED), .palm, "Sainte Lucie, la lumière en plein hiver 🕯️"),
    S(12, 14, "saint Jean de la Croix", nil, .hood(BROWN), .carmelite, .cross, "La nuit obscure... puis la lumière ✨"),
    S(12, 21, "saint Pierre Canisius", nil, .none, .cassock(BLACK), .book, "Docteur de l'Église et grand catéchiste 📖"),
    S(12, 23, "saint Jean de Kenty", nil, .none, .cassock(BLACK), .book, "Un prof d'université au grand cœur 🎓"),
    S(12, 24, "un berger de la crèche", "la veille de Noël", .hood(BROWNL), .robe(BROWNL, GREEN), .lamb, "Ce soir, on attend Jésus 🌟"),
    S(12, 25, "un ange de Noël", "Noël", .none, .robe(WHITEC, GOLD), .star, wings: true, "Gloria in excelsis Deo ! 🎶👼"),
    S(12, 26, "saint Étienne", nil, .none, .dalmatic(RED), .palm, "Le tout premier martyr ⭐"),
    S(12, 27, "saint Jean", "la fête de saint Jean l'Évangéliste", .none, .robe(GREEN, RED), .chalice, "L'apôtre que Jésus aimait 🦅"),
    S(12, 28, "un saint Innocent", "la fête des saints Innocents", .none, .robe(WHITEC, RED), .palm, "On prie pour tous les enfants 💛"),
    S(12, 29, "saint Thomas Becket", nil, MITRE, .chasuble(RED), .crosier, "L'archevêque de Cantorbéry ⛪"),
    S(12, 31, "saint Sylvestre", nil, .tiara, .cape(RED, true), .ferula, halo: false, "Un pape, comme moi ! Bonne fin d'année 🥂"),
]

// MARK: - Dessins des objets

let ITEMS: [Item: [String]] = [
    .key: [".GG.", "G..G", ".GG.", ".G..", ".G..", ".G..", ".GG.", ".G..", ".GG.", ".G.."],
    .book: ["rrrrrC", "rRGRRC", "rGGGRC", "rRGRRC", "rRGRRC", "rRRRRC", "rrrrrC"],
    .sword: [".S.", ".S.", ".S.", ".S.", ".S.", ".S.", ".S.", ".S.", ".S.", "GGG", ".b.", ".b.", ".G."],
    .lily: ["W...W", ".WYW.", "..W..", "..L..", ".LL..", "..L..", "..LL.", "..L..", "..L..", "..L.."],
    .rose: [".RR.", "RrRR", ".RR.", "..L.", ".LL.", "..L.", "..LL", "..L.", "..L."],
    .shell: [".CCCC.", "CcCcCC", "CcCcCc", ".CCCC.", "..CC.."],
    .palm: ["..L..", ".LlL.", "LLlLL", ".LlL.", "LLlLL", ".LlL.", "..l..", "..l..", "..l..", "..l..", "..l.."],
    .crosier: [".GGG.", "G...G", "G..GG", "....G", "....G", "....G", "....G", "....G", "....g", "....G", "....G", "....G", "....G", "....g", "....G", "....G"],
    .ferula: ["..G..", ".GGG.", "..G..", "..Y..", "..G..", "..G..", "..g..", "..G..", "..G..", "..G..", "..g..", "..G..", "..G..", "..G..", "..g.."],
    .cross: ["..B..", "BBBBB", "..B..", "..B..", "..B..", "..B..", "..B.."],
    .candle: ["..O..", ".OYO.", "..O..", ".WWW.", ".WWW.", ".WWw.", ".WWw.", "GGGGG"],
    .chalice: ["GGGGG", "GYGGg", ".GGg.", "..G..", "..G..", ".GGG."],
    .wheel: [".BBBB.", "BbBBbB", "BBbbBB", "BBbbBB", "BbBBbB", ".BBBB."],
    .arrows: ["S...S", ".B.B.", "..B..", ".B.B.", "R...R"],
    .gridiron: ["KKKKK", "K.K.K", "KKKKK", "K.K.K", "KKKKK", ".K.K."],
    .banner: ["bWWWW", "bWGWW", "bGGGW", "bWGWW", "bWWW.", "b....", "b....", "b....", "b....", "b....", "b....", "b...."],
    .shamrock: [".L.L.", "LLLLL", ".LLL.", "..L..", "..l..", ".l..."],
    .heart: ["...O...", "..OYO..", ".RR.RR.", "RRRRRRR", ".RRRRR.", "..RRR..", "...R..."],
    .dove: ["...WW.", "..WWWO", "WWWWW.", ".WWW.."],
    .jar: [".GG.", "CCCC", "CCCC", ".CC.", "CCCC", "CCCC", ".CC."],
    .lamb: [".WWWW...", "WWWWWWKK", "WWWWWWKK", ".WWWW...", ".K..K..."],
    .hammer: ["SSSS", "SSSS", ".B..", ".B..", ".B..", ".B..", ".B.."],
    .quill: ["..WW", ".WWW", ".WWw", "WWw.", "Ww..", "g..."],
    .xcross: ["B.....B", ".B...B.", "..B.B..", "...B...", "..B.B..", ".B...B.", "B.....B"],
    .lyre: ["G...G", "GwwwG", "GwwwG", ".GwG.", "..G.."],
    .rosary: [".bbb.", "b...b", "b...b", ".b.b.", "..b..", "..G..", ".GGG.", "..G.."],
    .star: ["..Y..", ".YYY.", "YYYYY", ".YYY.", ".Y.Y."],
]
