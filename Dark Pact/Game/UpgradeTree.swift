import SwiftUI

// MARK: - Единая балансная кривая

/// Единый балансный ориентир для всей игры:
/// — доход растёт не быстрее ×2 за 30–45 минут игры;
/// — следующая покупка стоит часы текущего дохода USDT (от минут в начале до суток в финале);
/// — цены остальных систем пересчитаны под этот медленный темп;
/// — полное прохождение рассчитано на месяц и больше активной игры.
enum ProgressionBalance {
    /// Мягкий рост цены уровня: 1,30–1,45 вместо прежних 1,55–1,90.
    static let minGrowth = 1.30
    static let maxGrowth = 1.45
    static let targetDoubleMinutes = 40.0
    static let minPurchaseSeconds = 90.0
    static let maxPurchaseSeconds = 240.0
    static let minBaseCost = 0.5
    /// Множительные эффекты ветви дороже плоских прибавок.
    static let multiplierPriceFactor = 1.35
    /// Масштаб фиксированных USDT-цен и доходов соперника и т.п.
    static let moneyScale = 0.03

    /// Растяжка цены улучшения по этапам игры: чем позже открывается ветвь,
    /// тем больше часов дохода стоит каждый уровень. Так первые шаги занимают
    /// минуты, средняя игра — дни, а финал — недели.
    static func upgradeTimeScale(unlockAt: Double) -> Double {
        switch unlockAt {
        case ..<1_000: return 2.2
        case ..<50_000: return 4
        case ..<1_000_000: return 8
        case ..<50_000_000: return 14
        case ..<1_000_000_000: return 22
        case ..<50_000_000_000: return 34
        default: return 48
        }
    }

    /// Эталонный доход этапа (USDT/с) на единицу накопленного влияния.
    /// Подобран под медленную кривую: доход растёт примерно вдвое за 40 минут.
    private static let incomePerTotalInfluence = 0.00055
    /// Минимальный эталонный доход, чтобы ранние цены не обнулялись.
    private static let minReferenceIncome = 0.05

    /// Эталонный доход в секунду на этапе, когда накоплено `total` влияния.
    static func referenceIncome(forTotalInfluence total: Double) -> Double {
        max(minReferenceIncome, max(0, total) * incomePerTotalInfluence)
    }

    /// Базовая цена первой покупки на данном пороге открытия:
    /// 90–240 секунд эталонного дохода этого этапа.
    static func baseCost(unlockAt: Double, seconds: Double) -> Double {
        let clampedSeconds = min(maxPurchaseSeconds, max(minPurchaseSeconds, seconds))
        let base = referenceIncome(forTotalInfluence: unlockAt) * clampedSeconds
        return max(minBaseCost, ceil(base))
    }

    static func clampedGrowth(_ growth: Double) -> Double {
        min(maxGrowth, max(minGrowth, growth))
    }

    /// Цена уровня — чистая экспонента base * growth^level,
    /// без дополнительного множителя 1,65 после второго уровня.
    static func cost(base: Double, growth: Double, level: Int) -> Double {
        ceil(base * pow(clampedGrowth(growth), Double(max(0, level))))
    }

    /// Минимальная цена покупки в USDT (чтобы старт с нулевым доходом не был бесплатным).
    static let minUsdtPrice = 0.5

    /// Цена в USDT по времени текущего дохода.
    static func usdtPrice(seconds: Double, income: Double, floor: Double = minUsdtPrice) -> Double {
        max(floor, max(0, income) * seconds)
    }
}

// MARK: - Категории улучшений

enum UpgradeCategory: String, CaseIterable, Identifiable {
    case sermon, flock, media, shadow, world, cult, passive

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sermon: return "ПРОПОВЕДЬ"
        case .flock: return "ПАСТВА"
        case .media: return "СМИ"
        case .shadow: return "ТАЙНЫЕ ДЕЛА"
        case .world: return "МИР"
        case .cult: return "КУЛЬТ"
        case .passive: return "ПАССИВНЫЙ ДОХОД"
        }
    }

    var shortTitle: String {
        switch self {
        case .sermon: return "Проповедь"
        case .flock: return "Паства"
        case .media: return "СМИ"
        case .shadow: return "Тайное"
        case .world: return "Мир"
        case .cult: return "Культ"
        case .passive: return "Пассив"
        }
    }

    var symbol: String {
        switch self {
        case .sermon: return "flame.fill"
        case .flock: return "person.2.fill"
        case .media: return "antenna.radiowaves.left.and.right"
        case .shadow: return "moon.fill"
        case .world: return "map.fill"
        case .cult: return "crown.fill"
        case .passive: return "hourglass"
        }
    }

    var tint: Color {
        switch self {
        case .sermon: return .inkAmber
        case .flock: return .inkRedBright
        case .media: return .inkBone
        case .shadow: return .inkRed
        case .world: return .inkAmberHi
        case .cult: return .inkAmber
        case .passive: return .inkAmberHi
        }
    }

    /// Единый мягкий рост цены уровня (1,30–1,45).
    var priceGrowth: Double {
        switch self {
        case .sermon: return 1.32
        case .flock: return 1.32
        case .media: return 1.36
        case .shadow: return 1.40
        case .world: return 1.38
        case .cult: return 1.43
        case .passive: return 1.45
        }
    }

    /// Сколько секунд эталонного дохода должна стоить первая покупка категории.
    var purchaseSeconds: Double {
        switch self {
        case .sermon: return 110
        case .flock: return 110
        case .media: return 140
        case .shadow: return 170
        case .world: return 160
        case .cult: return 200
        case .passive: return 220
        }
    }
}

// MARK: - Эффекты улучшений

enum UpgradeCurrency: String, CaseIterable {
    case usdt, influence, both

    /// Короткая подпись валюты для кнопок покупки.
    var shortTitle: String {
        switch self {
        case .usdt: return "USDT"
        case .influence: return "ВЛИЯНИЕ"
        case .both: return "USDT+ВЛИЯНИЕ"
        }
    }

    /// Компактная подпись для узких строк.
    var compactTitle: String {
        switch self {
        case .usdt: return "USDT"
        case .influence: return "ВЛ."
        case .both: return "USDT+ВЛ."
        }
    }

    var symbolName: String {
        switch self {
        case .usdt: return "dollarsign.circle.fill"
        case .influence: return "flame.fill"
        case .both: return "arrow.triangle.2.circlepath"
        }
    }
}

enum UpgradeEffect {
    case tapAdd(Double)              // +X к силе проповеди за уровень
    case tapMult(Double)             // +X доли к силе проповеди за уровень (суммируется в ветви)
    case followerTapAdd(Double)      // +X учеников за проповедь за уровень
    case followerRateAdd(Double)     // +X учеников в секунду за уровень
    case followerIncomeAdd(Double)   // +X к доходу с ученика за уровень
    case followerIncomeMult(Double)  // +X доли к доходу учеников за уровень (суммируется в ветви)
    case allMult(Double)             // +X доли ко всему доходу за уровень (суммируется в ветви)
    case countryMult(Double)         // +X доли к доходу стран за уровень (суммируется в ветви)
    case acolyteMult(Double)         // +X доли к силе служек за уровень (суммируется в ветви)
    case eventRewardAdd(Double)      // +X к наградам всплесков за уровень (доля)
    case eventRateMul(Double)        // интервал всплесков ×X за уровень
    case ritualPowerMult(Double)     // +X доли к силе обрядов за уровень (суммируется в ветви)
    case raidPowerAdd(Double)        // +X к силе рейдов за уровень (доля)
    case sphereEfficiencyAdd(Double) // +X к эффективности операций в странах за уровень (доля)
    case mediaReachAdd(Double)       // +X к медиа-охвату за уровень
    case starPowerAdd(Double)        // +X к силе звёзд за уровень (доля)
    case costReduce(Double)          // -X к цене стран, филиалов и операций за уровень (доля)
    case influenceRateAdd(Double)    // +X пассивного влияния в секунду за уровень (без множителей)
    case templeDefenseAdd(Double)    // +X к шансу защиты храма от облавы за уровень (доля)
    case peopleLimitAdd(Int)         // +X к лимиту людей в секте за уровень

    /// Множительные эффекты ветви: складываются как 1 + сумма процентов
    /// и стоят дороже плоских прибавок.
    var isBranchMultiplier: Bool {
        switch self {
        case .tapMult, .followerIncomeMult, .allMult, .countryMult, .acolyteMult, .ritualPowerMult:
            return true
        default:
            return false
        }
    }

    /// Усиливает эффект улучшения, чтобы вложения ощутимо меняли игру.
    /// Ограничитель частоты всплесков и скидки растут мягче, чтобы не ломать баланс.
    func scaled(_ factor: Double) -> UpgradeEffect {
        switch self {
        case .tapAdd(let v): return .tapAdd(v * factor)
        case .tapMult(let v): return .tapMult(v * factor)
        case .followerTapAdd(let v): return .followerTapAdd(v * factor)
        case .followerRateAdd(let v): return .followerRateAdd(v * factor)
        case .followerIncomeAdd(let v): return .followerIncomeAdd(v * factor)
        case .followerIncomeMult(let v): return .followerIncomeMult(v * factor)
        case .allMult(let v): return .allMult(v * factor)
        case .countryMult(let v): return .countryMult(v * factor)
        case .acolyteMult(let v): return .acolyteMult(v * factor)
        case .eventRewardAdd(let v): return .eventRewardAdd(v * factor)
        case .eventRateMul(let v): return .eventRateMul(pow(v, min(factor, 1.5)))
        case .ritualPowerMult(let v): return .ritualPowerMult(v * factor)
        case .raidPowerAdd(let v): return .raidPowerAdd(v * factor)
        case .sphereEfficiencyAdd(let v): return .sphereEfficiencyAdd(v * factor)
        case .mediaReachAdd(let v): return .mediaReachAdd(v * factor)
        case .starPowerAdd(let v): return .starPowerAdd(v * factor)
        case .costReduce(let v): return .costReduce(v * min(factor, 2.0))
        case .influenceRateAdd(let v): return .influenceRateAdd(v * factor)
        case .templeDefenseAdd(let v): return .templeDefenseAdd(v * min(factor, 2.0))
        case .peopleLimitAdd(let v): return .peopleLimitAdd(max(1, Int((Double(v) * factor).rounded())))
        }
    }

