import Foundation
import SwiftUI
import UIKit

// MARK: - Тактильный отклик

@MainActor
enum Haptics {
    private static let tapGen = UIImpactFeedbackGenerator(style: .medium)
    private static let heavyGen = UIImpactFeedbackGenerator(style: .heavy)
    private static let noteGen = UINotificationFeedbackGenerator()

    static func tapBeat() { tapGen.impactOccurred() }
    static func purchase() { heavyGen.impactOccurred() }
    static func success() { noteGen.notificationOccurred(.success) }
    static func warning() { noteGen.notificationOccurred(.warning) }
}

// MARK: - Улучшения

enum UpgradeID: String, CaseIterable, Identifiable {
    case sermon, recruit, internet, doctrine, candle
    var id: String { rawValue }
}

struct UpgradeDef: Identifiable {
    let id: UpgradeID
    let name: String
    let flavor: String
    let symbol: String
    let tint: Color
    let baseCost: Double
    let growth: Double

    func cost(level: Int) -> Double {
        ceil(baseCost * pow(growth, Double(level)))
    }

    func effect(_ level: Int) -> String {
        switch id {
        case .sermon:
            return "Влияние за проповедь: +\(Fmt.n(Double(1 + level)))"
        case .recruit:
            return "Учеников за проповедь: +\(Fmt.rate(0.4 * Double(level)))"
        case .internet:
            return "Учеников в секунду: +\(Fmt.rate(0.3 * Double(level)))"
        case .doctrine:
            return "Влияние/с с одного ученика: \(Fmt.rate(0.5 + 0.2 * Double(level)))"
        case .candle:
            return "Множитель всего дохода: ×\(Fmt.rate(pow(1.15, Double(level))))"
        }
    }

    static func def(_ id: UpgradeID) -> UpgradeDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [UpgradeDef] = [
        UpgradeDef(id: .sermon, name: "Пылающая проповедь",
                   flavor: "Слова, что жгут разум и наполняют казну.",
                   symbol: "flame.fill", tint: .inkAmber, baseCost: 15, growth: 1.55),
        UpgradeDef(id: .recruit, name: "Вербовка у алтаря",
                   flavor: "Слабые духом сами идут на свет свечей.",
                   symbol: "person.2.fill", tint: .inkRedBright, baseCost: 60, growth: 1.65),
        UpgradeDef(id: .internet, name: "Проповедь в интернете",
                   flavor: "Стримы и ролики: каждый просмотр — потенциальная душа.",
                   symbol: "antenna.radiowaves.left.and.right", tint: .inkBone, baseCost: 150, growth: 1.70),
        UpgradeDef(id: .doctrine, name: "Глубокое учение",
                   flavor: "Ученики молятся даже во сне.",
                   symbol: "book.closed.fill", tint: .inkRed, baseCost: 400, growth: 1.80),
        UpgradeDef(id: .candle, name: "Вечная свеча",
                   flavor: "Реликт из крипты под храмом. Не знает темноты.",
                   symbol: "sparkles", tint: .inkAmberHi, baseCost: 2500, growth: 2.30),
    ]
}

// MARK: - Обряды

enum RitualID: String, CaseIterable, Identifiable {
    case blackMass, bloodMoon, abyssCall
    var id: String { rawValue }
}

struct RitualDef: Identifiable {
    let id: RitualID
    let name: String
    let effectDesc: String
    let symbol: String
    let unlockAt: Double
    let cost: Double
    let duration: TimeInterval
    let cooldown: TimeInterval

    static func def(_ id: RitualID) -> RitualDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [RitualDef] = [
        RitualDef(id: .blackMass, name: "Чёрная месса",
                  effectDesc: "×3 ко всему доходу на 60 с",
                  symbol: "moon.stars.fill",
                  unlockAt: 3000, cost: 5000, duration: 60, cooldown: 180),
        RitualDef(id: .bloodMoon, name: "Кровавая луна",
                  effectDesc: "×2 к силе проповеди на 30 с",
                  symbol: "moon.haze.fill",
                  unlockAt: 10000, cost: 20000, duration: 30, cooldown: 150),
        RitualDef(id: .abyssCall, name: "Зов бездны",
                  effectDesc: "Мгновенный приток учеников: 60 с дохода, минимум 3",
                  symbol: "hurricane",
                  unlockAt: 50000, cost: 100000, duration: 0, cooldown: 300),
    ]
}

// MARK: - Регионы

enum RegionID: String, CaseIterable, Identifiable {
    case capital, suburbs, harbor, mountainKeep, wasteland, outlands
    var id: String { rawValue }
}

struct RegionDef: Identifiable {
    let id: RegionID
    let name: String
    let desc: String
    let symbol: String
    let cost: Double
    let income: Double
    let cities: [String]

