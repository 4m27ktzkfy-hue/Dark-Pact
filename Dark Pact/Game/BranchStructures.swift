import SwiftUI

// MARK: - Структуры филиалов

enum BranchStructureID: String, CaseIterable, Identifiable, Codable {
    case parish, printing, radio, school, shelter

    var id: String { rawValue }
}

enum BranchStructureEffect {
    case branchIncome(Double)
    case sphere(SphereID, Double)
    case followers(Double)
    case rivalDefense(Double)

    var perLevelValue: Double {
        switch self {
        case .branchIncome(let value), .sphere(_, let value),
             .followers(let value), .rivalDefense(let value):
            return value
        }
    }

    func perLevelText() -> String {
        switch self {
        case .branchIncome(let value):
            return "+\(Fmt.rate(value * 100))% к доходу страны за уровень"
        case .sphere(let sphere, let value):
            return "+\(Fmt.rate(value * 100))% к бонусу сферы «\(SphereDef.def(sphere).name)» за уровень"
        case .followers(let value):
            return "+\(Fmt.rate(value * 100))% к притоку учеников за уровень"
        case .rivalDefense(let value):
            return "−\(Fmt.rate(value * 100))% к скорости соперника в стране за уровень (макс. −75%)"
        }
    }
}

struct BranchStructureDef: Identifiable {
    let id: BranchStructureID
    let name: String
    let flavor: String
    let symbol: String
    let maxLevel: Int
    /// Длительность развития каждого следующего уровня в секундах.
    let levelDurations: [TimeInterval]
    /// Доля от цены филиала за первый уровень.
    let costFactor: Double
    let costGrowth: Double
    let effect: BranchStructureEffect
    let accent: Color

    /// Сколько идёт развитие со текущего уровня `currentLevel` до следующего.
    func duration(fromLevel currentLevel: Int) -> TimeInterval {
        guard !levelDurations.isEmpty else { return 0 }
        let index = min(max(0, currentLevel), levelDurations.count - 1)
        return levelDurations[index]
    }

    static func def(_ id: BranchStructureID) -> BranchStructureDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [BranchStructureDef] = [
        BranchStructureDef(id: .parish, name: "Приход",
                           flavor: "Молельный дом, где каждого прихожанина знают по имени.",
                           symbol: "flame.fill", maxLevel: 5,
                           levelDurations: [2400, 4800, 9600, 19200, 28800],
                           costFactor: 0.60, costGrowth: 1.75,
                           effect: .branchIncome(0.03), accent: .inkAmberHi),
        BranchStructureDef(id: .printing, name: "Типография",
                           flavor: "Печатный станок не устаёт и не задаёт вопросов.",
                           symbol: "doc.text.fill", maxLevel: 4,
                           levelDurations: [3840, 7680, 14400, 28800],
                           costFactor: 0.70, costGrowth: 1.80,
                           effect: .sphere(.media, 0.005), accent: .inkAmber),
        BranchStructureDef(id: .radio, name: "Радиостанция",
                           flavor: "Голос Пакта звучит в каждом доме, даже выключенном.",
                           symbol: "radio.fill", maxLevel: 4,
                           levelDurations: [4800, 9600, 21600, 43200],
                           costFactor: 0.80, costGrowth: 1.80,
                           effect: .sphere(.faith, 0.005), accent: .inkRedBright),
        BranchStructureDef(id: .school, name: "Школа",
                           flavor: "Детей учат молиться раньше, чем говорить.",
                           symbol: "book.closed.fill", maxLevel: 5,
                           levelDurations: [2880, 5760, 12000, 24000, 43200],
                           costFactor: 0.75, costGrowth: 1.75,
                           effect: .followers(0.02), accent: .inkAmberHi),
        BranchStructureDef(id: .shelter, name: "Убежище",
                           flavor: "Толстые стены и тайные ходы — сопернику придётся попотеть.",
                           symbol: "shield.fill", maxLevel: 3,
                           levelDurations: [7200, 14400, 28800],
                           costFactor: 0.90, costGrowth: 1.90,
                           effect: .rivalDefense(0.08), accent: .inkRedBright),
    ]
}
