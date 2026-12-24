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
                desc: "Небо наливается кровью, и каждая проповедь приносит вдвое больше. Доход секты ×2 на 10 минут.",
                shortResult: "доход ×2 на 10 минут",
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
                desc: "Тьма шепчет на языке, которого нет. Из глубины поднимается эссенция бездны: +1 эссенция.",
                shortResult: "эссенция бездны +1",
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
                desc: "Тень накрывает города, и слова проповеди звучат вдвое громче. Сила проповедей ×2 на 10 минут.",
                shortResult: "сила проповедей ×2 на 10 минут",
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
                desc: "Бездна требует добычи — и отдаёт военный трофей в казну: +1 трофей.",
                shortResult: "трофей +1",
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
