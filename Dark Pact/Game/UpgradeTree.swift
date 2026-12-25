import SwiftUI

// MARK: - Единая балансная кривая

/// Единый балансный ориентир для всей игры:
/// — пассивный доход удваивается примерно за 25 минут активной игры на каждом этапе;
/// — следующая покупка стоит 45–120 секунд текущего дохода;
/// — рост цены уровня ограничен коридором 1,55–1,90 по категориям.
enum ProgressionBalance {
    static let minGrowth = 1.55
    static let maxGrowth = 1.90
    static let targetDoubleMinutes = 25.0
    static let minPurchaseSeconds = 45.0
    static let maxPurchaseSeconds = 120.0
    static let minBaseCost = 45.0
    /// Множительные эффекты ветви дороже плоских прибавок.
    static let multiplierPriceFactor = 1.8

    /// При непрерывном росте дохода с удвоением за targetDoubleMinutes
    /// накопленное влияние связано с текущим доходом: I = U * ln2 / секунды.
    private static let incomePerTotalInfluence = log(2.0) / (targetDoubleMinutes * 60.0)

    /// Эталонный доход в секунду на этапе, когда накоплено `total` влияния.
    static func referenceIncome(forTotalInfluence total: Double) -> Double {
        max(1.0, max(0, total) * incomePerTotalInfluence)
    }

    /// Базовая цена первой покупки на данном пороге открытия:
    /// 45–120 секунд эталонного дохода этого этапа.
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
}

// MARK: - Категории улучшений

enum UpgradeCategory: String, CaseIterable, Identifiable {
    case sermon, flock, media, shadow, world, cult

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sermon: return "ПРОПОВЕДЬ"
        case .flock: return "ПАСТВА"
        case .media: return "СМИ"
        case .shadow: return "ТАЙНЫЕ ДЕЛА"
        case .world: return "МИР"
        case .cult: return "КУЛЬТ"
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
        }
    }

    /// Единый рост цены уровня по категории (в коридоре 1,55–1,90).
    var priceGrowth: Double {
        switch self {
        case .sermon: return 1.66
        case .flock: return 1.64
        case .media: return 1.70
        case .shadow: return 1.78
        case .world: return 1.76
        case .cult: return 1.86
        }
    }

    /// Сколько секунд эталонного дохода должна стоить первая покупка категории.
    var purchaseSeconds: Double {
        switch self {
        case .sermon: return 60
        case .flock: return 60
        case .media: return 75
        case .shadow: return 100
        case .world: return 95
        case .cult: return 115
        }
    }
}