    static func def(_ id: RegionID) -> RegionDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [RegionDef] = [
        RegionDef(id: .capital, name: "Столица",
                  desc: "Миллионы душ в бетонных коробках.",
                  symbol: "building.2.fill", cost: 1200, income: 1,
                  cities: ["Центр", "Старый квартал", "Вокзал"]),
        RegionDef(id: .suburbs, name: "Пригороды",
                  desc: "Тихие улицы, громкие шёпоты.",
                  symbol: "house.fill", cost: 10000, income: 8,
                  cities: ["Спальный район", "Стройка", "Дачи"]),
        RegionDef(id: .harbor, name: "Гавань",
                  desc: "Контрабанда реликвий и веры.",
                  symbol: "water.waves", cost: 100000, income: 83,
                  cities: ["Порт", "Склады", "Матросский квартал"]),
        RegionDef(id: .mountainKeep, name: "Горная крепость",
                  desc: "Шахты, где добывают не только руду.",
                  symbol: "hammer.fill", cost: 1e6, income: 833,
                  cities: ["Шахта", "Крепость", "Перевал"]),
        RegionDef(id: .wasteland, name: "Пустошь",
                  desc: "Никто не заметит ещё один культ.",
                  symbol: "sun.haze.fill", cost: 1e7, income: 8333,
                  cities: ["Выжженные поля", "Караван-сарай", "Долина костей"]),
        RegionDef(id: .outlands, name: "Чужеземье",
                  desc: "Дальние земли и чужие боги.",
                  symbol: "globe", cost: 1e8, income: 83333,
                  cities: ["Восточный квартал", "Храм чужих богов", "Кочевья"]),
    ]
}

// MARK: - Реликвии

enum RelicID: String, CaseIterable, Identifiable {
    case skulls, chalice, seal, shard, tooth, crown, heart, eye
    var id: String { rawValue }
}

enum RelicKind {
    case taps, influence, followers
}

struct RelicDef: Identifiable {
    let id: RelicID
    let name: String
    let flavor: String
    let symbol: String
    let bonus: Double
    let kind: RelicKind
    let threshold: Double

    func milestoneText() -> String {
        switch kind {
        case .taps: return "Веха: \(Fmt.n(threshold)) проповедей"
        case .influence: return "Веха: \(Fmt.n(threshold)) влияния собрано"
        case .followers: return "Веха: \(Fmt.n(threshold)) учеников"
        }
    }

    func progressText(taps: Int, influence: Double, followers: Double) -> String {
        switch kind {
        case .taps: return "\(Fmt.n(Double(taps))) / \(Fmt.n(threshold))"
        case .influence: return "\(Fmt.n(influence)) / \(Fmt.n(threshold))"
        case .followers: return "\(Fmt.n(followers)) / \(Fmt.n(threshold))"
        }
    }

    func isMet(taps: Int, influence: Double, followers: Double) -> Bool {
        switch kind {
        case .taps: return Double(taps) >= threshold
        case .influence: return influence >= threshold
        case .followers: return followers >= threshold
        }
    }

    static let all: [RelicDef] = [
        RelicDef(id: .skulls, name: "Черепа предков",
                 flavor: "Первые, кто поверил без доказательств.",
                 symbol: "skull.fill", bonus: 0.05, kind: .taps, threshold: 100),
        RelicDef(id: .chalice, name: "Кровавый потир",
                 flavor: "Не пустеет никогда.",
                 symbol: "drop.circle.fill", bonus: 0.10, kind: .influence, threshold: 10000),
        RelicDef(id: .seal, name: "Печать стража",
                 flavor: "Сотня душ — и замок поддался.",
                 symbol: "shield.fill", bonus: 0.15, kind: .followers, threshold: 100),
        RelicDef(id: .shard, name: "Осколок бездны",
                 flavor: "Он тёплый на ощупь. Это неправильно.",
                 symbol: "diamond.fill", bonus: 0.20, kind: .influence, threshold: 1e6),
        RelicDef(id: .tooth, name: "Зуб левиафана",
                 flavor: "Найден в том, что выловили сетью.",
                 symbol: "water.waves", bonus: 0.25, kind: .taps, threshold: 500),
        RelicDef(id: .crown, name: "Корона ереси",
                 flavor: "Десять тысяч голов под одним культом.",
                 symbol: "crown.fill", bonus: 0.30, kind: .followers, threshold: 10000),
        RelicDef(id: .heart, name: "Сердце пустоши",
                 flavor: "Бьётся раз в столетие. Сегодня его очередь.",
                 symbol: "heart.circle.fill", bonus: 0.40, kind: .influence, threshold: 1e8),
        RelicDef(id: .eye, name: "Око бездны",
                 flavor: "Смотрит в ответ.",
                 symbol: "eye.circle.fill", bonus: 0.50, kind: .followers, threshold: 100000),
    ]

    static func def(_ id: RelicID) -> RelicDef? {
        all.first(where: { $0.id == id })
    }
}

// MARK: - Престиж: Печати Пакта

