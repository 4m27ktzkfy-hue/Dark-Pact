import SwiftUI

// MARK: - Фамильяры бездны

enum FamiliarID: String, CaseIterable, Identifiable {
    case imp, raven, hound, serpent, cat, owl

    var id: String { rawValue }
}

enum FamiliarPayKind {
    case essence, trophies
}

enum FamiliarBonusKind {
    case tap, events, raid, essence, country, inquisition

    var title: String {
        switch self {
        case .tap: return "к силе тапа"
        case .events: return "к наградам событий"
        case .raid: return "к силе рейдов"
        case .essence: return "к эссенции за разгром сект"
        case .country: return "к доходу стран"
        case .inquisition: return "к шансу успеха дел инквизиции"
        }
    }
}

struct FamiliarDef: Identifiable {
    let id: FamiliarID
    let name: String
    let desc: String
    let symbol: String
    let bonus: FamiliarBonusKind
    let perLevel: Double
    let payKind: FamiliarPayKind
    let basePrice: Int
    let tint: Color
    let glyph: [String]

    let maxLevel = 5

    /// Цена следующего уровня (level — текущий уровень).
    func cost(forNextLevel level: Int) -> Int {
        basePrice * (level + 1)
    }

    func bonusPercent(level: Int) -> Double {
        perLevel * Double(level) * 100
    }

    func bonusText(level: Int) -> String {
        "+\(Fmt.n(bonusPercent(level: level), decimals: 1))% \(bonus.title)"
    }

    static func def(_ id: FamiliarID) -> FamiliarDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [FamiliarDef] = [
        FamiliarDef(id: .imp, name: "Бес",
                    desc: "Мелкий проказник шепчет слова прямо в уши. Каждый уровень даёт +10% к силе тапа.",
                    symbol: "flame.fill",
                    bonus: .tap, perLevel: 0.10, payKind: .essence, basePrice: 1,
                    tint: .inkRedBright,
                    glyph: [
                        "#.......#",
                        "##.....##",
                        ".#######.",
                        ".#b###b#.",
                        ".#######.",
                        "..#...#..",
                        ".#######.",
                        "..#...#..",
                        "..#...#..",
                    ]),
        FamiliarDef(id: .raven, name: "Ворон",
                    desc: "Разносит слухи быстрее ветра. Каждый уровень даёт +5% к наградам событий.",
                    symbol: "bird.fill",
                    bonus: .events, perLevel: 0.05, payKind: .trophies, basePrice: 2,
                    tint: .inkAmberHi,
                    glyph: [
                        "....#....",
                        "...###...",
                        "..#####..",
                        ".##b#b##.",
                        "..#####..",
                        "...#.#...",
                        "..#...#..",
                        ".#.....#.",
                        "#.......#",
                    ]),
        FamiliarDef(id: .hound, name: "Гончая",
                    desc: "Идёт по следу чужих сект без устали. Каждый уровень даёт +10% к силе рейдов.",
                    symbol: "dog.fill",
                    bonus: .raid, perLevel: 0.10, payKind: .essence, basePrice: 1,
                    tint: .inkRedBright,
                    glyph: [
                        ".##...##.",
                        "###...###",
                        ".#######.",
                        ".#b###b#.",
                        ".#######.",
                        "..#####..",
                        "..#####..",
                        "..#...#..",
                        ".##...##.",
                    ]),
        FamiliarDef(id: .serpent, name: "Змей",
                    desc: "Высасывает силу из разбитых алтарей. Каждый уровень даёт +15% к эссенции за разгром сект.",
                    symbol: "lizard.fill",
                    bonus: .essence, perLevel: 0.15, payKind: .essence, basePrice: 1,
                    tint: .inkAmber,
                    glyph: [
                        "..#####..",
                        ".##...##.",
                        ".#b###b#.",
                        ".##...##.",
                        "...###...",
                        "..#####..",
                        ".##...##.",
                        ".#.....#.",
                        ".#######.",
                    ]),
        FamiliarDef(id: .cat, name: "Кот",
                    desc: "Спит на сундуках и следит за порядком. Каждый уровень даёт +8% к доходу стран.",
                    symbol: "cat.fill",
                    bonus: .country, perLevel: 0.08, payKind: .trophies, basePrice: 2,
                    tint: .inkAmberHi,
                    glyph: [
                        "#.......#",
                        "##.....##",
                        ".#######.",
                        ".#b###b#.",
                        ".###b###.",
                        "..#####..",
                        "...###...",
                        "..#####..",
                        ".##...##.",
                    ]),
        FamiliarDef(id: .owl, name: "Сова",
                    desc: "Видит ересь раньше, чем она случится. Каждый уровень даёт +5% к шансу успеха дел инквизиции.",
                    symbol: "eye.fill",
                    bonus: .inquisition, perLevel: 0.05, payKind: .trophies, basePrice: 2,
                    tint: .inkBone,
                    glyph: [
                        ".##...##.",
                        "#########",
                        "#bb###bb#",
                        "#b#####b#",
                        "###.b.###",
                        ".#######.",
                        "..#####..",
                        "..##.##..",
                        "..#...#..",
                    ]),
    ]
}
