import SwiftUI

// MARK: - Знамения бездны

enum OmenID: String, CaseIterable, Identifiable {
    case bloodDawn, abyssWhisper, mapShadow, abyssHunger

    var id: String { rawValue }
}

struct OmenDef: Identifiable {
    let id: OmenID
    let name: String
    let desc: String
    let shortResult: String
    let symbol: String
    let tint: Color
    let glyph: [String]

    static func def(_ id: OmenID) -> OmenDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [OmenDef] = [
        OmenDef(id: .bloodDawn, name: "Кровавый рассвет",
                desc: "Небо наливается кровью, и казна Пакта наполняется разом. Разовый приток влияния.",
                shortResult: "приток влияния",
                symbol: "sunrise.fill", tint: .inkRedBright,
                glyph: [
                    "....#....",
                    ".#..#..#.",
                    "..#####..",
                    ".#######.",
                    "####b####",
                    "#########",
                    ".........",
                    "#########",
                    ".#.#.#.#.",
                ]),
        OmenDef(id: .abyssWhisper, name: "Шёпот бездны",
                desc: "Тьма шепчет на языке, которого нет, и в казну приходит USDT. Разовый приток 60 секунд дохода.",
                shortResult: "приток USDT",
                symbol: "waveform", tint: .inkAmber,
                glyph: [
                    ".........",
                    "..#####..",
                    ".#.....#.",
                    "#..###..#",
                    "#.#bbb#.#",
                    "#..###..#",
                    ".#.....#.",
                    "..#####..",
                    ".........",
                ]),
        OmenDef(id: .mapShadow, name: "Тень на карте",
                desc: "Тень накрывает города, и скрытые сборы стекаются в казну. Разовый приток влияния.",
                shortResult: "приток влияния",
                symbol: "map.fill", tint: .inkAmberHi,
                glyph: [
                    "#########",
                    "#...#...#",
                    "#.#.#.#.#",
                    "#..###..#",
                    "##..#..##",
                    "#..###..#",
                    "#.#.#.#.#",
                    "#...#...#",
                    "#########",
                ]),
        OmenDef(id: .abyssHunger, name: "Голод бездны",
                desc: "Бездна требует добычи — и приводит в секту новых учеников: +10% к текущей пастве.",
                shortResult: "новые ученики",
                symbol: "shield.fill", tint: .inkAmberHi,
                glyph: [
                    "#########",
                    "#.#...#.#",
                    "#...#...#",
                    "##.....##",
                    "#########",
                    ".#.###.#.",
                    "..#.#.#..",
                    "...###...",
                    "....#....",
                ]),
    ]
}
