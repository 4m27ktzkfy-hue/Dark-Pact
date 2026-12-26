import SwiftUI

// MARK: - Категории достижений

enum AchievementCategory: String, CaseIterable, Identifiable, Codable {
    case sermon, flock, countries, raids, abyss, relics, sect, economy, media, themes, events, beyond, fool

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sermon: return "Проповедь"
        case .flock: return "Паства"
        case .countries: return "Страны"
        case .raids: return "Рейды"
        case .abyss: return "Бездна"
        case .relics: return "Реликвии"
        case .sect: return "Секта"
        case .economy: return "Экономика"
        case .media: return "СМИ"
        case .themes: return "Темы"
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
        case .raids: return "shield.fill"
        case .abyss: return "drop.fill"
        case .relics: return "shippingbox.fill"
        case .sect: return "person.3.fill"
        case .economy: return "banknote.fill"
        case .media: return "tv.fill"
        case .themes: return "paintpalette.fill"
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
    var trophies: Int = 0
    var essence: Int = 0

    var isEmpty: Bool {
        influence <= 0 && followers <= 0 && trophies <= 0 && essence <= 0
    }

    var text: String {
        var parts: [String] = []
        if influence > 0 { parts.append("+\(Fmt.n(influence)) влияния") }
        if followers > 0 { parts.append("+\(Fmt.n(followers)) учеников") }
        if trophies > 0 {
            let word = trophies == 1 ? "трофей" : (trophies >= 2 && trophies <= 4 ? "трофея" : "трофеев")
            parts.append("+\(trophies) \(word)")
        }
        if essence > 0 { parts.append("+\(essence) эссенции бездны") }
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

    var isRare: Bool { tier >= 5 }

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
                               reward: AchievementReward(influence: 1500, followers: 100),
                               rewardTitle: "Глас Пакта", rewardBadgeName: "Пламя алтаря"),
        AchievementCategoryDef(id: .flock, title: "Паства", symbol: "person.2.fill",
                               reward: AchievementReward(influence: 2000, followers: 300, trophies: 1),
                               rewardTitle: "Пастырь Тьмы", rewardBadgeName: "Печать паствы"),
        AchievementCategoryDef(id: .countries, title: "Страны", symbol: "map.fill",
                               reward: AchievementReward(influence: 3000, trophies: 2, essence: 1),
                               rewardTitle: "Покоритель земель", rewardBadgeName: "Клеймо земель"),
        AchievementCategoryDef(id: .raids, title: "Рейды", symbol: "shield.fill",
                               reward: AchievementReward(influence: 2500, trophies: 3, essence: 1),
                               rewardTitle: "Гроза сект", rewardBadgeName: "Щит налётчика"),
        AchievementCategoryDef(id: .abyss, title: "Бездна", symbol: "drop.fill",
                               reward: AchievementReward(influence: 2500, trophies: 2, essence: 2),
                               rewardTitle: "Сосуд Бездны", rewardBadgeName: "Капля бездны"),
        AchievementCategoryDef(id: .relics, title: "Реликвии", symbol: "shippingbox.fill",
                               reward: AchievementReward(influence: 2500, trophies: 2, essence: 2),
                               rewardTitle: "Хранитель святынь", rewardBadgeName: "Ларец реликвий"),
        AchievementCategoryDef(id: .sect, title: "Секта", symbol: "person.3.fill",
                               reward: AchievementReward(influence: 3000, followers: 200, trophies: 1, essence: 1),
                               rewardTitle: "Настоятель", rewardBadgeName: "Венец общины"),
        AchievementCategoryDef(id: .economy, title: "Экономика", symbol: "banknote.fill",
                               reward: AchievementReward(influence: 4000, trophies: 2, essence: 1),
                               rewardTitle: "Тёмный казначей", rewardBadgeName: "Печать казны"),
        AchievementCategoryDef(id: .media, title: "СМИ", symbol: "tv.fill",
                               reward: AchievementReward(influence: 2500, followers: 100, trophies: 1),
                               rewardTitle: "Владыка эфира", rewardBadgeName: "Эфирный знак"),
        AchievementCategoryDef(id: .themes, title: "Темы", symbol: "paintpalette.fill",
                               reward: AchievementReward(influence: 1500, trophies: 2, essence: 1),
                               rewardTitle: "Мастер облика", rewardBadgeName: "Кисть тьмы"),
        AchievementCategoryDef(id: .events, title: "События", symbol: "book.fill",
                               reward: AchievementReward(influence: 2500, followers: 50, trophies: 1, essence: 1),
                               rewardTitle: "Летописец", rewardBadgeName: "Перо летописи"),
        AchievementCategoryDef(id: .beyond, title: "Тот, кто за пределами", symbol: "eye.fill",
                               reward: AchievementReward(influence: 3000, trophies: 1, essence: 2),
                               rewardTitle: "Замеченный извне", rewardBadgeName: "Знак глаза"),
        AchievementCategoryDef(id: .fool, title: "Дурак", symbol: "suit.spade.fill",
                               reward: AchievementReward(influence: 2000, trophies: 2, essence: 1),
                               rewardTitle: "Дурак-триумфатор", rewardBadgeName: "Козырная карта"),
    ]

    private static let byID: [AchievementCategory: AchievementCategoryDef] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.id, $0) }
    )

    static func def(_ id: AchievementCategory) -> AchievementCategoryDef {
        byID[id] ?? all[0]
    }
}