enum PrestigeID: String, CaseIterable, Identifiable {
    case flesh, souls, capital
    var id: String { rawValue }
}

struct PrestigeDef: Identifiable {
    let id: PrestigeID
    let name: String
    let flavor: String
    let symbol: String
    let maxLevel: Int

    /// Стоимость следующего уровня в печатях.
    func cost(_ level: Int) -> Int { level + 1 }

    func effectText(_ level: Int) -> String {
        switch id {
        case .flesh:
            return "Сила проповеди ×\(Fmt.n(pow(2, Double(level))))"
        case .souls:
            return "Доход учеников ×\(Fmt.rate(pow(1.5, Double(level))))"
        case .capital:
            return level == 0 ? "Старт: без влияния" : "Старт: \(Fmt.n(pow(10, 2 * Double(level) + 1))) влияния"
        }
    }

    static let all: [PrestigeDef] = [
        PrestigeDef(id: .flesh, name: "Власть над плотью",
                    flavor: "Каждое слово вдвое тяжелее.",
                    symbol: "hand.raised.fill", maxLevel: 10),
        PrestigeDef(id: .souls, name: "Власть над душами",
                    flavor: "Ученики молятся усерднее.",
                    symbol: "person.3.fill", maxLevel: 10),
        PrestigeDef(id: .capital, name: "Стартовый капитал",
                    flavor: "Начинать новый забег — не с нуля.",
                    symbol: "banknote.fill", maxLevel: 3),
    ]
}

// MARK: - События, летопись и достижения

struct ChronicleEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let date: Date
    let text: String
}

struct EventChoice: Identifiable {
    let id = UUID()
    let label: String
    let influence: Double
    let followersDelta: Double
}

struct PendingEvent: Identifiable {
    let id = UUID()
    let title: String
    let body: String
    let symbol: String
    let choices: [EventChoice]
}

enum AchievementID: String, CaseIterable, Identifiable {
    case flock50, taps1000, firstRegion, runMillion, relics4, firstRebirth
    var id: String { rawValue }
}

struct AchievementDef: Identifiable {
    let id: AchievementID
    let name: String
    let desc: String
    let symbol: String

    @MainActor
    func isMet(_ game: GameState) -> Bool {
        switch id {
        case .flock50: return game.followers >= 50
        case .taps1000: return game.totalTaps >= 1000
        case .firstRegion: return game.ownedRegions.count >= 1
        case .runMillion: return game.runInfluence >= 1e6
        case .relics4: return game.collectedRelics.count >= 4
        case .firstRebirth: return game.rebirths >= 1
        }
    }

    @MainActor
    func progressText(_ game: GameState) -> String {
        switch id {
        case .flock50: return "\(Fmt.n(game.followers)) / 50"
        case .taps1000: return "\(Fmt.n(Double(game.totalTaps))) / 1К"
        case .firstRegion: return "\(game.ownedRegions.count) / 1"
        case .runMillion: return "\(Fmt.n(game.runInfluence)) / 1М"
        case .relics4: return "\(game.collectedRelics.count) / 4"
        case .firstRebirth: return "\(game.rebirths) / 1"
        }
    }

    static let all: [AchievementDef] = [
        AchievementDef(id: .flock50, name: "Паства собрана",
                       desc: "Иметь 50 учеников одновременно.",
                       symbol: "person.2.fill"),
        AchievementDef(id: .taps1000, name: "Голос не дрогнул",
                       desc: "Провести 1000 проповедей.",
                       symbol: "flame.fill"),
        AchievementDef(id: .firstRegion, name: "Первый город за нами",
                       desc: "Обратить первый регион мира.",
                       symbol: "map.fill"),
        AchievementDef(id: .runMillion, name: "Миллион за забег",
                       desc: "Собрать 1М влияния за один забег.",
                       symbol: "banknote.fill"),
        AchievementDef(id: .relics4, name: "Хранитель крипты",
                       desc: "Собрать 4 реликвии.",
                       symbol: "diamond.fill"),
        AchievementDef(id: .firstRebirth, name: "Круг завершён",
                       desc: "Переродиться впервые.",
                       symbol: "arrow.triangle.2.circlepath"),
    ]
}

// MARK: - Каналы интернет-проповеди

enum ChannelID: String, CaseIterable, Identifiable {
    case blog, podcast, stream, tv
    var id: String { rawValue }
}

struct ChannelDef: Identifiable {
    let id: ChannelID
    let name: String
    let flavor: String
    let symbol: String
    let baseCost: Double
    let growth: Double
    let maxLevel: Int

    func cost(_ level: Int) -> Double {
        ceil(baseCost * pow(growth, Double(level)))
    }

