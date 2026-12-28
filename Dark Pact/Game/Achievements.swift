import SwiftUI

// MARK: - Категории достижений

enum AchievementCategory: String, CaseIterable, Identifiable, Codable {
    case sermon, flock, countries, relics, sect, economy, media, events, beyond, fool

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sermon: return "Проповедь"
        case .flock: return "Паства"
        case .countries: return "Страны"
        case .relics: return "Реликвии"
        case .sect: return "Секта"
        case .economy: return "Экономика"
        case .media: return "СМИ"
        case .events: return "События"
        case .beyond: return "Тот, кто за пределами"
        case .fool: return "Дурак"
        }
    }

    var symbol: String {
        switch self {
        case .sermon: return "flame.fill"
        case .flock: return "person.2.fill"
        case .countries: return "map.fill"
        case .relics: return "shippingbox.fill"
        case .sect: return "person.3.fill"
        case .economy: return "banknote.fill"
        case .media: return "tv.fill"
        case .events: return "book.fill"
        case .beyond: return "eye.fill"
        case .fool: return "suit.spade.fill"
        }
    }
}

// MARK: - Статистика для условий

enum AchievementStat: String {
    case taps, tapValue, followersPerTap, rituals
    case followers, followersPerSecond, followersGained, acolytes, sectPeople
    case countries, capturedCountries, spheresBought, branches, missionsDone, cathedralsBuilt
    case raidWins, raidDefeated, trophies, raidPower, raidUniqueRewards, dossierAgents
    case essence, abyssBlessings, abyssFloors, abyssCycles, familiarLevels
    case relics, shrines, reliquaryFilled, shrineUpgrades, cryptLevels
    case rebirths, seals, prestigeLevels, sectLimit, legates
    case totalInfluence, runInfluence, income, buildingsDone, orderLevels
    case mediaReach, mediaLevels, mediaOwned, starLevels, mediaBoost
    case events, playSeconds
    case themesUnlocked, themeUnlocked, themeSelected
    case counter
    case beyondInterventions, beyondWhispers, beyondAccepted, beyondTurnedAway, beyondVisits, beyondAttention
}

// MARK: - Награды

struct AchievementReward: Equatable {
    var influence: Double = 0
    var followers: Double = 0
    var usdt: Double = 0
    var relicID: String? = nil

    var isEmpty: Bool {
        influence <= 0 && followers <= 0 && usdt <= 0 && relicID == nil
    }

    var text: String {
        var parts: [String] = []
        if influence > 0 { parts.append("+\(Fmt.n(influence)) влияния") }
        if followers > 0 { parts.append("+\(Fmt.n(followers)) учеников") }
        if usdt > 0 { parts.append("+\(Fmt.rate(usdt)) USDT") }
        if let relicID, let id = RelicID(rawValue: relicID), let def = RelicDef.def(id) {
            parts.append("реликвия «\(def.name)»")
        }
        return parts.isEmpty ? "—" : parts.joined(separator: " · ")
    }
}

// MARK: - Описание достижения

struct AchievementDef: Identifiable {
    let id: String
    let category: AchievementCategory
    let name: String
    let desc: String
    let symbol: String
    let tier: Int
    let secret: Bool
    let target: Double
    let stat: AchievementStat
    let param: String?
    let reward: AchievementReward

    var isRare: Bool { tier >= 4 }

    @MainActor
    func value(in game: GameState) -> Double {
        game.achievementStatValue(stat, param: param)
    }

    @MainActor
    func isMet(_ game: GameState) -> Bool {
        value(in: game) >= target
    }

    @MainActor
    func progressFraction(_ game: GameState) -> Double {
        guard target > 0 else { return 1 }
        return min(1, max(0, value(in: game) / target))
    }

    @MainActor
    func progressText(_ game: GameState) -> String {
        "\(AchievementCatalog.pretty(value(in: game))) / \(AchievementCatalog.pretty(target))"
    }

    var rewardText: String { reward.text }
}

struct AchievementCategoryDef: Identifiable {
    let id: AchievementCategory
    let title: String
    let symbol: String
    let reward: AchievementReward
    let rewardTitle: String
    let rewardBadgeName: String