// MARK: - Каталог из 200+ достижений

enum AchievementCatalog {
    private static let romans = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]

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

    // MARK: Генерация наград и последовательностей

    private static func influenceForTier(_ tier: Int) -> Double {
        switch tier {
        case 1: return 25
        case 2: return 60
        case 3: return 150
        case 4: return 400
        case 5: return 1000
        default: return 2500
        }
    }

    private static func followersForTier(_ tier: Int) -> Double {
        switch tier {
        case 1: return 3
        case 2: return 10
        case 3: return 25
        case 4: return 80
        case 5: return 250
        default: return 800
        }
    }

    private static func categoryIndex(_ category: AchievementCategory) -> Int {
        AchievementCategory.allCases.firstIndex(of: category) ?? 0
    }

    private static func rewardFor(category: AchievementCategory, index: Int, tier: Int) -> AchievementReward {
        switch (index + categoryIndex(category)) % 9 {
        case 3: return AchievementReward(followers: followersForTier(tier))
        case 5: return AchievementReward(trophies: tier >= 4 ? 2 : 1)
        case 8: return AchievementReward(essence: 1)
        default: return AchievementReward(influence: influenceForTier(tier))
        }
    }

    private static func tierFor(_ index: Int, _ count: Int) -> Int {
        guard count > 1 else { return 2 }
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
        legacyIDs: [Int: String] = [:],
        secretIndexes: Set<Int> = [],
        describe: @escaping (Double) -> String
    ) -> [AchievementDef] {
        targets.enumerated().map { index, target in
            let tier = tierFor(index, targets.count)
            let id = legacyIDs[index] ?? "\(category.rawValue)_\(prefix)_\(index + 1)"
            let name = "\(title) \(romans[min(index, romans.count - 1)])"
            return AchievementDef(
                id: id,
                category: category,
                name: name,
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
        reward: AchievementReward? = nil
    ) -> AchievementDef {
        AchievementDef(
            id: id,
            category: category,
            name: name,
            desc: desc,
            symbol: symbol,
            tier: tier,
            secret: secret,
            target: target,
            stat: stat,
            param: param,
            reward: reward ?? AchievementReward(influence: influenceForTier(tier))
        )
    }

    // MARK: Категории

    private static func build() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sermon()
        list += flock()
        list += countries()
        list += raids()
        list += abyss()
        list += relics()
        list += sect()
        list += economy()
        list += media()
        list += themes()
        list += events()
        list += beyond()
        list += fool()
        return list
    }

    private static func sermon() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.sermon, prefix: "taps", title: "Голос алтаря", symbol: "flame.fill",
                         targets: [1, 100, 1000, 5000, 25000, 100000, 500000],
                         stat: .taps, legacyIDs: [2: "taps1000"],
                         describe: { t in "Провести \(pretty(t)) проповедей." })
        list += sequence(.sermon, prefix: "tapValue", title: "Сила слова", symbol: "bolt.fill",
                         targets: [1, 10, 100, 1000, 10000, 100000],
                         stat: .tapValue, secretIndexes: [5],
                         describe: { t in "Довести силу одной проповеди до \(pretty(t))." })
        list += sequence(.sermon, prefix: "followerTap", title: "Слово, ведущее за собой", symbol: "person.badge.plus",
                         targets: [0.1, 1, 10, 100],
                         stat: .followersPerTap,
                         describe: { t in "Довести приток учеников за проповедь до \(pretty(t))." })
        list += sequence(.sermon, prefix: "rituals", title: "Обрядовая практика", symbol: "moon.stars.fill",
                         targets: [1, 10, 50],
                         stat: .rituals,
                         describe: { t in "Провести \(pretty(t)) обрядов." })
        return list
    }

    private static func flock() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.flock, prefix: "followers", title: "Собранная паства", symbol: "person.2.fill",
                         targets: [10, 50, 500, 5000, 50000, 500000, 5000000],
                         stat: .followers, legacyIDs: [1: "flock50"],
                         describe: { t in "Собрать \(pretty(t)) учеников одновременно." })
        list += sequence(.flock, prefix: "rate", title: "Поток душ", symbol: "arrow.up.right.circle.fill",
                         targets: [0.1, 1, 10, 100, 1000],
                         stat: .followersPerSecond,
                         describe: { t in "Довести приток учеников до \(pretty(t)) в секунду." })
        list += sequence(.flock, prefix: "gained", title: "Долгий призыв", symbol: "person.3.fill",
                         targets: [100, 10000, 1000000],
                         stat: .followersGained,
                         describe: { t in "Привести в секту \(pretty(t)) учеников за всё время." })
        list += sequence(.flock, prefix: "acolytes", title: "Служки у алтаря", symbol: "hand.raised.fill",
                         targets: [1, 10, 50],
                         stat: .acolytes,
                         describe: { t in "Нанять \(pretty(t)) служек." })
        list += sequence(.flock, prefix: "people", title: "Община", symbol: "house.fill",
                         targets: [1, 10],
                         stat: .sectPeople, secretIndexes: [1],
                         describe: { t in "Собрать в секте \(pretty(t)) человек." })
        return list
    }

    private static func countries() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.countries, prefix: "owned", title: "Знамя над землями", symbol: "map.fill",
                         targets: [1, 2, 4, 8, 12],
                         stat: .countries, legacyIDs: [0: "firstRegion"],
                         describe: { t in "Обратить стран: \(pretty(t))." })
        list += sequence(.countries, prefix: "captured", title: "Полная власть", symbol: "flag.fill",
                         targets: [1, 2, 5, 10],
                         stat: .capturedCountries, legacyIDs: [0: "firstCapture"],
                         describe: { t in "Полностью подчинить стран во всех сферах: \(pretty(t))." })
        list += sequence(.countries, prefix: "spheres", title: "Пакт в каждой сфере", symbol: "circle.hexagongrid.fill",
                         targets: [10, 100, 500, 2000],
                         stat: .spheresBought,
                         describe: { t in "Провести \(pretty(t)) операций в сферах стран." })
        list += sequence(.countries, prefix: "branches", title: "Сеть филиалов", symbol: "building.2.fill",
                         targets: [5, 25, 100, 250],
                         stat: .branches,
                         describe: { t in "Открыть \(pretty(t)) филиалов в городах." })
        list += sequence(.countries, prefix: "missions", title: "Дальние миссии", symbol: "airplane",
                         targets: [1, 4, 8, 12],
                         stat: .missionsDone,
                         describe: { t in "Завершить \(pretty(t)) миссий в чужие страны." })
        list += sequence(.countries, prefix: "cathedrals", title: "Великие соборы", symbol: "building.columns.fill",
                         targets: [1, 5, 10],
                         stat: .cathedralsBuilt, secretIndexes: [2],
                         describe: { t in "Возвести великих соборов: \(pretty(t))." })
        return list
    }

    private static func raids() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.raids, prefix: "wins", title: "Налётчик", symbol: "shield.fill",
                         targets: [1, 5, 25, 100, 500],
                         stat: .raidWins, legacyIDs: [0: "firstRaid"],
                         describe: { t in "Выиграть \(pretty(t)) рейдовых операций." })
        list += sequence(.raids, prefix: "defeated", title: "Разгром чужих алтарей", symbol: "flame.circle.fill",
                         targets: [1, 5, 15, 40],
                         stat: .raidDefeated,
                         describe: { t in "Разгромить чужие секты \(pretty(t)) раз." })
        list += sequence(.raids, prefix: "trophies", title: "Военная добыча", symbol: "diamond.fill",
                         targets: [1, 10, 50, 200],
                         stat: .trophies,
                         describe: { t in "Добыть \(pretty(t)) военных трофеев." })
        list += sequence(.raids, prefix: "power", title: "Гроза сект", symbol: "bolt.fill",
                         targets: [100, 10000, 1000000, 100000000],
                         stat: .raidPower, secretIndexes: [3],
                         describe: { t in "Довести силу рейда до \(pretty(t))." })
        list += sequence(.raids, prefix: "rewards", title: "Уникальные трофеи", symbol: "trophy.fill",
                         targets: [1, 4, 8],
                         stat: .raidUniqueRewards,
                         describe: { t in "Получить \(pretty(t)) уникальных наград за разгром сект." })
        list += sequence(.raids, prefix: "dossier", title: "Тайные осведомители", symbol: "eye.slash.fill",
                         targets: [3, 12, 24],
                         stat: .dossierAgents,
                         describe: { t in "Отправить \(pretty(t)) осведомителей в чужие секты." })
        return list
    }

    private static func abyss() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.abyss, prefix: "essence", title: "Эссенция бездны", symbol: "drop.fill",
                         targets: [1, 5, 25, 100, 500],
                         stat: .essence,
                         describe: { t in "Собрать \(pretty(t)) эссенции бездны." })
        list += sequence(.abyss, prefix: "blessings", title: "Древо бездны", symbol: "leaf.fill",
                         targets: [1, 3, 6, 9],
                         stat: .abyssBlessings,
                         describe: { t in "Открыть \(pretty(t)) благословений древа бездны." })
        list += sequence(.abyss, prefix: "floors", title: "Этажи тьмы", symbol: "door.left.hand.open",
                         targets: [1, 5, 10, 25, 50],
                         stat: .abyssFloors,
                         describe: { t in "Пройти \(pretty(t)) этажей испытаний бездны." })
        list += sequence(.abyss, prefix: "cycles", title: "Круги бездны", symbol: "arrow.triangle.2.circlepath",
                         targets: [1, 3, 10],
                         stat: .abyssCycles,
                         describe: { t in "Завершить \(pretty(t)) циклов испытаний бездны." })
        list += sequence(.abyss, prefix: "familiars", title: "Повелитель фамильяров", symbol: "pawprint.fill",
                         targets: [1, 5, 15, 30],
                         stat: .familiarLevels, secretIndexes: [3],
                         describe: { t in "Поднять суммарный уровень фамильяров до \(pretty(t))." })
        return list
    }

    private static func relics() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.relics, prefix: "relics", title: "Сокровища секты", symbol: "diamond.fill",
                         targets: [1, 4, 6, 8, 10],
                         stat: .relics, legacyIDs: [1: "relics4"],
                         describe: { t in "Собрать \(pretty(t)) реликвий." })
        list += sequence(.relics, prefix: "shrines", title: "Святыни реликвария", symbol: "shippingbox.fill",
                         targets: [1, 4, 8, 12],
                         stat: .shrines,
                         describe: { t in "Найти \(pretty(t)) святынь реликвария." })
        list += sequence(.relics, prefix: "filled", title: "Заполненный ларец", symbol: "square.grid.2x2.fill",
                         targets: [1, 2, 4],
                         stat: .reliquaryFilled,
                         describe: { t in "Заполнить слотов реликвария: \(pretty(t))." })
        list += sequence(.relics, prefix: "upgrades", title: "Сияние святынь", symbol: "sparkles",
                         targets: [1, 5, 12],
                         stat: .shrineUpgrades,
                         describe: { t in "Провести \(pretty(t)) усилений святынь." })
        list += sequence(.relics, prefix: "crypt", title: "Кузнец крипты", symbol: "hammer.fill",
                         targets: [1, 3, 6],
                         stat: .cryptLevels, secretIndexes: [2],
                         describe: { t in "Выковать \(pretty(t)) артефактов в крипте." })
        return list
    }

    private static func sect() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.sect, prefix: "rebirths", title: "Круг завершён", symbol: "arrow.triangle.2.circlepath",
                         targets: [1, 3, 10, 25],
                         stat: .rebirths, legacyIDs: [0: "firstRebirth"],
                         describe: { t in "Переродиться \(pretty(t)) раз." })
        list += sequence(.sect, prefix: "seals", title: "Печати Пакта", symbol: "checkmark.seal.fill",
                         targets: [1, 10, 50, 200],
                         stat: .seals,
                         describe: { t in "Заработать \(pretty(t)) печатей Пакта." })
        list += sequence(.sect, prefix: "prestige", title: "Власть над культом", symbol: "crown.fill",
                         targets: [1, 10, 25, 50],
                         stat: .prestigeLevels,
                         describe: { t in "Купить \(pretty(t)) уровней престижа." })
        list += sequence(.sect, prefix: "people", title: "Люди секты", symbol: "person.3.fill",
                         targets: [1, 5, 15, 30, 100],
                         stat: .sectPeople,
                         describe: { t in "Собрать в секте \(pretty(t)) человек." })
        list += sequence(.sect, prefix: "legates", title: "Наместники Пакта", symbol: "figure.walk",
                         targets: [1, 3, 6],
                         stat: .legates,
                         describe: { t in "Нанять \(pretty(t)) легатов Пакта." })
        list += sequence(.sect, prefix: "limit", title: "Стены растут", symbol: "building.columns.fill",
                         targets: [300, 1000, 3000],
                         stat: .sectLimit, secretIndexes: [2],
                         describe: { t in "Расширить предел секты до \(pretty(t)) человек." })
        return list
    }

    private static func economy() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.economy, prefix: "total", title: "Вся мощь культа", symbol: "sum",
                         targets: [1000, 100000, 10000000, 1000000000, 100000000000],
                         stat: .totalInfluence,
                         describe: { t in "Собрать \(pretty(t)) влияния за всё время." })
        list += sequence(.economy, prefix: "run", title: "Сила одного забега", symbol: "banknote.fill",
                         targets: [1_000_000, 10_000_000, 100_000_000, 1_000_000_000, 10_000_000_000],
                         stat: .runInfluence, legacyIDs: [0: "runMillion"],
                         describe: { t in "Собрать \(pretty(t)) влияния за один забег." })
        list += sequence(.economy, prefix: "income", title: "Поток богатства", symbol: "chart.line.uptrend.xyaxis",
                         targets: [1, 100, 10000, 1000000, 100000000],
                         stat: .income,
                         describe: { t in "Довести доход секты до \(pretty(t)) в секунду." })
        list += sequence(.economy, prefix: "buildings", title: "Каменный рост", symbol: "hammer.fill",
                         targets: [1, 4, 8],
                         stat: .buildingsDone,
                         describe: { t in "Достроить сооружений: \(pretty(t))." })
        list += sequence(.economy, prefix: "orders", title: "Сильные ордена", symbol: "shield.lefthalf.filled",
                         targets: [5, 15],
                         stat: .orderLevels, secretIndexes: [1],
                         describe: { t in "Укрепить ордена служителей до суммарного уровня \(pretty(t))." })
        return list
    }

    private static func media() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.media, prefix: "reach", title: "Голос в эфире", symbol: "tv.fill",
                         targets: [100, 1000, 10000, 100000, 1000000],
                         stat: .mediaReach, legacyIDs: [1: "mediaMogul"],
                         describe: { t in "Достичь медиа-охвата \(pretty(t))." })
        list += sequence(.media, prefix: "levels", title: "Империя СМИ", symbol: "radio.fill",
                         targets: [1, 10, 50, 120],
                         stat: .mediaLevels,
                         describe: { t in "Поднять суммарный уровень СМИ до \(pretty(t))." })
        list += sequence(.media, prefix: "outlets", title: "Собственные каналы", symbol: "dot.radiowaves.left.and.right",
                         targets: [1, 3, 5, 7],
                         stat: .mediaOwned,
                         describe: { t in "Запустить СМИ-каналов: \(pretty(t))." })
        list += sequence(.media, prefix: "stars", title: "Звёздная труппа", symbol: "star.fill",
                         targets: [1, 5, 20, 50],
                         stat: .starLevels, legacyIDs: [1: "starIcon"],
                         describe: { t in "Завербовать уровней звёзд: \(pretty(t))." })
        list += sequence(.media, prefix: "boost", title: "Сила слова в массы", symbol: "speaker.wave.2.fill",
                         targets: [1.5, 2.5, 4],
                         stat: .mediaBoost, secretIndexes: [2],
                         describe: { t in "Довести медиа-множитель до ×\(pretty(t))." })
        return list
    }

    private static func themes() -> [AchievementDef] {
        let themePairs: [(String, String)] = [
            ("crimsonPact", "Багровый Пакт"),
            ("ashBone", "Пепел и Кость"),
            ("venomSilk", "Ядовитый Шёлк"),
            ("frostObelisk", "Ледяной Обелиск"),
            ("goldenHorde", "Золотая Орда"),
            ("bloodMoon", "Кровавая Луна"),
            ("emberForge", "Пламенная Кузня"),
            ("abyssVoid", "Бездна"),
            ("plagueGarden", "Чумной Сад"),
            ("sunkenTemple", "Затонувший Храм"),
        ]
        var list: [AchievementDef] = []
        for (index, pair) in themePairs.enumerated() {
            let tier = min(4, 1 + index / 3)
            list.append(single(
                id: "themes_unlock_\(pair.0)",
                category: .themes,
                name: "Тема: \(pair.1)",
                desc: "Открыть тему оформления «\(pair.1)».",
                symbol: "paintpalette.fill",
                tier: tier,
                target: 1,
                stat: .themeUnlocked,
                param: pair.0,
                secret: false,
                reward: rewardFor(category: .themes, index: index, tier: tier)
            ))
        }
        for (index, pair) in themePairs.enumerated() {
            let tier = min(5, 1 + index / 2)
            list.append(single(
                id: "themes_select_\(pair.0)",
                category: .themes,
                name: "Облик: \(pair.1)",
                desc: "Выбрать тему оформления «\(pair.1)».",
                symbol: "paintbrush.fill",
                tier: tier,
                target: 1,
                stat: .themeSelected,
                param: pair.0,
                secret: index == themePairs.count - 1,
                reward: rewardFor(category: .themes, index: index + 10, tier: tier)
            ))
        }
        list.append(single(
            id: "themeMaster",
            category: .themes,
            name: "Мастер декора",
            desc: "Открыть три темы оформления.",
            symbol: "paintpalette.fill",
            tier: 3,
            target: 3,
            stat: .themesUnlocked,
            reward: rewardFor(category: .themes, index: 5, tier: 3)
        ))
        return list
    }

    private static func events() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.events, prefix: "events", title: "Виральные волны", symbol: "dot.radiowaves.left.and.right",
                         targets: [1, 10, 50, 200, 1000],
                         stat: .events,
                         describe: { t in "Пережить \(pretty(t)) виральных всплесков." })
        list += sequence(.events, prefix: "rituals", title: "Обрядовый круг", symbol: "moon.stars.fill",
                         targets: [1, 10, 50, 200],
                         stat: .rituals,
                         describe: { t in "Провести \(pretty(t)) обрядов." })
        list += sequence(.events, prefix: "time", title: "Время тьмы", symbol: "hourglass",
                         targets: [600, 3600, 21600, 86400, 604800],
                         stat: .playSeconds,
                         describe: { t in "Провести в секте \(Fmt.duration(t))." })
        list += sequence(.events, prefix: "sacrifices", title: "Дары алтарю", symbol: "flame.fill",
                         targets: [1, 10, 50],
                         stat: .counter, param: "sacrifices",
                         describe: { t in "Принести дары на жертвенник \(pretty(t)) раз." })
        list += sequence(.events, prefix: "market", title: "Покупатель тьмы", symbol: "cart.fill",
                         targets: [1, 10, 50],
                         stat: .counter, param: "marketBuys", secretIndexes: [2],
                         describe: { t in "Купить лотов на чёрном рынке: \(pretty(t))." })
        return list
    }

    private static func beyond() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.beyond, prefix: "interventions", title: "Замеченный", symbol: "eye.fill",
                         targets: [1, 5, 20, 50],
                         stat: .beyondInterventions,
                         describe: { t in "Пережить вмешательств Того, кто за пределами: \(pretty(t))." })
        list += sequence(.beyond, prefix: "whispers", title: "Странные послания", symbol: "bubble.left.fill",
                         targets: [1, 5, 25],
                         stat: .beyondWhispers,
                         describe: { t in "Получить странных посланий в летопись: \(pretty(t))." })
        list += sequence(.beyond, prefix: "accepted", title: "Принятый знак", symbol: "checkmark.seal.fill",
                         targets: [1, 3, 10],
                         stat: .beyondAccepted,
                         describe: { t in "Принять знак Того, кто за пределами: \(pretty(t)) раз." })
        list += sequence(.beyond, prefix: "turned", title: "Отвернувшийся", symbol: "arrow.uturn.backward",
                         targets: [1, 5],
                         stat: .beyondTurnedAway,
                         describe: { t in "Отвернуться от знака: \(pretty(t)) раз." })
        list += sequence(.beyond, prefix: "visits", title: "Визиты извне", symbol: "questionmark.circle.fill",
                         targets: [1, 5],
                         stat: .beyondVisits,
                         describe: { t in "Пережить визитов сущности: \(pretty(t))." })
        list.append(single(
            id: "beyond_attention_1",
            category: .beyond,
            name: "Полное внимание",
            desc: "Довести внимание Того, кто за пределами, до 100.",
            symbol: "eye.circle.fill",
            tier: 5,
            target: 100,
            stat: .beyondAttention,
            secret: true,
            reward: AchievementReward(influence: 1000, essence: 2)
        ))
        return list
    }

    private static func fool() -> [AchievementDef] {
        var list: [AchievementDef] = []
        list += sequence(.fool, prefix: "games", title: "За столом", symbol: "suit.spade.fill",
                         targets: [1, 5, 25, 100],
                         stat: .counter, param: "foolGames",
                         describe: { t in "Сыграть партий в «Дурака»: \(pretty(t))." })
        list += sequence(.fool, prefix: "wins", title: "Победитель", symbol: "crown.fill",
                         targets: [1, 5, 25, 50, 100],
                         stat: .counter, param: "foolWins",
                         describe: { t in "Выиграть партий в «Дурака»: \(pretty(t))." })
        list += sequence(.fool, prefix: "streak", title: "Серия побед", symbol: "flame.fill",
                         targets: [1, 3, 5, 10],
                         stat: .counter, param: "foolStreak", secretIndexes: [3],
                         describe: { t in "Довести серию побед в «Дураке» до \(pretty(t))." })
        list += sequence(.fool, prefix: "cards", title: "Битые карты", symbol: "rectangle.stack.fill",
                         targets: [10, 100, 500],
                         stat: .counter, param: "foolCardsBeaten",
                         describe: { t in "Побить карт в «Дураке»: \(pretty(t))." })
        return list
    }
}
