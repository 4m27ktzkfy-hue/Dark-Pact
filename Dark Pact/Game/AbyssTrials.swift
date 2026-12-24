import SwiftUI

// MARK: - Испытания бездны: этажи тьмы

struct AbyssFloorDef: Identifiable {
    let index: Int
    let name: String
    let desc: String
    let symbol: String
    let tint: Color
    let glyph: [String]
    let basePower: Double
    let essenceCost: Int
    let baseReward: Double
    let essenceReward: Int
    let trophyReward: Int

    var id: Int { index }

    static func def(_ index: Int) -> AbyssFloorDef? {
        all.first(where: { $0.index == index })
    }

    static let all: [AbyssFloorDef] = [
        AbyssFloorDef(index: 0, name: "Врата шёпота",
                      desc: "Порог бездны. За дверью слышны голоса тех, кто уже не вернулся.",
                      symbol: "door.left.hand.open", tint: .inkAmber,
                      glyph: [
                          "..#####..",
                          ".#######.",
                          "##.....##",
                          "##..#..##",
                          "##..#..##",
                          "##..#..##",
                          "##..#..##",
                          "##.....##",
                          "#########",
                      ],
                      basePower: 10_000, essenceCost: 1, baseReward: 150_000,
                      essenceReward: 2, trophyReward: 1),
        AbyssFloorDef(index: 1, name: "Зал зеркал",
                      desc: "Тысяча отражений смотрит, как ты проходишь. Не всем отражениям это нравится.",
                      symbol: "rectangle.on.rectangle.angled", tint: .inkAmberHi,
                      glyph: [
                          "....#....",
                          "...###...",
                          "..#b#b#..",
                          ".#b###b#.",
                          "##b###b##",
                          ".#b###b#.",
                          "..#b#b#..",
                          "...###...",
                          "....#....",
                      ],
                      basePower: 60_000, essenceCost: 1, baseReward: 600_000,
                      essenceReward: 2, trophyReward: 1),
        AbyssFloorDef(index: 2, name: "Пепельный мост",
                      desc: "Мост из пепла висит над пустотой. Каждый шаг осыпается за спиной.",
                      symbol: "figure.walk", tint: .inkRedBright,
                      glyph: [
                          "#.......#",
                          "##.....##",
                          "#.#...#.#",
                          "#..#.#..#",
                          "#...b...#",
                          "#..#.#..#",
                          "#.#...#.#",
                          "##.....##",
                          "#########",
                      ],
                      basePower: 300_000, essenceCost: 2, baseReward: 3_000_000,
                      essenceReward: 3, trophyReward: 1),
        AbyssFloorDef(index: 3, name: "Логово теней",
                      desc: "Тени здесь густые, как смола. Они тянут руки к каждому живому.",
                      symbol: "moon.fill", tint: .inkPurple,
                      glyph: [
                          "##.....##",
                          "#.#...#.#",
                          "#..###..#",
                          ".#.#b#.#.",
                          "..#.#.#..",
                          ".#.#b#.#.",
                          "#..###..#",
                          "#.#...#.#",
                          "##.....##",
                      ],
                      basePower: 1_800_000, essenceCost: 2, baseReward: 15_000_000,
                      essenceReward: 3, trophyReward: 1),
        AbyssFloorDef(index: 4, name: "Трон бездны",
                      desc: "Сердце испытания. Здесь тьма сидит на троне и ждёт, кто осмелится подойти.",
                      symbol: "crown.fill", tint: .inkAmberHi,
                      glyph: [
                          "#...#...#",
                          "##..#..##",
                          "#.#.#.#.#",
                          "#..###..#",
                          "#########",
                          "##bb#bb##",
                          "#########",
                          ".#######.",
                          "..#####..",
                      ],
                      basePower: 10_000_000, essenceCost: 3, baseReward: 80_000_000,
                      essenceReward: 5, trophyReward: 2),
    ]
}

/// Итог пройденного этажа — показывается всплывающей карточкой.
struct AbyssTrialResult: Identifiable {
    let id = UUID()
    let floorName: String
    let influenceReward: Double
    let essenceReward: Int
    let trophyReward: Int
    let cycleReset: Bool
    let nextCycle: Int
}
