import SwiftUI

// MARK: - Ордена служителей

enum OrderID: String, CaseIterable, Identifiable {
    case inquisitors, missionaries, preachers

    var id: String { rawValue }
}

struct OrderDef: Identifiable {
    let id: OrderID
    let name: String
    let desc: String
    let symbol: String
    let tint: Color
    let bonusPerLevel: Double
    let bonusText: String
    let baseCost: Double
    let growth: Double
    let maxLevel: Int
    let membersPerLevel: Int

    func cost(_ level: Int) -> Double {
        ProgressionBalance.cost(base: baseCost, growth: growth, level: level)
    }

    func bonus(_ level: Int) -> Double {
        bonusPerLevel * Double(level)
    }

    func bonusLine(_ level: Int) -> String {
        "+\(Fmt.rate(bonus(level) * 100))% \(bonusText)"
    }

    func members(_ level: Int) -> Int {
        level * membersPerLevel
    }

    static func def(_ id: OrderID) -> OrderDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [OrderDef] = [
        OrderDef(id: .inquisitors, name: "Инквизиторы",
                 desc: "Их пламенные речи зажигают паству быстрее любого алтаря.",
                 symbol: "flame.fill", tint: .inkRedBright,
                 bonusPerLevel: 0.10, bonusText: "к силе проповеди",
                 baseCost: 1_500, growth: 1.40, maxLevel: 5, membersPerLevel: 25),
        OrderDef(id: .missionaries, name: "Миссионеры",
                 desc: "Обращают кварталы быстрее, чем ты успеваешь считать.",
                 symbol: "person.3.fill", tint: .inkAmber,
                 bonusPerLevel: 0.15, bonusText: "к ученикам в секунду",
                 baseCost: 2_200, growth: 1.40, maxLevel: 5, membersPerLevel: 25),
        OrderDef(id: .preachers, name: "Проповедники",
                 desc: "Их голос звучит громче, чем у самого алтаря.",
                 symbol: "flame.fill", tint: .inkAmberHi,
                 bonusPerLevel: 0.08, bonusText: "к силе проповеди",
                 baseCost: 1_000, growth: 1.40, maxLevel: 5, membersPerLevel: 25),
    ]
}
