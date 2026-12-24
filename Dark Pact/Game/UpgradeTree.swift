import SwiftUI

// MARK: - Замедление развития

/// Общая формула цены уровня: первые два-три уровня идут по обычной цене,
/// а дальше каждый следующий уровень дорожает ещё и с дополнительной наценкой.
enum ProgressionBalance {
    static let softLevels = 2
    static let extraGrowth = 1.65
    static let globalCostScale = 1.18

    static func cost(base: Double, growth: Double, level: Int) -> Double {
        var value = base * pow(growth, Double(level)) * globalCostScale
        if level > softLevels {
            value *= pow(extraGrowth, Double(level - softLevels))
        }
        return ceil(value)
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
}

// MARK: - Эффекты улучшений

enum UpgradeEffect {
    case tapAdd(Double)              // +X к силе проповеди за уровень
    case tapMult(Double)             // ×X к силе проповеди за уровень
    case followerTapAdd(Double)      // +X учеников за проповедь за уровень
    case followerRateAdd(Double)     // +X учеников в секунду за уровень
    case followerIncomeAdd(Double)   // +X к доходу с ученика за уровень
    case followerIncomeMult(Double)  // ×X к доходу учеников за уровень
    case allMult(Double)             // ×X ко всему доходу за уровень
    case countryMult(Double)         // ×X к доходу стран за уровень
    case acolyteMult(Double)         // ×X к силе служек за уровень
    case eventRewardAdd(Double)      // +X к наградам всплесков за уровень (доля)
    case eventRateMul(Double)        // интервал всплесков ×X за уровень
    case ritualPowerMult(Double)     // ×X к силе обрядов за уровень
    case raidPowerAdd(Double)        // +X к силе рейдов за уровень (доля)
    case sphereEfficiencyAdd(Double) // +X к эффективности операций в странах за уровень (доля)
    case mediaReachAdd(Double)       // +X к медиа-охвату за уровень
    case starPowerAdd(Double)        // +X к силе звёзд за уровень (доля)
    case costReduce(Double)          // -X к цене стран, филиалов и операций за уровень (доля)