    static let all: [ChannelDef] = [
        ChannelDef(id: .blog, name: "Текстовый блог",
                   flavor: "Сотни глаз на каждую проповедь.",
                   symbol: "doc.richtext.fill", baseCost: 3000, growth: 2.2, maxLevel: 10),
        ChannelDef(id: .podcast, name: "Подкаст «Глас ночи»",
                   flavor: "Голос в наушниках — всё равно что шёпот в ухо.",
                   symbol: "mic.fill", baseCost: 15000, growth: 2.3, maxLevel: 10),
        ChannelDef(id: .stream, name: "Ночной стрим",
                   flavor: "Паства в чате молится в реальном времени.",
                   symbol: "dot.radiowaves.left.and.right", baseCost: 80000, growth: 2.4, maxLevel: 10),
        ChannelDef(id: .tv, name: "Телеканал «Пакт-ТВ»",
                   flavor: "Эфир круглосуточный, совесть выключена.",
                   symbol: "video.fill", baseCost: 400000, growth: 2.5, maxLevel: 10),
    ]
}

// MARK: - Служки

struct AcolyteInfo {
    static let baseCost: Double = 500
    static let growth: Double = 1.6
}

// MARK: - Оффлайн-доход

struct OfflineGains: Identifiable {
    let id = UUID()
    let influence: Double
    let followers: Double
    let seconds: TimeInterval
}

// MARK: - Сохранение

private struct SaveData: Codable {
    var influence: Double
    var followers: Double
    var totalInfluence: Double
    var totalTaps: Int
    var levels: [String: Int]
    var ritualEnds: [String: Date]?
    var cooldownEnds: [String: Date]?
    var ownedRegions: [String]?
    var branches: [String: Int]?
    var collectedRelics: [String]?
    var seals: Int?
    var prestigeLevels: [String: Int]?
    var rebirths: Int?
    var runInfluence: Double?
    var chronicle: [ChronicleEntry]?
    var claimedAchievements: [String]?
    var channelLevels: [String: Int]?
    var acolytes: Int?
    var hapticsOn: Bool
    var startedAt: Date
    var lastSaved: Date
}

// MARK: - Состояние игры

@MainActor
final class GameState: ObservableObject {
    @Published private(set) var influence: Double = 0
    @Published private(set) var followers: Double = 0
    @Published private(set) var totalInfluence: Double = 0
    @Published private(set) var totalTaps: Int = 0
    @Published private(set) var levels: [UpgradeID: Int] = [:]
    @Published var hapticsOn = true
    @Published var offlineGains: OfflineGains?
    @Published private(set) var ritualEnds: [RitualID: Date] = [:]
    @Published private(set) var cooldownEnds: [RitualID: Date] = [:]
    @Published private(set) var ownedRegions: Set<RegionID> = []
    @Published private(set) var branches: [RegionID: Int] = [:]
    @Published private(set) var collectedRelics: Set<RelicID> = []
    @Published private(set) var seals: Int = 0
    @Published private(set) var prestigeLevels: [PrestigeID: Int] = [:]
    @Published private(set) var rebirths: Int = 0
    @Published private(set) var runInfluence: Double = 0
    @Published private(set) var pendingEvent: PendingEvent?
    @Published private(set) var chronicle: [ChronicleEntry] = []
    @Published private(set) var claimedAchievements: Set<AchievementID> = []
    @Published private(set) var channelLevels: [ChannelID: Int] = [:]
    @Published private(set) var acolytes: Int = 0

    private var nextEventAt = Date().addingTimeInterval(180)

    private(set) var startedAt = Date()
    private var lastSaved = Date()
    private var needsSave = false
    private var ticksSinceSave = 0

    let offlineCap: TimeInterval = 4 * 3600
    let offlineRate = 0.6

    static let saveURL = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("darkpact_save.json")

    init() {
        if let data = Self.loadSave() {
            influence = data.influence
            followers = data.followers
            totalInfluence = data.totalInfluence
            totalTaps = data.totalTaps
            var lv: [UpgradeID: Int] = [:]
            for (key, value) in data.levels {
                if let id = UpgradeID(rawValue: key) { lv[id] = value }
            }
            levels = lv
            var re: [RitualID: Date] = [:]
            for (key, value) in data.ritualEnds ?? [:] {
                if let id = RitualID(rawValue: key) { re[id] = value }
            }
            ritualEnds = re
            var cd: [RitualID: Date] = [:]
            for (key, value) in data.cooldownEnds ?? [:] {
                if let id = RitualID(rawValue: key) { cd[id] = value }
            }
            cooldownEnds = cd
            var regions: Set<RegionID> = []
            for key in data.ownedRegions ?? [] {
                if let id = RegionID(rawValue: key) { regions.insert(id) }
            }
            ownedRegions = regions
            var br: [RegionID: Int] = [:]
            for (key, value) in data.branches ?? [:] {
                if let id = RegionID(rawValue: key) { br[id] = value }
            }
            branches = br
            var relics: Set<RelicID> = []
            for key in data.collectedRelics ?? [] {
                if let id = RelicID(rawValue: key) { relics.insert(id) }
            }
            collectedRelics = relics
            seals = data.seals ?? 0
            var pl: [PrestigeID: Int] = [:]
            for (key, value) in data.prestigeLevels ?? [:] {
                if let id = PrestigeID(rawValue: key) { pl[id] = value }
            }
            prestigeLevels = pl
            rebirths = data.rebirths ?? 0
            runInfluence = data.runInfluence ?? 0
            chronicle = data.chronicle ?? []
            var ach: Set<AchievementID> = []
            for key in data.claimedAchievements ?? [] {
                if let id = AchievementID(rawValue: key) { ach.insert(id) }
            }
            claimedAchievements = ach
            var cl: [ChannelID: Int] = [:]
            for (key, value) in data.channelLevels ?? [:] {
                if let id = ChannelID(rawValue: key) { cl[id] = value }
            }
            channelLevels = cl
            acolytes = data.acolytes ?? 0
            if followersPerSecond > 0 {
                nextEventAt = Date().addingTimeInterval(Double.random(in: 60...180) * eventIntervalMultiplier)
            }
            pruneExpired()
            hapticsOn = data.hapticsOn
            startedAt = data.startedAt
            lastSaved = data.lastSaved
        }
        applyOffline()
    }

