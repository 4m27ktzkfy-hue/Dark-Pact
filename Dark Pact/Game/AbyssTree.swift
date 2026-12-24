import SwiftUI

// MARK: - Ветви древа благословений бездны

enum AbyssBranch: String, CaseIterable, Identifiable {
    case rage, greed, mystery

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rage: return "ЯРОСТЬ"
        case .greed: return "АЛЧНОСТЬ"
        case .mystery: return "ТАЙНА"
        }
    }

    var subtitle: String {
        switch self {
        case .rage: return "Рейды"
        case .greed: return "Доход"
        case .mystery: return "Сферы"
        }
    }

    var tint: Color {
        switch self {
        case .rage: return .inkRedBright
        case .greed: return .inkAmberHi
        case .mystery: return .inkAmber
        }
    }

    var effectName: String {
        switch self {
        case .rage: return "к силе рейдов"
        case .greed: return "ко всему доходу"
        case .mystery: return "к эффективности операций в странах"
        }
    }
}

// MARK: - Благословения (девять узлов, по три ранга в ветви)

struct AbyssBlessingDef: Identifiable {
    let id: String
    let branch: AbyssBranch
    let rank: Int
    let name: String
    let flavor: String
    let symbol: String
    let effectValue: Double
    let essenceCost: Int
    let requires: String?

    var effectText: String {
        "+\(Fmt.rate(effectValue * 100))% \(branch.effectName)"
    }

    static func def(_ id: String) -> AbyssBlessingDef? {
        all.first(where: { $0.id == id })
    }

    static func defs(in branch: AbyssBranch) -> [AbyssBlessingDef] {
        all.filter { $0.branch == branch }.sorted { $0.rank < $1.rank }
    }

    static let all: [AbyssBlessingDef] = [
        AbyssBlessingDef(id: "rage1", branch: .rage, rank: 1, name: "Клык бездны",
                         flavor: "Первый укус тьмы делает отряды смелее.",
                         symbol: "flame.fill", effectValue: 0.15, essenceCost: 1, requires: nil),
        AbyssBlessingDef(id: "rage2", branch: .rage, rank: 2, name: "Жажда крови",
                         flavor: "Чем больше чужих сект пало, тем громче зов.",
                         symbol: "drop.fill", effectValue: 0.25, essenceCost: 2, requires: "rage1"),
        AbyssBlessingDef(id: "rage3", branch: .rage, rank: 3, name: "Гнев Пакта",
                         flavor: "Сам Пакт ведёт твои отряды в бой.",
                         symbol: "shield.fill", effectValue: 0.40, essenceCost: 3, requires: "rage2"),
        AbyssBlessingDef(id: "greed1", branch: .greed, rank: 1, name: "Медная жила",
                         flavor: "Бездна щедра к тем, кто умеет брать.",
                         symbol: "circle.fill", effectValue: 0.10, essenceCost: 1, requires: nil),
        AbyssBlessingDef(id: "greed2", branch: .greed, rank: 2, name: "Золотой поток",
                         flavor: "Влияние течёт рекой в твою казну.",
                         symbol: "banknote.fill", effectValue: 0.20, essenceCost: 2, requires: "greed1"),
        AbyssBlessingDef(id: "greed3", branch: .greed, rank: 3, name: "Сокровищница бездны",
                         flavor: "То, что попало сюда, уже никогда не вернётся.",
                         symbol: "crown.fill", effectValue: 0.35, essenceCost: 3, requires: "greed2"),
        AbyssBlessingDef(id: "mystery1", branch: .mystery, rank: 1, name: "Шёпот порогов",
                         flavor: "Стены стран начинают шептать твоё имя.",
                         symbol: "eye.fill", effectValue: 0.10, essenceCost: 1, requires: nil),
        AbyssBlessingDef(id: "mystery2", branch: .mystery, rank: 2, name: "Тропы тьмы",
                         flavor: "Твои люди проходят туда, где нет дверей.",
                         symbol: "key.fill", effectValue: 0.15, essenceCost: 2, requires: "mystery1"),
        AbyssBlessingDef(id: "mystery3", branch: .mystery, rank: 3, name: "Печать тайны",
                         flavor: "Ни одна сфера не укроется от взгляда бездны.",
                         symbol: "sparkles", effectValue: 0.25, essenceCost: 3, requires: "mystery2"),
    ]
}