    /// Короткое описание того, что даёт один уровень.
    func perLevelText() -> String {
        switch self {
        case .tapAdd(let v): return "Сила проповеди +\(Fmt.n(v)) за ур."
        case .tapMult(let v): return "Сила проповеди ×\(Fmt.rate(v)) за ур."
        case .followerTapAdd(let v): return "Учеников за проповедь +\(Fmt.rate(v)) за ур."
        case .followerRateAdd(let v): return "Учеников в секунду +\(Fmt.rate(v)) за ур."
        case .followerIncomeAdd(let v): return "Доход с ученика +\(Fmt.rate(v)) за ур."
        case .followerIncomeMult(let v): return "Доход учеников ×\(Fmt.rate(v)) за ур."
        case .allMult(let v): return "Весь доход ×\(Fmt.rate(v)) за ур."
        case .countryMult(let v): return "Доход стран ×\(Fmt.rate(v)) за ур."
        case .acolyteMult(let v): return "Сила служек ×\(Fmt.rate(v)) за ур."
        case .eventRewardAdd(let v): return "Награды всплесков +\(Fmt.rate(v * 100))% за ур."
        case .eventRateMul(let v): return "Всплески чаще: интервал ×\(Fmt.rate(v)) за ур."
        case .ritualPowerMult(let v): return "Сила обрядов ×\(Fmt.rate(v)) за ур."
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
    let baseCost: Double
    let growth: Double
    let maxLevel: Int
    let requires: String?
    let requiresLevel: Int
    let unlockAt: Double

    var tint: Color { category.tint }

    func cost(level: Int) -> Double {
        ProgressionBalance.cost(base: baseCost, growth: growth, level: level)
    }

    var perLevelText: String { effect.perLevelText() }

    static let all: [UpgradeDef] = [
        // MARK: Проповедь — сила тапа
        UpgradeDef(id: "sermon", name: "Пылающая проповедь",
                   flavor: "Слова, что жгут разум и наполняют казну.",
                   symbol: "flame.fill", category: .sermon, effect: .tapAdd(1),
                   baseCost: 15, growth: 1.70, maxLevel: 200, requires: nil, requiresLevel: 0, unlockAt: 0),
        UpgradeDef(id: "sermonEmber", name: "Тлеющие угли",
                   flavor: "Старые проповеди не гаснут — они тлеют под кожей.",
                   symbol: "flame", category: .sermon, effect: .tapAdd(2),
                   baseCost: 250, growth: 1.75, maxLevel: 150, requires: "sermon", requiresLevel: 5, unlockAt: 0),
        UpgradeDef(id: "sermonChoir", name: "Хор во тьме",
                   flavor: "Когда поют сотни голосов, сомнения не слышно.",
                   symbol: "music.note.list", category: .sermon, effect: .tapMult(1.15),
                   baseCost: 1_500, growth: 1.90, maxLevel: 50, requires: "sermon", requiresLevel: 10, unlockAt: 1_000),
        UpgradeDef(id: "sermonLitany", name: "Пепельная литания",
                   flavor: "Каждое слово — горсть пепла на языке.",
                   symbol: "book.closed.fill", category: .sermon, effect: .tapAdd(12),
                   baseCost: 15_000, growth: 1.85, maxLevel: 150, requires: "sermonEmber", requiresLevel: 5, unlockAt: 5_000),
        UpgradeDef(id: "sermonBlood", name: "Кровавые слова",
                   flavor: "Имя, произнесённое с кровью на губах, звучит громче.",
                   symbol: "drop.fill", category: .sermon, effect: .tapMult(1.20),
                   baseCost: 120_000, growth: 2.00, maxLevel: 50, requires: "sermonChoir", requiresLevel: 5, unlockAt: 40_000),
        UpgradeDef(id: "sermonAbyss", name: "Слова бездны",
                   flavor: "Бездна отвечает эхом, и эхо приносит влияние.",
                   symbol: "eye.fill", category: .sermon, effect: .tapAdd(150),
                   baseCost: 1_500_000, growth: 1.90, maxLevel: 150, requires: "sermonLitany", requiresLevel: 5, unlockAt: 500_000),
        UpgradeDef(id: "sermonHymn", name: "Гимн конца",
                   flavor: "Его поют перед каждым концом света.",
                   symbol: "music.quarternote.3", category: .sermon, effect: .tapMult(1.25),
                   baseCost: 20_000_000, growth: 2.10, maxLevel: 40, requires: "sermonBlood", requiresLevel: 5, unlockAt: 5_000_000),
        UpgradeDef(id: "sermonCrown", name: "Венец проповеди",
                   flavor: "Корона из чужих обещаний.",
                   symbol: "crown.fill", category: .sermon, effect: .tapAdd(4_000),
                   baseCost: 300_000_000, growth: 1.95, maxLevel: 150, requires: "sermonAbyss", requiresLevel: 5, unlockAt: 60_000_000),
        UpgradeDef(id: "sermonEcho", name: "Эхо в костях",
                   flavor: "Слова отскакивают от рёбер и возвращаются вдвойне.",
                   symbol: "wave.3.right", category: .sermon, effect: .tapMult(1.30),
                   baseCost: 5_000_000_000, growth: 2.20, maxLevel: 30, requires: "sermonHymn", requiresLevel: 5, unlockAt: 1_000_000_000),

        // MARK: Паства — ученики и их доход
        UpgradeDef(id: "recruit", name: "Вербовка у алтаря",
                   flavor: "Слабые духом сами идут на свет свечей.",
                   symbol: "person.2.fill", category: .flock, effect: .followerTapAdd(0.4),
                   baseCost: 60, growth: 1.65, maxLevel: 150, requires: nil, requiresLevel: 0, unlockAt: 0),
        UpgradeDef(id: "internet", name: "Проповедь в интернете",
                   flavor: "Стримы и ролики: каждый просмотр — потенциальная душа.",
                   symbol: "antenna.radiowaves.left.and.right", category: .flock, effect: .followerRateAdd(0.3),
                   baseCost: 150, growth: 1.70, maxLevel: 150, requires: nil, requiresLevel: 0, unlockAt: 0),
        UpgradeDef(id: "flockSermon", name: "Уличные проповедники",
                   flavor: "Они стоят на углах и улыбаются слишком широко.",
                   symbol: "figure.walk", category: .flock, effect: .followerRateAdd(0.6),
                   baseCost: 400, growth: 1.70, maxLevel: 120, requires: "recruit", requiresLevel: 3, unlockAt: 200),
        UpgradeDef(id: "doctrine", name: "Глубокое учение",
                   flavor: "Ученики молятся даже во сне.",
                   symbol: "book.fill", category: .flock, effect: .followerIncomeAdd(0.2),
                   baseCost: 600, growth: 1.80, maxLevel: 150, requires: nil, requiresLevel: 0, unlockAt: 0),
        UpgradeDef(id: "flockCells", name: "Тайные ячейки",
                   flavor: "По три человека в каждом подвале — уже паства.",
                   symbol: "circle.hexagongrid.fill", category: .flock, effect: .followerTapAdd(2),
                   baseCost: 9_000, growth: 1.80, maxLevel: 120, requires: "recruit", requiresLevel: 10, unlockAt: 3_000),
        UpgradeDef(id: "flockTithe", name: "Десятина",
                   flavor: "Каждый отдаёт десятую часть — и благодарит.",
                   symbol: "percent", category: .flock, effect: .followerIncomeMult(1.12),
                   baseCost: 30_000, growth: 1.90, maxLevel: 50, requires: "doctrine", requiresLevel: 5, unlockAt: 12_000),
        UpgradeDef(id: "flockSchools", name: "Воскресные школы",
                   flavor: "Детей учат раньше, чем они научатся читать.",
                   symbol: "building.columns.fill", category: .flock, effect: .followerRateAdd(30),
                   baseCost: 60_000, growth: 1.80, maxLevel: 120, requires: "flockSermon", requiresLevel: 5, unlockAt: 25_000),
        UpgradeDef(id: "flockMonastery", name: "Монастыри",
                   flavor: "За стенами молятся круглосуточно, сменами.",
                   symbol: "building.columns", category: .flock, effect: .followerRateAdd(250),
                   baseCost: 800_000, growth: 1.85, maxLevel: 120, requires: "flockSchools", requiresLevel: 5, unlockAt: 300_000),
        UpgradeDef(id: "flockBlood", name: "Кровные узы",
                   flavor: "Семья, связанная обрядом, крепче любой другой.",
                   symbol: "drop.triangle.fill", category: .flock, effect: .followerIncomeMult(1.15),
                   baseCost: 3_000_000, growth: 2.00, maxLevel: 50, requires: "flockTithe", requiresLevel: 5, unlockAt: 1_000_000),
        UpgradeDef(id: "doctrineVoid", name: "Учение пустоты",
                   flavor: "Чем больше ученик смотрит в ничто, тем больше оно платит.",
                   symbol: "sparkles", category: .flock, effect: .followerIncomeAdd(12),
                   baseCost: 40_000_000, growth: 1.95, maxLevel: 120, requires: "doctrine", requiresLevel: 10, unlockAt: 10_000_000),
        UpgradeDef(id: "flockCity", name: "Города-ульи",
                   flavor: "Целые кварталы живут по расписанию секты.",
                   symbol: "building.2.fill", category: .flock, effect: .followerRateAdd(6_000),
                   baseCost: 60_000_000, growth: 1.90, maxLevel: 120, requires: "flockMonastery", requiresLevel: 5, unlockAt: 20_000_000),
        UpgradeDef(id: "flockSea", name: "Море паствы",
                   flavor: "Когда их миллиарды, ты уже не считаешь.",
                   symbol: "water.waves", category: .flock, effect: .followerIncomeMult(1.20),
                   baseCost: 300_000_000, growth: 2.10, maxLevel: 40, requires: "flockBlood", requiresLevel: 5, unlockAt: 100_000_000),

        // MARK: СМИ
        UpgradeDef(id: "mediaLeaflet", name: "Подпольные листовки",
                   flavor: "Бумага дешевле, чем совесть.",
                   symbol: "doc.text.fill", category: .media, effect: .mediaReachAdd(2),
                   baseCost: 2_500, growth: 1.80, maxLevel: 100, requires: "internet", requiresLevel: 1, unlockAt: 1_000),
        UpgradeDef(id: "mediaPaper", name: "Своя газета",
                   flavor: "Утренний тираж промывает мозги лучше кофе.",
                   symbol: "newspaper.fill", category: .media, effect: .mediaReachAdd(10),
                   baseCost: 40_000, growth: 1.85, maxLevel: 100, requires: "mediaLeaflet", requiresLevel: 5, unlockAt: 20_000),
        UpgradeDef(id: "mediaRadio", name: "Ночное радио",
                   flavor: "Шёпот в наушниках — всё равно что шёпот в ухо.",
                   symbol: "radio.fill", category: .media, effect: .mediaReachAdd(40),
                   baseCost: 400_000, growth: 1.90, maxLevel: 100, requires: "mediaPaper", requiresLevel: 5, unlockAt: 150_000),
        UpgradeDef(id: "mediaTv", name: "Телеканал «Пакт-ТВ»",
                   flavor: "Эфир круглосуточный, совесть выключена.",
                   symbol: "tv.fill", category: .media, effect: .mediaReachAdd(180),
                   baseCost: 8_000_000, growth: 1.95, maxLevel: 100, requires: "mediaRadio", requiresLevel: 5, unlockAt: 2_000_000),
        UpgradeDef(id: "mediaNet", name: "Сеть соцсетей",
                   flavor: "Лента, в которой нет ничего, кроме воли Пакта.",
                   symbol: "network", category: .media, effect: .mediaReachAdd(800),
                   baseCost: 150_000_000, growth: 2.00, maxLevel: 100, requires: "mediaTv", requiresLevel: 5, unlockAt: 50_000_000),
        UpgradeDef(id: "mediaGlobal", name: "Мировая медиаимперия",
                   flavor: "Все каналы планеты говорят одним голосом.",
                   symbol: "globe", category: .media, effect: .mediaReachAdd(3_500),
                   baseCost: 4_000_000_000, growth: 2.10, maxLevel: 50, requires: "mediaNet", requiresLevel: 5, unlockAt: 1_000_000_000),
        UpgradeDef(id: "mediaPropaganda", name: "Отдел пропаганды",
                   flavor: "Правда — это то, что успели напечатать первым.",
                   symbol: "megaphone.fill", category: .media, effect: .eventRewardAdd(0.15),
                   baseCost: 60_000, growth: 1.95, maxLevel: 25, requires: "mediaPaper", requiresLevel: 1, unlockAt: 30_000),
        UpgradeDef(id: "mediaViral", name: "Вирусный отдел",
                   flavor: "Они знают, что ты посмотришь, ещё до тебя.",
                   symbol: "bolt.fill", category: .media, effect: .eventRateMul(0.94),
                   baseCost: 250_000, growth: 2.00, maxLevel: 15, requires: "mediaPropaganda", requiresLevel: 3, unlockAt: 100_000),
        UpgradeDef(id: "mediaBlackPR", name: "Чёрный пиар",
                   flavor: "Грязь, выставленная на витрину, продаётся лучше правды.",
                   symbol: "speaker.slash.fill", category: .media, effect: .raidPowerAdd(0.10),
                   baseCost: 2_000_000, growth: 2.00, maxLevel: 25, requires: "mediaPropaganda", requiresLevel: 5, unlockAt: 800_000),
        UpgradeDef(id: "mediaStars", name: "Светская хроника",
                   flavor: "Сегодня в журнале: с кем ужинала звезда и кому она молится.",
                   symbol: "star.fill", category: .media, effect: .starPowerAdd(0.10),
                   baseCost: 5_000_000, growth: 2.00, maxLevel: 25, requires: "mediaViral", requiresLevel: 3, unlockAt: 2_000_000),

        // MARK: Тайные дела
        UpgradeDef(id: "candle", name: "Вечная свеча",
                   flavor: "Реликт из крипты под храмом. Не знает темноты.",
                   symbol: "sparkles", category: .shadow, effect: .allMult(1.15),
                   baseCost: 2_500, growth: 2.30, maxLevel: 40, requires: nil, requiresLevel: 0, unlockAt: 0),
        UpgradeDef(id: "shadowAcolytes", name: "Орден служек",
                   flavor: "Они служат не тебе, а тому, что говорит через тебя.",
                   symbol: "person.wave.2.fill", category: .shadow, effect: .acolyteMult(1.25),
                   baseCost: 25_000, growth: 2.00, maxLevel: 50, requires: "candle", requiresLevel: 1, unlockAt: 10_000),
        UpgradeDef(id: "shadowRites", name: "Тайные обряды",
                   flavor: "То, что не описано в книгах, работает сильнее.",
                   symbol: "moon.stars.fill", category: .shadow, effect: .ritualPowerMult(1.20),
                   baseCost: 150_000, growth: 2.00, maxLevel: 25, requires: "candle", requiresLevel: 3, unlockAt: 60_000),
        UpgradeDef(id: "shadowVault", name: "Крипта-хранилище",
                   flavor: "В подземельях хранят не золото, а рычаги влияния.",
                   symbol: "archivebox.fill", category: .shadow, effect: .costReduce(0.03),
                   baseCost: 800_000, growth: 2.10, maxLevel: 15, requires: "candle", requiresLevel: 5, unlockAt: 300_000),
        UpgradeDef(id: "shadowSilence", name: "Обет молчания",
                   flavor: "Молчание стоит дороже любой рекламы.",
                   symbol: "lock.fill", category: .shadow, effect: .eventRewardAdd(0.20),
                   baseCost: 8_000_000, growth: 2.05, maxLevel: 20, requires: "shadowRites", requiresLevel: 1, unlockAt: 3_000_000),
        UpgradeDef(id: "shadowSacrifice", name: "Кровавые жертвы",
                   flavor: "Алтарь любит, когда на него кладут что-то тёплое.",
                   symbol: "flame.circle.fill", category: .shadow, effect: .tapAdd(600),
                   baseCost: 5_000_000, growth: 2.00, maxLevel: 150, requires: "shadowAcolytes", requiresLevel: 5, unlockAt: 2_000_000),
        UpgradeDef(id: "shadowInquisition", name: "Инквизиция",
                   flavor: "Они приходят с вопросом и не принимают ответа.",
                   symbol: "cross.case.fill", category: .shadow, effect: .raidPowerAdd(0.25),
                   baseCost: 20_000_000, growth: 2.10, maxLevel: 20, requires: "shadowVault", requiresLevel: 3, unlockAt: 8_000_000),
        UpgradeDef(id: "shadowBlood", name: "Кровавый договор",
                   flavor: "Подпись ставится не чернилами.",
                   symbol: "seal.fill", category: .shadow, effect: .allMult(1.20),
                   baseCost: 40_000_000, growth: 2.20, maxLevel: 20, requires: "shadowRites", requiresLevel: 3, unlockAt: 15_000_000),
        UpgradeDef(id: "shadowAbyss", name: "Печать бездны",
                   flavor: "Тот, кто видел её, уже не принадлежит себе.",
                   symbol: "circle.hexagonpath.fill", category: .shadow, effect: .allMult(1.25),
                   baseCost: 1_000_000_000, growth: 2.30, maxLevel: 15, requires: "shadowBlood", requiresLevel: 5, unlockAt: 300_000_000),

        // MARK: Мир — страны и сферы
        UpgradeDef(id: "worldMap", name: "Карты и проводники",
                   flavor: "Местные проводники знают, где прячутся чужие боги.",
                   symbol: "map.fill", category: .world, effect: .sphereEfficiencyAdd(0.08),
                   baseCost: 12_000, growth: 1.90, maxLevel: 50, requires: "sermon", requiresLevel: 5, unlockAt: 4_000),
        UpgradeDef(id: "worldTrade", name: "Торговые пути",
                   flavor: "Караваны везут товар в одну сторону, веру — в обе.",
                   symbol: "shippingbox.fill", category: .world, effect: .countryMult(1.12),
                   baseCost: 150_000, growth: 2.00, maxLevel: 50, requires: "worldMap", requiresLevel: 3, unlockAt: 50_000),
        UpgradeDef(id: "worldBribes", name: "Подкуп чиновников",
                   flavor: "Любая граница открывается перед правильным конвертом.",
                   symbol: "banknote.fill", category: .world, effect: .costReduce(0.04),
                   baseCost: 500_000, growth: 2.10, maxLevel: 15, requires: "worldTrade", requiresLevel: 2, unlockAt: 200_000),
        UpgradeDef(id: "worldEmbassies", name: "Тайные посольства",
                   flavor: "Послы Пакта не пьют вино и не снимают перчаток.",
                   symbol: "globe.europe.africa.fill", category: .world, effect: .sphereEfficiencyAdd(0.12),
                   baseCost: 4_000_000, growth: 2.00, maxLevel: 50, requires: "worldBribes", requiresLevel: 2, unlockAt: 1_500_000),
        UpgradeDef(id: "worldCult", name: "Мировой культ",
                   flavor: "Религия, которая не знает границ, — уже не религия.",
                   symbol: "flame.circle", category: .world, effect: .countryMult(1.20),
                   baseCost: 100_000_000, growth: 2.10, maxLevel: 40, requires: "worldEmbassies", requiresLevel: 3, unlockAt: 30_000_000),
        UpgradeDef(id: "worldOutreach", name: "Дальние миссии",
                   flavor: "Там, где никогда не слышали о Пакте, уже ждут.",
                   symbol: "paperplane.fill", category: .world, effect: .sphereEfficiencyAdd(0.20),
                   baseCost: 300_000_000, growth: 2.10, maxLevel: 30, requires: "worldEmbassies", requiresLevel: 5, unlockAt: 100_000_000),
        UpgradeDef(id: "worldEmpire", name: "Империя тени",
                   flavor: "Ни одной страны без нашего алтаря.",
                   symbol: "crown.fill", category: .world, effect: .countryMult(1.30),
                   baseCost: 2_000_000_000, growth: 2.20, maxLevel: 30, requires: "worldCult", requiresLevel: 5, unlockAt: 500_000_000),

        // MARK: Культ — звёзды и глобальные множители
        UpgradeDef(id: "cultLegends", name: "Легенды о Пакте",
                   flavor: "Сказки рассказывают быстрее, чем новости.",
                   symbol: "text.book.closed.fill", category: .cult, effect: .starPowerAdd(0.15),
                   baseCost: 800_000, growth: 2.00, maxLevel: 40, requires: "mediaStars", requiresLevel: 1, unlockAt: 400_000),
        UpgradeDef(id: "cultMartyrs", name: "Мученики веры",
                   flavor: "Каждый погибший — вечный знаменосец.",
                   symbol: "flame.fill", category: .cult, effect: .allMult(1.10),
                   baseCost: 1_200_000, growth: 2.00, maxLevel: 30, requires: "doctrine", requiresLevel: 5, unlockAt: 500_000),
        UpgradeDef(id: "cultProphecy", name: "Книга пророчеств",
                   flavor: "В ней заранее записано всё, что ты сделаешь.",
                   symbol: "scroll.fill", category: .cult, effect: .followerIncomeMult(1.20),
                   baseCost: 15_000_000, growth: 2.15, maxLevel: 30, requires: "cultMartyrs", requiresLevel: 3, unlockAt: 5_000_000),
        UpgradeDef(id: "cultIdols", name: "Кумиры толпы",
                   flavor: "Толпа любит тех, кто уже любим, — и молится им.",
                   symbol: "person.3.fill", category: .cult, effect: .starPowerAdd(0.20),
                   baseCost: 60_000_000, growth: 2.10, maxLevel: 40, requires: "cultLegends", requiresLevel: 5, unlockAt: 20_000_000),
        UpgradeDef(id: "cultApocrypha", name: "Апокрифы",
                   flavor: "Чем меньше людей их читали, тем сильнее они звучат.",
                   symbol: "books.vertical.fill", category: .cult, effect: .ritualPowerMult(1.30),
                   baseCost: 400_000_000, growth: 2.20, maxLevel: 20, requires: "shadowRites", requiresLevel: 5, unlockAt: 150_000_000),
        UpgradeDef(id: "cultNight", name: "Ночь длиною в век",
                   flavor: "Одна молитва — и сутки не заканчиваются.",
                   symbol: "moon.fill", category: .cult, effect: .followerRateAdd(120_000),
                   baseCost: 3_000_000_000, growth: 2.10, maxLevel: 50, requires: "flockCity", requiresLevel: 5, unlockAt: 1_000_000_000),
        UpgradeDef(id: "cultEternity", name: "Вечность Пакта",
                   flavor: "Договор, который переживёт звёзды.",
                   symbol: "infinity", category: .cult, effect: .allMult(1.30),
                   baseCost: 15_000_000_000, growth: 2.30, maxLevel: 20, requires: "shadowAbyss", requiresLevel: 3, unlockAt: 5_000_000_000),
        UpgradeDef(id: "cultGenesis", name: "Начало начал",
                   flavor: "То, с чего началась вся эта тьма.",
                   symbol: "sparkle", category: .cult, effect: .tapMult(1.50),
                   baseCost: 60_000_000_000, growth: 2.40, maxLevel: 10, requires: "cultEternity", requiresLevel: 1, unlockAt: 20_000_000_000),
    ]

    static func def(_ id: String) -> UpgradeDef? {
        all.first(where: { $0.id == id })
    }

    static func defs(in category: UpgradeCategory) -> [UpgradeDef] {
        all.filter { $0.category == category }
    }
}