    /// Короткое описание того, что даёт один уровень.
    func perLevelText() -> String {
        switch self {
        case .tapAdd(let v): return "Сила проповеди +\(Fmt.n(v)) за ур."
        case .tapMult(let v): return "Сила проповеди +\(Fmt.rate(v * 100))% за ур."
        case .followerTapAdd(let v): return "Учеников за проповедь +\(Fmt.rate(v)) за ур."
        case .followerRateAdd(let v): return "Учеников в секунду +\(Fmt.rate(v)) за ур."
        case .followerIncomeAdd(let v): return "Доход с ученика +\(Fmt.n(v)) за ур."
        case .followerIncomeMult(let v): return "Доход учеников +\(Fmt.rate(v * 100))% за ур."
        case .allMult(let v): return "Весь доход +\(Fmt.rate(v * 100))% за ур."
        case .countryMult(let v): return "Доход стран +\(Fmt.rate(v * 100))% за ур."
        case .acolyteMult(let v): return "Сила служек +\(Fmt.rate(v * 100))% за ур."
        case .eventRewardAdd(let v): return "Награды всплесков +\(Fmt.rate(v * 100))% за ур."
        case .eventRateMul(let v): return "Всплески чаще: интервал ×\(Fmt.rate(v)) за ур."
        case .ritualPowerMult(let v): return "Сила обрядов +\(Fmt.rate(v * 100))% за ур."
        case .raidPowerAdd(let v): return "Сила проповеди +\(Fmt.rate(v * 100))% за ур."
        case .sphereEfficiencyAdd(let v): return "Операции в странах +\(Fmt.rate(v * 100))% за ур."
        case .mediaReachAdd(let v): return "Медиа-охват +\(Fmt.n(v)) за ур."
        case .starPowerAdd(let v): return "Сила звёзд +\(Fmt.rate(v * 100))% за ур."
        case .costReduce(let v): return "Цены стран и операций −\(Fmt.rate(v * 100))% за ур."
        case .influenceRateAdd(let v): return "Влияние +\(Fmt.rate(v))/с за ур."
        case .templeDefenseAdd(let v): return "Весь доход +\(Fmt.rate(v * 100))% за ур."
        case .peopleLimitAdd(let v): return "Доход учеников +\(Fmt.rate(Double(v) * 100))% за ур."
        }
    }
}

// MARK: - Описание улучшения

struct UpgradeDef: Identifiable {
    let id: String
    let name: String
    let flavor: String
    let symbol: String
    let category: UpgradeCategory
    let effect: UpgradeEffect
    /// Базовая цена первого уровня: у стартовых улучшений — из данных,
    /// у остальных рассчитана от порога открытия под балансный ориентир.
    let baseCost: Double
    let maxLevel: Int
    let requires: String?
    let requiresLevel: Int
    let unlockAt: Double
    let currency: UpgradeCurrency

    var tint: Color { category.tint }

    /// Улучшения приносят в 3 раза больше пользы за уровень.
    static let effectScale: Double = 3.0
    /// Все улучшения стали заметно дешевле: прокачка идёт уровнями, а не рывками.
    static let costScale: Double = 0.45

    /// Мягкий рост цены уровня задаётся категорией: 1,30–1,45.
    var growth: Double { category.priceGrowth }

    init(id: String, name: String, flavor: String, symbol: String, category: UpgradeCategory,
         effect: UpgradeEffect, maxLevel: Int, requires: String? = nil, requiresLevel: Int = 0,
         unlockAt: Double, baseCost: Double = 45, currency: UpgradeCurrency? = nil) {
        self.id = id
        self.name = name
        self.flavor = flavor
        self.symbol = symbol
        self.category = category
        let rawEffect = effect
        self.effect = rawEffect.scaled(UpgradeDef.effectScale)
        self.maxLevel = maxLevel
        self.requires = requires
        self.requiresLevel = requiresLevel
        self.unlockAt = unlockAt
        if let currency {
            self.currency = currency
        } else if category == .passive {
            self.currency = .influence
        } else if rawEffect.isBranchMultiplier {
            self.currency = .both
        } else if category == .sermon || category == .flock {
            self.currency = .influence
        } else {
            self.currency = .usdt
        }
        let rawBase: Double
        if unlockAt > 0 {
            rawBase = ProgressionBalance.baseCost(unlockAt: unlockAt, seconds: category.purchaseSeconds)
        } else {
            rawBase = max(ProgressionBalance.minBaseCost, ceil(baseCost))
        }
        if rawEffect.isBranchMultiplier {
            self.baseCost = ceil(rawBase * ProgressionBalance.multiplierPriceFactor)
        } else {
            self.baseCost = rawBase
        }
    }

    func cost(level: Int) -> Double {
        ceil(ProgressionBalance.cost(base: baseCost, growth: growth, level: level) * UpgradeDef.costScale)
    }

    /// Диапазон цены уровня в секундах текущего дохода (90–240 секунд)
    /// до умножения на растяжку этапа `ProgressionBalance.upgradeTimeScale`.
    var priceSecondsRange: (min: Double, max: Double) {
        switch effect {
        case .tapMult, .followerIncomeMult, .allMult, .countryMult, .acolyteMult, .ritualPowerMult:
            return (170, 240)
        case .influenceRateAdd:
            return (220, 240)
        case .peopleLimitAdd, .templeDefenseAdd:
            return (180, 240)
        default:
            return (110, 210)
        }
    }

    /// Сколько секунд текущего дохода стоит следующий уровень
    /// с учётом растяжки этапа: от минут в начале до часов в финале.
    func priceSeconds(atLevel level: Int) -> Double {
        let frac = maxLevel > 0 ? min(1, max(0, Double(level) / Double(maxLevel))) : 0
        let range = priceSecondsRange
        let base = range.min + (range.max - range.min) * frac
        return base * ProgressionBalance.upgradeTimeScale(unlockAt: unlockAt)
    }

    var perLevelText: String { effect.perLevelText() }