    // MARK: Производные показатели

    func level(_ id: UpgradeID) -> Int { levels[id] ?? 0 }

    /// Реликвии: каждый собранный артефакт прибавляет свой процент.
    var relicMultiplier: Double {
        collectedRelics.reduce(1.0) { $0 * (1 + (RelicDef.def($1)?.bonus ?? 0)) }
    }
    var multiplier: Double { pow(1.15, Double(level(.candle))) * relicMultiplier }
    var tapBoost: Double { ritualActive(.bloodMoon) ? 2 : 1 }
    var incomeBoost: Double { ritualActive(.blackMass) ? 3 : 1 }
    var prestigeTapMultiplier: Double { pow(2, Double(prestigeLevel(.flesh))) }
    var prestigeFollowerMultiplier: Double { pow(1.5, Double(prestigeLevel(.souls))) }
    var startCapital: Double {
        prestigeLevel(.capital) == 0 ? 0 : pow(10, 2 * Double(prestigeLevel(.capital)) + 1)
    }
    var tapValue: Double { Double(1 + level(.sermon)) * multiplier * tapBoost * prestigeTapMultiplier }
    var followersPerTap: Double { 0.4 * Double(level(.recruit)) }
    var followersPerSecond: Double { 0.3 * Double(level(.internet)) }
    var influencePerFollower: Double { (0.5 + 0.2 * Double(level(.doctrine))) * multiplier * prestigeFollowerMultiplier }
    var regionIncomePerSecond: Double {
        ownedRegions.reduce(0.0) { $0 + (RegionDef.def($1)?.income ?? 0) * branchMultiplier($1) }
    }
    var incomePerSecond: Double {
        followers * influencePerFollower * incomeBoost
            + regionIncomePerSecond * multiplier * incomeBoost
    }

    func cost(_ id: UpgradeID) -> Double {
        UpgradeDef.def(id)?.cost(level: level(id)) ?? .infinity
    }

    func canAfford(_ id: UpgradeID) -> Bool { influence >= cost(id) }

    // MARK: Обряды

    func ritualActive(_ id: RitualID) -> Bool {
        (ritualEnds[id] ?? .distantPast) > Date()
    }

    func ritualUnlocked(_ id: RitualID) -> Bool {
        (RitualDef.def(id)?.unlockAt ?? .infinity) <= totalInfluence
    }

    /// Возвращает приток учеников (для Зова бездны) или nil, если обряд не проведён.
    @discardableResult
    func activateRitual(_ id: RitualID) -> Double? {
        guard let def = RitualDef.def(id) else { return nil }
        let now = Date()
        guard ritualUnlocked(id),
              !ritualActive(id),
              (cooldownEnds[id] ?? .distantPast) <= now,
              influence >= def.cost
        else { return nil }
        influence -= def.cost
        needsSave = true
        var gained: Double = 0
        switch id {
        case .abyssCall:
            gained = max(incomePerSecond * 60, 3)
            followers += gained
        default:
            ritualEnds[id] = now.addingTimeInterval(def.duration)
        }
        cooldownEnds[id] = now.addingTimeInterval(def.cooldown)
        if hapticsOn { Haptics.purchase() }
        return gained
    }

    private func pruneExpired(now: Date = Date()) {
        let expiredEffects = ritualEnds.filter { $0.value <= now }
        if !expiredEffects.isEmpty {
            for key in expiredEffects.keys { ritualEnds.removeValue(forKey: key) }
            needsSave = true
        }
        let expiredCooldowns = cooldownEnds.filter { $0.value <= now }
        if !expiredCooldowns.isEmpty {
            for key in expiredCooldowns.keys { cooldownEnds.removeValue(forKey: key) }
            needsSave = true
        }
    }

    // MARK: Регионы

