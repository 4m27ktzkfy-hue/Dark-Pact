import SwiftUI

// MARK: - Жертвенник: подношения и дары

enum SacrificeCostKind {
    case influence, trophies, essence
}

enum SacrificeGiftKind: String, CaseIterable, Identifiable, Codable {
    case temporary, permanent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .temporary: return "Временный дар"
        case .permanent: return "Вечный дар"
        }
    }
}

struct SacrificeBoostDef: Identifiable {
    let id: String
    let name: String
    let desc: String
    let symbol: String
    let multiplier: Double

    static let all: [SacrificeBoostDef] = [
        SacrificeBoostDef(id: "raidPower", name: "Гнев Пакта",
                          desc: "×2 к силе рейдов на 15 минут",
                          symbol: "shield.fill", multiplier: 2.0),
        SacrificeBoostDef(id: "tapPower", name: "Огненная проповедь",
                          desc: "×2 к силе проповеди на 15 минут",
                          symbol: "flame.fill", multiplier: 2.0),
        SacrificeBoostDef(id: "followerIncome", name: "Тёмный урожай",
                          desc: "×2 к доходу учеников на 15 минут",
                          symbol: "person.2.fill", multiplier: 2.0),
    ]

    static func def(_ id: String) -> SacrificeBoostDef? {
        all.first(where: { $0.id == id })
    }
}

struct SacrificePermanentDef: Identifiable {
    let id: String
    let name: String
    let desc: String
    let symbol: String

    static let all: [SacrificePermanentDef] = [
        SacrificePermanentDef(id: "countryIncome", name: "Земли Пакта",
                              desc: "+5% к доходу стран навсегда",
                              symbol: "map.fill"),
        SacrificePermanentDef(id: "raidPower", name: "Закалка дружин",
                              desc: "+5% к силе рейдов навсегда",
                              symbol: "shield.fill"),
        SacrificePermanentDef(id: "followerIncome", name: "Шёпот бездны",
                              desc: "+5% к доходу учеников навсегда",
                              symbol: "moon.stars.fill"),
    ]

    static func def(_ id: String) -> SacrificePermanentDef? {
        all.first(where: { $0.id == id })
    }
}

struct SacrificeOfferingDef: Identifiable {
    let id: String
    let name: String
    let desc: String
    let symbol: String
    let costKind: SacrificeCostKind
    let boost: SacrificeBoostDef
    let permanent: SacrificePermanentDef

    static let all: [SacrificeOfferingDef] = [
        SacrificeOfferingDef(
            id: "influence",
            name: "Подношение влиянием",
            desc: "Отдай часть казны Пакту — алтарь примет дар и ответит.",
            symbol: "sparkles",
            costKind: .influence,
            boost: SacrificeBoostDef.all[0],
            permanent: SacrificePermanentDef.all[0]),
        SacrificeOfferingDef(
            id: "trophies",
            name: "Подношение трофеями",
            desc: "Военные трофеи, сложенные у подножия алтаря.",
            symbol: "diamond.fill",
            costKind: .trophies,
            boost: SacrificeBoostDef.all[1],
            permanent: SacrificePermanentDef.all[1]),
        SacrificeOfferingDef(
            id: "essence",
            name: "Подношение бездне",
            desc: "Капля эссенции бездны на чёрном камне алтаря.",
            symbol: "drop.fill",
            costKind: .essence,
            boost: SacrificeBoostDef.all[2],
            permanent: SacrificePermanentDef.all[2]),
    ]

    static func def(_ id: String) -> SacrificeOfferingDef? {
        all.first(where: { $0.id == id })
    }
}

enum SacrificeRule {
    static let boostDuration: TimeInterval = 15 * 60
    static let permanentBonus: Double = 0.05
    static let trophyCost = 2
    static let essenceCost = 1
    static let influenceCostSeconds: Double = 120
    static let minInfluenceCost: Double = 250
    static let powerBarMaxPercent: Double = 100
}