    static let all: [UpgradeDef] = [
        // MARK: ПРОПОВЕДЬ — 3 параллельные ветви (плоская сила, ученики с проповеди, процент к силе)
        UpgradeDef(id: "sermon", name: "Пылающая проповедь",
                   flavor: "Слова, что жгут разум и наполняют казну.",
                   symbol: "flame.fill", category: .sermon, effect: .tapAdd(0.08),
                   maxLevel: 200, unlockAt: 0, baseCost: 45),
        UpgradeDef(id: "sermonEmber", name: "Тлеющие угли",
                   flavor: "Старые проповеди не гаснут — они тлеют под кожей.",
                   symbol: "flame", category: .sermon, effect: .followerTapAdd(0.001),
                   maxLevel: 150, unlockAt: 400),
        UpgradeDef(id: "sermonChoir", name: "Хор во тьме",
                   flavor: "Когда поют сотни голосов, сомнения не слышно.",
                   symbol: "music.note.list", category: .sermon, effect: .tapMult(0.03),
                   maxLevel: 50, unlockAt: 800),
        UpgradeDef(id: "sermonLitany", name: "Пепельная литания",
                   flavor: "Каждое слово — горсть пепла на языке.",
                   symbol: "book.closed.fill", category: .sermon, effect: .tapAdd(0.12),
                   maxLevel: 150, requires: "sermon", requiresLevel: 3, unlockAt: 20_000),
        UpgradeDef(id: "sermonBlood", name: "Кровавые слова",
                   flavor: "Имя, произнесённое с кровью на губах, звучит громче.",
                   symbol: "drop.fill", category: .sermon, effect: .followerTapAdd(0.0015),
                   maxLevel: 120, requires: "sermonEmber", requiresLevel: 3, unlockAt: 30_000),
        UpgradeDef(id: "sermonAbyss", name: "Слова бездны",
                   flavor: "Бездна отвечает эхом, и эхо приносит влияние.",
                   symbol: "eye.fill", category: .sermon, effect: .tapMult(0.04),
                   maxLevel: 50, requires: "sermonChoir", requiresLevel: 3, unlockAt: 40_000),
        UpgradeDef(id: "sermonHymn", name: "Гимн конца",
                   flavor: "Его поют перед каждым концом света.",
                   symbol: "music.quarternote.3", category: .sermon, effect: .tapAdd(1.0),
                   maxLevel: 150, requires: "sermonLitany", requiresLevel: 3, unlockAt: 2_000_000),
        UpgradeDef(id: "sermonCrown", name: "Венец проповеди",
                   flavor: "Корона из чужих обещаний.",
                   symbol: "crown.fill", category: .sermon, effect: .followerTapAdd(0.002),
                   maxLevel: 120, requires: "sermonBlood", requiresLevel: 3, unlockAt: 3_000_000),
        UpgradeDef(id: "sermonEcho", name: "Эхо в костях",
                   flavor: "Слова отскакивают от рёбер и возвращаются вдвойне.",
                   symbol: "wave.3.right", category: .sermon, effect: .tapMult(0.05),
                   maxLevel: 50, requires: "sermonAbyss", requiresLevel: 3, unlockAt: 4_500_000),

        // MARK: ПАСТВА — 4 ветви (ученики за тап, поток учеников, доход с ученика, % дохода учеников)
        UpgradeDef(id: "recruit", name: "Вербовка у алтаря",
                   flavor: "Слабые духом сами идут на свет свечей.",
                   symbol: "person.2.fill", category: .flock, effect: .followerTapAdd(0.001),
                   maxLevel: 150, unlockAt: 0, baseCost: 75),
        UpgradeDef(id: "internet", name: "Проповедь в интернете",
                   flavor: "Стримы и ролики: каждый просмотр — потенциальная душа.",
                   symbol: "antenna.radiowaves.left.and.right", category: .flock, effect: .followerRateAdd(0.0015),
                   maxLevel: 150, unlockAt: 300),
        UpgradeDef(id: "doctrine", name: "Глубокое учение",
                   flavor: "Ученики молятся даже во сне.",
                   symbol: "book.fill", category: .flock, effect: .followerIncomeAdd(0.001),
                   maxLevel: 150, unlockAt: 600),
        UpgradeDef(id: "flockTithe", name: "Десятина",
                   flavor: "Каждый отдаёт десятую часть — и благодарит.",
                   symbol: "percent", category: .flock, effect: .followerIncomeMult(0.03),
                   maxLevel: 50, unlockAt: 900),
        UpgradeDef(id: "flockSermon", name: "Уличные проповедники",
                   flavor: "Они стоят на углах и улыбаются слишком широко.",
                   symbol: "figure.walk", category: .flock, effect: .followerRateAdd(0.002),
                   maxLevel: 120, requires: "internet", requiresLevel: 3, unlockAt: 20_000),
        UpgradeDef(id: "flockCells", name: "Тайные ячейки",
                   flavor: "По три человека в каждом подвале — уже паства.",
                   symbol: "circle.hexagongrid.fill", category: .flock, effect: .followerTapAdd(0.0015),
                   maxLevel: 120, requires: "recruit", requiresLevel: 3, unlockAt: 30_000),
        UpgradeDef(id: "doctrineVoid", name: "Учение пустоты",
                   flavor: "Чем больше ученик смотрит в ничто, тем больше оно платит.",
                   symbol: "sparkles", category: .flock, effect: .followerIncomeAdd(0.0015),
                   maxLevel: 120, requires: "doctrine", requiresLevel: 3, unlockAt: 40_000),
        UpgradeDef(id: "flockBlood", name: "Кровные узы",
                   flavor: "Семья, связанная обрядом, крепче любой другой.",
                   symbol: "drop.triangle.fill", category: .flock, effect: .followerIncomeMult(0.035),
                   maxLevel: 50, requires: "flockTithe", requiresLevel: 3, unlockAt: 50_000),
        UpgradeDef(id: "flockSchools", name: "Воскресные школы",
                   flavor: "Детей учат раньше, чем они научатся читать.",
                   symbol: "building.columns.fill", category: .flock, effect: .followerRateAdd(0.006),
                   maxLevel: 120, requires: "flockSermon", requiresLevel: 3, unlockAt: 2_000_000),
        UpgradeDef(id: "flockMonastery", name: "Монастыри",
                   flavor: "За стенами молятся круглосуточно, сменами.",
                   symbol: "building.columns", category: .flock, effect: .followerIncomeAdd(0.003),
                   maxLevel: 120, requires: "doctrineVoid", requiresLevel: 3, unlockAt: 4_000_000),
        UpgradeDef(id: "flockCity", name: "Города-ульи",
                   flavor: "Целые кварталы живут по расписанию секты.",
                   symbol: "building.2.fill", category: .flock, effect: .followerRateAdd(0.012),
                   maxLevel: 120, requires: "flockSchools", requiresLevel: 3, unlockAt: 6_000_000),
        UpgradeDef(id: "flockSea", name: "Море паствы",
                   flavor: "Когда их миллиарды, ты уже не считаешь.",
                   symbol: "water.waves", category: .flock, effect: .followerIncomeMult(0.04),
                   maxLevel: 40, requires: "flockBlood", requiresLevel: 3, unlockAt: 8_000_000),

        // MARK: СМИ — 4 ветви (охват, награды всплесков, частота всплесков, рейды и звёзды)
        UpgradeDef(id: "mediaLeaflet", name: "Подпольные листовки",
                   flavor: "Бумага дешевле, чем совесть.",
                   symbol: "doc.text.fill", category: .media, effect: .mediaReachAdd(2),
                   maxLevel: 100, unlockAt: 300),
        UpgradeDef(id: "mediaPropaganda", name: "Отдел пропаганды",
                   flavor: "Правда — это то, что успели напечатать первым.",
                   symbol: "megaphone.fill", category: .media, effect: .eventRewardAdd(0.03),
                   maxLevel: 25, unlockAt: 600),
        UpgradeDef(id: "mediaBlackPR", name: "Чёрный пиар",
                   flavor: "Грязь, выставленная на витрину, продаётся лучше правды.",
                   symbol: "speaker.slash.fill", category: .media, effect: .raidPowerAdd(0.02),
                   maxLevel: 25, unlockAt: 900),
        UpgradeDef(id: "mediaPaper", name: "Своя газета",
                   flavor: "Утренний тираж промывает мозги лучше кофе.",
                   symbol: "newspaper.fill", category: .media, effect: .mediaReachAdd(15),
                   maxLevel: 100, requires: "mediaLeaflet", requiresLevel: 3, unlockAt: 20_000),
        UpgradeDef(id: "mediaViral", name: "Вирусный отдел",
                   flavor: "Они знают, что ты посмотришь, ещё до тебя.",
                   symbol: "bolt.fill", category: .media, effect: .eventRateMul(0.97),
                   maxLevel: 15, requires: "mediaPropaganda", requiresLevel: 3, unlockAt: 30_000),
        UpgradeDef(id: "mediaStars", name: "Светская хроника",
                   flavor: "Сегодня в журнале: с кем ужинала звезда и кому она молится.",
                   symbol: "star.fill", category: .media, effect: .starPowerAdd(0.04),
                   maxLevel: 25, requires: "mediaBlackPR", requiresLevel: 3, unlockAt: 40_000),
        UpgradeDef(id: "mediaRadio", name: "Ночное радио",
                   flavor: "Шёпот в наушниках — всё равно что шёпот в ухо.",
                   symbol: "radio.fill", category: .media, effect: .eventRewardAdd(0.05),
                   maxLevel: 25, requires: "mediaPropaganda", requiresLevel: 3, unlockAt: 2_000_000),
        UpgradeDef(id: "mediaTv", name: "Телеканал «Пакт-ТВ»",
                   flavor: "Эфир круглосуточный, совесть выключена.",
                   symbol: "tv.fill", category: .media, effect: .raidPowerAdd(0.05),
                   maxLevel: 25, requires: "mediaBlackPR", requiresLevel: 3, unlockAt: 4_000_000),
        UpgradeDef(id: "mediaNet", name: "Сеть соцсетей",
                   flavor: "Лента, в которой нет ничего, кроме воли Пакта.",
                   symbol: "network", category: .media, effect: .eventRateMul(0.94),
                   maxLevel: 15, requires: "mediaViral", requiresLevel: 3, unlockAt: 8_000_000),
        UpgradeDef(id: "mediaGlobal", name: "Мировая медиаимперия",
                   flavor: "Все каналы планеты говорят одним голосом.",
                   symbol: "globe", category: .media, effect: .mediaReachAdd(1500),
                   maxLevel: 50, requires: "mediaPaper", requiresLevel: 3, unlockAt: 15_000_000),

        // MARK: ТАЙНЫЕ ДЕЛА — 3 ветви (глобальный %, служки/обряды, экономия и события)
        UpgradeDef(id: "candle", name: "Вечная свеча",
                   flavor: "Реликт из крипты под храмом. Не знает темноты.",
                   symbol: "sparkles", category: .shadow, effect: .allMult(0.02),
                   maxLevel: 40, unlockAt: 0, baseCost: 120),
        UpgradeDef(id: "shadowAcolytes", name: "Орден служек",
                   flavor: "Они служат не тебе, а тому, что говорит через тебя.",
                   symbol: "person.wave.2.fill", category: .shadow, effect: .acolyteMult(0.03),
                   maxLevel: 50, unlockAt: 500),
        UpgradeDef(id: "shadowRites", name: "Тайные обряды",
                   flavor: "То, что не описано в книгах, работает сильнее.",
                   symbol: "moon.stars.fill", category: .shadow, effect: .ritualPowerMult(0.08),
                   maxLevel: 25, unlockAt: 1_000),
        UpgradeDef(id: "shadowVault", name: "Крипта-хранилище",
                   flavor: "В подземельях хранят не золото, а рычаги влияния.",
                   symbol: "archivebox.fill", category: .shadow, effect: .costReduce(0.015),
                   maxLevel: 15, requires: "candle", requiresLevel: 3, unlockAt: 20_000),
        UpgradeDef(id: "shadowSilence", name: "Обет молчания",
                   flavor: "Молчание стоит дороже любой рекламы.",
                   symbol: "lock.fill", category: .shadow, effect: .eventRewardAdd(0.05),
                   maxLevel: 20, requires: "candle", requiresLevel: 3, unlockAt: 30_000),
        UpgradeDef(id: "shadowBlood", name: "Кровавый договор",
                   flavor: "Подпись ставится не чернилами.",
                   symbol: "seal.fill", category: .shadow, effect: .allMult(0.02),
                   maxLevel: 30, requires: "candle", requiresLevel: 3, unlockAt: 40_000),
        UpgradeDef(id: "shadowSacrifice", name: "Кровавые жертвы",
                   flavor: "Алтарь любит, когда на него кладут что-то тёплое.",
                   symbol: "flame.circle.fill", category: .shadow, effect: .acolyteMult(0.05),
                   maxLevel: 40, requires: "shadowAcolytes", requiresLevel: 3, unlockAt: 2_000_000),
        UpgradeDef(id: "shadowInquisition", name: "Инквизиция",
                   flavor: "Они приходят с вопросом и не принимают ответа.",
                   symbol: "cross.case.fill", category: .shadow, effect: .raidPowerAdd(0.06),
                   maxLevel: 25, requires: "shadowVault", requiresLevel: 3, unlockAt: 4_000_000),
        UpgradeDef(id: "shadowAbyss", name: "Печать бездны",
                   flavor: "Тот, кто видел её, уже не принадлежит себе.",
                   symbol: "circle.hexagonpath.fill", category: .shadow, effect: .allMult(0.03),
                   maxLevel: 25, requires: "shadowBlood", requiresLevel: 3, unlockAt: 8_000_000),

        // MARK: МИР — 3 ветви (эффективность сфер, доход стран, скидки)
        UpgradeDef(id: "worldMap", name: "Карты и проводники",
                   flavor: "Местные проводники знают, где прячутся чужие боги.",
                   symbol: "map.fill", category: .world, effect: .sphereEfficiencyAdd(0.04),
                   maxLevel: 40, unlockAt: 400),
        UpgradeDef(id: "worldTrade", name: "Торговые пути",
                   flavor: "Караваны везут товар в одну сторону, веру — в обе.",
                   symbol: "shippingbox.fill", category: .world, effect: .countryMult(0.04),
                   maxLevel: 40, unlockAt: 700),
        UpgradeDef(id: "worldBribes", name: "Подкуп чиновников",
                   flavor: "Любая граница открывается перед правильным конвертом.",
                   symbol: "banknote.fill", category: .world, effect: .costReduce(0.015),
                   maxLevel: 12, unlockAt: 1_000),
        UpgradeDef(id: "worldEmbassies", name: "Тайные посольства",
                   flavor: "Послы Пакта не пьют вино и не снимают перчаток.",
                   symbol: "globe.europe.africa.fill", category: .world, effect: .sphereEfficiencyAdd(0.07),
                   maxLevel: 40, requires: "worldMap", requiresLevel: 3, unlockAt: 2_000_000),
        UpgradeDef(id: "worldCult", name: "Мировой культ",
                   flavor: "Религия, которая не знает границ, — уже не религия.",
                   symbol: "flame.circle", category: .world, effect: .countryMult(0.05),
                   maxLevel: 30, requires: "worldTrade", requiresLevel: 3, unlockAt: 4_000_000),
        UpgradeDef(id: "worldOutreach", name: "Дальние миссии",
                   flavor: "Там, где никогда не слышали о Пакте, уже ждут.",
                   symbol: "paperplane.fill", category: .world, effect: .sphereEfficiencyAdd(0.10),
                   maxLevel: 30, requires: "worldEmbassies", requiresLevel: 3, unlockAt: 8_000_000),
        UpgradeDef(id: "worldEmpire", name: "Империя тени",
                   flavor: "Ни одной страны без нашего алтаря.",
                   symbol: "crown.fill", category: .world, effect: .countryMult(0.07),
                   maxLevel: 30, requires: "worldCult", requiresLevel: 3, unlockAt: 15_000_000),

        // MARK: КУЛЬТ — 4 ветви на поздних этапах (глобальный %, доход учеников, звёзды, обряды/проповедь)
        UpgradeDef(id: "cultMartyrs", name: "Мученики веры",
                   flavor: "Каждый погибший — вечный знаменосец.",
                   symbol: "flame.fill", category: .cult, effect: .allMult(0.02),
                   maxLevel: 30, unlockAt: 5_000_000),
        UpgradeDef(id: "cultProphecy", name: "Книга пророчеств",
                   flavor: "В ней заранее записано всё, что ты сделаешь.",
                   symbol: "scroll.fill", category: .cult, effect: .followerIncomeMult(0.04),
                   maxLevel: 30, unlockAt: 8_000_000),
        UpgradeDef(id: "cultLegends", name: "Легенды о Пакте",
                   flavor: "Сказки рассказывают быстрее, чем новости.",
                   symbol: "text.book.closed.fill", category: .cult, effect: .starPowerAdd(0.05),
                   maxLevel: 40, unlockAt: 12_000_000),
        UpgradeDef(id: "cultApocrypha", name: "Апокрифы",
                   flavor: "Чем меньше людей их читали, тем сильнее они звучат.",
                   symbol: "books.vertical.fill", category: .cult, effect: .ritualPowerMult(0.08),
                   maxLevel: 20, unlockAt: 20_000_000),
        UpgradeDef(id: "cultIdols", name: "Кумиры толпы",
                   flavor: "Толпа любит тех, кто уже любим, — и молится им.",
                   symbol: "person.3.fill", category: .cult, effect: .starPowerAdd(0.08),
                   maxLevel: 40, requires: "cultLegends", requiresLevel: 3, unlockAt: 600_000_000),
        UpgradeDef(id: "cultNight", name: "Ночь длиною в век",
                   flavor: "Одна молитва — и сутки не заканчиваются.",
                   symbol: "moon.fill", category: .cult, effect: .followerRateAdd(0.04),
                   maxLevel: 50, requires: "cultProphecy", requiresLevel: 3, unlockAt: 800_000_000),
        UpgradeDef(id: "cultEternity", name: "Вечность Пакта",
                   flavor: "Договор, который переживёт звёзды.",
                   symbol: "infinity", category: .cult, effect: .allMult(0.03),
                   maxLevel: 20, requires: "cultMartyrs", requiresLevel: 3, unlockAt: 1_000_000_000),
        UpgradeDef(id: "cultGenesis", name: "Начало начал",
                   flavor: "То, с чего началась вся эта тьма.",
                   symbol: "sparkle", category: .cult, effect: .tapMult(0.06),
                   maxLevel: 10, requires: "cultApocrypha", requiresLevel: 3, unlockAt: 1_500_000_000),

        // MARK: ПАССИВНЫЙ ДОХОД — 13 улучшений с длинной шкалой цен и уровней.
        // Приток влияния в секунду не умножается тапами, учениками, странами и временными эффектами.
        UpgradeDef(id: "passiveCandle", name: "Неугасимая свеча",
                   flavor: "Огонёк теплится сам по себе и приносит крохи влияния.",
                   symbol: "flame.fill", category: .passive, effect: .influenceRateAdd(0.2),
                   maxLevel: 20, unlockAt: 0, baseCost: 120),
        UpgradeDef(id: "passivePrayer", name: "Молитва в тишине",
                   flavor: "Слова, сказанные в пустом храме, всё равно доходят до Пакта.",
                   symbol: "moon.stars.fill", category: .passive, effect: .influenceRateAdd(0.5),
                   maxLevel: 20, requires: "passiveCandle", requiresLevel: 1, unlockAt: 1_000),
        UpgradeDef(id: "passiveIncense", name: "Дым благовоний",
                   flavor: "Вьётся вверх и уносит с собой чужие сомнения.",
                   symbol: "sparkles", category: .passive, effect: .influenceRateAdd(1.2),
                   maxLevel: 18, requires: "passivePrayer", requiresLevel: 1, unlockAt: 10_000),
        UpgradeDef(id: "passiveChoir", name: "Несмолкаемый хор",
                   flavor: "Голоса звучат без отдыха, даже когда певцы уже молчат.",
                   symbol: "music.note.list", category: .passive, effect: .influenceRateAdd(3),
                   maxLevel: 18, requires: "passiveIncense", requiresLevel: 1, unlockAt: 50_000),
        UpgradeDef(id: "passiveReliquary", name: "Тихая реликвия",
                   flavor: "Лежит в тёмном углу и понемногу собирает веру вокруг.",
                   symbol: "shippingbox.fill", category: .passive, effect: .influenceRateAdd(8),
                   maxLevel: 16, requires: "passiveChoir", requiresLevel: 1, unlockAt: 250_000),
        UpgradeDef(id: "passiveCrypt", name: "Шёпот крипты",
                   flavor: "Из-под алтаря доносится шёпот, и он никогда не смолкает.",
                   symbol: "eye.fill", category: .passive, effect: .influenceRateAdd(20),
                   maxLevel: 15, requires: "passiveReliquary", requiresLevel: 1, unlockAt: 1_500_000),
        UpgradeDef(id: "passiveAltar", name: "Дремлющий алтарь",
                   flavor: "Он не спит — он ждёт, пока ты отвернёшься.",
                   symbol: "building.columns.fill", category: .passive, effect: .influenceRateAdd(50),
                   maxLevel: 14, requires: "passiveCrypt", requiresLevel: 1, unlockAt: 8_000_000),
        UpgradeDef(id: "passiveBell", name: "Колокол без языка",
                   flavor: "Его звон слышен только тем, кто уже принадлежит Пакту.",
                   symbol: "bell.fill", category: .passive, effect: .influenceRateAdd(120),
                   maxLevel: 12, requires: "passiveAltar", requiresLevel: 1, unlockAt: 40_000_000),
        UpgradeDef(id: "passiveNight", name: "Вечная ночь",
                   flavor: "Тьма стала гуще, и в ней легче собирать души.",
                   symbol: "moon.fill", category: .passive, effect: .influenceRateAdd(300),
                   maxLevel: 12, requires: "passiveBell", requiresLevel: 1, unlockAt: 200_000_000),
        UpgradeDef(id: "passiveAbyss", name: "Дыхание бездны",
                   flavor: "Оно приносит влияние так же естественно, как ветер — пыль.",
                   symbol: "circle.hexagonpath.fill", category: .passive, effect: .influenceRateAdd(750),
                   maxLevel: 10, requires: "passiveNight", requiresLevel: 1, unlockAt: 1_000_000_000),
        UpgradeDef(id: "passiveStars", name: "Хор звёзд",
                   flavor: "Даже далёкие огни повторяют имя Пакта.",
                   symbol: "star.fill", category: .passive, effect: .influenceRateAdd(2_000),
                   maxLevel: 10, requires: "passiveAbyss", requiresLevel: 1, unlockAt: 5_000_000_000),
        UpgradeDef(id: "passiveWorld", name: "Молитва мира",
                   flavor: "Миллионы голосов сливаются в один нескончаемый приток.",
                   symbol: "globe.europe.africa.fill", category: .passive, effect: .influenceRateAdd(5_000),
                   maxLevel: 8, requires: "passiveStars", requiresLevel: 1, unlockAt: 25_000_000_000),
        UpgradeDef(id: "passiveEternity", name: "Вечный приток",
                   flavor: "Пакт не устаёт. Устают только те, кто ещё не верит в него.",
                   symbol: "infinity", category: .passive, effect: .influenceRateAdd(12_000),
                   maxLevel: 8, requires: "passiveWorld", requiresLevel: 1, unlockAt: 150_000_000_000),

        // MARK: РАСШИРЕНИЕ ДЕРЕВА — ПРОПОВЕДЬ (средние и поздние ступени, альтернативные ветви)
        UpgradeDef(id: "sermonWhisper", name: "Шёпот на ухо",
                   flavor: "Слово, сказанное слишком близко, уже не забудешь.",
                   symbol: "waveform", category: .sermon, effect: .followerTapAdd(0.002),
                   maxLevel: 100, requires: "sermonEmber", requiresLevel: 3, unlockAt: 60_000),
        UpgradeDef(id: "sermonTorch", name: "Факелы на площади",
                   flavor: "Свет факелов собирает тех, кто боится темноты.",
                   symbol: "flame.fill", category: .sermon, effect: .tapAdd(0.35),
                   maxLevel: 120, requires: "sermon", requiresLevel: 5, unlockAt: 90_000),
        UpgradeDef(id: "sermonScript", name: "Письменное слово",
                   flavor: "Записанная молитва звучит даже в пустой комнате.",
                   symbol: "doc.text.fill", category: .sermon, effect: .tapMult(0.02),
                   maxLevel: 40, requires: "sermonChoir", requiresLevel: 3, unlockAt: 120_000),
        UpgradeDef(id: "sermonCursed", name: "Проклятая проповедь",
                   flavor: "После неё у слушателей дрожат руки и тянутся к кошельку.",
                   symbol: "drop.fill", category: .sermon, effect: .followerTapAdd(0.0025),
                   maxLevel: 80, requires: "sermonBlood", requiresLevel: 3, unlockAt: 150_000),
        UpgradeDef(id: "sermonSilence", name: "Проповедь молчанием",
                   flavor: "Тишина между словами убеждает сильнее самих слов.",
                   symbol: "speaker.slash.fill", category: .sermon, effect: .tapMult(0.035),
                   maxLevel: 40, requires: "sermonLitany", requiresLevel: 3, unlockAt: 220_000),
        UpgradeDef(id: "sermonProcession", name: "Крестный ход",
                   flavor: "Толпа, идущая за гробом, не замечает, что несёт его сама.",
                   symbol: "figure.walk", category: .sermon, effect: .followerTapAdd(0.003),
                   maxLevel: 80, requires: "sermonLitany", requiresLevel: 3, unlockAt: 220_000),
        UpgradeDef(id: "sermonRanks", name: "Собор проповедников",
                   flavor: "Сотни голосов читают одно слово, и слово становится приговором.",
                   symbol: "person.3.fill", category: .sermon, effect: .tapAdd(0.8),
                   maxLevel: 100, requires: "sermonHymn", requiresLevel: 2, unlockAt: 25_000_000),
        UpgradeDef(id: "sermonRequiem", name: "Реквием по живым",
                   flavor: "Они слушают и не сразу понимают, что уже оплаканы.",
                   symbol: "music.quarternote.3", category: .sermon, effect: .followerTapAdd(0.004),
                   maxLevel: 80, requires: "sermonCrown", requiresLevel: 2, unlockAt: 35_000_000),
        UpgradeDef(id: "sermonFracture", name: "Слово, ломающее кости",
                   flavor: "Его слышат не ушами, а суставами.",
                   symbol: "bolt.fill", category: .sermon, effect: .tapMult(0.045),
                   maxLevel: 30, requires: "sermonEcho", requiresLevel: 2, unlockAt: 45_000_000),
        UpgradeDef(id: "sermonAbyssChoir", name: "Хор бездны",
                   flavor: "Он поёт на языке, которого ещё не выучили люди.",
                   symbol: "eye.fill", category: .sermon, effect: .tapMult(0.05),
                   maxLevel: 25, requires: "sermonFracture", requiresLevel: 3, unlockAt: 180_000_000),
        UpgradeDef(id: "sermonAsh", name: "Пепельная кафедра",
                   flavor: "Каждое слово осыпается на плечи и остаётся там навсегда.",
                   symbol: "smoke.fill", category: .sermon, effect: .followerTapAdd(0.006),
                   maxLevel: 60, requires: "sermonRequiem", requiresLevel: 3, unlockAt: 300_000_000),
        UpgradeDef(id: "sermonGodWord", name: "Слово, ставшее плотью",
                   flavor: "Оно больше не нуждается в проповеднике — оно идёт само.",
                   symbol: "sparkles", category: .sermon, effect: .tapAdd(4.0),
                   maxLevel: 80, requires: "sermonAbyssChoir", requiresLevel: 2, unlockAt: 2_000_000_000),
        UpgradeDef(id: "sermonFinal", name: "Последняя проповедь",
                   flavor: "Её произнесут один раз, а услышат до конца времён.",
                   symbol: "infinity", category: .sermon, effect: .tapMult(0.06),
                   maxLevel: 20, requires: "sermonGodWord", requiresLevel: 2, unlockAt: 15_000_000_000),

        // MARK: РАСШИРЕНИЕ ДЕРЕВА — ПАСТВА (лимит людей, защита храма, альтернативные выборы)
        UpgradeDef(id: "flockHostel", name: "Ночлежки",
                   flavor: "Тёплая крыша стоит дешевле, чем проповедь, и приводит больше людей.",
                   symbol: "house.fill", category: .flock, effect: .followerIncomeAdd(0.004),
                   maxLevel: 10, requires: "recruit", requiresLevel: 3, unlockAt: 5_000),
        UpgradeDef(id: "flockAlms", name: "Раздача хлеба",
                   flavor: "Сначала миска похлёбки, потом вечность — так надёжнее.",
                   symbol: "cup.and.saucer.fill", category: .flock, effect: .followerRateAdd(0.0025),
                   maxLevel: 100, requires: "internet", requiresLevel: 3, unlockAt: 8_000),
        UpgradeDef(id: "flockSermonTents", name: "Шатры проповеди",
                   flavor: "Там, где ставят шатёр, через неделю уже свой алтарь.",
                   symbol: "tent.fill", category: .flock, effect: .followerRateAdd(0.0035),
                   maxLevel: 90, requires: "flockSermon", requiresLevel: 3, unlockAt: 80_000),
        UpgradeDef(id: "flockWardens", name: "Стража у врат",
                   flavor: "Они не молятся, они смотрят на дорогу и ждут гостей.",
                   symbol: "shield.fill", category: .flock, effect: .templeDefenseAdd(0.02),
                   maxLevel: 20, requires: "flockCells", requiresLevel: 3, unlockAt: 80_000),
        UpgradeDef(id: "flockCellsGold", name: "Складские ячейки",
                   flavor: "В каждом подвале — не только люди, но и общий кошель.",
                   symbol: "shippingbox.fill", category: .flock, effect: .followerIncomeAdd(0.003),
                   maxLevel: 90, requires: "flockCells", requiresLevel: 3, unlockAt: 80_000),
        UpgradeDef(id: "flockChronicle", name: "Приходские книги",
                   flavor: "Кто записан в книгу, тот уже не уйдёт без спроса.",
                   symbol: "book.closed.fill", category: .flock, effect: .followerIncomeAdd(0.0025),
                   maxLevel: 90, requires: "doctrine", requiresLevel: 5, unlockAt: 160_000),
        UpgradeDef(id: "flockOrphans", name: "Приюты Пакта",
                   flavor: "Дети, выросшие под этими сводами, не знают другой крыши.",
                   symbol: "figure.and.child.holdinghands", category: .flock, effect: .followerRateAdd(0.004),
                   maxLevel: 12, requires: "flockSchools", requiresLevel: 2, unlockAt: 25_000_000),
        UpgradeDef(id: "flockVigil", name: "Ночные бдения",
                   flavor: "Когда все спят, у врат всё равно горят свечи и стоят люди.",
                   symbol: "moon.stars.fill", category: .flock, effect: .templeDefenseAdd(0.025),
                   maxLevel: 20, requires: "flockWardens", requiresLevel: 5, unlockAt: 40_000_000),
        UpgradeDef(id: "flockTitheChain", name: "Цепь десятины",
                   flavor: "Каждый приводит следующего, и каждый приносит десятую часть.",
                   symbol: "link", category: .flock, effect: .followerIncomeMult(0.035),
                   maxLevel: 30, requires: "flockBlood", requiresLevel: 5, unlockAt: 60_000_000),
        UpgradeDef(id: "flockConvents", name: "Обители затворников",
                   flavor: "За высокими стенами молятся и считают дни до конца света.",
                   symbol: "building.columns.fill", category: .flock, effect: .followerIncomeAdd(0.006),
                   maxLevel: 90, requires: "flockMonastery", requiresLevel: 3, unlockAt: 120_000_000),
        UpgradeDef(id: "flockSprawl", name: "Разрастание улиц",
                   flavor: "Целые кварталы просыпаются по звону твоих колоколов.",
                   symbol: "building.2.fill", category: .flock, effect: .followerRateAdd(0.015),
                   maxLevel: 90, requires: "flockCity", requiresLevel: 3, unlockAt: 350_000_000),
        UpgradeDef(id: "flockTide", name: "Прилив паствы",
                   flavor: "Их приходит больше, чем помещается в любых стенах.",
                   symbol: "water.waves", category: .flock, effect: .followerIncomeMult(0.03),
                   maxLevel: 12, requires: "flockSprawl", requiresLevel: 3, unlockAt: 800_000_000),
        UpgradeDef(id: "flockHolyHerd", name: "Святое стадо",
                   flavor: "Они идут туда, куда смотрит пастух, и отдают всё, что имеют.",
                   symbol: "person.3.sequence.fill", category: .flock, effect: .followerIncomeMult(0.05),
                   maxLevel: 25, requires: "flockSea", requiresLevel: 3, unlockAt: 2_000_000_000),
        UpgradeDef(id: "flockImmortal", name: "Бессмертные прихожане",
                   flavor: "Смерть не освобождает от обета — они остаются защищать храм.",
                   symbol: "heart.circle.fill", category: .flock, effect: .templeDefenseAdd(0.04),
                   maxLevel: 15, requires: "flockHolyHerd", requiresLevel: 2, unlockAt: 8_000_000_000),
        UpgradeDef(id: "flockWorldFlock", name: "Паства всего мира",
                   flavor: "Каждое утро к алтарю прибавляются тысячи новых голосов.",
                   symbol: "globe", category: .flock, effect: .followerRateAdd(0.08),
                   maxLevel: 60, requires: "flockTide", requiresLevel: 5, unlockAt: 30_000_000_000),

        // MARK: РАСШИРЕНИЕ ДЕРЕВА — СМИ (альтернативные отделы и поздние сети)
        UpgradeDef(id: "mediaPamphlet", name: "Уличные памфлеты",
                   flavor: "Их передают из рук в руки быстрее, чем читают.",
                   symbol: "doc.on.doc.fill", category: .media, effect: .mediaReachAdd(4),
                   maxLevel: 100, requires: "mediaLeaflet", requiresLevel: 3, unlockAt: 8_000),
        UpgradeDef(id: "mediaRumors", name: "Провинциальные слухи",
                   flavor: "В маленьких городах новость обгоняет гонца.",
                   symbol: "bubble.left.and.bubble.right.fill", category: .media, effect: .eventRewardAdd(0.02),
                   maxLevel: 30, requires: "mediaPropaganda", requiresLevel: 3, unlockAt: 50_000),
        UpgradeDef(id: "mediaTabloid", name: "Жёлтая газета",
                   flavor: "Скандал на первой полосе продаёт веру лучше проповеди.",
                   symbol: "newspaper.fill", category: .media, effect: .eventRewardAdd(0.04),
                   maxLevel: 30, requires: "mediaPaper", requiresLevel: 3, unlockAt: 80_000),
        UpgradeDef(id: "mediaMercenaries", name: "Наёмные писаки",
                   flavor: "За гонорар они напишут даже то, во что сами не верят.",
                   symbol: "pencil.and.outline", category: .media, effect: .raidPowerAdd(0.025),
                   maxLevel: 30, requires: "mediaBlackPR", requiresLevel: 3, unlockAt: 130_000),
        UpgradeDef(id: "mediaWave", name: "Радиоволны в каждом доме",
                   flavor: "Их не выключить, не выкинуть и не заставить молчать.",
                   symbol: "wave.3.right", category: .media, effect: .eventRateMul(0.98),
                   maxLevel: 20, requires: "mediaRadio", requiresLevel: 2, unlockAt: 25_000_000),
        UpgradeDef(id: "mediaSermonRadio", name: "Проповедь на частоте",
                   flavor: "Даже те, кто не слушает, слышат её краем уха.",
                   symbol: "radio.fill", category: .media, effect: .mediaReachAdd(80),
                   maxLevel: 60, requires: "mediaRadio", requiresLevel: 2, unlockAt: 25_000_000),
        UpgradeDef(id: "mediaGossip", name: "Светские сплетни",
                   flavor: "Звезда улыбается с обложки, и толпа верит этой улыбке.",
                   symbol: "star.circle.fill", category: .media, effect: .starPowerAdd(0.06),
                   maxLevel: 25, requires: "mediaStars", requiresLevel: 3, unlockAt: 35_000_000),
        UpgradeDef(id: "mediaCinema", name: "Кинотеатры Пакта",
                   flavor: "Тёмный зал и мерцающий экран — лучшая кафедра.",
                   symbol: "film.fill", category: .media, effect: .eventRewardAdd(0.06),
                   maxLevel: 25, requires: "mediaTv", requiresLevel: 2, unlockAt: 60_000_000),
        UpgradeDef(id: "mediaInfluencers", name: "Армия блогеров",
                   flavor: "Каждый из них говорит «это не реклама» и улыбается в камеру.",
                   symbol: "iphone", category: .media, effect: .eventRateMul(0.95),
                   maxLevel: 20, requires: "mediaNet", requiresLevel: 2, unlockAt: 160_000_000),
        UpgradeDef(id: "mediaBots", name: "Сеть ботов",
                   flavor: "Миллион голосов, и ни один из них не устаёт.",
                   symbol: "cpu", category: .media, effect: .raidPowerAdd(0.05),
                   maxLevel: 25, requires: "mediaNet", requiresLevel: 3, unlockAt: 400_000_000),
        UpgradeDef(id: "mediaCensorship", name: "Тишина в эфире",
                   flavor: "Чужие голоса глохнут раньше, чем успевают прозвучать.",
                   symbol: "speaker.slash.fill", category: .media, effect: .costReduce(0.02),
                   maxLevel: 15, requires: "mediaGlobal", requiresLevel: 2, unlockAt: 900_000_000),
        UpgradeDef(id: "mediaEmpireNews", name: "Новости одной строкой",
                   flavor: "Весь мир узнаёт о Пакте из одной и той же строки.",
                   symbol: "newspaper.fill", category: .media, effect: .eventRewardAdd(0.08),
                   maxLevel: 20, requires: "mediaCensorship", requiresLevel: 3, unlockAt: 3_000_000_000),
        UpgradeDef(id: "mediaOmnipresent", name: "Вездесущая пропаганда",
                   flavor: "Она уже не новость. Она — воздух.",
                   symbol: "antenna.radiowaves.left.and.right", category: .media, effect: .mediaReachAdd(8_000),
                   maxLevel: 40, requires: "mediaEmpireNews", requiresLevel: 2, unlockAt: 20_000_000_000),

        // MARK: РАСШИРЕНИЕ ДЕРЕВА — ТАЙНЫЕ ДЕЛА (стража храма, скидки, поздние обряды)
        UpgradeDef(id: "shadowCellar", name: "Тайный подвал",
                   flavor: "В подвале дешевле прятать не только книги, но и расходы.",
                   symbol: "door.left.hand.closed", category: .shadow, effect: .costReduce(0.01),
                   maxLevel: 15, requires: "candle", requiresLevel: 3, unlockAt: 10_000),
        UpgradeDef(id: "shadowInformants", name: "Осведомители в тавернах",
                   flavor: "Пьяный язык приносит больше новостей, чем трезвый отчёт.",
                   symbol: "eye.fill", category: .shadow, effect: .eventRewardAdd(0.03),
                   maxLevel: 25, requires: "shadowAcolytes", requiresLevel: 3, unlockAt: 60_000),
        UpgradeDef(id: "shadowOath", name: "Кровавая клятва",
                   flavor: "Её нельзя нарушить, не оставив часть себя на алтаре.",
                   symbol: "seal.fill", category: .shadow, effect: .allMult(0.015),
                   maxLevel: 25, requires: "shadowBlood", requiresLevel: 3, unlockAt: 90_000),
        UpgradeDef(id: "shadowGuards", name: "Тайная стража",
                   flavor: "Их не видно, пока кто-то не попробует войти без стука.",
                   symbol: "lock.shield.fill", category: .shadow, effect: .templeDefenseAdd(0.03),
                   maxLevel: 20, requires: "shadowVault", requiresLevel: 3, unlockAt: 140_000),
        UpgradeDef(id: "shadowStash", name: "Скрытые склады",
                   flavor: "Всё, что нужно храму, уже куплено впрок и спрятано.",
                   symbol: "archivebox.fill", category: .shadow, effect: .costReduce(0.015),
                   maxLevel: 15, requires: "shadowVault", requiresLevel: 3, unlockAt: 140_000),
        UpgradeDef(id: "shadowLabyrinth", name: "Лабиринты под храмом",
                   flavor: "Незваный гость найдёт выход, но уже не тем, кем вошёл.",
                   symbol: "square.grid.3x3.fill", category: .shadow, effect: .templeDefenseAdd(0.02),
                   maxLevel: 15, requires: "shadowGuards", requiresLevel: 4, unlockAt: 30_000_000),
        UpgradeDef(id: "shadowChoir", name: "Шёпот в стенах",
                   flavor: "Стены повторяют обряды даже тогда, когда все ушли.",
                   symbol: "waveform", category: .shadow, effect: .ritualPowerMult(0.10),
                   maxLevel: 20, requires: "shadowRites", requiresLevel: 5, unlockAt: 45_000_000),
        UpgradeDef(id: "shadowRelics", name: "Тёмные реликвии",
                   flavor: "Каждая из них помнит руки, которые её украли.",
                   symbol: "shippingbox.fill", category: .shadow, effect: .allMult(0.025),
                   maxLevel: 20, requires: "shadowSacrifice", requiresLevel: 3, unlockAt: 80_000_000),
        UpgradeDef(id: "shadowTrials", name: "Тайные судилища",
                   flavor: "Приговор выносят заранее, суд лишь зачитывает его.",
                   symbol: "hammer.fill", category: .shadow, effect: .acolyteMult(0.06),
                   maxLevel: 25, requires: "shadowInquisition", requiresLevel: 3, unlockAt: 150_000_000),
        UpgradeDef(id: "shadowVoidPact", name: "Договор с пустотой",
                   flavor: "Она не требует подписи — только тишины и внимания.",
                   symbol: "circle.hexagonpath.fill", category: .shadow, effect: .ritualPowerMult(0.12),
                   maxLevel: 15, requires: "shadowAbyss", requiresLevel: 3, unlockAt: 400_000_000),
        UpgradeDef(id: "shadowWeb", name: "Паутина осведомителей",
                   flavor: "Каждая нить ведёт к чьей-то тайне, а тайна — к скидке.",
                   symbol: "network", category: .shadow, effect: .costReduce(0.02),
                   maxLevel: 15, requires: "shadowTrials", requiresLevel: 3, unlockAt: 1_000_000_000),
        UpgradeDef(id: "shadowBloodMoon", name: "Кровавая месса",
                   flavor: "Под багровой луной даже служки молятся вдвое истовее.",
                   symbol: "moon.fill", category: .shadow, effect: .acolyteMult(0.08),
                   maxLevel: 20, requires: "shadowVoidPact", requiresLevel: 2, unlockAt: 3_000_000_000),
        UpgradeDef(id: "shadowEternal", name: "Вечная тень",
                   flavor: "Она накрывает храм и всё, что вокруг него, без конца.",
                   symbol: "cloud.fill", category: .shadow, effect: .allMult(0.03),
                   maxLevel: 15, requires: "shadowWeb", requiresLevel: 3, unlockAt: 10_000_000_000),
        UpgradeDef(id: "shadowSanctum", name: "Непроницаемая святая святых",
                   flavor: "Даже тени не пускают внутрь без особого приглашения.",
                   symbol: "shield.lefthalf.filled", category: .shadow, effect: .templeDefenseAdd(0.05),
                   maxLevel: 12, requires: "shadowBloodMoon", requiresLevel: 2, unlockAt: 40_000_000_000),
        UpgradeDef(id: "shadowCult", name: "Тайный культ теней",
                   flavor: "Они наносят удары там, где нет ни окон, ни свидетелей.",
                   symbol: "moon.stars.fill", category: .shadow, effect: .raidPowerAdd(0.10),
                   maxLevel: 20, requires: "shadowEternal", requiresLevel: 2, unlockAt: 100_000_000_000),

        // MARK: РАСШИРЕНИЕ ДЕРЕВА — МИР (страны, сферы, скидки, альтернативные договоры)
        UpgradeDef(id: "worldCaravans", name: "Караванные тропы",
                   flavor: "Верблюды и повозки несут веру в обе стороны.",
                   symbol: "shippingbox.fill", category: .world, effect: .countryMult(0.025),
                   maxLevel: 30, requires: "worldTrade", requiresLevel: 3, unlockAt: 20_000),
        UpgradeDef(id: "worldGuides", name: "Наёмные проводники",
                   flavor: "Они знают, где спрятаны чужие алтари и налоги.",
                   symbol: "map.fill", category: .world, effect: .sphereEfficiencyAdd(0.03),
                   maxLevel: 35, requires: "worldMap", requiresLevel: 3, unlockAt: 45_000),
        UpgradeDef(id: "worldBorders", name: "Открытые границы",
                   flavor: "С правильной печатью граница становится просто линией на карте.",
                   symbol: "door.left.hand.open", category: .world, effect: .costReduce(0.01),
                   maxLevel: 15, requires: "worldBribes", requiresLevel: 3, unlockAt: 100_000),
        UpgradeDef(id: "worldMissions", name: "Миссионерские дворы",
                   flavor: "При дворе всегда найдётся комната для твоего проповедника.",
                   symbol: "building.columns.fill", category: .world, effect: .sphereEfficiencyAdd(0.05),
                   maxLevel: 30, requires: "worldEmbassies", requiresLevel: 3, unlockAt: 35_000_000),
        UpgradeDef(id: "worldTreaties", name: "Тайные договоры",
                   flavor: "Подписанные кровью и золотом, они дороже любых границ.",
                   symbol: "handshake.fill", category: .world, effect: .countryMult(0.04),
                   maxLevel: 30, requires: "worldEmbassies", requiresLevel: 3, unlockAt: 35_000_000),
        UpgradeDef(id: "worldTradeHouses", name: "Торговые дома",
                   flavor: "Там, где торгуют твои люди, всегда стоит алтарь.",
                   symbol: "bag.fill", category: .world, effect: .countryMult(0.05),
                   maxLevel: 30, requires: "worldTrade", requiresLevel: 5, unlockAt: 55_000_000),
        UpgradeDef(id: "worldRites", name: "Местные обряды",
                   flavor: "Чужие праздники переписаны на твой лад — и уже не чужие.",
                   symbol: "circle.dashed", category: .world, effect: .sphereEfficiencyAdd(0.06),
                   maxLevel: 25, requires: "worldCult", requiresLevel: 3, unlockAt: 90_000_000),
        UpgradeDef(id: "worldCrown", name: "Наместники короны",
                   flavor: "Они правят не именем Пакта, а его тенью.",
                   symbol: "crown.fill", category: .world, effect: .countryMult(0.06),
                   maxLevel: 25, requires: "worldEmpire", requiresLevel: 2, unlockAt: 200_000_000),
        UpgradeDef(id: "worldPath", name: "Дальние караваны",
                   flavor: "Они возвращаются с золотом и новыми списками верных.",
                   symbol: "paperplane.fill", category: .world, effect: .sphereEfficiencyAdd(0.08),
                   maxLevel: 25, requires: "worldOutreach", requiresLevel: 3, unlockAt: 450_000_000),
        UpgradeDef(id: "worldGold", name: "Золотая жила мира",
                   flavor: "В каждой стране уже есть твой склад и твой ростовщик.",
                   symbol: "dollarsign.circle.fill", category: .world, effect: .countryMult(0.07),
                   maxLevel: 20, requires: "worldTradeHouses", requiresLevel: 3, unlockAt: 1_200_000_000),
        UpgradeDef(id: "worldShadow", name: "Теневая дипломатия",
                   flavor: "Всё решается в коридорах, о которых нет на картах.",
                   symbol: "handshake.fill", category: .world, effect: .costReduce(0.025),
                   maxLevel: 15, requires: "worldRites", requiresLevel: 3, unlockAt: 3_500_000_000),
        UpgradeDef(id: "worldDominion", name: "Владычество над миром",
                   flavor: "Не осталось стран, где не знают твоего имени.",
                   symbol: "globe.europe.africa.fill", category: .world, effect: .allMult(0.025),
                   maxLevel: 20, requires: "worldCrown", requiresLevel: 3, unlockAt: 12_000_000_000),
        UpgradeDef(id: "worldEra", name: "Эра Пакта",
                   flavor: "Границы стёрлись, осталась только воля.",
                   symbol: "sun.max.fill", category: .world, effect: .countryMult(0.10),
                   maxLevel: 15, requires: "worldDominion", requiresLevel: 2, unlockAt: 60_000_000_000),

        // MARK: РАСШИРЕНИЕ ДЕРЕВА — КУЛЬТ (защита храма, лимит людей, альтернативные ветви)
        UpgradeDef(id: "cultPrayer", name: "Общие молитвы",
                   flavor: "Тысячи голосов складываются в один ровный гул.",
                   symbol: "hands.clap.fill", category: .cult, effect: .allMult(0.015),
                   maxLevel: 25, unlockAt: 1_500_000),
        UpgradeDef(id: "cultRelicProcession", name: "Крестный ход с реликвией",
                   flavor: "Толпа идёт за ракой, а рака — за твоим словом.",
                   symbol: "figure.walk", category: .cult, effect: .followerIncomeMult(0.03),
                   maxLevel: 25, requires: "cultPrayer", requiresLevel: 3, unlockAt: 20_000_000),
        UpgradeDef(id: "cultSacredTexts", name: "Священные тексты",
                   flavor: "Переписанные от руки, они стоят дороже печатных.",
                   symbol: "text.book.closed.fill", category: .cult, effect: .followerIncomeAdd(0.004),
                   maxLevel: 80, requires: "cultProphecy", requiresLevel: 2, unlockAt: 30_000_000),
        UpgradeDef(id: "cultMiracles", name: "Явленные чудеса",
                   flavor: "Каждое чудо собирает толпу и наполняет кружки для подати.",
                   symbol: "sparkles", category: .cult, effect: .eventRewardAdd(0.05),
                   maxLevel: 25, requires: "cultLegends", requiresLevel: 2, unlockAt: 50_000_000),
        UpgradeDef(id: "cultForbidden", name: "Запретные главы",
                   flavor: "Их читают шёпотом, но сила их звучит громко.",
                   symbol: "books.vertical.fill", category: .cult, effect: .ritualPowerMult(0.10),
                   maxLevel: 20, requires: "cultApocrypha", requiresLevel: 3, unlockAt: 70_000_000),
        UpgradeDef(id: "cultTemples", name: "Храмы Пакта",
                   flavor: "Каждый новый храм — ещё одна крыша для верных.",
                   symbol: "building.columns.fill", category: .cult, effect: .allMult(0.02),
                   maxLevel: 10, requires: "cultPrayer", requiresLevel: 5, unlockAt: 100_000_000),
        UpgradeDef(id: "cultZealots", name: "Ревнители веры",
                   flavor: "Они стоят у алтаря с факелами и не задают вопросов.",
                   symbol: "shield.fill", category: .cult, effect: .templeDefenseAdd(0.04),
                   maxLevel: 15, requires: "cultMartyrs", requiresLevel: 5, unlockAt: 150_000_000),
        UpgradeDef(id: "cultMartyrsChoir", name: "Хор мучеников",
                   flavor: "Они поют из-под алтаря, и паства приносит больше.",
                   symbol: "music.note.list", category: .cult, effect: .followerIncomeMult(0.04),
                   maxLevel: 20, requires: "cultMartyrs", requiresLevel: 5, unlockAt: 150_000_000),
        UpgradeDef(id: "cultStars", name: "Падшие звёзды",
                   flavor: "Они спускаются на сцену и говорят, что видели свет.",
                   symbol: "star.fill", category: .cult, effect: .starPowerAdd(0.08),
                   maxLevel: 25, requires: "cultIdols", requiresLevel: 2, unlockAt: 700_000_000),
        UpgradeDef(id: "cultEclipse", name: "Вечное затмение",
                   flavor: "Солнце больше не встаёт над землёй Пакта.",
                   symbol: "moon.fill", category: .cult, effect: .followerRateAdd(0.03),
                   maxLevel: 50, requires: "cultNight", requiresLevel: 2, unlockAt: 1_000_000_000),
        UpgradeDef(id: "cultCovenant", name: "Новый завет",
                   flavor: "Он написан не на камне, а на костях верных.",
                   symbol: "scroll.fill", category: .cult, effect: .allMult(0.03),
                   maxLevel: 20, requires: "cultEternity", requiresLevel: 2, unlockAt: 2_000_000_000),
        UpgradeDef(id: "cultDawn", name: "Заря Пакта",
                   flavor: "Первый луч нового мира падает прямо на алтарь.",
                   symbol: "sunrise.fill", category: .cult, effect: .tapMult(0.05),
                   maxLevel: 20, requires: "cultGenesis", requiresLevel: 1, unlockAt: 5_000_000_000),
        UpgradeDef(id: "cultOrder", name: "Орден посвящённых",
                   flavor: "Их клятва сильнее стен и страха.",
                   symbol: "seal.fill", category: .cult, effect: .templeDefenseAdd(0.05),
                   maxLevel: 12, requires: "cultZealots", requiresLevel: 4, unlockAt: 8_000_000_000),
        UpgradeDef(id: "cultThousandYears", name: "Тысячелетнее царство",
                   flavor: "Царство, которому не нужны границы и замки.",
                   symbol: "crown.fill", category: .cult, effect: .allMult(0.03),
                   maxLevel: 8, requires: "cultCovenant", requiresLevel: 2, unlockAt: 20_000_000_000),
        UpgradeDef(id: "cultSilence", name: "Тишина после конца",
                   flavor: "Когда всё сказано, остаётся только воля Пакта.",
                   symbol: "moon.stars.fill", category: .cult, effect: .allMult(0.04),
                   maxLevel: 15, requires: "cultDawn", requiresLevel: 2, unlockAt: 80_000_000_000),

        // MARK: РАСШИРЕНИЕ ДЕРЕВА — ПАССИВНЫЙ ДОХОД (длинная шкала и боковые ветви)
        UpgradeDef(id: "passiveRosary", name: "Чётки",
                   flavor: "Каждая бусина — короткая молитва, каждая молитва — капля влияния.",
                   symbol: "circle.grid.3x3.fill", category: .passive, effect: .influenceRateAdd(0.3),
                   maxLevel: 20, requires: "passiveCandle", requiresLevel: 5, unlockAt: 5_000),
        UpgradeDef(id: "passiveWax", name: "Восковая печать",
                   flavor: "Ею запечатаны двери храма от чужих рук.",
                   symbol: "shield.fill", category: .passive, effect: .templeDefenseAdd(0.015),
                   maxLevel: 10, requires: "passiveCandle", requiresLevel: 5, unlockAt: 5_000),
        UpgradeDef(id: "passiveCandleRow", name: "Ряд свечей",
                   flavor: "Они горят ровно и не дают тени упасть на алтарь.",
                   symbol: "flame", category: .passive, effect: .influenceRateAdd(0.8),
                   maxLevel: 18, requires: "passivePrayer", requiresLevel: 3, unlockAt: 30_000),
        UpgradeDef(id: "passiveAltarChoir", name: "Хор у алтаря",
                   flavor: "Их пение не смолкает ни днём, ни ночью.",
                   symbol: "music.note.list", category: .passive, effect: .influenceRateAdd(2.5),
                   maxLevel: 16, requires: "passiveChoir", requiresLevel: 3, unlockAt: 150_000),
        UpgradeDef(id: "passiveOfferings", name: "Медные подношения",
                   flavor: "Мелкие монеты в кружке складываются в заметную сумму.",
                   symbol: "dollarsign.circle.fill", category: .passive, effect: .influenceRateAdd(5),
                   maxLevel: 16, requires: "passiveIncense", requiresLevel: 3, unlockAt: 700_000),
        UpgradeDef(id: "passiveCandleSea", name: "Море свечей",
                   flavor: "Целое море огоньков, и каждый приносит свой свет.",
                   symbol: "sparkles", category: .passive, effect: .influenceRateAdd(15),
                   maxLevel: 14, requires: "passiveReliquary", requiresLevel: 3, unlockAt: 4_000_000),
        UpgradeDef(id: "passiveLitany", name: "Нескончаемая литания",
                   flavor: "Она идёт сама, стоит лишь однажды её начать.",
                   symbol: "book.closed.fill", category: .passive, effect: .influenceRateAdd(40),
                   maxLevel: 12, requires: "passiveCrypt", requiresLevel: 3, unlockAt: 25_000_000),
        UpgradeDef(id: "passiveCryptGuard", name: "Стражи крипты",
                   flavor: "Они не спят и не пускают в подземелье непрошеных гостей.",
                   symbol: "lock.shield.fill", category: .passive, effect: .templeDefenseAdd(0.02),
                   maxLevel: 12, requires: "passiveCrypt", requiresLevel: 2, unlockAt: 60_000_000),
        UpgradeDef(id: "passiveBellTower", name: "Колокольни мира",
                   flavor: "Их звон разносится над городами и не умолкает.",
                   symbol: "bell.fill", category: .passive, effect: .influenceRateAdd(100),
                   maxLevel: 12, requires: "passiveBell", requiresLevel: 3, unlockAt: 150_000_000),
        UpgradeDef(id: "passiveFaithful", name: "Сонмы верных",
                   flavor: "Их так много, что стены храма давно стали тесны.",
                   symbol: "person.3.fill", category: .passive, effect: .followerIncomeAdd(0.01),
                   maxLevel: 10, requires: "passiveAltar", requiresLevel: 2, unlockAt: 500_000_000),
        UpgradeDef(id: "passiveDeepNight", name: "Глубина ночи",
                   flavor: "Тьма сгущается и сама приносит всё больше влияния.",
                   symbol: "moon.fill", category: .passive, effect: .influenceRateAdd(250),
                   maxLevel: 10, requires: "passiveNight", requiresLevel: 3, unlockAt: 2_000_000_000),
        UpgradeDef(id: "passiveVoidHymn", name: "Гимн пустоты",
                   flavor: "Пустота подпевает, и от этого приток только сильнее.",
                   symbol: "waveform", category: .passive, effect: .influenceRateAdd(600),
                   maxLevel: 10, requires: "passiveAbyss", requiresLevel: 3, unlockAt: 15_000_000_000),
        UpgradeDef(id: "passiveStarlight", name: "Свет далёких звёзд",
                   flavor: "Он идёт миллионы лет, чтобы упасть на твой алтарь.",
                   symbol: "star.fill", category: .passive, effect: .influenceRateAdd(1_800),
                   maxLevel: 8, requires: "passiveStars", requiresLevel: 3, unlockAt: 80_000_000_000),
        UpgradeDef(id: "passiveWorldAltar", name: "Алтари всех земель",
                   flavor: "Каждый час где-то молятся — и влияние не прекращается.",
                   symbol: "globe", category: .passive, effect: .influenceRateAdd(4_500),
                   maxLevel: 8, requires: "passiveWorld", requiresLevel: 3, unlockAt: 500_000_000_000),
        UpgradeDef(id: "passiveEnd", name: "Конец времени",
                   flavor: "Последняя молитва уже прочитана, а приток всё идёт.",
                   symbol: "hourglass", category: .passive, effect: .influenceRateAdd(12_000),
                   maxLevel: 6, requires: "passiveEternity", requiresLevel: 2, unlockAt: 3_000_000_000_000),
    ]

    static func def(_ id: String) -> UpgradeDef? {
        all.first(where: { $0.id == id })
    }

    static func defs(in category: UpgradeCategory) -> [UpgradeDef] {
        all.filter { $0.category == category }
    }
}