    func regionOwned(_ id: RegionID) -> Bool { ownedRegions.contains(id) }

    @discardableResult
    func buyRegion(_ id: RegionID) -> Bool {
        guard let def = RegionDef.def(id),
              !ownedRegions.contains(id),
              influence >= def.cost
        else { return false }
        influence -= def.cost
        ownedRegions.insert(id)
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Филиалы

    func branchCount(_ id: RegionID) -> Int { branches[id] ?? 0 }

    /// Каждый филиал умножает доход своего региона: ×1,25 за филиал.
    func branchMultiplier(_ id: RegionID) -> Double {
        pow(1.25, Double(branchCount(id)))
    }

    func branchCost(_ id: RegionID, index: Int) -> Double {
        guard let def = RegionDef.def(id) else { return .infinity }
        return ceil(def.cost * 0.4 * pow(2.5, Double(index)))
    }

    @discardableResult
    func buyBranch(_ id: RegionID) -> Bool {
        guard let def = RegionDef.def(id), ownedRegions.contains(id) else { return false }
        let next = branchCount(id)
        guard next < def.cities.count else { return false }
        let cost = branchCost(id, index: next)
        guard influence >= cost else { return false }
        influence -= cost
        branches[id] = next + 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Реликвии

    func relicCollected(_ id: RelicID) -> Bool { collectedRelics.contains(id) }

    @discardableResult
    func collectRelic(_ id: RelicID) -> Bool {
        guard let def = RelicDef.def(id),
              !collectedRelics.contains(id),
              def.isMet(taps: totalTaps, influence: totalInfluence, followers: followers)
        else { return false }
        collectedRelics.insert(id)
        needsSave = true
        if hapticsOn { Haptics.success() }
        return true
    }

    // MARK: Престиж: Печати Пакта

    func prestigeLevel(_ id: PrestigeID) -> Int { prestigeLevels[id] ?? 0 }

    func canBuyPrestige(_ id: PrestigeID) -> Bool {
        guard let def = PrestigeDef.all.first(where: { $0.id == id }) else { return false }
        let lvl = prestigeLevel(id)
        return lvl < def.maxLevel && seals >= def.cost(lvl)
    }

    @discardableResult
    func buyPrestige(_ id: PrestigeID) -> Bool {
        guard canBuyPrestige(id) else { return false }
        let cost = PrestigeDef.all.first(where: { $0.id == id })!.cost(prestigeLevel(id))
        seals -= cost
        prestigeLevels[id, default: 0] += 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    /// Печатей за перерождение: одна за каждый порядок величины от 1М влияния за забег.
    func sealsForRebirth() -> Int {
        let magnitude = log10(max(runInfluence, 1))
        return magnitude >= 6 ? Int(floor(magnitude)) - 5 : 0
    }

    /// Влияния за забег до следующей печати.
    func nextSealThreshold() -> Double {
        let magnitude = log10(max(runInfluence, 1))
        return pow(10, max(6, floor(magnitude) + 1))
    }

    func rebirth() {
        let earned = sealsForRebirth()
        guard earned > 0 else { return }
        seals += earned
        rebirths += 1
        influence = startCapital
        followers = 0
        levels = [:]
        ritualEnds = [:]
        cooldownEnds = [:]
        ownedRegions = []
        branches = [:]
        runInfluence = 0
        channelLevels = [:]
        acolytes = 0
        offlineGains = nil
        needsSave = true
        save()
        addChronicle("Перерождение №\(rebirths): +\(earned) печатей")
        if hapticsOn { Haptics.success() }
    }

    // MARK: Каналы

    func channelLevel(_ id: ChannelID) -> Int { channelLevels[id] ?? 0 }

    var channelTotalLevels: Int {
        ChannelID.allCases.reduce(0) { $0 + channelLevel($1) }
    }

    /// Всплески приходят чаще: интервал сокращается за каждый уровень каналов.
    var eventIntervalMultiplier: Double {
        max(0.25, pow(0.92, Double(channelTotalLevels)))
    }

    /// Награды всплесков крупнее: +12% за каждый уровень каналов.
    var eventRewardMultiplier: Double {
        1 + 0.12 * Double(channelTotalLevels)
    }

    @discardableResult
    func buyChannel(_ id: ChannelID) -> Bool {
        guard let def = ChannelDef.all.first(where: { $0.id == id }),
              level(.internet) > 0,
              channelLevel(id) < def.maxLevel,
              influence >= def.cost(channelLevel(id))
        else { return false }
        influence -= def.cost(channelLevel(id))
        channelLevels[id, default: 0] += 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Служки

    func acolyteCost() -> Double {
        ceil(AcolyteInfo.baseCost * pow(AcolyteInfo.growth, Double(acolytes)))
    }

    /// Служки сами проводят проповедь раз в секунду — с текущей силой тапа.
    var acolyteIncomePerSecond: Double {
        Double(acolytes) * tapValue
    }

    @discardableResult
    func hireAcolyte() -> Bool {
        let cost = acolyteCost()
        guard influence >= cost else { return false }
        influence -= cost
        acolytes += 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: События и летопись

    private func influenceGain(_ seconds: Double) -> Double {
        max(incomePerSecond * seconds, tapValue * seconds * 0.25)
    }

    private func choice(_ label: String, _ influence: Double, _ followers: Double) -> EventChoice {
        EventChoice(
            label: label,
            influence: influence * eventRewardMultiplier,
            followersDelta: followers * eventRewardMultiplier
        )
    }

    private func makeEvent() -> PendingEvent {
        switch Int.random(in: 0..<6) {
        case 0:
            return PendingEvent(title: "Набег просмотров",
                                body: "Ролик ночной проповеди разлетелся по сети.",
                                symbol: "play.rectangle.fill",
                                choices: [
                                    choice("Закрепить пост",
                                           influenceGain(90),
                                           max(followersPerSecond * 60, followers * 0.05)),
                                    choice("Продать рекламное место",
                                           influenceGain(200),
                                           -followers * 0.08),
                                ])
        case 1:
            return PendingEvent(title: "Псарня скептиков",
                                body: "Интернет-скептики роются в прошлом секты.",
                                symbol: "eye.slash.fill",
                                choices: [
                                    choice("Выступить с ответом",
                                           influenceGain(120),
                                           -followers * 0.05),
                                    choice("Сделать вид, что не слышали",
                                           -influenceGain(30),
                                           max(followersPerSecond * 90, followers * 0.06)),
                                ])
        case 2:
            return PendingEvent(title: "Буйство толпы",
                                body: "Толпа любопытных собралась у храма.",
                                symbol: "person.3.fill",
                                choices: [
                                    choice("Открыть двери",
                                           -influenceGain(45),
                                           max(followersPerSecond * 120, followers * 0.10)),
                                    choice("Запереться и молиться",
                                           influenceGain(75),
                                           max(followersPerSecond * 30, followers * 0.02)),
                                ])
        case 3:
            return PendingEvent(title: "Репортаж с телеканала",
                                body: "Телеканал снимает репортаж о «странной общине».",
                                symbol: "video.fill",
                                choices: [
                                    choice("Дать интервью",
                                           influenceGain(240),
                                           -followers * 0.06),
                                    choice("Откупиться от эфира",
                                           -influenceGain(90),
                                           max(followersPerSecond * 60, followers * 0.08)),
                                ])
        case 4:
            return PendingEvent(title: "Чужой культ рядом",
                                body: "По соседству завёлся конкурирующий культ.",
                                symbol: "flame.circle.fill",
                                choices: [
                                    choice("Предать их алтарь огню",
                                           influenceGain(150),
                                           -followers * 0.04),
                                    choice("Переманить паству",
                                           -influenceGain(60),
                                           max(followersPerSecond * 100, followers * 0.09)),
                                ])
        default:
            return PendingEvent(title: "Утечка архива",
                                body: "Кто-то выложил внутренние документы секты.",
                                symbol: "doc.text.fill",
                                choices: [
                                    choice("Отрицать всё",
                                           influenceGain(100),
                                           -followers * 0.05),
                                    choice("Покаяться публично",
                                           -influenceGain(40),
                                           max(followersPerSecond * 80, followers * 0.07)),
                                ])
        }
    }

    func resolveEvent(_ index: Int) {
        guard let event = pendingEvent, event.choices.indices.contains(index) else { return }
        let choice = event.choices[index]
        influence += choice.influence
        totalInfluence += choice.influence
        runInfluence += choice.influence
        followers = max(0, followers + choice.followersDelta)
        pendingEvent = nil
        needsSave = true

        var parts: [String] = []
        if choice.influence != 0 {
            parts.append("\(choice.influence > 0 ? "+" : "−")\(Fmt.n(abs(choice.influence))) влияния")
        }
        if choice.followersDelta != 0 {
            parts.append("\(choice.followersDelta > 0 ? "+" : "−")\(Fmt.n(abs(choice.followersDelta), decimals: 1)) учеников")
        }
        let result = parts.isEmpty ? "без последствий" : parts.joined(separator: ", ")
        addChronicle("Всплеск: \(event.title) — «\(choice.label)»: \(result)")
        if hapticsOn { Haptics.tapBeat() }
    }

    func addChronicle(_ text: String) {
        chronicle.insert(ChronicleEntry(id: UUID(), date: Date(), text: text), at: 0)
        if chronicle.count > 40 {
            chronicle.removeLast(chronicle.count - 40)
        }
        needsSave = true
    }

    // MARK: Достижения

    func achievementClaimed(_ id: AchievementID) -> Bool { claimedAchievements.contains(id) }

    @discardableResult
    func claimAchievement(_ id: AchievementID) -> Bool {
        guard let def = AchievementDef.all.first(where: { $0.id == id }),
              !claimedAchievements.contains(id),
              def.isMet(self)
        else { return false }
        let reward = max(incomePerSecond * 60, tapValue * 15)
        influence += reward
        totalInfluence += reward
        runInfluence += reward
        claimedAchievements.insert(id)
        needsSave = true
        addChronicle("Достижение: \(def.name) — +\(Fmt.n(reward)) влияния")
        if hapticsOn { Haptics.success() }
        return true
    }

    // MARK: Действия

    func tap() {
        let gained = tapValue
        influence += gained
        totalInfluence += gained
        runInfluence += gained
        followers += followersPerTap
        totalTaps += 1
        needsSave = true
        if hapticsOn { Haptics.tapBeat() }
    }

    func buy(_ id: UpgradeID) {
        guard canAfford(id) else { return }
        influence -= cost(id)
        levels[id, default: 0] += 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
    }

    func tick(_ dt: Double) {
        pruneExpired()
        let inc = incomePerSecond * dt
        if inc > 0 {
            influence += inc
            totalInfluence += inc
            runInfluence += inc
            needsSave = true
        }
        let f = followersPerSecond * dt
        if f > 0 {
            followers += f
            needsSave = true
        }
        let auto = acolyteIncomePerSecond * dt
        if auto > 0 {
            influence += auto
            totalInfluence += auto
            runInfluence += auto
            needsSave = true
        }
        ticksSinceSave += 1
        if needsSave && ticksSinceSave >= 20 {
            ticksSinceSave = 0
            save()
        }

        // Виральные всплески: только когда проповедь идёт в интернете.
        let now = Date()
        if followersPerSecond > 0 {
            if pendingEvent == nil && now >= nextEventAt {
                pendingEvent = makeEvent()
                nextEventAt = now + Double.random(in: 150...300) * eventIntervalMultiplier
            }
        } else {
            nextEventAt = now + 180
        }
    }

    func autosave() {
        if needsSave { save() }
    }

    func reset() {
        influence = 0
        followers = 0
        totalInfluence = 0
        totalTaps = 0
        levels = [:]
        ritualEnds = [:]
        cooldownEnds = [:]
        ownedRegions = []
        branches = [:]
        collectedRelics = []
        seals = 0
        prestigeLevels = [:]
        rebirths = 0
        runInfluence = 0
        channelLevels = [:]
        acolytes = 0
        offlineGains = nil
        pendingEvent = nil
        chronicle = []
        claimedAchievements = []
        startedAt = Date()
        needsSave = true
        save()
        if hapticsOn { Haptics.warning() }
    }

    // MARK: Оффлайн-доход

    func applyOffline() {
        let now = Date()
        let raw = now.timeIntervalSince(lastSaved)
        guard raw > 60 else {
            lastSaved = now
            return
        }
        let dt = min(raw, offlineCap)
        let inc = incomePerSecond * dt * offlineRate
        let f = followersPerSecond * dt * offlineRate
        influence += inc
        totalInfluence += inc
        followers += f
        if inc >= 1 || f >= 1 {
            offlineGains = OfflineGains(influence: inc, followers: f, seconds: dt)
            if hapticsOn { Haptics.success() }
        }
        needsSave = true
        save()
    }

    // MARK: Сохранение / загрузка

    func save() {
        var lv: [String: Int] = [:]
        for (id, value) in levels { lv[id.rawValue] = value }
        var re: [String: Date] = [:]
        for (id, value) in ritualEnds { re[id.rawValue] = value }
        var cd: [String: Date] = [:]
        for (id, value) in cooldownEnds { cd[id.rawValue] = value }
        var br: [String: Int] = [:]
        for (id, value) in branches { br[id.rawValue] = value }
        let data = SaveData(
            influence: influence,
            followers: followers,
            totalInfluence: totalInfluence,
            totalTaps: totalTaps,
            levels: lv,
            ritualEnds: re,
            cooldownEnds: cd,
            ownedRegions: ownedRegions.map(\.rawValue),
            branches: br,
            collectedRelics: collectedRelics.map(\.rawValue),
            seals: seals,
            prestigeLevels: prestigeLevels.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            rebirths: rebirths,
            runInfluence: runInfluence,
            chronicle: chronicle,
            claimedAchievements: claimedAchievements.map(\.rawValue),
            channelLevels: channelLevels.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            acolytes: acolytes,
            hapticsOn: hapticsOn,
            startedAt: startedAt,
            lastSaved: Date()
        )
        if let encoded = try? JSONEncoder().encode(data) {
            try? encoded.write(to: Self.saveURL, options: .atomic)
        }
        lastSaved = data.lastSaved
        needsSave = false
        ticksSinceSave = 0
    }

    private static func loadSave() -> SaveData? {
        guard let data = try? Data(contentsOf: saveURL) else { return nil }
        return try? JSONDecoder().decode(SaveData.self, from: data)
    }
}