    var rewardText: String {
        "\(reward.text) · титул «\(rewardTitle)» · значок «\(rewardBadgeName)»"
    }

    static let all: [AchievementCategoryDef] = [
        AchievementCategoryDef(id: .sermon, title: "Проповедь", symbol: "flame.fill",
                               reward: AchievementReward(influence: 25_000, usdt: 15),
                               rewardTitle: "Глас Пакта", rewardBadgeName: "Пламя алтаря"),
        AchievementCategoryDef(id: .flock, title: "Паства", symbol: "person.2.fill",
                               reward: AchievementReward(influence: 40_000, followers: 200, usdt: 15),
                               rewardTitle: "Пастырь Тьмы", rewardBadgeName: "Печать паствы"),
        AchievementCategoryDef(id: .countries, title: "Страны", symbol: "map.fill",
                               reward: AchievementReward(influence: 80_000, usdt: 40),
                               rewardTitle: "Покоритель земель", rewardBadgeName: "Клеймо земель"),
        AchievementCategoryDef(id: .relics, title: "Реликвии", symbol: "shippingbox.fill",
                               reward: AchievementReward(influence: 60_000, usdt: 30, relicID: "heart"),
                               rewardTitle: "Хранитель святынь", rewardBadgeName: "Ларец реликвий"),
        AchievementCategoryDef(id: .sect, title: "Секта", symbol: "person.3.fill",
                               reward: AchievementReward(influence: 60_000, followers: 150, usdt: 30),
                               rewardTitle: "Настоятель", rewardBadgeName: "Венец общины"),
        AchievementCategoryDef(id: .economy, title: "Экономика", symbol: "banknote.fill",
                               reward: AchievementReward(influence: 120_000, usdt: 80),
                               rewardTitle: "Тёмный казначей", rewardBadgeName: "Печать казны"),
        AchievementCategoryDef(id: .media, title: "СМИ", symbol: "tv.fill",
                               reward: AchievementReward(influence: 50_000, followers: 100, usdt: 25),
                               rewardTitle: "Владыка эфира", rewardBadgeName: "Эфирный знак"),
        AchievementCategoryDef(id: .events, title: "События", symbol: "book.fill",
                               reward: AchievementReward(influence: 80_000, usdt: 50),
                               rewardTitle: "Летописец", rewardBadgeName: "Перо летописи"),
        AchievementCategoryDef(id: .beyond, title: "Тот, кто за пределами", symbol: "eye.fill",
                               reward: AchievementReward(influence: 80_000, usdt: 30, relicID: "eye"),
                               rewardTitle: "Замеченный извне", rewardBadgeName: "Знак глаза"),
        AchievementCategoryDef(id: .fool, title: "Дурак", symbol: "suit.spade.fill",
                               reward: AchievementReward(influence: 50_000, usdt: 60),
                               rewardTitle: "Дурак-триумфатор", rewardBadgeName: "Козырная карта"),
    ]

    private static let byID: [AchievementCategory: AchievementCategoryDef] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    static func def(_ id: AchievementCategory) -> AchievementCategoryDef {
        byID[id] ?? all[0]
    }
}

// MARK: - Каталог достижений: мало, но каждое — событие

enum AchievementCatalog {
    static let all: [AchievementDef] = build()

