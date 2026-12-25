import SwiftUI

// MARK: - СМИ: медиаимперия

struct MediaOutletDef: Identifiable {
    let id: String
    let name: String
    let flavor: String
    let symbol: String
    let baseCost: Double
    let growth: Double
    let maxLevel: Int
    let reachPerLevel: Double
    let incomePerLevel: Double
    let boostPerLevel: Double
    let unlockAt: Double

    func cost(_ level: Int) -> Double {
        // Базовая цена — 100 секунд эталонного дохода этапа открытия.
        let balancedBase = ProgressionBalance.baseCost(unlockAt: unlockAt, seconds: 100)
        return ProgressionBalance.cost(base: balancedBase, growth: growth, level: level)
    }

    static let all: [MediaOutletDef] = [
        MediaOutletDef(id: "press", name: "Подпольная листовка",
                       flavor: "Тираж — с подвала. Влияние — на весь квартал.",
                       symbol: "doc.text.fill", baseCost: 3_000, growth: 2.10, maxLevel: 25,
                       reachPerLevel: 2, incomePerLevel: 0.4, boostPerLevel: 0.020, unlockAt: 1_500),
        MediaOutletDef(id: "radio", name: "Радиостанция",
                       flavor: "Ночной эфир слушают те, кто не спит. И те, кто боится.",
                       symbol: "radio.fill", baseCost: 25_000, growth: 2.15, maxLevel: 25,
                       reachPerLevel: 8, incomePerLevel: 1.5, boostPerLevel: 0.020, unlockAt: 12_000),
        MediaOutletDef(id: "paper", name: "Национальная газета",
                       flavor: "Утренний тираж промывает мозги лучше кофе.",
                       symbol: "newspaper.fill", baseCost: 200_000, growth: 2.20, maxLevel: 25,
                       reachPerLevel: 25, incomePerLevel: 5, boostPerLevel: 0.020, unlockAt: 90_000),
        MediaOutletDef(id: "tv", name: "Телеканал «Пакт-ТВ»",
                       flavor: "Эфир круглосуточный, совесть выключена.",
                       symbol: "tv.fill", baseCost: 2_000_000, growth: 2.25, maxLevel: 25,
                       reachPerLevel: 80, incomePerLevel: 18, boostPerLevel: 0.020, unlockAt: 800_000),
        MediaOutletDef(id: "social", name: "Социальная сеть",
                       flavor: "Лента, в которой нет ничего, кроме воли Пакта.",
                       symbol: "network", baseCost: 20_000_000, growth: 2.30, maxLevel: 25,
                       reachPerLevel: 250, incomePerLevel: 60, boostPerLevel: 0.025, unlockAt: 8_000_000),
        MediaOutletDef(id: "streaming", name: "Видеоплатформа",
                       flavor: "Рекомендации знают, что ты захочешь посмотреть завтра.",
                       symbol: "play.rectangle.fill", baseCost: 200_000_000, growth: 2.35, maxLevel: 25,
                       reachPerLevel: 800, incomePerLevel: 500, boostPerLevel: 0.025, unlockAt: 70_000_000),
        MediaOutletDef(id: "satellite", name: "Спутниковая сеть",
                       flavor: "Сигнал Пакта ловят даже в открытом океане.",
                       symbol: "antenna.radiowaves.left.and.right", baseCost: 2_000_000_000, growth: 2.40, maxLevel: 25,
                       reachPerLevel: 2_500, incomePerLevel: 3_000, boostPerLevel: 0.030, unlockAt: 700_000_000),
    ]

    static func def(_ id: String) -> MediaOutletDef? {
        all.first(where: { $0.id == id })
    }
}

// MARK: - Звёзды

struct StarDef: Identifiable {
    let id: String
    let name: String
    let flavor: String
    let symbol: String
    let baseCost: Double
    let growth: Double
    let maxLevel: Int
    let bonusPerLevel: Double
    let unlockAt: Double

    func cost(_ level: Int) -> Double {
        // Базовая цена — 110 секунд эталонного дохода этапа открытия.
        let balancedBase = ProgressionBalance.baseCost(unlockAt: unlockAt, seconds: 110)
        return ProgressionBalance.cost(base: balancedBase, growth: growth, level: level)
    }

    static let all: [StarDef] = [
        StarDef(id: "blogger", name: "Блогер-миллионник",
                flavor: "Утром — челлендж, вечером — проповедь.",
                symbol: "iphone", baseCost: 120_000, growth: 2.10, maxLevel: 10,
                bonusPerLevel: 0.030, unlockAt: 50_000),
        StarDef(id: "singer", name: "Эстрадная звезда",
                flavor: "Её новый хит — гимн Пакта в трёх куплетах.",
                symbol: "music.mic", baseCost: 600_000, growth: 2.15, maxLevel: 10,
                bonusPerLevel: 0.035, unlockAt: 250_000),
        StarDef(id: "actress", name: "Актриса экрана",
                flavor: "На вопрос о вере она загадочно улыбается.",
                symbol: "theatermasks.fill", baseCost: 2_500_000, growth: 2.20, maxLevel: 10,
                bonusPerLevel: 0.040, unlockAt: 1_000_000),
        StarDef(id: "athlete", name: "Чемпион арены",
                flavor: "После победы он всегда смотрит в одну сторону.",
                symbol: "figure.run", baseCost: 12_000_000, growth: 2.20, maxLevel: 10,
                bonusPerLevel: 0.045, unlockAt: 5_000_000),
        StarDef(id: "anchor", name: "Телеведущий",
                flavor: "Вечерние новости начинаются с его улыбки.",
                symbol: "mic.and.signal.meter.fill", baseCost: 50_000_000, growth: 2.25, maxLevel: 10,
                bonusPerLevel: 0.050, unlockAt: 20_000_000),
        StarDef(id: "preacher", name: "Телепроповедник",
                flavor: "Собирает стадионы и не задаёт неудобных вопросов.",
                symbol: "megaphone.fill", baseCost: 200_000_000, growth: 2.30, maxLevel: 10,
                bonusPerLevel: 0.055, unlockAt: 80_000_000),
        StarDef(id: "politician", name: "Тайный советник",
                flavor: "Его лицо не показывают по телевизору — только его решения.",
                symbol: "person.crop.circle.fill", baseCost: 900_000_000, growth: 2.30, maxLevel: 10,
                bonusPerLevel: 0.060, unlockAt: 300_000_000),
        StarDef(id: "icon", name: "Икона эпохи",
                flavor: "Её образ висит в каждом доме. И на каждом алтаре.",
                symbol: "star.circle.fill", baseCost: 4_000_000_000, growth: 2.35, maxLevel: 10,
                bonusPerLevel: 0.070, unlockAt: 1_000_000_000),
    ]

    static func def(_ id: String) -> StarDef? {
        all.first(where: { $0.id == id })
    }
}