// MARK: - Эффекты улучшений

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

    /// Короткое описание того, что даёт один уровень.
    func perLevelText() -> String {
        switch self {
        case .tapAdd(let v): return "Сила проповеди +\(Fmt.n(v)) за ур."
        case .tapMult(let v): return "Сила проповеди +\(Fmt.rate(v * 100))% за ур."
        case .followerTapAdd(let v): return "Учеников за проповедь +\(Fmt.rate(v)) за ур."
        case .followerRateAdd(let v): return "Учеников в секунду +\(Fmt.rate(v)) за ур."
        case .followerIncomeAdd(let v): return "Доход с ученика +\(Fmt.n(v, decimals: 2)) за ур."
        case .followerIncomeMult(let v): return "Доход учеников +\(Fmt.rate(v * 100))% за ур."
        case .allMult(let v): return "Весь доход +\(Fmt.rate(v * 100))% за ур."
        case .countryMult(let v): return "Доход стран +\(Fmt.rate(v * 100))% за ур."
        case .acolyteMult(let v): return "Сила служек +\(Fmt.rate(v * 100))% за ур."
        case .eventRewardAdd(let v): return "Награды всплесков +\(Fmt.rate(v * 100))% за ур."
        case .eventRateMul(let v): return "Всплески чаще: интервал ×\(Fmt.rate(v)) за ур."
        case .ritualPowerMult(let v): return "Сила обрядов +\(Fmt.rate(v * 100))% за ур."
        case .raidPowerAdd(let v): return "Сила рейдов +\(Fmt.rate(v * 100))% за ур."
        case .sphereEfficiencyAdd(let v): return "Операции в странах +\(Fmt.rate(v * 100))% за ур."
        case .mediaReachAdd(let v): return "Медиа-охват +\(Fmt.n(v)) за ур."
        case .starPowerAdd(let v): return "Сила звёзд +\(Fmt.rate(v * 100))% за ур."
        case .costReduce(let v): return "Цены стран и операций −\(Fmt.rate(v * 100))% за ур."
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

    var tint: Color { category.tint }

    /// Рост цены уровня задаётся категорией: 1,55–1,90.
    var growth: Double { category.priceGrowth }

    init(id: String, name: String, flavor: String, symbol: String, category: UpgradeCategory,
         effect: UpgradeEffect, maxLevel: Int, requires: String? = nil, requiresLevel: Int = 0,
         unlockAt: Double, baseCost: Double = 45) {
        self.id = id
        self.name = name
        self.flavor = flavor
        self.symbol = symbol
        self.category = category
        self.effect = effect
        self.maxLevel = maxLevel
        self.requires = requires
        self.requiresLevel = requiresLevel
        self.unlockAt = unlockAt
        let rawBase: Double
        if unlockAt > 0 {
            rawBase = ProgressionBalance.baseCost(unlockAt: unlockAt, seconds: category.purchaseSeconds)
        } else {
            rawBase = max(ProgressionBalance.minBaseCost, ceil(baseCost))
        }
        if effect.isBranchMultiplier {
            self.baseCost = ceil(rawBase * ProgressionBalance.multiplierPriceFactor)
        } else {
            self.baseCost = rawBase
        }
    }

    func cost(level: Int) -> Double {
        ProgressionBalance.cost(base: baseCost, growth: growth, level: level)
    }

    var perLevelText: String { effect.perLevelText() }

    static let all: [UpgradeDef] = [
        // MARK: ПРОПОВЕДЬ — 3 параллельные ветви (плоская сила, ученики с проповеди, процент к силе)
        UpgradeDef(id: "sermon", name: "Пылающая проповедь",
                   flavor: "Слова, что жгут разум и наполняют казну.",
                   symbol: "flame.fill", category: .sermon, effect: .tapAdd(1),
                   maxLevel: 200, unlockAt: 0, baseCost: 45),
        UpgradeDef(id: "sermonEmber", name: "Тлеющие угли",
                   flavor: "Старые проповеди не гаснут — они тлеют под кожей.",
                   symbol: "flame", category: .sermon, effect: .followerTapAdd(0.3),
                   maxLevel: 150, unlockAt: 400),
        UpgradeDef(id: "sermonChoir", name: "Хор во тьме",
                   flavor: "Когда поют сотни голосов, сомнения не слышно.",
                   symbol: "music.note.list", category: .sermon, effect: .tapMult(0.05),
                   maxLevel: 50, unlockAt: 800),
        UpgradeDef(id: "sermonLitany", name: "Пепельная литания",
                   flavor: "Каждое слово — горсть пепла на языке.",
                   symbol: "book.closed.fill", category: .sermon, effect: .tapAdd(1),
                   maxLevel: 150, requires: "sermon", requiresLevel: 3, unlockAt: 20_000),
        UpgradeDef(id: "sermonBlood", name: "Кровавые слова",
                   flavor: "Имя, произнесённое с кровью на губах, звучит громче.",
                   symbol: "drop.fill", category: .sermon, effect: .followerTapAdd(2.8),
                   maxLevel: 120, requires: "sermonEmber", requiresLevel: 3, unlockAt: 30_000),
        UpgradeDef(id: "sermonAbyss", name: "Слова бездны",
                   flavor: "Бездна отвечает эхом, и эхо приносит влияние.",
                   symbol: "eye.fill", category: .sermon, effect: .tapMult(0.06),
                   maxLevel: 50, requires: "sermonChoir", requiresLevel: 3, unlockAt: 40_000),
        UpgradeDef(id: "sermonHymn", name: "Гимн конца",
                   flavor: "Его поют перед каждым концом света.",
                   symbol: "music.quarternote.3", category: .sermon, effect: .tapAdd(75),
                   maxLevel: 150, requires: "sermonLitany", requiresLevel: 3, unlockAt: 2_000_000),
        UpgradeDef(id: "sermonCrown", name: "Венец проповеди",
                   flavor: "Корона из чужих обещаний.",
                   symbol: "crown.fill", category: .sermon, effect: .followerTapAdd(280),
                   maxLevel: 120, requires: "sermonBlood", requiresLevel: 3, unlockAt: 3_000_000),
        UpgradeDef(id: "sermonEcho", name: "Эхо в костях",
                   flavor: "Слова отскакивают от рёбер и возвращаются вдвойне.",
                   symbol: "wave.3.right", category: .sermon, effect: .tapMult(0.07),
                   maxLevel: 50, requires: "sermonAbyss", requiresLevel: 3, unlockAt: 4_500_000),

        // MARK: ПАСТВА — 4 ветви (ученики за тап, поток учеников, доход с ученика, % дохода учеников)
        UpgradeDef(id: "recruit", name: "Вербовка у алтаря",
                   flavor: "Слабые духом сами идут на свет свечей.",
                   symbol: "person.2.fill", category: .flock, effect: .followerTapAdd(0.3),
                   maxLevel: 150, unlockAt: 0, baseCost: 75),
        UpgradeDef(id: "internet", name: "Проповедь в интернете",
                   flavor: "Стримы и ролики: каждый просмотр — потенциальная душа.",
                   symbol: "antenna.radiowaves.left.and.right", category: .flock, effect: .followerRateAdd(0.3),
                   maxLevel: 150, unlockAt: 300),
        UpgradeDef(id: "doctrine", name: "Глубокое учение",
                   flavor: "Ученики молятся даже во сне.",
                   symbol: "book.fill", category: .flock, effect: .followerIncomeAdd(0.04),
                   maxLevel: 150, unlockAt: 600),
        UpgradeDef(id: "flockTithe", name: "Десятина",
                   flavor: "Каждый отдаёт десятую часть — и благодарит.",
                   symbol: "percent", category: .flock, effect: .followerIncomeMult(0.05),
                   maxLevel: 50, unlockAt: 900),
        UpgradeDef(id: "flockSermon", name: "Уличные проповедники",
                   flavor: "Они стоят на углах и улыбаются слишком широко.",
                   symbol: "figure.walk", category: .flock, effect: .followerRateAdd(1.9),
                   maxLevel: 120, requires: "internet", requiresLevel: 3, unlockAt: 20_000),
        UpgradeDef(id: "flockCells", name: "Тайные ячейки",
                   flavor: "По три человека в каждом подвале — уже паства.",
                   symbol: "circle.hexagongrid.fill", category: .flock, effect: .followerTapAdd(2.8),
                   maxLevel: 120, requires: "recruit", requiresLevel: 3, unlockAt: 30_000),
        UpgradeDef(id: "doctrineVoid", name: "Учение пустоты",
                   flavor: "Чем больше ученик смотрит в ничто, тем больше оно платит.",
                   symbol: "sparkles", category: .flock, effect: .followerIncomeAdd(0.25),
                   maxLevel: 120, requires: "doctrine", requiresLevel: 3, unlockAt: 40_000),
        UpgradeDef(id: "flockBlood", name: "Кровные узы",
                   flavor: "Семья, связанная обрядом, крепче любой другой.",
                   symbol: "drop.triangle.fill", category: .flock, effect: .followerIncomeMult(0.06),
                   maxLevel: 50, requires: "flockTithe", requiresLevel: 3, unlockAt: 50_000),
        UpgradeDef(id: "flockSchools", name: "Воскресные школы",
                   flavor: "Детей учат раньше, чем они научатся читать.",
                   symbol: "building.columns.fill", category: .flock, effect: .followerRateAdd(185),
                   maxLevel: 120, requires: "flockSermon", requiresLevel: 3, unlockAt: 2_000_000),
        UpgradeDef(id: "flockMonastery", name: "Монастыри",
                   flavor: "За стенами молятся круглосуточно, сменами.",
                   symbol: "building.columns", category: .flock, effect: .followerIncomeAdd(2.5),
                   maxLevel: 120, requires: "doctrineVoid", requiresLevel: 3, unlockAt: 4_000_000),
        UpgradeDef(id: "flockCity", name: "Города-ульи",
                   flavor: "Целые кварталы живут по расписанию секты.",
                   symbol: "building.2.fill", category: .flock, effect: .followerRateAdd(555),
                   maxLevel: 120, requires: "flockSchools", requiresLevel: 3, unlockAt: 6_000_000),
        UpgradeDef(id: "flockSea", name: "Море паствы",
                   flavor: "Когда их миллиарды, ты уже не считаешь.",
                   symbol: "water.waves", category: .flock, effect: .followerIncomeMult(0.08),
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
                   symbol: "sparkles", category: .shadow, effect: .allMult(0.03),
                   maxLevel: 40, unlockAt: 0, baseCost: 120),
        UpgradeDef(id: "shadowAcolytes", name: "Орден служек",
                   flavor: "Они служат не тебе, а тому, что говорит через тебя.",
                   symbol: "person.wave.2.fill", category: .shadow, effect: .acolyteMult(0.12),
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
                   symbol: "seal.fill", category: .shadow, effect: .allMult(0.04),
                   maxLevel: 30, requires: "candle", requiresLevel: 3, unlockAt: 40_000),
        UpgradeDef(id: "shadowSacrifice", name: "Кровавые жертвы",
                   flavor: "Алтарь любит, когда на него кладут что-то тёплое.",
                   symbol: "flame.circle.fill", category: .shadow, effect: .acolyteMult(0.20),
                   maxLevel: 40, requires: "shadowAcolytes", requiresLevel: 3, unlockAt: 2_000_000),
        UpgradeDef(id: "shadowInquisition", name: "Инквизиция",
                   flavor: "Они приходят с вопросом и не принимают ответа.",
                   symbol: "cross.case.fill", category: .shadow, effect: .raidPowerAdd(0.06),
                   maxLevel: 25, requires: "shadowVault", requiresLevel: 3, unlockAt: 4_000_000),
        UpgradeDef(id: "shadowAbyss", name: "Печать бездны",
                   flavor: "Тот, кто видел её, уже не принадлежит себе.",
                   symbol: "circle.hexagonpath.fill", category: .shadow, effect: .allMult(0.05),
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
                   symbol: "flame.fill", category: .cult, effect: .allMult(0.04),
                   maxLevel: 30, unlockAt: 5_000_000),
        UpgradeDef(id: "cultProphecy", name: "Книга пророчеств",
                   flavor: "В ней заранее записано всё, что ты сделаешь.",
                   symbol: "scroll.fill", category: .cult, effect: .followerIncomeMult(0.07),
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
                   symbol: "moon.fill", category: .cult, effect: .followerRateAdd(75_000),
                   maxLevel: 50, requires: "cultProphecy", requiresLevel: 3, unlockAt: 800_000_000),
        UpgradeDef(id: "cultEternity", name: "Вечность Пакта",
                   flavor: "Договор, который переживёт звёзды.",
                   symbol: "infinity", category: .cult, effect: .allMult(0.06),
                   maxLevel: 20, requires: "cultMartyrs", requiresLevel: 3, unlockAt: 1_000_000_000),
        UpgradeDef(id: "cultGenesis", name: "Начало начал",
                   flavor: "То, с чего началась вся эта тьма.",
                   symbol: "sparkle", category: .cult, effect: .tapMult(0.08),
                   maxLevel: 10, requires: "cultApocrypha", requiresLevel: 3, unlockAt: 1_500_000_000),
    ]

    static func def(_ id: String) -> UpgradeDef? {
        all.first(where: { $0.id == id })
    }

    static func defs(in category: UpgradeCategory) -> [UpgradeDef] {
        all.filter { $0.category == category }
    }
}