    private static let byID: [String: AchievementDef] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )
    private static let byCategory: [AchievementCategory: [AchievementDef]] = Dictionary(
        grouping: all, by: { $0.category }
    )

    static func def(_ id: String) -> AchievementDef? { byID[id] }

    static func categoryDef(_ id: AchievementCategory) -> AchievementCategoryDef {
        AchievementCategoryDef.def(id)
    }

    static func defs(in category: AchievementCategory) -> [AchievementDef] {
        byCategory[category] ?? []
    }

    static func pretty(_ value: Double) -> String {
        if value >= 1000 { return Fmt.n(value) }
        if value == value.rounded() { return String(Int(value)) }
        return Fmt.rate(value)
    }

    // MARK: Генерация наград

    private static func influenceForTier(_ tier: Int) -> Double {
        switch tier {
        case 1: return 500
        case 2: return 3_000
        case 3: return 20_000
        case 4: return 150_000
        default: return 1_000_000
        }
    }

    private static func followersForTier(_ tier: Int) -> Double {
        switch tier {
        case 1: return 60
        case 2: return 250
        case 3: return 1_500
        case 4: return 10_000
        default: return 80_000
        }
    }

    private static func usdtForTier(_ tier: Int) -> Double {
        switch tier {
        case 1: return 4
        case 2: return 12
        case 3: return 35
        case 4: return 110
        default: return 400
        }
    }

    private static func categoryIndex(_ category: AchievementCategory) -> Int {
        AchievementCategory.allCases.firstIndex(of: category) ?? 0
    }

    private static func rewardFor(category: AchievementCategory, index: Int, tier: Int) -> AchievementReward {
        switch (index + categoryIndex(category)) % 7 {
        case 2: return AchievementReward(followers: followersForTier(tier))
        case 4: return AchievementReward(usdt: usdtForTier(tier))
        case 6 where tier >= 4:
            let relicIDs = RelicID.allCases.filter { $0 != .worldCrown }
            let raw = relicIDs[(categoryIndex(category) + index) % relicIDs.count].rawValue
            return AchievementReward(influence: influenceForTier(tier) * 0.5, relicID: raw)
        default: return AchievementReward(influence: influenceForTier(tier))
        }
    }

    private static func tierFor(_ index: Int, _ count: Int) -> Int {
        guard count > 1 else { return 3 }
        return min(5, 1 + Int((Double(index) / Double(count - 1) * 4.0).rounded()))
    }

    private static func sequence(
        _ category: AchievementCategory,
        prefix: String,
        title: String,
        symbol: String,
        targets: [Double],
        stat: AchievementStat,
        param: String? = nil,
        secretIndexes: Set<Int> = [],
        describe: @escaping (Double) -> String
    ) -> [AchievementDef] {
        let romans = ["I", "II", "III", "IV", "V"]
        return targets.enumerated().map { index, target in
            let tier = tierFor(index, targets.count)
            return AchievementDef(
                id: "\(category.rawValue)_\(prefix)_\(index + 1)",
                category: category,
                name: "\(title) \(romans[min(index, romans.count - 1)])",
                desc: describe(target),
                symbol: symbol,
                tier: tier,
                secret: secretIndexes.contains(index),
                target: target,
                stat: stat,
                param: param,
                reward: rewardFor(category: category, index: index, tier: tier)
            )
        }
    }

    private static func single(
        id: String,
        category: AchievementCategory,
        name: String,
        desc: String,
        symbol: String,
        tier: Int,
        target: Double,
        stat: AchievementStat,
        param: String? = nil,
        secret: Bool = false,
        reward: AchievementReward
    ) -> AchievementDef {
        AchievementDef(id: id, category: category, name: name, desc: desc, symbol: symbol,
                       tier: tier, secret: secret, target: target, stat: stat,
                       param: param, reward: reward)
    }

    // MARK: Сборка

    private static func build() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sermon()
        list += flock()
        list += countries()
        list += relics()
        list += sect()
        list += economy()
        list += media()
        list += events()
        list += beyond()
        list += fool()
        return list
    }

    private static func sermon() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.sermon, prefix: "taps", title: "Голос алтаря", symbol: "flame.fill",
                         targets: [2_500, 25_000, 250_000, 2_000_000],
                         stat: .taps,
                         describe: { "Провести \(pretty($0)) проповедей." })
        list += sequence(.sermon, prefix: "tapValue", title: "Сила слова", symbol: "bolt.fill",
                         targets: [50, 5_000, 500_000],
                         stat: .tapValue, secretIndexes: [2],
                         describe: { "Довести силу одной проповеди до \(pretty($0))." })
        list += sequence(.sermon, prefix: "rituals", title: "Обрядовая практика", symbol: "moon.stars.fill",
                         targets: [25, 250, 1_000],
                         stat: .rituals,
                         describe: { "Провести \(pretty($0)) обрядов." })
        list += sequence(.sermon, prefix: "followerTap", title: "Слово, ведущее за собой", symbol: "person.badge.plus",
                         targets: [1, 50, 500],
                         stat: .followersPerTap,
                         describe: { "Довести приток учеников за проповедь до \(pretty($0))." })
        list.append(single(id: "sermon_final_word", category: .sermon, name: "Последняя проповедь",
                           desc: "Довести силу одной проповеди до 50 млн.", symbol: "infinity",
                           tier: 5, target: 50_000_000, stat: .tapValue, secret: true,
                           reward: AchievementReward(usdt: 500, relicID: RelicID.worldCrown.rawValue)))
        return list
    }

    private static func flock() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.flock, prefix: "followers", title: "Собранная паства", symbol: "person.2.fill",
                         targets: [1_000, 50_000, 1_000_000, 25_000_000],
                         stat: .followers,
                         describe: { "Собрать \(pretty($0)) учеников одновременно." })
        list += sequence(.flock, prefix: "rate", title: "Поток душ", symbol: "arrow.up.right.circle.fill",
                         targets: [10, 1_000, 100_000],
                         stat: .followersPerSecond,
                         describe: { "Довести приток учеников до \(pretty($0)) в секунду." })
        list += sequence(.flock, prefix: "gained", title: "Долгий призыв", symbol: "person.3.fill",
                         targets: [25_000, 2_000_000, 100_000_000],
                         stat: .followersGained,
                         describe: { "Привести в секту \(pretty($0)) учеников за всё время." })
        list += sequence(.flock, prefix: "acolytes", title: "Служки у алтаря", symbol: "hand.raised.fill",
                         targets: [10, 75, 250],
                         stat: .acolytes,
                         describe: { "Нанять \(pretty($0)) служек." })
        list.append(single(id: "flock_full_ten", category: .flock, name: "Десять избранных",
                           desc: "Собрать в секте полные десять человек.", symbol: "person.3.sequence.fill",
                           tier: 4, target: 10, stat: .sectPeople, secret: true,
                           reward: AchievementReward(influence: 100_000, followers: 500, usdt: 25)))
        return list
    }

    private static func countries() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.countries, prefix: "owned", title: "Знамя над землями", symbol: "map.fill",
                         targets: [2, 6, 12],
                         stat: .countries,
                         describe: { "Обратить стран: \(pretty($0))." })
        list += sequence(.countries, prefix: "captured", title: "Полная власть", symbol: "flag.fill",
                         targets: [1, 5, 10],
                         stat: .capturedCountries,
                         describe: { "Полностью подчинить стран во всех сферах: \(pretty($0))." })
        list += sequence(.countries, prefix: "spheres", title: "Пакт в каждой сфере", symbol: "circle.hexagongrid.fill",
                         targets: [50, 500, 2_500],
                         stat: .spheresBought,
                         describe: { "Провести \(pretty($0)) операций в сферах стран." })
        list += sequence(.countries, prefix: "branches", title: "Сеть филиалов", symbol: "building.2.fill",
                         targets: [20, 100, 300],
                         stat: .branches,
                         describe: { "Открыть \(pretty($0)) филиалов в городах." })
        list += sequence(.countries, prefix: "missions", title: "Дальние миссии", symbol: "airplane",
                         targets: [2, 6, 12],
                         stat: .missionsDone,
                         describe: { "Завершить \(pretty($0)) миссий в чужие страны." })
        list += sequence(.countries, prefix: "cathedrals", title: "Великие соборы", symbol: "building.columns.fill",
                         targets: [2, 6, 12],
                         stat: .cathedralsBuilt, secretIndexes: [2],
                         describe: { "Возвести великих соборов: \(pretty($0))." })
        return list
    }

    private static func relics() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.relics, prefix: "relics", title: "Сокровища секты", symbol: "diamond.fill",
                         targets: [2, 6, 10],
                         stat: .relics,
                         describe: { "Собрать \(pretty($0)) реликвий." })
        list += sequence(.relics, prefix: "shrines", title: "Святыни реликвария", symbol: "shippingbox.fill",
                         targets: [3, 8, 12],
                         stat: .shrines,
                         describe: { "Найти \(pretty($0)) святынь реликвария." })
        list += sequence(.relics, prefix: "filled", title: "Заполненный ларец", symbol: "square.grid.2x2.fill",
                         targets: [2, 4],
                         stat: .reliquaryFilled,
                         describe: { "Заполнить слотов реликвария: \(pretty($0))." })
        list += sequence(.relics, prefix: "upgrades", title: "Сияние святынь", symbol: "sparkles",
                         targets: [3, 10, 20],
                         stat: .shrineUpgrades,
                         describe: { "Провести \(pretty($0)) усилений святынь." })
        return list
    }

    private static func sect() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.sect, prefix: "rebirths", title: "Круг завершён", symbol: "arrow.triangle.2.circlepath",
                         targets: [1, 5, 20],
                         stat: .rebirths,
                         describe: { "Переродиться \(pretty($0)) раз." })
        list += sequence(.sect, prefix: "seals", title: "Печати Пакта", symbol: "checkmark.seal.fill",
                         targets: [10, 100, 500],
                         stat: .seals,
                         describe: { "Заработать \(pretty($0)) печатей Пакта." })
        list += sequence(.sect, prefix: "prestige", title: "Власть над культом", symbol: "crown.fill",
                         targets: [5, 30, 80],
                         stat: .prestigeLevels,
                         describe: { "Купить \(pretty($0)) уровней престижа." })
        list += sequence(.sect, prefix: "legates", title: "Наместники Пакта", symbol: "figure.walk",
                         targets: [2, 6],
                         stat: .legates,
                         describe: { "Нанять \(pretty($0)) легатов Пакта." })
        list += sequence(.sect, prefix: "buildings", title: "Каменный рост", symbol: "hammer.fill",
                         targets: [3, 6, 8],
                         stat: .buildingsDone,
                         describe: { "Достроить сооружений: \(pretty($0))." })
        list += sequence(.sect, prefix: "orders", title: "Сильные ордена", symbol: "shield.lefthalf.filled",
                         targets: [8, 20, 40],
                         stat: .orderLevels, secretIndexes: [2],
                         describe: { "Укрепить ордена служителей до суммарного уровня \(pretty($0))." })
        return list
    }

    private static func economy() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.economy, prefix: "total", title: "Вся мощь культа", symbol: "sum",
                         targets: [50_000, 5_000_000, 500_000_000, 50_000_000_000],
                         stat: .totalInfluence,
                         describe: { "Собрать \(pretty($0)) влияния за всё время." })
        list += sequence(.economy, prefix: "run", title: "Сила одного забега", symbol: "banknote.fill",
                         targets: [10_000_000, 1_000_000_000, 100_000_000_000],
                         stat: .runInfluence,
                         describe: { "Собрать \(pretty($0)) влияния за один забег." })
        list += sequence(.economy, prefix: "income", title: "Поток богатства", symbol: "chart.line.uptrend.xyaxis",
                         targets: [100, 100_000, 100_000_000],
                         stat: .income,
                         describe: { "Довести доход секты до \(pretty($0)) USDT в секунду." })
        list += sequence(.economy, prefix: "people", title: "Цена человека", symbol: "person.fill",
                         targets: [5, 10],
                         stat: .sectPeople, secretIndexes: [1],
                         describe: { "Собрать в секте \(pretty($0)) человек." })
        return list
    }

    private static func media() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.media, prefix: "reach", title: "Голос в эфире", symbol: "tv.fill",
                         targets: [1_000, 100_000, 10_000_000],
                         stat: .mediaReach,
                         describe: { "Достичь медиа-охвата \(pretty($0))." })
        list += sequence(.media, prefix: "levels", title: "Империя СМИ", symbol: "radio.fill",
                         targets: [20, 100, 300],
                         stat: .mediaLevels,
                         describe: { "Поднять суммарный уровень СМИ до \(pretty($0))." })
        list += sequence(.media, prefix: "outlets", title: "Собственные каналы", symbol: "dot.radiowaves.left.and.right",
                         targets: [2, 4, 7],
                         stat: .mediaOwned,
                         describe: { "Запустить СМИ-каналов: \(pretty($0))." })
        list += sequence(.media, prefix: "stars", title: "Звёздная труппа", symbol: "star.fill",
                         targets: [5, 30, 80],
                         stat: .starLevels,
                         describe: { "Завербовать уровней звёзд: \(pretty($0))." })
        list += sequence(.media, prefix: "boost", title: "Сила слова в массы", symbol: "speaker.wave.2.fill",
                         targets: [3, 8, 15],
                         stat: .mediaBoost, secretIndexes: [2],
                         describe: { "Довести медиа-множитель до ×\(pretty($0))." })
        return list
    }

    private static func events() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.events, prefix: "events", title: "Виральные волны", symbol: "dot.radiowaves.left.and.right",
                         targets: [10, 100, 1_000],
                         stat: .events,
                         describe: { "Пережить \(pretty($0)) виральных всплесков." })
        list += sequence(.events, prefix: "time", title: "Время тьмы", symbol: "hourglass",
                         targets: [4 * 3600.0, 24 * 3600.0, 7 * 86400.0],
                         stat: .playSeconds,
                         describe: { "Провести в секте \(Fmt.duration($0))." })
        list += sequence(.events, prefix: "sacrifices", title: "Дары алтарю", symbol: "flame.fill",
                         targets: [3, 30, 150],
                         stat: .counter, param: "sacrifices",
                         describe: { "Принести дары на жертвенник \(pretty($0)) раз." })
        list += sequence(.events, prefix: "market", title: "Покупатель тьмы", symbol: "cart.fill",
                         targets: [3, 30, 150],
                         stat: .counter, param: "marketBuys", secretIndexes: [2],
                         describe: { "Купить лотов на чёрном рынке: \(pretty($0))." })
        return list
    }

    private static func beyond() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.beyond, prefix: "interventions", title: "Замеченный", symbol: "eye.fill",
                         targets: [3, 15, 50],
                         stat: .beyondInterventions,
                         describe: { "Пережить вмешательств Того, кто за пределами: \(pretty($0))." })
        list += sequence(.beyond, prefix: "whispers", title: "Странные послания", symbol: "bubble.left.fill",
                         targets: [5, 25, 100],
                         stat: .beyondWhispers,
                         describe: { "Получить странных посланий в летопись: \(pretty($0))." })
        list += sequence(.beyond, prefix: "accepted", title: "Принятый знак", symbol: "checkmark.seal.fill",
                         targets: [2, 8, 25],
                         stat: .beyondAccepted,
                         describe: { "Принять знак Того, кто за пределами: \(pretty($0)) раз." })
        list += sequence(.beyond, prefix: "visits", title: "Визиты извне", symbol: "questionmark.circle.fill",
                         targets: [3, 10, 30],
                         stat: .beyondVisits,
                         describe: { "Пережить визитов сущности: \(pretty($0))." })
        list.append(single(id: "beyond_attention_1", category: .beyond, name: "Полное внимание",
                           desc: "Довести внимание Того, кто за пределами, до 100.",
                           symbol: "eye.circle.fill", tier: 4, target: 100, stat: .beyondAttention,
                           secret: true, reward: AchievementReward(usdt: 60, relicID: "eye")))
        return list
    }

    private static func fool() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.fool, prefix: "games", title: "За столом", symbol: "suit.spade.fill",
                         targets: [10, 100, 500],
                         stat: .counter, param: "foolGames",
                         describe: { "Сыграть партий в «Дурака»: \(pretty($0))." })
        list += sequence(.fool, prefix: "wins", title: "Победитель", symbol: "crown.fill",
                         targets: [10, 100, 500],
                         stat: .counter, param: "foolWins",
                         describe: { "Выиграть партий в «Дурака»: \(pretty($0))." })
        list += sequence(.fool, prefix: "streak", title: "Серия побед", symbol: "flame.fill",
                         targets: [5, 10, 20],
                         stat: .counter, param: "foolStreak", secretIndexes: [2],
                         describe: { "Довести серию побед в «Дураке» до \(pretty($0))." })
        list += sequence(.fool, prefix: "cards", title: "Битые карты", symbol: "rectangle.stack.fill",
                         targets: [200, 2_000, 10_000],
                         stat: .counter, param: "foolCardsBeaten",
                         describe: { "Побить карт в «Дураке»: \(pretty($0))." })
        return list
    }
}
