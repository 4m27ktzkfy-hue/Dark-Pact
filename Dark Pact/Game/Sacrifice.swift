import SwiftUI

// MARK: - Жертвенник: подношения и дары

enum SacrificeCostKind {
    case influence, usdt, followers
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
        SacrificeBoostDef(id: "incomePower", name: "Тёмное изобилие",
                          desc: "×2 ко всему доходу на 15 минут",
                          symbol: "chart.line.uptrend.xyaxis", multiplier: 2.0),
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
        SacrificePermanentDef(id: "incomePower", name: "Изобилие Пакта",
                              desc: "+5% ко всему доходу навсегда",
                              symbol: "chart.line.uptrend.xyaxis"),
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
            id: "usdt",
            name: "Подношение USDT",
            desc: "Звонкая монета, сложенная у подножия алтаря.",
            symbol: "dollarsign.circle.fill",
            costKind: .usdt,
            boost: SacrificeBoostDef.all[1],
            permanent: SacrificePermanentDef.all[1]),
        SacrificeOfferingDef(
            id: "followers",
            name: "Подношение паствой",
            desc: "Часть учеников остаётся у алтаря на ночную молитву.",
            symbol: "person.2.fill",
            costKind: .followers,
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
    static let usdtCostSeconds: Double = 90
    static let minUsdtCost: Double = 20
    static let followerCostShare: Double = 0.05
    static let minFollowerCost: Double = 5
    static let influenceCostSeconds: Double = 120
    static let minInfluenceCost: Double = 250
    static let powerBarMaxPercent: Double = 100
}
