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

// MARK: - Обряды

enum RitualID: String, CaseIterable, Identifiable {
    case blackMass, bloodMoon, abyssCall, mediaStorm, ironCrusade, goldenTithe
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
                  effectDesc: "Мгновенный приток учеников: +10% к текущей пастве",
                  symbol: "hurricane",
                  unlockAt: 50000, cost: 100000, duration: 0, cooldown: 300),
        RitualDef(id: .mediaStorm, name: "Медиа-шторм",
                  effectDesc: "Всплески вдвое чаще и ×3 к наградам на 90 с",
                  symbol: "bolt.fill",
                  unlockAt: 150000, cost: 250000, duration: 90, cooldown: 300),
        RitualDef(id: .ironCrusade, name: "Пламенная месса",
                  effectDesc: "×3 к силе проповеди на 120 с",
                  symbol: "flame.fill",
                  unlockAt: 600000, cost: 1_000_000, duration: 120, cooldown: 420),
        RitualDef(id: .goldenTithe, name: "Золотая десятина",
                  effectDesc: "×2 к доходу стран на 120 с",
                  symbol: "banknote.fill",
                  unlockAt: 3_000_000, cost: 5_000_000, duration: 120, cooldown: 480),
    ]
}

// MARK: - Реликвии

enum RelicID: String, CaseIterable, Identifiable {
    case skulls, chalice, seal, shard, tooth, crown, heart, eye, microphone, banner, key, worldCrown
    var id: String { rawValue }
}

enum RelicKind {
    case taps, influence, followers, media, raids, countries, worldCrown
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
        case .media: return "Веха: медиа-охват \(Fmt.n(threshold))"
        case .raids: return "Веха: \(Fmt.n(threshold)) побед в рейдах"
        case .countries: return "Веха: \(Fmt.n(threshold)) стран под началом"
        case .worldCrown: return "Награда за «Землю под Пактом»"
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
        RelicDef(id: .microphone, name: "Микрофон проповедника",
                 flavor: "Его слышно в каждом доме страны.",
                 symbol: "mic.fill", bonus: 0.25, kind: .media, threshold: 1000),
        RelicDef(id: .heart, name: "Сердце пустоши",
                 flavor: "Бьётся раз в столетие. Сегодня его очередь.",
                 symbol: "heart.circle.fill", bonus: 0.40, kind: .influence, threshold: 1e8),
        RelicDef(id: .banner, name: "Знамя павшей секты",
                 flavor: "Сорвано с чужого алтаря в ночь великой проповеди.",
                 symbol: "flag.fill", bonus: 0.35, kind: .taps, threshold: 100_000),
        RelicDef(id: .eye, name: "Око бездны",
                 flavor: "Смотрит в ответ.",
                 symbol: "eye.circle.fill", bonus: 0.50, kind: .followers, threshold: 100000),
        RelicDef(id: .key, name: "Ключ от столицы",
                 flavor: "Открывает двери, которые не открывает проповедь.",
                 symbol: "key.fill", bonus: 0.30, kind: .countries, threshold: 5),
        RelicDef(id: .worldCrown, name: "Корона Мира",
                 flavor: "Земля под Пактом. Венец над всеми городами.",
                 symbol: "globe.americas.fill", bonus: 1.0, kind: .worldCrown, threshold: 0),
    ]

    static func def(_ id: RelicID) -> RelicDef? {
        all.first(where: { $0.id == id })
    }
}

// MARK: - Престиж: Печати Пакта

enum PrestigeID: String, CaseIterable, Identifiable {
    case flesh, souls, capital, media, war
    var id: String { rawValue }
}

struct PrestigeDef: Identifiable {
    let id: PrestigeID
    let name: String
    let flavor: String
    let symbol: String
    let maxLevel: Int

    /// Суммарный бонус ветви ограничен +200%.
    static let maxBranchBonus = 2.0
    static let bonusPerLevel = 0.20

    static func branchBonus(_ level: Int) -> Double {
        min(maxBranchBonus, bonusPerLevel * Double(max(0, level)))
    }

    /// Стоимость следующего уровня в печатях: 1, 3, 6, 10, 15…
    func cost(_ level: Int) -> Int { (level + 1) * (level + 2) / 2 }

    /// Стартовый капитал уровня ветви «Стартовый капитал» (в новой медленной экономике).
    static func startCapital(level: Int) -> Double {
        level <= 0 ? 0 : 50 * pow(5, Double(level - 1))
    }

    func effectText(_ level: Int) -> String {
        switch id {
        case .flesh:
            return "Сила проповеди ×\(Fmt.rate(1 + Self.branchBonus(level)))"
        case .souls:
            return "Доход учеников ×\(Fmt.rate(1 + Self.branchBonus(level)))"
        case .capital:
            return level == 0 ? "Старт: 0 USDT" : "Старт: \(Fmt.n(Self.startCapital(level: level))) USDT"
        case .media:
            return "Доход СМИ ×\(Fmt.rate(1 + Self.branchBonus(level)))"
        case .war:
            return "Сила проповедей ×\(Fmt.rate(1 + Self.branchBonus(level)))"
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
        PrestigeDef(id: .media, name: "Власть над эфиром",
                    flavor: "Твои слова звучат из каждого приёмника.",
                    symbol: "antenna.radiowaves.left.and.right", maxLevel: 10),
        PrestigeDef(id: .war, name: "Власть над пламенем",
                    flavor: "Каждая проповедь звучит как приговор.",
                    symbol: "flame.fill", maxLevel: 10),
    ]
}

// MARK: - События, летопись и достижения

struct ChronicleEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let date: Date
    let text: String
    var icon: String?

    init(id: UUID = UUID(), date: Date = Date(), text: String, icon: String? = nil) {
        self.id = id
        self.date = date
        self.text = text
        self.icon = icon
    }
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
        ProgressionBalance.cost(base: baseCost, growth: growth, level: level)
    }

    static let all: [ChannelDef] = [
        ChannelDef(id: .blog, name: "Текстовый блог",
                   flavor: "Сотни глаз на каждую проповедь.",
                   symbol: "doc.richtext.fill", baseCost: 30, growth: 1.70, maxLevel: 10),
        ChannelDef(id: .podcast, name: "Подкаст «Глас ночи»",
                   flavor: "Голос в наушниках — всё равно что шёпот в ухо.",
                   symbol: "mic.fill", baseCost: 120, growth: 1.75, maxLevel: 10),
        ChannelDef(id: .stream, name: "Ночной стрим",
                   flavor: "Паства в чате молится в реальном времени.",
                   symbol: "dot.radiowaves.left.and.right", baseCost: 500, growth: 1.80, maxLevel: 10),
        ChannelDef(id: .tv, name: "Телеканал «Пакт-ТВ»",
                   flavor: "Эфир круглосуточный, совесть выключена.",
                   symbol: "video.fill", baseCost: 2_000, growth: 1.85, maxLevel: 10),
    ]
}

// MARK: - Служки

struct AcolyteInfo {
    static let baseCost: Double = 500
    static let growth: Double = 1.6
}

// MARK: - Личности соперников

enum RivalArchetype: String, CaseIterable, Identifiable {
    case ascetics, merchants, prophets
    var id: String { rawValue }
}

struct RivalPersona {
    let name: String
    let symbol: String
    let flavor: String
    let rateFactor: Double
    let actionInterval: ClosedRange<Double>
    let captureNeedFactor: Double
    let actions: [(text: String, factor: Double, weight: Double)]

    static func forArchetype(_ id: RivalArchetype) -> RivalPersona {
        switch id {
        case .ascetics:
            return RivalPersona(
                name: "Пепел Голодных",
                symbol: "moon.haze.fill",
                flavor: "Терпеливый голод медленнее огня, но неутомимее.",
                rateFactor: 1.0,
                actionInterval: 70...140,
                captureNeedFactor: 2.5,
                actions: [
                    ("голодным постом укрепил дух паствы", 1.08, 3),
                    ("разослал странствующих проповедников", 1.10, 3),
                    ("провёл молчаливый обряд", 1.12, 2),
                    ("открыл скит у чужого города", 1.15, 1),
                ])
        case .merchants:
            return RivalPersona(
                name: "Золотой Телец",
                symbol: "banknote.fill",
                flavor: "Каждая душа имеет цену — и они её платят.",
                rateFactor: 1.15,
                actionInterval: 130...240,
                captureNeedFactor: 2.2,
                actions: [
                    ("выкупил молву о себе", 1.08, 2),
                    ("купил реликвию на чёрном рынке", 1.15, 3),
                    ("нанял проповедников за золото", 1.18, 3),
                    ("скупил целый квартал", 1.25, 1),
                ])
        case .prophets:
            return RivalPersona(
                name: "Дети Зари",
                symbol: "sun.max.fill",
                flavor: "Их заря обещает всем одно и то же — всё.",
                rateFactor: 1.0,
                actionInterval: 90...180,
                captureNeedFactor: 1.5,
                actions: [
                    ("нарастил паству уличной проповедью", 1.10, 3),
                    ("провёл чёрный обряд", 1.15, 2),
                    ("обратил спальный район", 1.20, 2),
                    ("объявил нового пророка", 1.25, 1),
                ])
        }
    }
}

// MARK: - Еженедельный отчёт

struct WeeklyReport: Codable, Identifiable {
    let id: UUID
    let weekNumber: Int
    let influence: Double
    let taps: Int
    let attacks: Int
    let rivalActions: Int
    let incomeBySource: [String: Double]

    init(id: UUID = UUID(), weekNumber: Int, influence: Double, taps: Int, attacks: Int, rivalActions: Int, incomeBySource: [String: Double]) {
        self.id = id
        self.weekNumber = weekNumber
        self.influence = influence
        self.taps = taps
        self.attacks = attacks
        self.rivalActions = rivalActions
        self.incomeBySource = incomeBySource
    }
}

// MARK: - Оффлайн-доход

struct OfflineGains: Identifiable {
    let id = UUID()
    let usdt: Double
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
    var ownedCountries: [String]?
    var ownedRegions: [String]?
    var branches: [String: Int]?
    var sphereSegments: [String: Int]?
    var collectedRelics: [String]?
    var seals: Int?
    var prestigeLevels: [String: Int]?
    var rebirths: Int?
    var runInfluence: Double?
    var runStartedAt: Date?
    var chronicle: [ChronicleEntry]?
    var claimedAchievements: [String]?
    var channelLevels: [String: Int]?
    var acolytes: Int?
    var mediaLevels: [String: Int]?
    var starLevels: [String: Int]?
    var theme: String?
    var unlockedThemes: [String]?
    var raidTargets: [String: RaidTargetState]?
    var raidCooldowns: [String: Date]?
    var raidTrophies: Int?
    var ambientOn: Bool?
    var effectsOn: Bool?
    var ambientVolume: Double?
    var rivalInfluence: Double?
    var rivalWavePower: Double?
    var rivalFeed: [ChronicleEntry]?
    var attackBoostEnds: Date?
    var rivalArchetype: String?
    var rivalStartBoostUntil: Date?
    var crusadeStep: Int?
    var crusadeBoostEnds: Date?
    var crusadeBoostValue: Double?
    var rivalStunnedUntil: Date?
    var weeklyTaps: Int?
    var weeklyInfluence: Double?
    var weeklyAttacks: Int?
    var weeklyRivalActions: Int?
    var weeklyIncomeBySource: [String: Double]?
    var currentWeekNumber: Int?
    var weeklyReports: [WeeklyReport]?
    var finaleUnlocked: Bool?
    var hapticsOn: Bool
    var startedAt: Date
    var lastSaved: Date
    var totalFollowersGained: Double?
    var totalRituals: Int?
    var totalEvents: Int?
    var totalRaidsWon: Int?
    var totalRaidsLost: Int?
    var totalRaidsDefeated: Int?
    var totalSpheresBought: Int?
    var playSeconds: Double?
    var offlineInfluenceTotal: Double?
    var bestIncome: Double?
    var peakFollowers: Double?
    var legatesHired: Int?
    var legateCountries: [String]?
    var legateNextAt: [String: Date]?
    var orderLevels: [String: Int]?
    var festivalCelebratedDay: Int?
    var cryptLevels: [String: Int]?
    var dossierAgents: [String: Int]?
    var cathedralStages: [String: Int]?
    var upgradeCooldowns: [String: Date]?
    var broadcastAttemptsLeft: Int?
    var broadcastNextAt: Date?
    var broadcastCombo: Int?
    var borderGuards: [String: Int]?
    var borderGuardEnds: [String: Date]?
    var abyssEssence: Int?
    var abyssBlessings: [String]?
    var pilgrimages: [String: PilgrimageProgress]?
    var vaticanPhase: Int?
    var vaticanCompletions: Int?
    var vaticanCooldownEnds: Date?
    var heresyCases: [HeresyCase]?
    var heresyPenalties: [String: HeresyPenalty]?
    var sectName: String?
    var leaderName: String?
    var sectEmblem: String?
    var sectPeople: [SectPerson]?
    var activeAffairs: [PersonalAffair]?
    var relationships: [PersonRelationship]?
    var activeConflicts: [PersonConflict]?
    var communitySplit: CommunitySplit?
    var positionAssignments: [String: String]?
    var activeTrainings: [PersonTraining]?
    var sectAssignments: [SectAssignment]?
    var sectMood: Double?
    var sectReputation: Double?
    var sectEventBoost: SectEventBoost?
    var pendingSectEvent: PendingSectEvent?
    var nextSectEventAt: Date?
    var faithTaskCooldowns: [String: Date]?
    var inquisitionInvestigators: Int?
    var inquisitionNextRaidAt: Date?
    var pactPowerCooldowns: [String: Date]?
    var pactBlessingEnds: Date?
    var blackMarketDay: Int?
    var blackMarketPurchased: [String]?
    var blackMarketIncomeEnds: Date?
    var blackMarketRaidEnds: Date?
    var familiarLevels: [String: Int]?
    var designStyle: String?
    var designStyleVersion: Int?
    var omenDay: Int?
    var omenOfferIDs: [String]?
    var omenChosenID: String?
    var omenIncomeEnds: Date?
    var omenTapEnds: Date?
    var abyssTrialCycle: Int?
    var abyssTrialFloor: Int?
    var missions: [MissionProgress]?
    var missionCompletedCountries: [String]?
    var reliquarySlots: [String?]?
    var shrineCopies: [String: Int]?
    var shrineUpgrades: [String: Int]?
    var templeShields: Int?
    var nextTempleRaidAt: Date?
    var templeRaidPenaltyEnds: Date?
    var usdt: Double?
    var completedBuildings: [String]?
    var buildingStartDates: [String: Date]?
    var branchStructureLevels: [String: Int]?
    var branchStructureEnds: [String: Date]?
    var claimedRaidRewards: [String]?
    var sectCurses: [String: SectCurse]?
    var sacrificeDay: Int?
    var sacrificeOfferedToday: String?
    var sacrificeGiftToday: String?
    var sacrificeBoosts: [String: Date]?
    var sacrificeBonuses: [String: Double]?
    var beyondAttention: Double?
    var beyondFrequency: String?
    var beyondIncomeFactor: Double?
    var beyondIncomeEnds: Date?
    var beyondDistortionKind: String?
    var beyondDistortionEnds: Date?
    var beyondEventArmed: Bool?
    var beyondVisit: BeyondVisit?
    var beyondVisitHistory: [BeyondVisitRecord]?
    var beyondAcceptedSigns: Int?
    var beyondTurnedAway: Int?
    var beyondWhisperCount: Int?
    var beyondInterventionsCount: Int?
    var beyondNextCheckAt: Date?
    var claimedAchievementCategoryRewards: [String]?
    var achievementCounters: [String: Int]?
    var badgeSeen: [String: [String]]?
    var foolProfile: FoolProfile?
    var foolMatch: FoolMatch?
    var foolDaily: FoolDailyChallenge?
    // Настройки анимаций и фона
    var appearanceBackgroundAnimations: Double?
    var appearanceParticles: Double?
    var appearanceCardSpeed: Double?
    var appearanceButtonGlow: Bool?
    var appearanceBorderGlow: Bool?
    var appearanceCRT: Bool?
    var appearanceReduceMotion: Bool?
    var interfaceScale: Double?
    var compactInterface: Bool?
    // Алхимическая лаборатория
    var alchemyBrews: [AlchemyBrew]?
    var alchemySecondSlotUnlocked: Bool?
    var alchemyTapBoostEnds: Date?
    var alchemyIncomeBoostEnds: Date?
    var alchemyFaithBoostEnds: Date?
    // Уведомления-награды и выбранные скины
    var rewardOffers: [RewardOffer]?
    var rewardTapBoostEnds: Date?
    var rewardIncomeBoostEnds: Date?
    var nextRewardOfferAt: Date?
    var selectedLeaderID: String?
    var selectedLeaderSkinID: String?
    // Живой храм
    var livingTempleNotes: [LivingTempleNote]?
    var livingTempleCooldowns: [String: Date]?
    var livingTempleLastVisit: Date?
}

// MARK: - Количество покупок улучшений за один тап

enum UpgradeBuyAmount: String, CaseIterable, Identifiable {
    case one, x2, x5, x10, x25, max
    var id: String { rawValue }

    var title: String {
        switch self {
        case .one: return "×1"
        case .x2: return "×2"
        case .x5: return "×5"
        case .x10: return "×10"
        case .x25: return "×25"
        case .max: return "НА ВСЁ"
        }
    }

    /// Сколько уровней купить за один тап; nil — все, на сколько хватит влияния.
    var limit: Int? {
        switch self {
        case .one: return 1
        case .x2: return 2
        case .x5: return 5
        case .x10: return 10
        case .x25: return 25
        case .max: return nil
        }
    }
}

// MARK: - Состояние игры

@MainActor
final class GameState: ObservableObject {
    @Published private(set) var influence: Double = 0
    @Published private(set) var usdt: Double = 0
    @Published private(set) var followers: Double = 0
    @Published private(set) var totalInfluence: Double = 0
    @Published private(set) var totalTaps: Int = 0
    @Published private(set) var levels: [String: Int] = [:]
    @Published var hapticsOn = true
    @Published var offlineGains: OfflineGains?
    @Published var ambientOn = true
    @Published var effectsOn = true
    @Published var ambientVolume = 0.35
    @Published var backgroundAnimationIntensity: Double = 0
    @Published var particleIntensity: Double = 0
    @Published var cardAppearSpeed: Double = 0.5
    @Published var buttonGlowEnabled: Bool = false
    @Published var borderGlowEnabled: Bool = false
    @Published var crtEffectEnabled: Bool = false
    @Published var reduceMotionEnabled: Bool = false
    @Published var interfaceScale: Double = 1.0
    @Published var compactInterface: Bool = false
    @Published private(set) var rewardOffers: [RewardOffer] = []
    @Published private(set) var rewardTapBoostEnds: Date?
    @Published private(set) var rewardIncomeBoostEnds: Date?
    @Published private(set) var alchemyBrews: [AlchemyBrew] = []
    @Published private(set) var alchemySecondSlotUnlocked = false
    @Published private(set) var alchemyTapBoostEnds: Date?
    @Published private(set) var alchemyIncomeBoostEnds: Date?
    @Published private(set) var alchemyFaithBoostEnds: Date?
    @Published var selectedLeaderID: String = CharacterCatalog.leaders[0].id
    @Published var selectedLeaderSkinID: String = CharacterCatalog.leaders[0].skins[0].id
    private var nextRewardOfferAt = Date().addingTimeInterval(Double.random(in: 90...150))

    @Published private(set) var ritualEnds: [RitualID: Date] = [:]
    @Published private(set) var cooldownEnds: [RitualID: Date] = [:]
    @Published private(set) var ownedCountries: Set<String> = []
    @Published private(set) var branches: [String: Int] = [:]
    @Published private(set) var sphereSegments: [String: Int] = [:]
    @Published private(set) var collectedRelics: Set<RelicID> = []
    @Published private(set) var seals: Int = 0
    @Published private(set) var prestigeLevels: [PrestigeID: Int] = [:]
    @Published private(set) var rebirths: Int = 0
    @Published private(set) var runInfluence: Double = 0
    @Published private(set) var pendingEvent: PendingEvent?
    @Published private(set) var chronicle: [ChronicleEntry] = []
    @Published private(set) var claimedAchievements: Set<String> = []
    @Published private(set) var claimedAchievementCategoryRewards: Set<AchievementCategory> = []
    @Published private(set) var achievementCounters: [String: Int] = [:]
    @Published var badgeCounts: [String: Int] = [:]
    @Published var foolProfile: FoolProfile = FoolProfile()
    @Published var foolMatch: FoolMatch?
    @Published var foolDaily: FoolDailyChallenge?
    var badgeSeen: [String: [String]] = [:]
    var badgeSignalsCache: [String: Set<String>] = [:]
    private var badgeRefreshTicks = 0
    @Published private(set) var channelLevels: [ChannelID: Int] = [:]
    @Published private(set) var acolytes: Int = 0
    @Published private(set) var mediaLevels: [String: Int] = [:]
    @Published private(set) var starLevels: [String: Int] = [:]
    @Published private(set) var raidTargets: [String: RaidTargetState] = [:]
    @Published private(set) var raidCooldowns: [String: Date] = [:]
    @Published private(set) var raidTrophies: Int = 0
    @Published private(set) var claimedRaidRewards: Set<String> = []
    @Published private(set) var sectCurses: [String: SectCurse] = [:]
    @Published private(set) var theme: GameTheme = .crimsonPact
    @Published private(set) var unlockedThemes: Set<String> = ["crimsonPact"]
    @Published private(set) var designStyle: AppDesignStyle = .pixel
    private var designStyleVersion: Int = 3
    var rivalInfluence: Double {
        get { raidTargets[RaidTargetDef.mainRivalID]?.power ?? 0 }
        set {
            let value = max(0, newValue)
            var st = raidTargets[RaidTargetDef.mainRivalID] ?? .initial(RaidTargetDef.mainRival)
            st.power = value
            raidTargets[RaidTargetDef.mainRivalID] = st
            if value > rivalWavePower { rivalWavePower = value }
        }
    }
    @Published private(set) var rivalWavePower: Double = 0
    @Published private(set) var rivalFeed: [ChronicleEntry] = []
    @Published private(set) var attackBoostEnds: Date?
    @Published private(set) var rivalArchetype: RivalArchetype = .prophets
    @Published private(set) var rivalStartBoostUntil: Date?
    @Published private(set) var crusadeStep: Int = 0
    @Published private(set) var crusadeBoostEnds: Date?
    @Published private(set) var crusadeBoostValue: Double?
    @Published private(set) var rivalStunnedUntil: Date?
    @Published private(set) var weeklyTaps: Int = 0
    @Published private(set) var weeklyInfluence: Double = 0
    @Published private(set) var weeklyAttacks: Int = 0
    @Published private(set) var weeklyRivalActions: Int = 0
    @Published private(set) var weeklyIncomeBySource: [String: Double] = GameState.emptyWeeklySources()
    @Published private(set) var currentWeekNumber: Int = 0
    @Published private(set) var weeklyReports: [WeeklyReport] = []
    @Published private(set) var finaleUnlocked = false

    // Расширенная статистика
    @Published private(set) var totalFollowersGained: Double = 0
    @Published private(set) var totalRituals: Int = 0
    @Published private(set) var totalEvents: Int = 0
    @Published private(set) var totalRaidsWon: Int = 0
    @Published private(set) var totalRaidsLost: Int = 0
    @Published private(set) var totalRaidsDefeated: Int = 0
    @Published private(set) var totalSpheresBought: Int = 0
    @Published private(set) var playSeconds: Double = 0
    @Published private(set) var offlineInfluenceTotal: Double = 0
    @Published private(set) var bestIncome: Double = 0
    @Published private(set) var peakFollowers: Double = 0

    // Легаты: наместники Пакта в обращённых странах
    @Published private(set) var legatesHired: Int = 0
    @Published private(set) var legateCountries: Set<String> = []
    @Published private(set) var legateNextAt: [String: Date] = [:]

    // Ордена служителей
    @Published private(set) var orderLevels: [OrderID: Int] = [:]

    // Календарь праздников и постов
    @Published private(set) var festivalWeekday: Int = 0
    @Published private(set) var festivalDayNumber: Int = 0
    @Published private(set) var festivalCelebratedDay: Int?

    // Крипта: кованые артефакты из трофеев
    @Published private(set) var cryptLevels: [CryptRecipeID: Int] = [:]

    // Досье: осведомители в чужих сектах
    @Published private(set) var dossierAgents: [String: Int] = [:]

    // Великие соборы мира
    @Published private(set) var cathedralStages: [String: Int] = [:]

    // Откаты улучшений и пульс интерфейса (обновляет таймеры)
    @Published private(set) var upgradeCooldowns: [String: Date] = [:]

    // Прямой эфир: живая проповедь
    @Published private(set) var broadcastAttemptsLeft: Int = 3
    @Published private(set) var broadcastNextAt: Date = Date()
    @Published private(set) var broadcastCombo: Int = 0

    // Стражи границ
    @Published private(set) var borderGuards: [String: Int] = [:]
    @Published private(set) var borderGuardEnds: [String: Date] = [:]

    // Древо благословений бездны
    @Published private(set) var abyssEssence: Int = 0
    @Published private(set) var abyssBlessings: Set<String> = []

    // Паломничество к соборам
    @Published private(set) var pilgrimages: [String: PilgrimageProgress] = [:]

    // Осада Ватикана
    @Published private(set) var vaticanPhase: Int = 0
    @Published private(set) var vaticanCompletions: Int = 0
    @Published private(set) var vaticanCooldownEnds: Date?

    // Дела инквизиции: ересь внутри обращённых стран
    @Published private(set) var heresyCases: [HeresyCase] = []
    @Published private(set) var heresyPenalties: [String: HeresyPenalty] = [:]
    @Published private(set) var heresyInvestigators: Int = 0
    @Published private(set) var nextInvestigatorRaidAt: Date?

    // Силы Пакта и эпохи мира
    @Published private(set) var pactPowerCooldowns: [String: Date] = [:]
    @Published private(set) var pactBlessingEnds: Date?

    // Чёрный рынок реликвий
    @Published private(set) var blackMarketPurchased: [String] = []
    @Published private(set) var blackMarketIncomeEnds: Date?
    @Published private(set) var blackMarketRaidEnds: Date?
    private var blackMarketDay: Int = 0

    // Знамения бездны
    @Published private(set) var omenOffer: [OmenID] = []
    @Published private(set) var omenChosen: OmenID?
    @Published private(set) var omenIncomeEnds: Date?
    @Published private(set) var omenTapEnds: Date?
    private var omenDay: Int = -1

    // Жертвенник: подношения и дары
    @Published private(set) var sacrificeOfferedToday: String?
    @Published private(set) var sacrificeGiftToday: SacrificeGiftKind?
    @Published private(set) var sacrificeBoosts: [String: Date] = [:]
    @Published private(set) var sacrificeBonuses: [String: Double] = [:]
    private var sacrificeDay: Int = -1

    // Тот, кто за пределами
    @Published private(set) var beyondAttention: Double = 0
    @Published private(set) var beyondFrequency: BeyondFrequency = .normal
    @Published private(set) var beyondIncomeFactor: Double = 1.0
    @Published private(set) var beyondIncomeEnds: Date?
    @Published private(set) var beyondDistortionKind: BeyondDistortionKind?
    @Published private(set) var beyondDistortionEnds: Date?
    @Published var beyondVisit: BeyondVisit?
    @Published private(set) var beyondVisitHistory: [BeyondVisitRecord] = []
    @Published private(set) var beyondAcceptedSigns: Int = 0
    @Published private(set) var beyondTurnedAway: Int = 0
    @Published private(set) var beyondWhisperCount: Int = 0
    @Published private(set) var beyondInterventionsCount: Int = 0
    private var beyondEventArmed: Bool = false
    private var beyondLastActivityAt: Date = Date()
    private var nextBeyondCheckAt: Date = Date().addingTimeInterval(30)

    // Испытания бездны: этажи тьмы
    @Published private(set) var abyssTrialCycle: Int = 0
    @Published private(set) var abyssTrialFloor: Int = 0

    // Миссии в чужие страны
    @Published private(set) var missions: [MissionProgress] = []
    @Published private(set) var missionCompletedCountries: Set<String> = []

    // Реликварий: коллекция святынь
    @Published private(set) var reliquarySlots: [ShrineID?] = Array(repeating: nil, count: ReliquaryRule.slotCount)
    @Published private(set) var shrineInventory: [ShrineID: Int] = [:]
    @Published private(set) var shrineUpgrades: [ShrineID: Int] = [:]

    // Облавы: защита храма
    @Published private(set) var templeShields: Int = 0
    @Published private(set) var nextTempleRaidAt: Date = Date().addingTimeInterval(Double.random(in: 25 * 60...45 * 60))
    @Published private(set) var templeRaidPenaltyEnds: Date?

    // Фамильяры бездны
    @Published private(set) var familiarLevels: [FamiliarID: Int] = [:]

    // Строения секты
    @Published private(set) var completedBuildings: Set<String> = []
    @Published private(set) var buildingStartDates: [String: Date] = [:]

    // Развитие филиалов по структурам
    @Published private(set) var branchStructureLevels: [String: Int] = [:]
    @Published private(set) var branchStructureEnds: [String: Date] = [:]

    // Секта: профиль, люди и вера
    @Published private(set) var sectName: String = GameState.defaultSectName
    @Published private(set) var leaderName: String = GameState.defaultLeaderName
    @Published private(set) var sectEmblem: String = GameState.defaultSectEmblem
    @Published private(set) var sectPeople: [SectPerson] = []
    @Published private(set) var activeAffairs: [PersonalAffair] = []
    @Published private(set) var relationships: [PersonRelationship] = []
    @Published private(set) var activeConflicts: [PersonConflict] = []
    @Published private(set) var communitySplit: CommunitySplit?
    @Published private(set) var positionAssignments: [SectPositionID: UUID] = [:]
    @Published private(set) var activeTrainings: [PersonTraining] = []
    @Published private(set) var sectAssignments: [SectAssignment] = []
    @Published private(set) var sectMood: Double = 60
    @Published private(set) var sectReputation: Double = 50
    @Published private(set) var sectEventBoost: SectEventBoost?
    @Published private(set) var pendingSectEvent: PendingSectEvent?
    @Published private(set) var faithTaskCooldowns: [String: Date] = [:]
    @Published var faithIncident: FaithIncidentNotice?

    // Живой храм: наблюдения, откаты вмешательств и время прошлого визита
    @Published private(set) var livingTempleNotes: [LivingTempleNote] = []
    @Published private(set) var livingTempleCooldowns: [String: Date] = [:]
    @Published private(set) var livingTempleLastVisit: Date?

    private var nextRivalActionAt = Date().addingTimeInterval(120)
    private var nextEventAt = Date().addingTimeInterval(180)
    private var nextHeresyAt = Date().addingTimeInterval(90)
    private var nextPersonAt = Date().addingTimeInterval(30)
    private var nextFaithIncidentAt = Date().addingTimeInterval(Double.random(in: 900...1800))
    private var nextAffairAt = Date().addingTimeInterval(Double.random(in: 120...240))
    private var nextConflictAt = Date().addingTimeInterval(Double.random(in: 150...300))
    private var nextSectEventAt = Date().addingTimeInterval(Double.random(in: 120...240))
    private var nextMoodLeaveCheckAt = Date().addingTimeInterval(Double.random(in: 60...120))

    private(set) var startedAt = Date()
    /// Начало текущего забега (после последнего перерождения): престиж
    /// открывается не раньше чем через несколько дней с этого момента.
    private(set) var runStartedAt = Date()
    private var lastSaved = Date()
    var needsSave = false
    private var ticksSinceSave = 0
    private var themeCheckTicks = 0

    let offlineCap: TimeInterval = 4 * 3600
    let offlineRate = 0.6

    static let maxLegates = 6
    static let legateInterval: TimeInterval = 25
    /// Доход стран усилен, чтобы владение странами было заметной частью экономики.
    static let countryIncomeBoost: Double = 8.0
    /// Каждый филиал добавляет +50% к доходу своей страны.
    static let branchIncomeBonus: Double = 0.50
    /// Одновременно в пути может быть не больше трёх групп паломников:
    /// это держит доход от паломничества в пределах общего бюджета побочных систем.
    static let maxActivePilgrimages = 3
    /// Найм легата стоит 120 секунд среднего базового дохода обращённой страны,
    /// цена каждого следующего растёт ×4.
    private static let legateBaseSeconds: Double = 120
    private static let legateGrowth: Double = 4.0
    /// Цена первой стадии собора — 45 минут базового дохода его страны.
    static let cathedralBaseSeconds: Double = 2700

    static let broadcastMaxAttempts = 3
    static let broadcastCooldown: TimeInterval = 120
    static let broadcastZoneHalfWidth: Double = 0.12
    static let broadcastPerfectAccuracy: Double = 0.65

    static let maxBorderGuards = 3
    static let borderGuardDuration: TimeInterval = 24 * 3600
    static let borderGuardSlowdownPerGuard: Double = 0.30

    static let maxTempleShields = 3
    static let templeRaidMinInterval: TimeInterval = 25 * 60
    static let templeRaidMaxInterval: TimeInterval = 45 * 60
    static let templeRaidPenaltyDuration: TimeInterval = 15 * 60
    static let templeRaidPenaltyFactor: Double = 0.5
    static let templeShieldTrophyCost = 1
    static let templeRaidLeaveChance: Double = 0.5

    /// Проклятия побеждённых сект: 10–15 минут, повторный разгром усиливает
    /// проклятие на 20% и продлевает срок. Снять досрочно — 1 трофей или 1 эссенция.
    static let sectCurseBaseMinutesRange = 10...15
    static let sectCurseRepeatPenaltyStep: Double = 0.20
    static let sectCurseRepeatDurationStep: Double = 0.5
    static let sectCurseRemovalTrophyCost = 1
    static let sectCurseRemovalEssenceCost = 1

    static let weeklySourceKeys = ["taps", "followers", "countries", "acolytes", "media", "raids", "events", "achievements"]

    static func emptyWeeklySources() -> [String: Double] {
        weeklySourceKeys.reduce(into: [:]) { $0[$1] = 0 }
    }

    /// Новая эпоха игры: старые сохранения сбрасываются, все начинают с чистого листа.
    static let saveURL = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("darkpact_save_v3.json")

    init() {
        if let data = Self.loadSave() {
            influence = data.influence
            usdt = max(0, data.usdt ?? 0)
            followers = data.followers
            totalInfluence = data.totalInfluence
            totalTaps = data.totalTaps
            levels = data.levels
            cachedUpgradeTotals = nil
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
            // Страны: новые id + миграция старых регионов v1.0.
            var countries: Set<String> = []
            for key in data.ownedCountries ?? [] where CountryDef.def(key) != nil {
                countries.insert(key)
            }
            for key in data.ownedRegions ?? [] {
                let mapped = WorldMapLayout.legacyMap[key] ?? key
                if CountryDef.def(mapped) != nil { countries.insert(mapped) }
            }
            ownedCountries = countries
            var br: [String: Int] = [:]
            for (key, value) in data.branches ?? [:] {
                let mapped = WorldMapLayout.legacyMap[key] ?? key
                if CountryDef.def(mapped) != nil { br[mapped] = value }
            }
            branches = br
            sphereSegments = data.sphereSegments ?? [:]
            var relics: Set<RelicID> = []
            for key in data.collectedRelics ?? [] {
                if let id = RelicID(rawValue: key) { relics.insert(id) }
            }
            collectedRelics = relics
            seals = data.seals ?? 0
            var pl: [PrestigeID: Int] = [:]
            for (key, value) in data.prestigeLevels ?? [:] {
                if let id = PrestigeID(rawValue: key),
                   let def = PrestigeDef.all.first(where: { $0.id == id }) {
                    pl[id] = min(def.maxLevel, max(0, value))
                }
            }
            prestigeLevels = pl
            rebirths = data.rebirths ?? 0
            runInfluence = data.runInfluence ?? 0
            chronicle = data.chronicle ?? []
            var ach: Set<String> = []
            let validAchievementIDs = Set(AchievementCatalog.all.map(\.id))
            for key in data.claimedAchievements ?? [] where validAchievementIDs.contains(key) {
                ach.insert(key)
            }
            claimedAchievements = ach
            claimedAchievementCategoryRewards = Set(
                (data.claimedAchievementCategoryRewards ?? []).compactMap(AchievementCategory.init(rawValue:))
            )
            var restoredCounters: [String: Int] = [:]
            for (key, value) in data.achievementCounters ?? [:] where value > 0 {
                restoredCounters[key] = value
            }
            achievementCounters = restoredCounters
            if let savedSeen = data.badgeSeen {
                // Новые счётчики показывают только происшествия; из старых
                // сохранений оставляем отметки лишь для захватов и миссий.
                let kept: Set<String> = [BadgeKey.worldCaptures.rawValue, BadgeKey.worldMissions.rawValue]
                var restoredSeen: [String: [String]] = [:]
                for (key, ids) in savedSeen where kept.contains(key) && !ids.isEmpty {
                    restoredSeen[key] = Array(Set(ids))
                }
                badgeSeen = restoredSeen
            }
            if let savedProfile = data.foolProfile {
                var profile = savedProfile
                if FoolCharacter.def(profile.selectedOpponentID) == nil {
                    profile.selectedOpponentID = FoolCharacter.all[0].id
                }
                foolProfile = profile
            }
            if let savedMatch = data.foolMatch, FoolCharacter.def(savedMatch.opponentID) != nil {
                foolMatch = savedMatch
            }
            if let savedDaily = data.foolDaily,
               !savedDaily.dateKey.isEmpty,
               FoolCharacter.def(savedDaily.opponentID) != nil,
               FoolDailyRule(rawValue: savedDaily.rule) != nil {
                foolDaily = savedDaily
            }
            var cl: [ChannelID: Int] = [:]
            for (key, value) in data.channelLevels ?? [:] {
                if let id = ChannelID(rawValue: key) { cl[id] = value }
            }
            channelLevels = cl
            acolytes = data.acolytes ?? 0
            mediaLevels = data.mediaLevels ?? [:]
            starLevels = data.starLevels ?? [:]
            ambientOn = data.ambientOn ?? true
            effectsOn = data.effectsOn ?? true
            ambientVolume = data.ambientVolume ?? 0.35
            backgroundAnimationIntensity = min(1, max(0, data.appearanceBackgroundAnimations ?? 0))
            particleIntensity = min(1, max(0, data.appearanceParticles ?? 0))
            cardAppearSpeed = min(1, max(0, data.appearanceCardSpeed ?? 0.5))
            buttonGlowEnabled = data.appearanceButtonGlow ?? false
            borderGlowEnabled = data.appearanceBorderGlow ?? false
            crtEffectEnabled = data.appearanceCRT ?? false
            reduceMotionEnabled = data.appearanceReduceMotion ?? false
            interfaceScale = min(1.30, max(0.85, data.interfaceScale ?? 1.0))
            compactInterface = data.compactInterface ?? false
            alchemySecondSlotUnlocked = data.alchemySecondSlotUnlocked ?? false
            let alchemyMaxSlot = alchemySecondSlotUnlocked ? AlchemyRule.slots : 1
            var seenAlchemySlots = Set<Int>()
            alchemyBrews = (data.alchemyBrews ?? []).filter { brew in
                brew.slot >= 0 && brew.slot < alchemyMaxSlot
                    && brew.endsAt > brew.startedAt
                    && seenAlchemySlots.insert(brew.slot).inserted
            }
            alchemyTapBoostEnds = data.alchemyTapBoostEnds
            alchemyIncomeBoostEnds = data.alchemyIncomeBoostEnds
            alchemyFaithBoostEnds = data.alchemyFaithBoostEnds
            rivalFeed = data.rivalFeed ?? []
            attackBoostEnds = data.attackBoostEnds
            rivalArchetype = data.rivalArchetype.flatMap(RivalArchetype.init(rawValue:)) ?? .prophets
            rivalStartBoostUntil = data.rivalStartBoostUntil
            crusadeStep = min(5, max(0, data.crusadeStep ?? 0))
            crusadeBoostEnds = data.crusadeBoostEnds
            crusadeBoostValue = data.crusadeBoostValue
            rivalStunnedUntil = data.rivalStunnedUntil
            weeklyTaps = data.weeklyTaps ?? 0
            weeklyInfluence = data.weeklyInfluence ?? 0
            weeklyAttacks = data.weeklyAttacks ?? 0
            weeklyRivalActions = data.weeklyRivalActions ?? 0
            var bySource = data.weeklyIncomeBySource ?? [:]
            for key in Self.weeklySourceKeys where bySource[key] == nil { bySource[key] = 0 }
            weeklyIncomeBySource = bySource
            currentWeekNumber = max(0, data.currentWeekNumber ?? 0)
            weeklyReports = data.weeklyReports ?? []
            finaleUnlocked = data.finaleUnlocked ?? (capturedCountryCount == CountryDef.all.count)
            totalFollowersGained = data.totalFollowersGained ?? 0
            totalRituals = data.totalRituals ?? 0
            totalEvents = data.totalEvents ?? 0
            totalRaidsWon = data.totalRaidsWon ?? 0
            totalRaidsLost = data.totalRaidsLost ?? 0
            totalRaidsDefeated = data.totalRaidsDefeated ?? 0
            totalSpheresBought = data.totalSpheresBought ?? 0
            playSeconds = data.playSeconds ?? 0
            offlineInfluenceTotal = data.offlineInfluenceTotal ?? 0
            bestIncome = data.bestIncome ?? 0
            peakFollowers = data.peakFollowers ?? followers
            legatesHired = min(Self.maxLegates, max(0, data.legatesHired ?? 0))
            let savedLegates = Set(data.legateCountries ?? []).filter { ownedCountries.contains($0) }
            let cappedLegates = Set(savedLegates.sorted().prefix(legatesHired))
            legateCountries = cappedLegates
            var legateNext: [String: Date] = [:]
            for (key, value) in data.legateNextAt ?? [:] where cappedLegates.contains(key) {
                legateNext[key] = value
            }
            legateNextAt = legateNext
            var ol: [OrderID: Int] = [:]
            for (key, value) in data.orderLevels ?? [:] {
                if let id = OrderID(rawValue: key) {
                    ol[id] = min(max(0, value), OrderDef.def(id)?.maxLevel ?? 0)
                }
            }
            orderLevels = ol
            festivalCelebratedDay = data.festivalCelebratedDay
            var crypt: [CryptRecipeID: Int] = [:]
            for (key, value) in data.cryptLevels ?? [:] {
                if let id = CryptRecipeID(rawValue: key) {
                    crypt[id] = min(max(0, value), CryptRecipeDef.def(id)?.maxLevel ?? 0)
                }
            }
            cryptLevels = crypt
            var dossiers: [String: Int] = [:]
            for (key, value) in data.dossierAgents ?? [:] where RaidTargetDef.def(key) != nil {
                dossiers[key] = min(max(0, value), Self.dossierMaxAgents)
            }
            dossierAgents = dossiers
            var cathedrals: [String: Int] = [:]
            for (key, value) in data.cathedralStages ?? [:] {
                if let def = CathedralDef.def(key) {
                    cathedrals[key] = min(max(0, value), def.stages)
                }
            }
            cathedralStages = cathedrals
            upgradeCooldowns = [:]
            broadcastAttemptsLeft = min(Self.broadcastMaxAttempts, max(0, data.broadcastAttemptsLeft ?? Self.broadcastMaxAttempts))
            broadcastNextAt = data.broadcastNextAt ?? Date()
            broadcastCombo = min(Self.broadcastMaxAttempts, max(0, data.broadcastCombo ?? 0))
            var guards: [String: Int] = [:]
            for (key, value) in data.borderGuards ?? [:] where ownedCountries.contains(key) {
                let count = min(Self.maxBorderGuards, max(0, value))
                if count > 0 { guards[key] = count }
            }
            borderGuards = guards
            var guardEnds: [String: Date] = [:]
            for (key, value) in data.borderGuardEnds ?? [:] where guards[key] == Self.maxBorderGuards && value > Date() {
                guardEnds[key] = value
            }
            borderGuardEnds = guardEnds
            abyssEssence = max(0, data.abyssEssence ?? 0)
            abyssBlessings = Set((data.abyssBlessings ?? []).filter { AbyssBlessingDef.def($0) != nil })
            pilgrimages = data.pilgrimages ?? [:]
            vaticanPhase = min(VaticanPhaseDef.all.count, max(0, data.vaticanPhase ?? 0))
            vaticanCompletions = max(0, data.vaticanCompletions ?? 0)
            vaticanCooldownEnds = data.vaticanCooldownEnds
            heresyCases = (data.heresyCases ?? []).filter { ownedCountries.contains($0.countryID) }
            heresyPenalties = (data.heresyPenalties ?? [:]).filter { ownedCountries.contains($0.key) && $0.value.endsAt > Date() }
            heresyInvestigators = min(Self.maxInvestigators, max(0, data.inquisitionInvestigators ?? 0))
            nextInvestigatorRaidAt = data.inquisitionNextRaidAt
            var powerCooldowns: [String: Date] = [:]
            for (key, value) in data.pactPowerCooldowns ?? [:] where value > Date() {
                powerCooldowns[key] = value
            }
            pactPowerCooldowns = powerCooldowns
            pactBlessingEnds = data.pactBlessingEnds
            blackMarketDay = data.blackMarketDay ?? 0
            blackMarketPurchased = (data.blackMarketPurchased ?? []).filter { BlackMarketLotID(rawValue: $0) != nil }
            blackMarketIncomeEnds = data.blackMarketIncomeEnds
            blackMarketRaidEnds = data.blackMarketRaidEnds
            var familiars: [FamiliarID: Int] = [:]
            for (key, value) in data.familiarLevels ?? [:] {
                if let id = FamiliarID(rawValue: key) {
                    familiars[id] = min(FamiliarDef.def(id)?.maxLevel ?? 5, max(0, value))
                }
            }
            familiarLevels = familiars
            completedBuildings = Set((data.completedBuildings ?? []).filter { BuildingDef.def($0) != nil })
            var restoredBuildingStarts: [String: Date] = [:]
            for (key, value) in data.buildingStartDates ?? [:]
            where BuildingDef.def(key) != nil && !completedBuildings.contains(key) {
                restoredBuildingStarts[key] = value
            }
            buildingStartDates = restoredBuildingStarts
            var restoredStructureLevels: [String: Int] = [:]
            for (key, value) in data.branchStructureLevels ?? [:] {
                guard let parsed = Self.parseBranchStructureKey(key),
                      let def = BranchStructureDef.def(parsed.structureID)
                else { continue }
                let level = min(def.maxLevel, max(0, value))
                if level > 0 { restoredStructureLevels[key] = level }
            }
            branchStructureLevels = restoredStructureLevels
            var restoredStructureEnds: [String: Date] = [:]
            for (key, value) in data.branchStructureEnds ?? [:] {
                guard let parsed = Self.parseBranchStructureKey(key),
                      let def = BranchStructureDef.def(parsed.structureID),
                      (restoredStructureLevels[key] ?? 0) < def.maxLevel
                else { continue }
                restoredStructureEnds[key] = value
            }
            branchStructureEnds = restoredStructureEnds
            let savedSect = data.sectName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            sectName = savedSect.isEmpty ? Self.defaultSectName : savedSect
            let savedLeader = data.leaderName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            leaderName = savedLeader.isEmpty ? Self.defaultLeaderName : savedLeader
            let savedEmblem = data.sectEmblem ?? Self.defaultSectEmblem
            sectEmblem = SectEmblemOptions.all.contains(savedEmblem) ? savedEmblem : Self.defaultSectEmblem
            sectPeople = Array((data.sectPeople ?? []).prefix(sectPeopleLimit)).map { person in
                var p = SectPeopleInfo.backfilled(person)
                p.faith = min(100, max(0, p.faith))
                return p
            }
            let personIDs = Set(sectPeople.map(\.id))
            var seenAffairPersons = Set<UUID>()
            activeAffairs = (data.activeAffairs ?? []).filter { affair in
                personIDs.contains(affair.personID) && seenAffairPersons.insert(affair.personID).inserted
            }
            relationships = (data.relationships ?? []).filter {
                personIDs.contains($0.personA) && personIDs.contains($0.personB) && $0.personA != $0.personB
            }
            activeConflicts = (data.activeConflicts ?? []).filter {
                personIDs.contains($0.personA) && personIDs.contains($0.personB)
            }
            if let split = data.communitySplit {
                let a = split.groupA.filter { personIDs.contains($0) }
                let b = split.groupB.filter { personIDs.contains($0) }
                communitySplit = (a.isEmpty || b.isEmpty) ? nil : CommunitySplit(groupA: a, groupB: b, startedAt: split.startedAt)
            } else {
                communitySplit = nil
            }
            if data.relationships == nil, sectPeople.count >= 2 {
                backfillRelationships()
            }
            var parsedPositions: [SectPositionID: UUID] = [:]
            var usedPositionPersons = Set<UUID>()
            for (rawPosition, rawPerson) in data.positionAssignments ?? [:] {
                guard let position = SectPositionID(rawValue: rawPosition),
                      let personID = UUID(uuidString: rawPerson),
                      personIDs.contains(personID),
                      !usedPositionPersons.contains(personID) else { continue }
                parsedPositions[position] = personID
                usedPositionPersons.insert(personID)
            }
            positionAssignments = parsedPositions
            var seenTrainingPersons = Set<UUID>()
            activeTrainings = (data.activeTrainings ?? []).filter { training in
                personIDs.contains(training.personID) && seenTrainingPersons.insert(training.personID).inserted
            }
            var seenAssignmentPersons = Set<UUID>()
            sectAssignments = Array((data.sectAssignments ?? []).filter { assignment in
                personIDs.contains(assignment.personID) && seenAssignmentPersons.insert(assignment.personID).inserted
            }.prefix(SectAssignmentRule.maxActive))
            sectMood = min(100, max(0, data.sectMood ?? SectLifeInfo.naturalMood(people: sectPeople,
                                                                                    hasSplit: communitySplit != nil)))
            sectReputation = min(100, max(0, data.sectReputation ?? 50))
            sectEventBoost = ((data.sectEventBoost?.endsAt ?? .distantPast) > Date()) ? data.sectEventBoost : nil
            if let pending = data.pendingSectEvent,
               let def = SectLifeEventDef.def(pending.defID),
               pending.influenceDeltas.count == def.choices.count {
                pendingSectEvent = pending
            } else {
                pendingSectEvent = nil
            }
            nextSectEventAt = data.nextSectEventAt ?? Date().addingTimeInterval(Double.random(in: 120...240))
            var faithCooldowns: [String: Date] = [:]
            for (key, value) in data.faithTaskCooldowns ?? [:] where value > Date() {
                faithCooldowns[key] = value
            }
            faithTaskCooldowns = faithCooldowns
            raidTargets = data.raidTargets ?? [:]
            if raidTargets[RaidTargetDef.mainRivalID] == nil {
                var st = RaidTargetState.initial(RaidTargetDef.mainRival)
                st.power = max(0, data.rivalInfluence ?? 0)
                st.followers = st.power * 4
                raidTargets[RaidTargetDef.mainRivalID] = st
            }
            rivalWavePower = max(data.rivalWavePower ?? 0, raidTargets[RaidTargetDef.mainRivalID]?.power ?? 0)
            raidCooldowns = data.raidCooldowns ?? [:]
            raidTrophies = data.raidTrophies ?? 0
            claimedRaidRewards = Set((data.claimedRaidRewards ?? []).filter {
                RaidTargetDef.def($0)?.uniqueReward != nil
            })
            var restoredCurses: [String: SectCurse] = [:]
            let nowForCurses = Date()
            for (targetID, curse) in data.sectCurses ?? [:] {
                guard let def = RaidTargetDef.def(targetID),
                      def.id != RaidTargetDef.mainRivalID,
                      curse.endsAt > nowForCurses else { continue }
                var restored = curse
                restored.targetID = targetID
                restored.targetName = def.name
                restored.tier = max(1, restored.tier)
                restoredCurses[targetID] = restored
            }
            sectCurses = restoredCurses
            let savedTheme = data.theme.flatMap(GameTheme.init(rawValue:)) ?? .crimsonPact
            theme = savedTheme
            var unlocked = Set(data.unlockedThemes ?? ["crimsonPact"])
            unlocked.insert("crimsonPact")
            unlocked.insert(savedTheme.rawValue)
            unlockedThemes = unlocked
            let savedStyleVersion = data.designStyleVersion ?? 0
            designStyleVersion = 3
            if savedStyleVersion >= 3 {
                designStyle = data.designStyle.flatMap(AppDesignStyle.init(rawValue:)) ?? .pixel
            } else {
                // Возвращаем переделанный пиксельный стиль оформления.
                designStyle = .pixel
            }
            omenDay = data.omenDay ?? -1
            omenOffer = (data.omenOfferIDs ?? []).compactMap { OmenID(rawValue: $0) }
            omenChosen = data.omenChosenID.flatMap(OmenID.init(rawValue:))
            omenIncomeEnds = data.omenIncomeEnds
            omenTapEnds = data.omenTapEnds
            sacrificeDay = data.sacrificeDay ?? -1
            sacrificeOfferedToday = data.sacrificeOfferedToday.flatMap { SacrificeOfferingDef.def($0) != nil ? $0 : nil }
            sacrificeGiftToday = data.sacrificeGiftToday.flatMap(SacrificeGiftKind.init(rawValue:))
            if sacrificeOfferedToday == nil { sacrificeGiftToday = nil }
            var restoredSacrificeBoosts: [String: Date] = [:]
            let nowForSacrifice = Date()
            for (key, value) in data.sacrificeBoosts ?? [:]
            where SacrificeBoostDef.def(key) != nil && value > nowForSacrifice {
                restoredSacrificeBoosts[key] = value
            }
            sacrificeBoosts = restoredSacrificeBoosts
            var restoredSacrificeBonuses: [String: Double] = [:]
            for (key, value) in data.sacrificeBonuses ?? [:] where SacrificePermanentDef.def(key) != nil {
                let bonus = max(0, value)
                if bonus > 0 { restoredSacrificeBonuses[key] = bonus }
            }
            sacrificeBonuses = restoredSacrificeBonuses
            beyondAttention = min(BeyondRule.maxAttention, max(0, data.beyondAttention ?? 0))
            beyondFrequency = data.beyondFrequency.flatMap(BeyondFrequency.init(rawValue:)) ?? .normal
            let nowBeyond = Date()
            if let ends = data.beyondIncomeEnds, ends > nowBeyond,
               let factor = data.beyondIncomeFactor, factor >= 0.5, factor <= 1.5, abs(factor - 1) > 0.001 {
                beyondIncomeEnds = ends
                beyondIncomeFactor = factor
            } else {
                beyondIncomeEnds = nil
                beyondIncomeFactor = 1.0
            }
            if let ends = data.beyondDistortionEnds, ends > nowBeyond,
               let kind = data.beyondDistortionKind.flatMap(BeyondDistortionKind.init(rawValue:)) {
                beyondDistortionEnds = ends
                beyondDistortionKind = kind
            } else {
                beyondDistortionEnds = nil
                beyondDistortionKind = nil
            }
            beyondEventArmed = data.beyondEventArmed ?? false
            beyondVisit = data.beyondVisit
            beyondVisitHistory = Array((data.beyondVisitHistory ?? []).prefix(BeyondRule.maxVisitHistory))
            beyondAcceptedSigns = max(0, data.beyondAcceptedSigns ?? 0)
            beyondTurnedAway = max(0, data.beyondTurnedAway ?? 0)
            beyondWhisperCount = max(0, data.beyondWhisperCount ?? 0)
            beyondInterventionsCount = max(0, data.beyondInterventionsCount ?? 0)
            nextBeyondCheckAt = data.beyondNextCheckAt ?? nowBeyond.addingTimeInterval(30)
            beyondLastActivityAt = nowBeyond
            abyssTrialCycle = max(0, data.abyssTrialCycle ?? 0)
            abyssTrialFloor = min(AbyssFloorDef.all.count - 1, max(0, data.abyssTrialFloor ?? 0))
            missions = Array((data.missions ?? [])
                .filter { CountryDef.def($0.countryID) != nil }
                .prefix(MissionRule.maxActive))
            missionCompletedCountries = Set((data.missionCompletedCountries ?? []).filter { CountryDef.def($0) != nil })
            var restoredSlots = Array<ShrineID?>(repeating: nil, count: ReliquaryRule.slotCount)
            for (index, raw) in (data.reliquarySlots ?? []).prefix(ReliquaryRule.slotCount).enumerated() {
                restoredSlots[index] = raw.flatMap(ShrineID.init(rawValue:))
            }
            var restoredCopies: [ShrineID: Int] = [:]
            for (raw, count) in data.shrineCopies ?? [:] {
                if let id = ShrineID(rawValue: raw), count > 0 {
                    restoredCopies[id] = count
                }
            }
            for id in restoredSlots.compactMap({ $0 }) {
                restoredCopies[id] = max(restoredCopies[id] ?? 0, 1)
            }
            reliquarySlots = restoredSlots
            shrineInventory = restoredCopies
            var restoredUpgrades: [ShrineID: Int] = [:]
            for (raw, level) in data.shrineUpgrades ?? [:] {
                if let id = ShrineID(rawValue: raw) {
                    let clamped = min(ShrineDef.maxUpgradeLevel, max(0, level))
                    if clamped > 0 { restoredUpgrades[id] = clamped }
                }
            }
            shrineUpgrades = restoredUpgrades
            templeShields = min(Self.maxTempleShields, max(0, data.templeShields ?? 0))
            templeRaidPenaltyEnds = data.templeRaidPenaltyEnds
            if let savedRaidAt = data.nextTempleRaidAt {
                nextTempleRaidAt = savedRaidAt
            }
            checkWeekRollover()
            nextRivalActionAt = Date().addingTimeInterval(Double.random(in: 60...150))
            if followersPerSecond > 0 {
                nextEventAt = Date().addingTimeInterval(Double.random(in: 60...180) * eventIntervalMultiplier)
            }
            pruneExpired()
            hapticsOn = data.hapticsOn
            startedAt = data.startedAt
            runStartedAt = data.runStartedAt ?? data.startedAt
            lastSaved = data.lastSaved
            rewardOffers = Array((data.rewardOffers ?? []).prefix(RewardOfferRule.maxOffers))
            rewardTapBoostEnds = data.rewardTapBoostEnds
            rewardIncomeBoostEnds = data.rewardIncomeBoostEnds
            nextRewardOfferAt = data.nextRewardOfferAt ?? Date().addingTimeInterval(RewardOfferRule.nextInterval())
            let leader = CharacterCatalog.leaderEntry(data.selectedLeaderID ?? "")
            selectedLeaderID = leader.id
            selectedLeaderSkinID = CharacterCatalog.skin(data.selectedLeaderSkinID, in: leader.skins).id
            livingTempleNotes = Array((data.livingTempleNotes ?? []).prefix(LivingTempleRule.maxNotes))
            livingTempleCooldowns = (data.livingTempleCooldowns ?? [:]).filter { $0.value > Date() }
            livingTempleLastVisit = data.livingTempleLastVisit
        }
        ensureRaidTargets()
        refreshBlackMarketDay()
        refreshOmens()
        refreshSacrifices()
        expireBeyond()
        refreshFestival()
        refreshPilgrimages()
        refreshMissions()
        refreshBuildings()
        refreshBranchStructures()
        ThemeManager.style = designStyle
        ThemeManager.currentTheme = theme
        ThemeManager.current = designStyle == .modern ? theme.palette.glass : theme.palette
        syncAppearanceSettings()
        syncInterfaceSettings()
        applyOffline()
        refreshThemes(announce: false)
        refreshBadges()
        _ = foolEnsureDaily()
        refreshRewardOffers(now: Date(), offline: true)
    }

    private func ensureRaidTargets() {
        for def in RaidTargetDef.all where raidTargets[def.id] == nil {
            raidTargets[def.id] = .initial(def)
        }
        if raidTargets[RaidTargetDef.mainRivalID] == nil {
            raidTargets[RaidTargetDef.mainRivalID] = .initial(RaidTargetDef.mainRival)
        }
    }

    // MARK: Улучшения — расчёт эффектов

    private struct UpgradeTotals {
        var tapAdd = 0.0
        var tapMult = 0.0
        var followerTapAdd = 0.0
        var followerRateAdd = 0.0
        var followerIncomeAdd = 0.0
        var followerIncomeMult = 0.0
        var allMult = 0.0
        var countryMult = 0.0
        var acolyteMult = 0.0
        var eventRewardAdd = 0.0
        var eventRateMul = 1.0
        var ritualPowerMult = 0.0
        var raidPowerAdd = 0.0
        var sphereEfficiencyAdd = 0.0
        var mediaReachAdd = 0.0
        var starPowerAdd = 0.0
        var costReduce = 0.0
        var influenceRateAdd = 0.0
        var templeDefenseAdd = 0.0
        var peopleLimitAdd = 0.0
    }

    private var cachedUpgradeTotals: UpgradeTotals?

    /// Все суммы эффектов улучшений считаются один раз за покупку,
    /// а не при каждом обращении из интерфейса и тика.
    private var upgradeTotals: UpgradeTotals {
        if let cached = cachedUpgradeTotals { return cached }
        var t = UpgradeTotals()
        for def in UpgradeDef.all {
            guard let lvl = levels[def.id], lvl > 0 else { continue }
            let d = Double(lvl)
            switch def.effect {
            case .tapAdd(let v): t.tapAdd += v * d
            case .tapMult(let v): t.tapMult += v * d
            case .followerTapAdd(let v): t.followerTapAdd += v * d
            case .followerRateAdd(let v): t.followerRateAdd += v * d
            case .followerIncomeAdd(let v): t.followerIncomeAdd += v * d
            case .followerIncomeMult(let v): t.followerIncomeMult += v * d
            case .allMult(let v): t.allMult += v * d
            case .countryMult(let v): t.countryMult += v * d
            case .acolyteMult(let v): t.acolyteMult += v * d
            case .eventRewardAdd(let v): t.eventRewardAdd += v * d
            case .eventRateMul(let v): t.eventRateMul *= pow(v, d)
            case .ritualPowerMult(let v): t.ritualPowerMult += v * d
            case .raidPowerAdd(let v):
                t.raidPowerAdd += v * d
                t.tapMult += v * d
            case .sphereEfficiencyAdd(let v): t.sphereEfficiencyAdd += v * d
            case .mediaReachAdd(let v): t.mediaReachAdd += v * d
            case .starPowerAdd(let v): t.starPowerAdd += v * d
            case .costReduce(let v): t.costReduce += v * d
            case .influenceRateAdd(let v): t.influenceRateAdd += v * d
            case .templeDefenseAdd(let v):
                t.templeDefenseAdd += v * d
                t.allMult += v * d
            case .peopleLimitAdd(let v): t.peopleLimitAdd += Double(v) * d
            }
        }
        cachedUpgradeTotals = t
        return t
    }

    var tapAddTotal: Double {
        1 + upgradeTotals.tapAdd
    }

    /// Ветви множителей складываются: итог = 1 + сумма процентов за все уровни.
    var tapMultTotal: Double {
        1 + upgradeTotals.tapMult
    }

    var followersPerTap: Double {
        0.01 + upgradeTotals.followerTapAdd
    }

    var followersPerSecond: Double {
        let base = upgradeTotals.followerRateAdd
        return base * orderFollowerMultiplier * festivalFollowerRateMultiplier * buildingsFollowerRateMultiplier * (1 + branchSchoolFollowerBonus) * raidRewardFollowerMultiplier * sectCurseFollowerRateFactor
    }

    var followerIncomeBase: Double {
        0.02 + upgradeTotals.followerIncomeAdd
    }

    var followerIncomeMultTotal: Double {
        1 + upgradeTotals.followerIncomeMult
    }

    var allMultTotal: Double {
        1 + upgradeTotals.allMult
    }

    var countryMultTotal: Double {
        1 + upgradeTotals.countryMult
    }

    var acolyteMultTotal: Double {
        1 + upgradeTotals.acolyteMult
    }

    var eventRewardUpgradeAdd: Double {
        upgradeTotals.eventRewardAdd
    }

    var eventRateUpgradeMul: Double {
        upgradeTotals.eventRateMul
    }

    var ritualPowerMultTotal: Double {
        1 + upgradeTotals.ritualPowerMult
    }

    var raidPowerUpgradeAdd: Double {
        upgradeTotals.raidPowerAdd
    }

    var sphereEfficiencyAdd: Double {
        upgradeTotals.sphereEfficiencyAdd + 0.10 * Double(cryptLevel(.legateBrand)) + cathedralSphereEfficiencyAdd + abyssSphereEfficiencyAdd
    }

    var mediaReachUpgrade: Double {
        upgradeTotals.mediaReachAdd
    }

    var starPowerUpgradeAdd: Double {
        upgradeTotals.starPowerAdd
    }

    /// Бонус улучшений к шансу отбить облаву на храм.
    var upgradeTempleDefenseBonus: Double {
        upgradeTotals.templeDefenseAdd
    }

    /// Бонус улучшений к предельному числу людей в секте.
    var upgradePeopleLimitBonus: Int {
        Int(upgradeTotals.peopleLimitAdd)
    }

    var costDiscount: Double {
        min(0.6, upgradeTotals.costReduce)
    }

    var ritualPower: Double { ritualPowerMultTotal }

    // MARK: Производные показатели

    func level(_ id: String) -> Int { levels[id] ?? 0 }

    func isUpgradeUnlocked(_ def: UpgradeDef) -> Bool {
        if totalInfluence < def.unlockAt { return false }
        if let req = def.requires, level(req) < def.requiresLevel { return false }
        return true
    }

    func upgradeRequirementText(_ def: UpgradeDef) -> String {
        if totalInfluence < def.unlockAt {
            return "Нужно \(Fmt.n(def.unlockAt)) всего влияния"
        }
        if let req = def.requires, level(req) < def.requiresLevel {
            let name = UpgradeDef.def(req)?.name ?? req
            return "Нужно: «\(name)» ур. \(def.requiresLevel)"
        }
        return ""
    }

    func upgradeCost(_ def: UpgradeDef) -> Double {
        upgradePrice(def, level: level(def.id))
    }

    /// Цена следующего уровня зависит только от уровня этого улучшения:
    /// тапы и рост дохода не поднимают цену — она меняется лишь после покупки.
    private func upgradePrice(_ def: UpgradeDef, level lvl: Int) -> Double {
        def.cost(level: lvl)
    }

    func isUpgradeMaxed(_ def: UpgradeDef) -> Bool {
        level(def.id) >= def.maxLevel
    }

    /// Пассивный приток влияния в секунду: только от уровней улучшений категории
    /// «Пассивный доход», без множителей и временных эффектов.
    var passiveInfluencePerSecond: Double {
        var total = 0.0
        for def in UpgradeDef.defs(in: .passive) {
            let lvl = level(def.id)
            guard lvl > 0, case .influenceRateAdd(let value) = def.effect else { continue }
            total += value * Double(lvl)
        }
        return total
    }

    /// Сколько улучшений можно оплатить выбранной валютой.
    private func upgradeBudget(for def: UpgradeDef) -> Double {
        switch def.currency {
        case .usdt: return usdt
        case .influence: return influence
        case .both: return min(usdt, influence)
        }
    }

    private func payUpgrade(_ def: UpgradeDef, amount: Double) {
        switch def.currency {
        case .usdt:
            usdt -= amount
        case .influence:
            influence -= amount
        case .both:
            usdt -= amount
            influence -= amount
        }
    }

    /// Сколько уровней реально купится за один тап при выбранном количестве:
    /// покупает до указанного лимита, пока хватает валюты и не достигнут максимум.
    func upgradePurchaseCount(_ def: UpgradeDef, amount: UpgradeBuyAmount) -> Int {
        guard isUpgradeUnlocked(def) else { return 0 }
        let remaining = max(0, def.maxLevel - level(def.id))
        guard remaining > 0 else { return 0 }
        let limit = min(remaining, amount.limit ?? remaining)
        var lvl = level(def.id)
        var budget = upgradeBudget(for: def)
        var count = 0
        while count < limit {
            let cost = upgradePrice(def, level: lvl)
            if cost > budget { break }
            budget -= cost
            count += 1
            lvl += 1
        }
        return count
    }

    /// Суммарная цена указанного числа следующих уровней улучшения.
    func upgradeBulkCost(_ def: UpgradeDef, count: Int) -> Double {
        guard count > 0 else { return 0 }
        var total = 0.0
        var lvl = level(def.id)
        for _ in 0..<count {
            total += upgradePrice(def, level: lvl)
            lvl += 1
        }
        return total
    }

    func canBuyUpgrade(_ def: UpgradeDef) -> Bool {
        isUpgradeUnlocked(def)
            && !isUpgradeMaxed(def)
            && upgradeBudget(for: def) >= upgradeCost(def)
    }

    @discardableResult
    func buyUpgrade(_ def: UpgradeDef) -> Bool {
        guard canBuyUpgrade(def) else { return false }
        payUpgrade(def, amount: upgradeCost(def))
        levels[def.id] = level(def.id) + 1
        cachedUpgradeTotals = nil
        needsSave = true
        noteBeyondActivity(0.25)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    func canBuyUpgrade(_ def: UpgradeDef, amount: UpgradeBuyAmount) -> Bool {
        upgradePurchaseCount(def, amount: amount) > 0
    }

    /// Покупает за один тап столько уровней, сколько выбрано (или на все деньги).
    @discardableResult
    func buyUpgrade(_ def: UpgradeDef, amount: UpgradeBuyAmount) -> Int {
        let count = upgradePurchaseCount(def, amount: amount)
        guard count > 0 else { return 0 }
        payUpgrade(def, amount: upgradeBulkCost(def, count: count))
        levels[def.id] = level(def.id) + count
        cachedUpgradeTotals = nil
        needsSave = true
        noteBeyondActivity(0.25 * Double(count))
        if hapticsOn { Haptics.purchase() }
        return count
    }

    // MARK: Множители

    var mediaPrestigeMultiplier: Double { 1 + PrestigeDef.branchBonus(prestigeLevel(.media)) }
    var warPrestigeMultiplier: Double { 1 + PrestigeDef.branchBonus(prestigeLevel(.war)) }
    var prestigeTapMultiplier: Double { 1 + PrestigeDef.branchBonus(prestigeLevel(.flesh)) }
    var prestigeFollowerMultiplier: Double { 1 + PrestigeDef.branchBonus(prestigeLevel(.souls)) }
    var startCapital: Double {
        PrestigeDef.startCapital(level: prestigeLevel(.capital))
    }

    /// Множители реликвий: каждый собранный артефакт прибавляет свой процент.
    /// Складываются, а не перемножаются, чтобы не давать скачков дохода.
    var relicMultiplier: Double {
        1 + collectedRelics.reduce(0.0) { $0 + (RelicDef.def($1)?.bonus ?? 0) }
    }

    var raidTrophyMultiplier: Double {
        1 + 0.02 * Double(raidTrophies)
    }

    func raidRewardClaimed(_ targetID: String) -> Bool {
        claimedRaidRewards.contains(targetID)
    }

    private func raidRewardBonus(_ transform: (RaidRewardKind) -> Double) -> Double {
        RaidTargetDef.all.reduce(0) { sum, def in
            guard claimedRaidRewards.contains(def.id), let reward = def.uniqueReward else { return sum }
            return sum + transform(reward.kind)
        }
    }

    var raidRewardTapMultiplier: Double {
        1 + raidRewardBonus { if case .tap(let v) = $0 { return v }; return 0 }
    }

    var raidRewardIncomeMultiplier: Double {
        1 + raidRewardBonus { if case .income(let v) = $0 { return v }; return 0 }
    }

    var raidRewardFollowerMultiplier: Double {
        1 + raidRewardBonus { if case .followers(let v) = $0 { return v }; return 0 }
    }

    var raidRewardRaidMultiplier: Double {
        1 + raidRewardBonus { if case .raidPower(let v) = $0 { return v }; return 0 }
    }

    var starsMultiplier: Double {
        1 + starsRawBonus * (1 + starPowerUpgradeAdd)
    }

    private var starsRawBonus: Double {
        StarDef.all.reduce(0.0) { $0 + $1.bonusPerLevel * Double(starLevel($1.id)) }
    }

    /// Единый постоянный множитель дохода и проповеди: улучшения «×всё», реликвии,
    /// звёзды, трофеи и ранг секты. Каждый из них входит сюда ровно один раз;
    /// сферы дают свои бонусы отдельно (sphereBonus).
    var globalMult: Double {
        allMultTotal * relicMultiplier * starsMultiplier * sectRankMultiplier
    }

    var multiplier: Double { globalMult }

    var tapBoost: Double { ritualActive(.bloodMoon) ? pow(2, ritualPower) : 1 }
    var incomeBoost: Double { ritualActive(.blackMass) ? pow(3, ritualPower) : 1 }
    var countryRitualBoost: Double { ritualActive(.goldenTithe) ? pow(2, ritualPower) : 1 }
    var eventRewardRitualBoost: Double { ritualActive(.mediaStorm) ? pow(3, ritualPower) : 1 }
    var eventIntervalRitualMul: Double { ritualActive(.mediaStorm) ? pow(0.5, ritualPower) : 1 }
    var raidRitualBoost: Double { ritualActive(.ironCrusade) ? pow(3, ritualPower) : 1 }

    var rivalWarBoost: Double {
        let now = Date()
        var boost = 1.0
        if (attackBoostEnds ?? .distantPast) > now {
            boost = max(boost, 2.0)
        }
        if let end = crusadeBoostEnds, end > now, let value = crusadeBoostValue {
            boost = max(boost, value)
        }
        return boost
    }

    var rewardTapBoostActive: Bool { (rewardTapBoostEnds ?? .distantPast) > Date() }
    var rewardIncomeBoostActive: Bool { (rewardIncomeBoostEnds ?? .distantPast) > Date() }
    var rewardTapBoostRemaining: TimeInterval { max(0, (rewardTapBoostEnds ?? .distantPast).timeIntervalSinceNow) }
    var rewardIncomeBoostRemaining: TimeInterval { max(0, (rewardIncomeBoostEnds ?? .distantPast).timeIntervalSinceNow) }
    var rewardTapMultiplier: Double { rewardTapBoostActive ? RewardOfferRule.boostMultiplier : 1 }
    var rewardIncomeMultiplier: Double { rewardIncomeBoostActive ? RewardOfferRule.boostMultiplier : 1 }

    /// Сила проповеди: все «военные» бонусы перекованы в пламя проповеди.
    var tapValue: Double {
        tapAddTotal * tapMultTotal * globalMult * tapBoost * prestigeTapMultiplier * orderTapMultiplier * orderRaidMultiplier * festivalTapMultiplier * peopleTapMultiplier * peopleRaidMultiplier * familiarTapMultiplier * omenTapMultiplier * sacrificeTapMultiplier * streetsSphereMultiplier * powerSphereMultiplier * preacherPositionMultiplier * buildingsTapMultiplier * buildingsRaidMultiplier * cathedralRaidMultiplier * reliquaryRaidMultiplier * warPrestigeMultiplier * raidRitualBoost * worldEraRaidMultiplier * raidRewardTapMultiplier * rewardTapMultiplier * alchemyTapMultiplier
    }

    var mediaOutletIncomeBase: Double {
        MediaOutletDef.all.reduce(0.0) { $0 + $1.incomePerLevel * Double(mediaOutletLevel($1.id)) }
    }

    var influencePerFollower: Double {
        followerIncomeBase
            * followerIncomeMultTotal
            * prestigeFollowerMultiplier
            * globalMult
            * incomeBoost
            * festivalFollowerIncomeMultiplier
            * festivalAllIncomeMultiplier
            * cathedralIncomeMultiplier
            * abyssIncomeMultiplier
            * reliquaryIncomeMultiplier
            * buildingsFollowerIncomeMultiplier
            * buildingsIncomeMultiplier
    }

    // Части дохода по источникам (каждая в /с, с учётом всех множителей).
    var followerIncomePerSecond: Double {
        followers * influencePerFollower * rivalWarBoost * peopleIncomeMultiplier * blackMarketIncomeMultiplier * omenIncomeMultiplier * templeRaidIncomeFactor * sectCurseFollowerIncomeFactor * sacrificeFollowerIncomeMultiplier * streetsSphereMultiplier * faithSphereMultiplier * treasurerPositionMultiplier
    }

    var mediaIncomePerSecond: Double {
        mediaOutletIncomeBase * mediaPrestigeMultiplier * globalMult * incomeBoost * rivalWarBoost * festivalAllIncomeMultiplier * cathedralIncomeMultiplier * abyssIncomeMultiplier * peopleIncomeMultiplier * blackMarketIncomeMultiplier * omenIncomeMultiplier * reliquaryIncomeMultiplier * templeRaidIncomeFactor * mediaSphereMultiplier * faithSphereMultiplier * treasurerPositionMultiplier * buildingsMediaMultiplier * buildingsIncomeMultiplier
    }

    var acolyteIncomePerSecond: Double {
        Double(acolytes) * tapValue * 0.20 * acolyteMultTotal * rivalWarBoost * festivalAllIncomeMultiplier * cathedralIncomeMultiplier * abyssIncomeMultiplier * peopleIncomeMultiplier * blackMarketIncomeMultiplier * omenIncomeMultiplier * reliquaryIncomeMultiplier * faithSphereMultiplier * treasurerPositionMultiplier * buildingsIncomeMultiplier
    }

    var countryIncomePerSecond: Double {
        ownedCountries.reduce(0.0) { $0 + countryIncome(CountryDef.def($1) ?? CountryDef.all[0]) }
    }

    /// Постоянная часть дохода страны (без временных баффов и без проверки владения).
    /// На неё опираются цены сфер, филиалов, миссий, легатов и соборов.
    func countryBaseIncome(_ def: CountryDef) -> Double {
        def.income
            * (isCountryCaptured(def.id) ? 1.5 : 1.0)
            * faithSphereMultiplier
            * moneySphereMultiplier
            * countryMultTotal
            * globalMult
            * cathedralIncomeMultiplier
            * abyssIncomeMultiplier
            * peopleIncomeMultiplier
            * peopleCountryMultiplier
            * worldEraCountryMultiplier
            * familiarCountryMultiplier
            * reliquaryIncomeMultiplier
            * buildingsCountryMultiplier
            * buildingsIncomeMultiplier
    }

    func countryIncome(_ def: CountryDef) -> Double {
        guard ownedCountries.contains(def.id) else { return 0 }
        return countryBaseIncome(def)
            * Self.countryIncomeBoost
            * branchIncomeMultiplier(def.id)
            * incomeBoost
            * countryRitualBoost
            * rivalWarBoost
            * festivalCountryMultiplier
            * festivalAllIncomeMultiplier
            * heresyIncomeFactor(def.id)
            * (pactBlessingActive ? 1.5 : 1.0)
            * blackMarketIncomeMultiplier
            * omenIncomeMultiplier
            * treasurerPositionMultiplier
            * (1 + branchParishIncomeBonus(def.id))
            * sacrificeCountryIncomeMultiplier
    }

    var incomePerSecond: Double {
        (followerIncomePerSecond + countryIncomePerSecond + mediaIncomePerSecond + acolyteIncomePerSecond)
            * sectLifeIncomeMultiplier
            * raidRewardIncomeMultiplier
            * beyondIncomeMultiplier
            * rewardIncomeMultiplier
            * sacrificeIncomeMultiplier
            * alchemyIncomeMultiplier
    }

    /// Источники дохода для разбивки в статистике.
    var incomeBreakdown: [(label: String, value: Double)] {
        let mult = sectLifeIncomeMultiplier * raidRewardIncomeMultiplier * beyondIncomeMultiplier * rewardIncomeMultiplier * sacrificeIncomeMultiplier * alchemyIncomeMultiplier
        return [
            ("Ученики", followerIncomePerSecond * mult),
            ("Страны", countryIncomePerSecond * mult),
            ("СМИ", mediaIncomePerSecond * mult),
            ("Служки", acolyteIncomePerSecond * mult),
        ].filter { $0.value > 0 }
    }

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
        totalRituals += 1
        var gained: Double = 0
        switch id {
        case .abyssCall:
            let baseGain = max(followers * 0.10, followersPerSecond * 120, 3)
            gained = baseGain * pow(max(1, ritualPower), 0.5)
            followers += gained
            totalFollowersGained += gained
            peakFollowers = max(peakFollowers, followers)
        default:
            ritualEnds[id] = now.addingTimeInterval(def.duration)
        }
        cooldownEnds[id] = now.addingTimeInterval(def.cooldown)
        noteBeyondActivity(0.5)
        if hapticsOn { Haptics.purchase() }
        return gained
    }

    private func pruneExpired(now: Date = Date()) {
        let expiredEffects = ritualEnds.filter { $0.value <= now }
        if !expiredEffects.isEmpty {
            for key in expiredEffects.keys { ritualEnds.removeValue(forKey: key) }
            needsSave = true
        }
        if let end = rewardTapBoostEnds, end <= now {
            rewardTapBoostEnds = nil
            needsSave = true
        }
        if let end = rewardIncomeBoostEnds, end <= now {
            rewardIncomeBoostEnds = nil
            needsSave = true
        }
        let expiredCooldowns = cooldownEnds.filter { $0.value <= now }
        if !expiredCooldowns.isEmpty {
            for key in expiredCooldowns.keys { cooldownEnds.removeValue(forKey: key) }
            needsSave = true
        }
    }

    // MARK: Страны и сферы

    var countryCount: Int { ownedCountries.count }

    func countryOwned(_ id: String) -> Bool { ownedCountries.contains(id) }

    /// Статичная ценовая база страны: зависит только от её дохода в данных,
    /// а не от текущего дохода игрока или тапов. Цены растут только от уровня.
    func countryPriceBase(_ def: CountryDef) -> Double {
        def.income * Self.countryIncomeBoost
    }

    /// Цена захвата статична для страны: окупаемость 48×сложность часов
    /// при базовом доходе, без привязки к текущим множителям.
    func countryCost(_ def: CountryDef) -> Double {
        let base = countryPriceBase(def) * def.paybackSeconds * (1 - costDiscount)
        let missionFactor = missionCompletedCountries.contains(def.id) ? MissionRule.discountFactor : 1.0
        return ceil(max(ProgressionBalance.minUsdtPrice, base * missionFactor))
    }

    /// Примерная окупаемость захвата с учётом текущих скидок.
    func countryPaybackSeconds(_ def: CountryDef) -> TimeInterval {
        let missionFactor = missionCompletedCountries.contains(def.id) ? MissionRule.discountFactor : 1.0
        let boost = Self.countryIncomeBoost * branchIncomeMultiplier(def.id)
        return def.paybackSeconds / max(1, boost) * (1 - costDiscount) * missionFactor
    }

    func countryPaybackText(_ def: CountryDef) -> String {
        let seconds = countryPaybackSeconds(def)
        if seconds <= 0 { return "—" }
        if seconds < 60 { return "меньше минуты" }
        return "≈ \(Fmt.duration(seconds))"
    }

    @discardableResult
    func buyCountry(_ id: String) -> Bool {
        guard let def = CountryDef.def(id),
              !ownedCountries.contains(id),
              usdt >= countryCost(def)
        else { return false }
        usdt -= countryCost(def)
        ownedCountries.insert(id)
        needsSave = true
        noteBeyondActivity(4.0)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // Филиалы (реальные города)

    func branchCount(_ id: String) -> Int { branches[id] ?? 0 }

    /// Прямой множитель дохода страны от открытых в ней филиалов.
    func branchIncomeMultiplier(_ id: String) -> Double {
        1 + Self.branchIncomeBonus * Double(branchCount(id))
    }

    /// Цена филиала — 900 секунд базового дохода страны × сложность, каждый следующий ×2.
    /// Филиалы покупаются за влияние и открываются по очереди.
    func branchCost(_ id: String, index: Int) -> Double {
        guard let def = CountryDef.def(id) else { return .infinity }
        let base = countryPriceBase(def) * 900 * def.difficulty * pow(2.0, Double(index))
        return ceil(base * (1 - costDiscount))
    }

    @discardableResult
    func buyBranch(_ id: String) -> Bool {
        guard let def = CountryDef.def(id), ownedCountries.contains(id) else { return false }
        let next = branchCount(id)
        guard next < def.cities.count else { return false }
        let cost = branchCost(id, index: next)
        guard influence >= cost else { return false }
        influence -= cost
        branches[id] = next + 1
        needsSave = true
        noteBeyondActivity(0.3)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Развитие филиалов

    private func branchStructureKey(countryID: String, cityIndex: Int, structureID: BranchStructureID) -> String {
        "\(countryID)|\(cityIndex)|\(structureID.rawValue)"
    }

    private static func parseBranchStructureKey(_ key: String) -> (countryID: String, cityIndex: Int, structureID: BranchStructureID)? {
        let parts = key.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 3,
              let country = CountryDef.def(parts[0]),
              let cityIndex = Int(parts[1]),
              cityIndex >= 0, cityIndex < country.cities.count,
              let structure = BranchStructureID(rawValue: parts[2])
        else { return nil }
        return (country.id, cityIndex, structure)
    }

    func branchStructureLevel(countryID: String, cityIndex: Int, structureID: BranchStructureID) -> Int {
        let key = branchStructureKey(countryID: countryID, cityIndex: cityIndex, structureID: structureID)
        let maxLevel = BranchStructureDef.def(structureID)?.maxLevel ?? 0
        return min(maxLevel, max(0, branchStructureLevels[key] ?? 0))
    }

    func branchStructureEndsAt(countryID: String, cityIndex: Int, structureID: BranchStructureID) -> Date? {
        branchStructureEnds[branchStructureKey(countryID: countryID, cityIndex: cityIndex, structureID: structureID)]
    }

    func branchStructureCost(countryID: String, cityIndex: Int, structureID: BranchStructureID, currentLevel: Int) -> Double {
        guard let def = BranchStructureDef.def(structureID) else { return .infinity }
        let base = branchCost(countryID, index: cityIndex) * def.costFactor * pow(def.costGrowth, Double(currentLevel))
        return ceil(max(1, base))
    }

    func canUpgradeBranchStructure(countryID: String, cityIndex: Int, structureID: BranchStructureID) -> Bool {
        guard let def = BranchStructureDef.def(structureID),
              ownedCountries.contains(countryID),
              branchCount(countryID) > cityIndex,
              branchStructureEndsAt(countryID: countryID, cityIndex: cityIndex, structureID: structureID) == nil
        else { return false }
        let level = branchStructureLevel(countryID: countryID, cityIndex: cityIndex, structureID: structureID)
        guard level < def.maxLevel else { return false }
        let cost = branchStructureCost(countryID: countryID, cityIndex: cityIndex,
                                       structureID: structureID, currentLevel: level)
        return influence >= cost
    }

    @discardableResult
    func upgradeBranchStructure(countryID: String, cityIndex: Int, structureID: BranchStructureID) -> Bool {
        guard let def = BranchStructureDef.def(structureID),
              let country = CountryDef.def(countryID),
              cityIndex >= 0, cityIndex < country.cities.count,
              canUpgradeBranchStructure(countryID: countryID, cityIndex: cityIndex, structureID: structureID)
        else { return false }
        let level = branchStructureLevel(countryID: countryID, cityIndex: cityIndex, structureID: structureID)
        let cost = branchStructureCost(countryID: countryID, cityIndex: cityIndex,
                                       structureID: structureID, currentLevel: level)
        influence -= cost
        let key = branchStructureKey(countryID: countryID, cityIndex: cityIndex, structureID: structureID)
        branchStructureEnds[key] = Date().addingTimeInterval(def.duration(fromLevel: level))
        needsSave = true
        addChronicle("Начато развитие филиала «\(country.cities[cityIndex])»: \(def.name) до ур. \(level + 1)", icon: def.symbol)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func branchStructureSum(countryID: String, structureID: BranchStructureID) -> Int {
        let count = branchCount(countryID)
        guard count > 0 else { return 0 }
        var total = 0
        for cityIndex in 0..<count {
            total += branchStructureLevel(countryID: countryID, cityIndex: cityIndex, structureID: structureID)
        }
        return total
    }

    func branchTotalStructureLevels(countryID: String, cityIndex: Int) -> Int {
        BranchStructureDef.all.reduce(0) { sum, def in
            sum + branchStructureLevel(countryID: countryID, cityIndex: cityIndex, structureID: def.id)
        }
    }

    var branchMaxStructureLevels: Int {
        BranchStructureDef.all.reduce(0) { $0 + $1.maxLevel }
    }

    /// Стадия роста филиала 0...4 для смены его вида.
    func branchGrowthStage(countryID: String, cityIndex: Int) -> Int {
        let total = branchTotalStructureLevels(countryID: countryID, cityIndex: cityIndex)
        let fraction = Double(total) / Double(max(1, branchMaxStructureLevels))
        if fraction >= 0.85 { return 4 }
        if fraction >= 0.60 { return 3 }
        if fraction >= 0.35 { return 2 }
        if fraction >= 0.15 { return 1 }
        return 0
    }

    /// Прибавка к доходу страны от «Приходов» во всех её филиалах.
    func branchParishIncomeBonus(_ countryID: String) -> Double {
        Double(branchStructureSum(countryID: countryID, structureID: .parish)) * 0.10
    }

    /// Общая прибавка к притоку учеников от «Школ» и странноприимных домов во всех филиалах.
    var branchSchoolFollowerBonus: Double {
        let total = ownedCountries.reduce(0) { sum, id in
            sum + branchStructureSum(countryID: id, structureID: .school)
                + branchStructureSum(countryID: id, structureID: .shelter)
        }
        return Double(total) * 0.05
    }

    func branchStructureSphereBonus(countryID: String, sphere: SphereID) -> Double {
        var total = 0.0
        for def in BranchStructureDef.all {
            if case .sphere(let target, let perLevel) = def.effect, target == sphere {
                total += Double(branchStructureSum(countryID: countryID, structureID: def.id)) * perLevel
            }
        }
        return total
    }

    /// Замедление роста соперника от «Убежищ» в филиалах страны (не ниже 0,25).
    func branchShelterSlowdown(countryID: String) -> Double {
        let levels = branchStructureSum(countryID: countryID, structureID: .shelter)
        return max(0.25, 1 - Double(levels) * 0.08)
    }

    private func clearBranchStructures(countryID: String) {
        let prefix = "\(countryID)|"
        branchStructureLevels = branchStructureLevels.filter { !$0.key.hasPrefix(prefix) }
        branchStructureEnds = branchStructureEnds.filter { !$0.key.hasPrefix(prefix) }
    }

    private func refreshBranchStructures(now: Date = Date()) {
        guard !branchStructureEnds.isEmpty else { return }
        let completed = branchStructureEnds.filter { $0.value <= now }.map(\.key)
        guard !completed.isEmpty else { return }
        for key in completed {
            branchStructureEnds.removeValue(forKey: key)
            guard let parsed = Self.parseBranchStructureKey(key),
                  let def = BranchStructureDef.def(parsed.structureID),
                  let country = CountryDef.def(parsed.countryID),
                  ownedCountries.contains(country.id),
                  branchCount(country.id) > parsed.cityIndex
            else { continue }
            let current = branchStructureLevel(countryID: parsed.countryID,
                                               cityIndex: parsed.cityIndex,
                                               structureID: parsed.structureID)
            guard current < def.maxLevel else { continue }
            let next = current + 1
            branchStructureLevels[key] = next
            let city = country.cities[parsed.cityIndex]
            addChronicle("Филиал «\(city)»: \(def.name) улучшен до ур. \(next)", icon: def.symbol)
            if hapticsOn { Haptics.success() }
        }
        needsSave = true
    }

    // Сферы влияния

    private func sphereKey(_ country: String, _ sphere: SphereID) -> String {
        "\(country)|\(sphere.rawValue)"
    }

    func sphereSegments(_ country: String, _ sphere: SphereID) -> Int {
        sphereSegments[sphereKey(country, sphere)] ?? 0
    }

    func countrySpherePercent(_ id: String) -> Double {
        let total = SphereID.allCases.reduce(0) { $0 + sphereSegments(id, $1) }
        return Double(total) / Double(SphereID.allCases.count * SphereID.segments) * 100
    }

    // Бонусы сфер: +1% за сегмент, +10% за захваченную страну особой сферы,
    // каждый филиал усиливает особую сферу страны на +50%.
    static let sphereSegmentBonus = 0.01
    static let sphereCaptureBonus = 0.10
    static let branchSphereBoost = 0.50

    /// Вклад сегментов страны в бонус сферы с учётом её филиалов.
    func sphereCountryContribution(_ countryID: String, _ sphere: SphereID) -> Double {
        let segments = Double(sphereSegments(countryID, sphere))
        guard segments > 0 else { return 0 }
        let def = CountryDef.def(countryID)
        let branchBoost = def?.specialty == sphere
            ? 1 + Self.branchSphereBoost * Double(branchCount(countryID))
            : 1
        return segments * branchBoost * Self.sphereSegmentBonus
    }

    /// Суммарный бонус сферы для секты (доля): сегменты всех обращённых стран
    /// и особый бонус за каждую захваченную страну этой сферы.
    func sphereBonus(_ sphere: SphereID) -> Double {
        ownedCountries.reduce(0.0) { sum, id in
            var value = sum + sphereCountryContribution(id, sphere)
            if let def = CountryDef.def(id), def.specialty == sphere, isCountryCaptured(id) {
                value += Self.sphereCaptureBonus
            }
            value += branchStructureSphereBonus(countryID: id, sphere: sphere)
            return value
        }
    }

    /// Суммарная прибавка к бонусу сферы от всех филиалов.
    func branchStructureSphereBonusTotal(_ sphere: SphereID) -> Double {
        ownedCountries.reduce(0.0) { sum, id in
            sum + branchStructureSphereBonus(countryID: id, sphere: sphere)
        }
    }

    func capturedSpecialtyCount(_ sphere: SphereID) -> Int {
        ownedCountries.filter { id in
            CountryDef.def(id)?.specialty == sphere && isCountryCaptured(id)
        }.count
    }

    var streetsSphereMultiplier: Double { 1 + sphereBonus(.streets) }
    var faithSphereMultiplier: Double { 1 + sphereBonus(.faith) }
    var mediaSphereMultiplier: Double { 1 + sphereBonus(.media) }
    var moneySphereMultiplier: Double { 1 + sphereBonus(.money) }
    var powerSphereMultiplier: Double { 1 + sphereBonus(.power) }
    var starsSphereMultiplier: Double { 1 + sphereBonus(.stars) }

    func isCountryCaptured(_ id: String) -> Bool {
        guard ownedCountries.contains(id) else { return false }
        return SphereID.allCases.allSatisfy { sphereSegments(id, $0) >= SphereID.segments }
    }

    var capturedCountryCount: Int {
        ownedCountries.filter { isCountryCaptured($0) }.count
    }

    var controlledSphereCount: Int {
        ownedCountries.reduce(0) { partial, id in
            partial + SphereID.allCases.filter { sphereSegments(id, $0) >= SphereID.segments }.count
        }
    }

    func sphereOperationUnlocked(_ country: String, _ sphere: SphereID) -> Bool {
        switch sphere {
        case .streets, .faith:
            return true
        case .media:
            return mediaReach >= 10
        case .money:
            return sphereSegments(country, .streets) >= 6
        case .power:
            return sphereSegments(country, .money) >= 6 && sphereSegments(country, .media) >= 6
        case .stars:
            return starsTotalLevels >= 1
        }
    }

    func sphereGateText(_ country: String, _ sphere: SphereID) -> String? {
        switch sphere {
        case .streets, .faith:
            return nil
        case .media:
            if mediaReach >= 10 { return nil }
            return "Нужен медиа-охват 10 (сейчас \(Fmt.n(mediaReach)))"
        case .money:
            if sphereSegments(country, .streets) >= 6 { return nil }
            return "Сначала «Улица» 6/\(SphereID.segments)"
        case .power:
            if sphereSegments(country, .money) >= 6 && sphereSegments(country, .media) >= 6 { return nil }
            return "Сначала «Бизнес» 6/\(SphereID.segments) и «СМИ» 6/\(SphereID.segments)"
        case .stars:
            if starsTotalLevels >= 1 { return nil }
            return "Нужна хотя бы одна звезда (в разделе «СМИ и звёзды»)"
        }
    }

    func sphereSegmentCost(_ def: CountryDef, _ sphere: SphereID) -> Double {
        let seg = sphereSegments(def.id, sphere)
        let sphereDef = SphereDef.def(sphere)
        // 240 секунд базового дохода страны за первый сегмент, дальше ×1,32.
        let base = countryPriceBase(def)
            * 240
            * sphereDef.costFactor
            * pow(1.32, Double(seg))
        let discounted = base * (1 - costDiscount) / max(1, 1 + sphereEfficiencyAdd)
        return ceil(discounted)
    }

    /// Проводит операцию в сфере: списывает её стоимость и добавляет сегмент.
    /// Возвращает false, если сфера заперта, уже полна или в казне не хватает влияния.
    @discardableResult
    func buySphereSegment(country id: String, sphere: SphereID) -> Bool {
        guard let def = CountryDef.def(id), ownedCountries.contains(id) else { return false }
        guard sphereOperationUnlocked(id, sphere) else { return false }
        let seg = sphereSegments(id, sphere)
        guard seg < SphereID.segments else { return false }
        let cost = sphereSegmentCost(def, sphere)
        guard usdt >= cost else { return false }
        usdt -= cost
        applySphereSegment(country: id, sphere: sphere)
        noteBeyondActivity(0.4)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func applySphereSegment(country id: String, sphere: SphereID) {
        guard let def = CountryDef.def(id), ownedCountries.contains(id) else { return }
        let seg = sphereSegments(id, sphere)
        guard seg < SphereID.segments else { return }
        let wasCaptured = isCountryCaptured(id)
        sphereSegments[sphereKey(id, sphere)] = seg + 1
        totalSpheresBought += 1
        needsSave = true
        let sphereDef = SphereDef.def(sphere)
        if seg + 1 == SphereID.segments {
            addChronicle("Сфера «\(sphereDef.name)» в стране \(def.name) под контролем Пакта", icon: sphereDef.symbol)
        }
        checkCountryCapture(id, wasCapturedBefore: wasCaptured)
    }

    // MARK: Миссии в чужие страны

    var activeMissionCount: Int { missions.count }

    var canStartAnyMission: Bool {
        missions.count < MissionRule.maxActive
    }

    func missionCost(_ def: CountryDef) -> Double {
        MissionRule.cost(income: countryPriceBase(def), difficulty: def.difficulty)
    }

    func missionDuration(_ def: CountryDef) -> TimeInterval {
        MissionRule.duration(for: def) / (1 + missionaryPositionSpeed)
    }

    func missionSuccessChance(_ def: CountryDef) -> Double {
        min(0.98, MissionRule.successChance(for: def) + peopleMissionsBonus)
    }

    func missionActive(for countryID: String) -> MissionProgress? {
        missions.first(where: { $0.countryID == countryID })
    }

    func missionCompleted(_ countryID: String) -> Bool {
        missionCompletedCountries.contains(countryID)
    }

    /// Страну можно выбрать целью миссии, если она ещё не обращена,
    /// по ней не было успешной миссии и она не занята другой миссией.
    func missionTargetAvailable(_ def: CountryDef) -> Bool {
        !ownedCountries.contains(def.id)
            && !missionCompletedCountries.contains(def.id)
            && missionActive(for: def.id) == nil
    }

    func canStartMission(_ def: CountryDef) -> Bool {
        missions.count < MissionRule.maxActive
            && missionTargetAvailable(def)
            && influence >= missionCost(def)
    }

    @discardableResult
    func startMission(_ def: CountryDef) -> Bool {
        refreshMissions()
        guard canStartMission(def) else { return false }
        let now = Date()
        let cost = missionCost(def)
        influence -= cost
        let mission = MissionProgress(
            countryID: def.id,
            startedAt: now,
            endsAt: now.addingTimeInterval(missionDuration(def)),
            cost: cost,
            chance: missionSuccessChance(def)
        )
        missions.append(mission)
        needsSave = true
        addChronicle("Миссионеры отправлены в страну \(def.name)", icon: "paperplane.fill")
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func refreshMissions(now: Date = Date()) {
        guard !missions.isEmpty else { return }
        let finished = missions.filter { $0.isFinished(now: now) }
        guard !finished.isEmpty else { return }
        missions.removeAll { $0.isFinished(now: now) }
        for mission in finished.sorted(by: { $0.endsAt < $1.endsAt }) {
            guard let def = CountryDef.def(mission.countryID) else { continue }
            if Double.random(in: 0..<1) < mission.chance {
                grantMissionSuccess(def)
            } else {
                addChronicle("Миссия в страну \(def.name) сорвана: влияние сгорело", icon: "xmark.seal.fill")
                if hapticsOn { Haptics.warning() }
            }
        }
        needsSave = true
    }

    private func grantMissionSuccess(_ def: CountryDef) {
        missionCompletedCountries.insert(def.id)
        let spheres = SphereID.allCases.shuffled().prefix(MissionRule.sphereRewardCount)
        var rewarded: [String] = []
        for sphere in spheres {
            let key = sphereKey(def.id, sphere)
            let current = sphereSegments[key] ?? 0
            guard current < SphereID.segments else { continue }
            sphereSegments[key] = min(SphereID.segments, current + MissionRule.sphereRewardSegments)
            rewarded.append(SphereDef.def(sphere).name)
        }
        let rewardText = rewarded.isEmpty
            ? "сферы уже полны"
            : "сегменты в сферах: \(rewarded.joined(separator: ", "))"
        addChronicle("Миссия в страну \(def.name) удалась: скидка 15% на обращение, \(rewardText)",
                     icon: "paperplane.fill")
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        needsSave = true
    }

    // MARK: Реликварий: коллекция святынь

    var shrineFoundCount: Int { shrineInventory.keys.count }

    var reliquaryInsertedCount: Int { reliquarySlots.compactMap { $0 }.count }

    var reliquaryHasFreeSlot: Bool { reliquarySlots.contains(where: { $0 == nil }) }

    func shrineCopies(_ id: ShrineID) -> Int { shrineInventory[id] ?? 0 }

    func shrineInsertedCount(_ id: ShrineID) -> Int {
        reliquarySlots.filter { $0 == id }.count
    }

    func shrineIsInserted(_ id: ShrineID) -> Bool {
        shrineInsertedCount(id) > 0
    }

    /// Копии, которые не вставлены в слоты: их можно вставить или разобрать.
    func shrineAvailableCopies(_ id: ShrineID) -> Int {
        max(0, shrineCopies(id) - shrineInsertedCount(id))
    }

    func shrineLevel(_ id: ShrineID) -> Int {
        min(ShrineDef.maxUpgradeLevel, max(0, shrineUpgrades[id] ?? 0))
    }

    /// Цена следующего уровня усиления или nil, если святыня уже максимальна.
    func shrineUpgradeCost(_ id: ShrineID) -> Int? {
        ShrineDef.upgradeCost(toReach: shrineLevel(id))
    }

    func canUpgradeShrine(_ id: ShrineID) -> Bool {
        guard shrineCopies(id) > 0, let cost = shrineUpgradeCost(id) else { return false }
        return influence >= Double(cost)
    }

    @discardableResult
    func upgradeShrine(_ id: ShrineID) -> Bool {
        guard shrineCopies(id) > 0,
              let def = ShrineDef.def(id),
              let cost = shrineUpgradeCost(id),
              influence >= Double(cost) else { return false }
        influence -= Double(cost)
        let next = shrineLevel(id) + 1
        shrineUpgrades[id] = next
        needsSave = true
        addChronicle("Святыня «\(def.name)» усилена до уровня \(next) из \(ShrineDef.maxUpgradeLevel): \(def.bonusText(atLevel: next))", icon: "shippingbox.fill")
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return true
    }

    func shrineEffectiveBonusText(_ id: ShrineID) -> String {
        ShrineDef.def(id)?.bonusText(atLevel: shrineLevel(id)) ?? ""
    }

    func canInsertShrine(_ id: ShrineID) -> Bool {
        !shrineIsInserted(id) && shrineAvailableCopies(id) > 0 && reliquaryHasFreeSlot
    }

    @discardableResult
    func insertShrine(_ id: ShrineID) -> Bool {
        guard !shrineIsInserted(id),
              shrineAvailableCopies(id) > 0,
              let slot = reliquarySlots.firstIndex(where: { $0 == nil }) else { return false }
        reliquarySlots[slot] = id
        needsSave = true
        if let def = ShrineDef.def(id) {
            addChronicle("Святыня «\(def.name)» вставлена в реликварий: \(def.bonusText)", icon: "shippingbox.fill")
        }
        if hapticsOn { Haptics.purchase() }
        return true
    }

    @discardableResult
    func removeShrine(fromSlot slot: Int) -> Bool {
        guard reliquarySlots.indices.contains(slot), let id = reliquarySlots[slot] else { return false }
        reliquarySlots[slot] = nil
        needsSave = true
        if let def = ShrineDef.def(id) {
            addChronicle("Святыня «\(def.name)» извлечена из реликвария", icon: "shippingbox.fill")
        }
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    func canDismantleShrine(_ id: ShrineID) -> Bool {
        shrineAvailableCopies(id) > 0
    }

    @discardableResult
    func dismantleShrine(_ id: ShrineID) -> Bool {
        guard shrineAvailableCopies(id) > 0 else { return false }
        let remaining = shrineCopies(id) - 1
        if remaining > 0 {
            shrineInventory[id] = remaining
        } else {
            shrineInventory.removeValue(forKey: id)
        }
        let reward = ShrineDef.def(id)?.dismantleInfluence ?? 24_000
        influence += Double(reward)
        totalInfluence += Double(reward)
        runInfluence += Double(reward)
        weeklyInfluence += Double(reward)
        weeklyIncomeBySource["relics", default: 0] += Double(reward)
        needsSave = true
        if let def = ShrineDef.def(id) {
            addChronicle("Святыня «\(def.name)» разобрана: +\(Fmt.n(Double(reward))) влияния", icon: "sparkles")
        }
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return true
    }

    // Бонусы вставленных святынь

    func reliquaryBonus(_ kind: ShrineBonusKind) -> Double {
        let base = reliquarySlots.compactMap { $0 }.reduce(0.0) { partial, id in
            guard let def = ShrineDef.def(id), def.bonusKind == kind else { return partial }
            return partial + def.bonusValue(atLevel: shrineLevel(id))
        }
        return base * reliquaryKeeperPositionMultiplier
    }

    var reliquaryIncomeMultiplier: Double { 1 + reliquaryBonus(.income) }
    var reliquaryRaidMultiplier: Double { 1 + reliquaryBonus(.raidPower) }
    var reliquaryEventMultiplier: Double { 1 + reliquaryBonus(.eventReward) }
    var reliquaryInquisitionBonus: Double { reliquaryBonus(.inquisition) }

    // Выпадение святынь

    @discardableResult
    private func rollShrineDrop(chance: Double, source: String) -> ShrineID? {
        guard Double.random(in: 0..<1) < chance,
              let id = ShrineID.allCases.randomElement() else { return nil }
        grantShrine(id, source: source)
        return id
    }

    private func grantShrine(_ id: ShrineID, source: String) {
        let wasNew = shrineCopies(id) == 0
        shrineInventory[id] = shrineCopies(id) + 1
        needsSave = true
        let name = ShrineDef.def(id)?.name ?? "Святыня"
        if wasNew {
            addChronicle("В реликварий попала новая святыня «\(name)» — \(source)", icon: "shippingbox.fill")
        } else {
            addChronicle("Святыня «\(name)» выпала снова (копий: \(shrineCopies(id))) — \(source)", icon: "shippingbox.fill")
        }
        if effectsOn { SoundManager.shared.playBell() }
    }

    // MARK: Легаты: наместники в странах

    /// Средний базовый доход обращённых стран (если стран ещё нет — первой страны).
    private func legateReferenceIncome() -> Double {
        let owned = ownedCountries.compactMap { CountryDef.def($0) }
        if owned.isEmpty, let first = CountryDef.all.first {
            return max(1, countryPriceBase(first))
        }
        let total = owned.reduce(0.0) { $0 + countryPriceBase($1) }
        return max(1, total / Double(max(1, owned.count)))
    }

    func legateCost() -> Double {
        ceil(max(50, legateReferenceIncome() * Self.legateBaseSeconds) * pow(Self.legateGrowth, Double(legatesHired)))
    }

    var canHireLegate: Bool { legatesHired < Self.maxLegates }

    var legatesAssigned: Int { legateCountries.count }

    var legatesFree: Int { max(0, legatesHired - legateCountries.count) }

    func hasLegate(_ country: String) -> Bool { legateCountries.contains(country) }

    @discardableResult
    func hireLegate() -> Bool {
        guard canHireLegate else { return false }
        let cost = legateCost()
        guard influence >= cost else { return false }
        influence -= cost
        legatesHired += 1
        needsSave = true
        noteBeyondActivity(1.0)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    @discardableResult
    func assignLegate(to country: String) -> Bool {
        guard ownedCountries.contains(country),
              !legateCountries.contains(country),
              legatesFree > 0
        else { return false }
        legateCountries.insert(country)
        legateNextAt[country] = Date().addingTimeInterval(Self.legateInterval)
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    @discardableResult
    func recallLegate(from country: String) -> Bool {
        guard legateCountries.contains(country) else { return false }
        legateCountries.remove(country)
        legateNextAt.removeValue(forKey: country)
        needsSave = true
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    /// Сколько осталось до следующей операции легата в этой стране.
    func legateRemaining(_ country: String) -> TimeInterval {
        guard legateCountries.contains(country) else { return 0 }
        return max(0, (legateNextAt[country] ?? Date()).timeIntervalSinceNow)
    }

    /// Самая отстающая доступная сфера страны, которую легат обработает следующей.
    func legateNextOperation(for country: String) -> (sphere: SphereDef, cost: Double)? {
        guard ownedCountries.contains(country), let def = CountryDef.def(country) else { return nil }
        let candidates = SphereDef.all.filter {
            sphereSegments(country, $0.id) < SphereID.segments && sphereOperationUnlocked(country, $0.id)
        }
        guard let target = candidates.min(by: { sphereSegments(country, $0.id) < sphereSegments(country, $1.id) }) else {
            return nil
        }
        return (target, sphereSegmentCost(def, target.id))
    }

    private func simulateLegates(now: Date = Date()) {
        guard !legateCountries.isEmpty else { return }
        var changed = false
        for id in legateCountries {
            guard ownedCountries.contains(id), CountryDef.def(id) != nil else { continue }
            if let scheduled = legateNextAt[id] {
                if now >= scheduled {
                    performLegateOperation(country: id)
                    legateNextAt[id] = now.addingTimeInterval(Self.legateInterval)
                    changed = true
                }
            } else {
                legateNextAt[id] = now.addingTimeInterval(Self.legateInterval)
                changed = true
            }
        }
        if changed { needsSave = true }
    }

    private func performLegateOperation(country id: String) {
        guard ownedCountries.contains(id), let next = legateNextOperation(for: id) else { return }
        guard influence >= next.cost else { return }
        influence -= next.cost
        applySphereSegment(country: id, sphere: next.sphere.id)
    }

    private func clearLegates() {
        legatesHired = 0
        legateCountries = []
        legateNextAt = [:]
    }

    // MARK: Ордена служителей

    func orderLevel(_ id: OrderID) -> Int { orderLevels[id] ?? 0 }

    func orderMembers(_ id: OrderID) -> Int {
        (OrderDef.def(id)?.membersPerLevel ?? 0) * orderLevel(id)
    }

    var totalOrderMembers: Int {
        OrderID.allCases.reduce(0) { $0 + orderMembers($1) }
    }

    func orderCost(_ def: OrderDef) -> Double {
        def.cost(orderLevel(def.id))
    }

    func isOrderMaxed(_ def: OrderDef) -> Bool {
        orderLevel(def.id) >= def.maxLevel
    }

    func canBuyOrder(_ def: OrderDef) -> Bool {
        !isOrderMaxed(def) && influence >= orderCost(def)
    }

    @discardableResult
    func buyOrder(_ id: OrderID) -> Bool {
        guard let def = OrderDef.def(id), canBuyOrder(def) else { return false }
        influence -= orderCost(def)
        orderLevels[id] = orderLevel(id) + 1
        needsSave = true
        noteBeyondActivity(0.5)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    var orderRaidMultiplier: Double { 1 + 0.10 * Double(orderLevel(.inquisitors)) }
    var orderFollowerMultiplier: Double { 1 + 0.15 * Double(orderLevel(.missionaries)) }
    var orderTapMultiplier: Double { 1 + 0.08 * Double(orderLevel(.preachers)) }

    // MARK: Календарь праздников и постов

    var currentFestival: FestivalDef { FestivalDef.def(festivalWeekday) }

    private func festivalBoost(_ kind: FestivalKind) -> Double {
        let festival = currentFestival
        return festival.kind == kind ? festival.multiplier : 1
    }

    var festivalCountryMultiplier: Double { festivalBoost(.countryIncome) }
    var festivalFollowerIncomeMultiplier: Double { festivalBoost(.followerIncome) }
    var festivalTapMultiplier: Double { festivalBoost(.tapPower) }
    var festivalFollowerRateMultiplier: Double { festivalBoost(.followerRate) }
    var festivalRaidMultiplier: Double { festivalBoost(.raidPower) }
    var festivalEventMultiplier: Double { festivalBoost(.eventReward) }
    var festivalAllIncomeMultiplier: Double { festivalBoost(.allIncome) }

    private func refreshFestival(now: Date = Date()) {
        let day = FestivalCalendar.dayNumber(since: startedAt, now: now)
        let weekday = FestivalCalendar.weekdayIndex(since: startedAt, now: now)
        if festivalDayNumber != day { festivalDayNumber = day }
        if festivalWeekday != weekday { festivalWeekday = weekday }
    }

    var festivalCelebratedToday: Bool { festivalCelebratedDay == festivalDayNumber }

    func festivalCelebrationCost() -> Double {
        ceil(max(25, incomePerSecond * 30))
    }

    func festivalRewardPreview() -> (influence: Double, followers: Double) {
        switch currentFestival.celebration {
        case .influence:
            return (max(incomePerSecond * 90, tapValue * 15, 10), 0)
        case .followers:
            return (0, max(followersPerSecond * 90, followers * 0.05, 1))
        }
    }

    func canCelebrateFestival() -> Bool {
        !festivalCelebratedToday && influence >= festivalCelebrationCost()
    }

    @discardableResult
    func celebrateFestival() -> FestivalReward? {
        guard !festivalCelebratedToday else { return nil }
        let cost = festivalCelebrationCost()
        guard influence >= cost else { return nil }
        let festival = currentFestival
        let reward = festivalRewardPreview()
        influence -= cost
        festivalCelebratedDay = festivalDayNumber
        needsSave = true
        if reward.influence > 0 {
            let gain = reward.influence
            influence += gain
            totalInfluence += gain
            runInfluence += gain
            weeklyInfluence += gain
            weeklyIncomeBySource["events", default: 0] += gain
            addChronicle("Отмечен праздник «\(festival.name)»: +\(Fmt.n(gain)) влияния", icon: festival.symbol)
        }
        if reward.followers > 0 {
            let gain = reward.followers
            followers += gain
            totalFollowersGained += gain
            peakFollowers = max(peakFollowers, followers)
            addChronicle("Отмечен праздник «\(festival.name)»: +\(Fmt.n(gain, decimals: 1)) учеников", icon: festival.symbol)
        }
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return FestivalReward(festivalName: festival.name, influence: reward.influence, followers: reward.followers)
    }

    // MARK: Крипта: ковка артефактов

    func cryptLevel(_ id: CryptRecipeID) -> Int { cryptLevels[id] ?? 0 }

    func isCryptMaxed(_ def: CryptRecipeDef) -> Bool {
        cryptLevel(def.id) >= def.maxLevel
    }

    func cryptTrophyCost(_ def: CryptRecipeDef) -> Int {
        def.trophyCost(cryptLevel(def.id))
    }

    func cryptInfluenceCost(_ def: CryptRecipeDef) -> Double {
        def.influenceCost(cryptLevel(def.id))
    }

    func canForgeCrypt(_ def: CryptRecipeDef) -> Bool {
        !isCryptMaxed(def)
            && raidTrophies >= cryptTrophyCost(def)
            && influence >= cryptInfluenceCost(def)
    }

    @discardableResult
    func forgeCrypt(_ id: CryptRecipeID) -> Bool {
        guard let def = CryptRecipeDef.def(id), canForgeCrypt(def) else { return false }
        raidTrophies -= cryptTrophyCost(def)
        influence -= cryptInfluenceCost(def)
        cryptLevels[id] = cryptLevel(id) + 1
        needsSave = true
        addChronicle("В Крипте выковано: \(def.name) ур. \(cryptLevel(id))", icon: def.symbol)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    var cryptRaidMultiplier: Double { 1 + 0.10 * Double(cryptLevel(.inquisitorSeal)) }
    var cryptEventMultiplier: Double { 1 + 0.15 * Double(cryptLevel(.preacherMirror)) }

    // MARK: Досье: разведка чужих сект

    static let dossierMaxAgents = 3

    func dossierAgentsSent(_ targetID: String) -> Int {
        min(Self.dossierMaxAgents, max(0, dossierAgents[targetID] ?? 0))
    }

    func dossierAgentCost(_ targetID: String) -> Double {
        guard RaidTargetDef.def(targetID) != nil else { return .infinity }
        let sent = dossierAgentsSent(targetID)
        let base: Double
        if targetID == RaidTargetDef.mainRivalID {
            base = raidTargetMaxPower(targetID)
        } else {
            base = RaidTargetDef.def(targetID)?.basePower ?? 0
        }
        return ceil(base * 0.15 * pow(2.0, Double(sent)))
    }

    func canSendDossierAgent(_ targetID: String) -> Bool {
        dossierAgentsSent(targetID) < Self.dossierMaxAgents && influence >= dossierAgentCost(targetID)
    }

    @discardableResult
    func sendDossierAgent(_ targetID: String) -> Bool {
        guard RaidTargetDef.def(targetID) != nil, canSendDossierAgent(targetID) else { return false }
        influence -= dossierAgentCost(targetID)
        let newCount = dossierAgentsSent(targetID) + 1
        dossierAgents[targetID] = newCount
        needsSave = true
        if let weaknesses = DossierDef.def(for: targetID)?.weaknesses, newCount - 1 < weaknesses.count {
            let weakness = weaknesses[newCount - 1]
            addChronicle("Досье: осведомитель раскрыл слабость — \(weakness.fullText)", icon: "eye.fill")
        }
        if hapticsOn { Haptics.purchase() }
        return true
    }

    func dossierRevealedWeaknesses(_ targetID: String) -> [DossierWeaknessDef] {
        guard let weaknesses = DossierDef.def(for: targetID)?.weaknesses else { return [] }
        return Array(weaknesses.prefix(dossierAgentsSent(targetID)))
    }

    /// Раскрытая слабость усиливает соответствующую операцию на 50%.
    func dossierWeaknessBonus(_ targetID: String, op: RaidOpID) -> Double {
        dossierRevealedWeaknesses(targetID).contains(where: { $0.opID == op }) ? 1.5 : 1.0
    }

    // MARK: Великие соборы мира

    func cathedralStage(_ countryID: String) -> Int {
        min(CathedralDef.def(countryID)?.stages ?? 0, max(0, cathedralStages[countryID] ?? 0))
    }

    func isCathedralBuilt(_ countryID: String) -> Bool {
        guard let def = CathedralDef.def(countryID) else { return false }
        return cathedralStage(countryID) >= def.stages
    }

    /// Собор доступен только в полностью обращённой стране.
    func cathedralUnlocked(_ countryID: String) -> Bool {
        isCountryCaptured(countryID)
    }

    /// Базовая цена собора — 45 минут базового дохода его страны.
    private func cathedralBaseCost(_ countryID: String) -> Double {
        let income = CountryDef.def(countryID).map { countryPriceBase($0) } ?? 0
        return max(200, income * Self.cathedralBaseSeconds)
    }

    /// Цена стадии собора: базовая цена страны, рост ×3 за стадию.
    func cathedralCost(_ def: CathedralDef) -> Double {
        let stage = cathedralStage(def.countryID)
        return ceil(cathedralBaseCost(def.countryID) * pow(3.0, Double(stage)))
    }

    func canBuildCathedral(_ def: CathedralDef) -> Bool {
        cathedralUnlocked(def.countryID)
            && !isCathedralBuilt(def.countryID)
            && influence >= cathedralCost(def)
    }

    @discardableResult
    func buildCathedral(_ countryID: String) -> Bool {
        guard let def = CathedralDef.def(countryID), canBuildCathedral(def) else { return false }
        influence -= cathedralCost(def)
        cathedralStages[countryID] = cathedralStage(countryID) + 1
        needsSave = true
        noteBeyondActivity(1.2)
        if isCathedralBuilt(countryID) {
            addChronicle("Возведён великий собор: \(def.name)", icon: "building.columns.fill")
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
        } else {
            addChronicle("Стройка собора «\(def.name)»: стадия \(cathedralStage(countryID)) из \(def.stages)", icon: "building.columns.fill")
            if hapticsOn { Haptics.purchase() }
        }
        return true
    }

    var cathedralBuiltCount: Int {
        CathedralDef.all.filter { isCathedralBuilt($0.countryID) }.count
    }

    private func cathedralBonus(_ effect: CathedralEffect) -> Double {
        CathedralDef.all.reduce(0.0) { sum, def in
            guard def.effect == effect else { return sum }
            return sum + def.bonusPerStage * Double(cathedralStage(def.countryID))
        }
    }

    var cathedralIncomeMultiplier: Double { 1 + cathedralBonus(.income) }
    var cathedralRaidMultiplier: Double { 1 + cathedralBonus(.raidPower) }
    var cathedralSphereEfficiencyAdd: Double { cathedralBonus(.sphereEfficiency) }

    // MARK: Прямой эфир: живая проповедь

    var broadcastReady: Bool { broadcastAttemptsLeft > 0 }

    func broadcastCooldownRemaining(now: Date = Date()) -> TimeInterval {
        guard broadcastAttemptsLeft <= 0 else { return 0 }
        return max(0, broadcastNextAt.timeIntervalSince(now))
    }

    private func refreshBroadcast(now: Date = Date()) {
        if broadcastAttemptsLeft <= 0 && now >= broadcastNextAt {
            broadcastAttemptsLeft = Self.broadcastMaxAttempts
            broadcastCombo = 0
            needsSave = true
        }
    }

    /// Множитель награды эфира с учётом текущей серии попаданий и идеального тапа.
    func broadcastRewardMultiplier(forCombo combo: Int, accuracy: Double, hit: Bool) -> Double {
        guard hit else { return 0.2 }
        let comboMul = 1 + 0.75 * Double(max(0, combo))
        let perfectMul = accuracy >= Self.broadcastPerfectAccuracy ? 1.4 : 1.0
        return (0.4 + 0.6 * accuracy) * comboMul * perfectMul
    }

    /// Следующая награда эфира при точном попадании в центр — для подсказки на экране.
    func broadcastPreviewReward() -> (influence: Double, followers: Double, multiplier: Double) {
        let systemLevel = Double(mediaTotalLevels + channelTotalLevels)
        let baseInfluence = SideReward.influence(
            fixed: ceil(25 * (1 + 0.10 * systemLevel)),
            incomeSeconds: SideReward.maxIncomeSeconds,
            income: incomePerSecond)
        let baseFollowers = SideReward.followers(
            fixed: 2 * (1 + 0.08 * systemLevel),
            rateSeconds: SideReward.maxIncomeSeconds,
            rate: followersPerSecond)
        let mult = broadcastRewardMultiplier(forCombo: broadcastCombo, accuracy: 1, hit: true)
        return (baseInfluence * mult, baseFollowers * mult, mult)
    }

    /// Тап в прямом эфире: offset — расстояние от центра шкалы (0...0.5).
    @discardableResult
    func performBroadcastTap(offset: Double) -> BroadcastResult? {
        guard broadcastAttemptsLeft > 0 else { return nil }
        let dist = abs(offset)
        let zone = Self.broadcastZoneHalfWidth
        let hit = dist <= zone
        let accuracy = hit ? max(0, min(1, 1 - dist / zone)) : 0
        let isPerfect = hit && accuracy >= Self.broadcastPerfectAccuracy
        let comboBefore = broadcastCombo
        let factor = broadcastRewardMultiplier(forCombo: comboBefore, accuracy: accuracy, hit: hit)
        let systemLevel = Double(mediaTotalLevels + channelTotalLevels)
        let baseInfluence = SideReward.influence(
            fixed: ceil(25 * (1 + 0.10 * systemLevel)),
            incomeSeconds: SideReward.maxIncomeSeconds,
            income: incomePerSecond)
        let baseFollowers = SideReward.followers(
            fixed: 2 * (1 + 0.08 * systemLevel),
            rateSeconds: SideReward.maxIncomeSeconds,
            rate: followersPerSecond)
        let gainInfluence = baseInfluence * factor
        let gainFollowers = baseFollowers * factor
        influence += gainInfluence
        totalInfluence += gainInfluence
        runInfluence += gainInfluence
        weeklyInfluence += gainInfluence
        weeklyIncomeBySource["events", default: 0] += gainInfluence
        followers += gainFollowers
        totalFollowersGained += gainFollowers
        peakFollowers = max(peakFollowers, followers)
        broadcastCombo = hit ? min(Self.broadcastMaxAttempts, comboBefore + 1) : 0
        broadcastAttemptsLeft -= 1
        if broadcastAttemptsLeft <= 0 {
            broadcastNextAt = Date().addingTimeInterval(Self.broadcastCooldown)
        }
        needsSave = true
        if hit {
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn {
                if isPerfect { Haptics.success() } else { Haptics.purchase() }
            }
        } else {
            if hapticsOn { Haptics.warning() }
        }
        return BroadcastResult(accuracy: accuracy, isHit: hit, isPerfect: isPerfect,
                               influence: gainInfluence, followers: gainFollowers,
                               attemptsLeft: broadcastAttemptsLeft, combo: broadcastCombo)
    }

    // MARK: Стражи границ

    func borderGuardCount(_ countryID: String) -> Int {
        min(Self.maxBorderGuards, max(0, borderGuards[countryID] ?? 0))
    }

    func borderGuardCost(_ countryID: String) -> Double {
        guard let def = CountryDef.def(countryID) else { return .infinity }
        let count = borderGuardCount(countryID)
        return ceil(max(150, countryPriceBase(def) * 450) * pow(3.0, Double(count)))
    }

    func canAssignBorderGuard(_ countryID: String) -> Bool {
        ownedCountries.contains(countryID)
            && borderGuardCount(countryID) < Self.maxBorderGuards
            && influence >= borderGuardCost(countryID)
    }

    @discardableResult
    func assignBorderGuard(_ countryID: String) -> Bool {
        guard let def = CountryDef.def(countryID), canAssignBorderGuard(countryID) else { return false }
        influence -= borderGuardCost(countryID)
        let count = borderGuardCount(countryID) + 1
        borderGuards[countryID] = count
        if count >= Self.maxBorderGuards {
            borderGuardEnds[countryID] = Date().addingTimeInterval(Self.borderGuardDuration)
            addChronicle("Стражи границ страны \(def.name) выставлены: захват заблокирован на сутки", icon: "shield.fill")
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
        } else if hapticsOn {
            Haptics.purchase()
        }
        needsSave = true
        return true
    }

    func borderGuardProtectionRemaining(_ countryID: String, now: Date = Date()) -> TimeInterval {
        guard borderGuardCount(countryID) >= Self.maxBorderGuards else { return 0 }
        return max(0, (borderGuardEnds[countryID] ?? .distantPast).timeIntervalSince(now))
    }

    func isCountryProtectedByGuards(_ countryID: String) -> Bool {
        borderGuardProtectionRemaining(countryID) > 0
    }

    /// Насколько стражи замедляют рост соперника (0.30 за стража; при трёх — блокировка захвата).
    func borderGuardSlowdown(_ countryID: String) -> Double {
        let count = min(2, borderGuardCount(countryID))
        return max(0.1, 1.0 - Self.borderGuardSlowdownPerGuard * Double(count))
    }

    private func refreshBorderGuards(now: Date = Date()) {
        guard !borderGuardEnds.isEmpty else { return }
        let expired = borderGuardEnds.filter { $0.value <= now }.map { $0.key }
        guard !expired.isEmpty else { return }
        for id in expired {
            borderGuardEnds.removeValue(forKey: id)
            if borderGuardCount(id) >= Self.maxBorderGuards { borderGuards[id] = 0 }
            if let def = CountryDef.def(id) {
                addChronicle("Срок службы стражей границ страны \(def.name) истёк", icon: "shield.fill")
            }
        }
        needsSave = true
    }

    /// Защищённая стражами текущая цель соперника и остаток защиты.
    func protectedTargetInfo() -> (country: CountryDef, remaining: TimeInterval)? {
        guard let target = rivalTargetCountry(), let def = CountryDef.def(target),
              isCountryProtectedByGuards(target) else { return nil }
        return (def, borderGuardProtectionRemaining(target))
    }

    // MARK: Облавы: защита храма

    var templeShieldTrophyCost: Int { Self.templeShieldTrophyCost }

    func templeShieldInfluenceCost() -> Double {
        ceil(max(25, incomePerSecond * 45))
    }

    func templeRaidRemaining(now: Date = Date()) -> TimeInterval {
        max(0, nextTempleRaidAt.timeIntervalSince(now))
    }

    func templeRaidPenaltyRemaining(now: Date = Date()) -> TimeInterval {
        max(0, (templeRaidPenaltyEnds ?? .distantPast).timeIntervalSince(now))
    }

    var templeRaidPenaltyActive: Bool {
        (templeRaidPenaltyEnds ?? .distantPast) > Date()
    }

    var templeRaidIncomeFactor: Double {
        templeRaidPenaltyActive ? Self.templeRaidPenaltyFactor : 1.0
    }

    var canPlaceTempleShield: Bool {
        templeShields < Self.maxTempleShields
    }

    func canPlaceTempleShieldWithTrophies() -> Bool {
        canPlaceTempleShield && raidTrophies >= templeShieldTrophyCost
    }

    func canPlaceTempleShieldWithInfluence() -> Bool {
        canPlaceTempleShield && influence >= templeShieldInfluenceCost()
    }

    @discardableResult
    func placeTempleShield(withTrophies: Bool) -> Bool {
        guard canPlaceTempleShield else { return false }
        if withTrophies {
            guard raidTrophies >= templeShieldTrophyCost else { return false }
            raidTrophies -= templeShieldTrophyCost
        } else {
            let cost = templeShieldInfluenceCost()
            guard influence >= cost else { return false }
            influence -= cost
        }
        templeShields += 1
        needsSave = true
        addChronicle("Оберег храма выставлен (\(templeShields) из \(Self.maxTempleShields)): облава будет отбита без потерь", icon: "shield.fill")
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func refreshTempleRaids(now: Date = Date()) {
        var changed = false
        if let penaltyEnds = templeRaidPenaltyEnds, penaltyEnds <= now {
            templeRaidPenaltyEnds = nil
            addChronicle("Облава на храм закончилась: доход учеников и СМИ восстановлен", icon: "lock.shield.fill")
            changed = true
        }
        if now >= nextTempleRaidAt {
            resolveTempleRaid(now: now)
            nextTempleRaidAt = now.addingTimeInterval(Double.random(in: Self.templeRaidMinInterval...Self.templeRaidMaxInterval))
            changed = true
        }
        if changed { needsSave = true }
    }

    private func resolveTempleRaid(now: Date) {
        if templeShields > 0 {
            templeShields -= 1
            addChronicle("Облава на храм отбита оберегом: потерь нет (оберегов осталось: \(templeShields))", icon: "shield.fill")
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
            return
        }
        let defenseChance = min(0.9, min(0.6, peopleTempleDefenseBonus) + upgradeTempleDefenseBonus)
        if defenseChance > 0, Double.random(in: 0..<1) < defenseChance {
            addChronicle("Облава на храм отбита верными и стражами: люди секты не пустили врагов (защита \(Int((defenseChance * 100).rounded()))%)", icon: "lock.shield.fill")
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
            return
        }
        templeRaidPenaltyEnds = now.addingTimeInterval(Self.templeRaidPenaltyDuration)
        addChronicle("Облава на храм: доход учеников и СМИ снижен вдвое на \(Fmt.duration(Self.templeRaidPenaltyDuration))", icon: "lock.shield.fill")
        if !sectPeople.isEmpty,
           Double.random(in: 0..<1) < min(0.95, Self.templeRaidLeaveChance * moodLeaveChanceMultiplier),
           let leaver = sectPeople.randomElement() {
            sectPeople.removeAll { $0.id == leaver.id }
            addChronicle("После облавы секту покинул \(leaver.name)", icon: "person.fill.xmark")
        }
        if hapticsOn { Haptics.warning() }
    }

    // MARK: Древо благословений бездны

    func isBlessingPurchased(_ id: String) -> Bool {
        abyssBlessings.contains(id)
    }

    func isBlessingUnlocked(_ def: AbyssBlessingDef) -> Bool {
        guard let req = def.requires else { return true }
        return abyssBlessings.contains(req)
    }

    func canBuyBlessing(_ def: AbyssBlessingDef) -> Bool {
        isBlessingUnlocked(def)
            && !isBlessingPurchased(def.id)
            && abyssEssence >= def.essenceCost
    }

    @discardableResult
    func buyBlessing(_ id: String) -> Bool {
        guard let def = AbyssBlessingDef.def(id), canBuyBlessing(def) else { return false }
        abyssEssence -= def.essenceCost
        abyssBlessings.insert(id)
        needsSave = true
        addChronicle("Благословение бездны: \(def.name) — \(def.effectText)", icon: def.symbol)
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return true
    }

    private func abyssBonus(_ branch: AbyssBranch) -> Double {
        AbyssBlessingDef.defs(in: branch).reduce(0.0) { sum, def in
            abyssBlessings.contains(def.id) ? sum + def.effectValue : sum
        }
    }

    var abyssRaidMultiplier: Double { 1 + abyssBonus(.rage) }
    var abyssIncomeMultiplier: Double { 1 + abyssBonus(.greed) }
    var abyssSphereEfficiencyAdd: Double { abyssBonus(.mystery) }

    // MARK: Паломничество к соборам

    func builtCathedralCountries() -> [String] {
        CathedralDef.all.map(\.countryID).filter { isCathedralBuilt($0) }
    }

    /// Паломничество доступно после двух построенных соборов.
    var pilgrimageUnlocked: Bool {
        builtCathedralCountries().count >= 2
    }

    /// Маршруты между соседними возведёнными соборами.
    func pilgrimageRoutes() -> [PilgrimRoute] {
        let built = builtCathedralCountries()
        guard built.count >= 2 else { return [] }
        var routes: [PilgrimRoute] = []
        for index in 0..<(built.count - 1) {
            routes.append(makePilgrimRoute(from: built[index], to: built[index + 1]))
        }
        return routes
    }

    private func makePilgrimRoute(from a: String, to b: String) -> PilgrimRoute {
        let tierA = CathedralDef.all.firstIndex(where: { $0.countryID == a }) ?? 0
        let tierB = CathedralDef.all.firstIndex(where: { $0.countryID == b }) ?? 0
        let tier = max(tierA, tierB)
        let duration = min(600, 180 + Double(tier) * 30)
        let tierCountryID = CathedralDef.all[min(tier, CathedralDef.all.count - 1)].countryID
        let tierCost = CountryDef.def(tierCountryID)?.stageInfluence ?? 0
        let fixedReward = ceil(ProgressionBalance.referenceIncome(forTotalInfluence: tierCost) * 30)
        let incomeSeconds = min(SideReward.maxIncomeSeconds, duration / 24.0)
        let reward = SideReward.influence(fixed: fixedReward, incomeSeconds: incomeSeconds, income: incomePerSecond)
        let cost = max(15, ceil(ProgressionBalance.referenceIncome(forTotalInfluence: tierCost) * duration / 40.0))
        let usdtReward = max(10, ceil(ProgressionBalance.referenceIncome(forTotalInfluence: tierCost) * duration * 2.5))
        return PilgrimRoute(id: "\(a)|\(b)",
                            fromCountryID: a,
                            toCountryID: b,
                            duration: duration,
                            cost: cost,
                            influenceReward: reward,
                            usdtReward: usdtReward)
    }

    var activePilgrimageCount: Int { pilgrimages.count }

    func pilgrimageRemaining(_ routeID: String, now: Date = Date()) -> TimeInterval {
        guard let progress = pilgrimages[routeID] else { return 0 }
        return max(0, progress.endsAt.timeIntervalSince(now))
    }

    func canStartPilgrimage(_ route: PilgrimRoute) -> Bool {
        pilgrimages[route.id] == nil
            && pilgrimages.count < Self.maxActivePilgrimages
            && influence >= route.cost
    }

    @discardableResult
    func startPilgrimage(_ route: PilgrimRoute) -> Bool {
        guard canStartPilgrimage(route) else { return false }
        influence -= route.cost
        let now = Date()
        pilgrimages[route.id] = PilgrimageProgress(startedAt: now,
                                                   endsAt: now.addingTimeInterval(route.duration),
                                                   rewardInfluence: route.influenceReward,
                                                   usdtReward: route.usdtReward)
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func refreshPilgrimages(now: Date = Date()) {
        guard !pilgrimages.isEmpty else { return }
        let finished = pilgrimages.filter { $0.value.endsAt <= now }
        guard !finished.isEmpty else { return }
        for (id, progress) in finished {
            pilgrimages.removeValue(forKey: id)
            influence += progress.rewardInfluence
            totalInfluence += progress.rewardInfluence
            runInfluence += progress.rewardInfluence
            weeklyInfluence += progress.rewardInfluence
            weeklyIncomeBySource["events", default: 0] += progress.rewardInfluence
            usdt += progress.usdtReward
            let parts = id.split(separator: "|")
            let fromName = CathedralDef.def(String(parts.first ?? ""))?.name ?? "собор"
            let toName = CathedralDef.def(String(parts.last ?? ""))?.name ?? "собор"
            addChronicle("Паломники прошли путь «\(fromName)» → «\(toName)»: +\(Fmt.n(progress.rewardInfluence)) влияния, +\(Fmt.rate(progress.usdtReward)) USDT", icon: "figure.walk")
        }
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        needsSave = true
    }

    // MARK: Осада Ватикана

    var vaticanUnlocked: Bool {
        cathedralBuiltCount >= VaticanSiegeInfo.unlockCathedrals
    }

    var vaticanCompleted: Bool {
        vaticanPhase >= VaticanPhaseDef.all.count
    }

    var vaticanCooldownRemaining: TimeInterval {
        max(0, (vaticanCooldownEnds ?? .distantPast).timeIntervalSinceNow)
    }

    private var vaticanCycleMultiplier: Double {
        pow(VaticanSiegeInfo.cycleFactor, Double(vaticanCompletions))
    }

    var currentVaticanPhase: VaticanPhaseDef? {
        guard vaticanPhase >= 0, vaticanPhase < VaticanPhaseDef.all.count else { return nil }
        return VaticanPhaseDef.all[vaticanPhase]
    }

    func vaticanRequiredPower(_ def: VaticanPhaseDef) -> Double {
        def.basePower * vaticanCycleMultiplier
    }

    func vaticanInfluenceCost(_ def: VaticanPhaseDef) -> Double {
        def.baseCost * vaticanCycleMultiplier
    }

    func vaticanReward(_ def: VaticanPhaseDef) -> Double {
        def.baseReward * vaticanCycleMultiplier
    }

    func canStormVatican() -> Bool {
        guard vaticanUnlocked, let def = currentVaticanPhase else { return false }
        return raidPower >= vaticanRequiredPower(def) && influence >= vaticanInfluenceCost(def)
    }

    /// Штурм текущей фазы: списывает влияние, ломает фазу и выдаёт награду с эссенцией.
    @discardableResult
    func stormVatican() -> VaticanStormResult? {
        guard vaticanUnlocked, let def = currentVaticanPhase else { return nil }
        let needPower = vaticanRequiredPower(def)
        let cost = vaticanInfluenceCost(def)
        guard raidPower >= needPower, influence >= cost else { return nil }
        influence -= cost
        let reward = vaticanReward(def)
        influence += reward
        totalInfluence += reward
        runInfluence += reward
        weeklyInfluence += reward
        weeklyIncomeBySource["raids", default: 0] += reward
        abyssEssence += def.essenceReward
        vaticanPhase += 1
        var completed = false
        if vaticanPhase >= VaticanPhaseDef.all.count {
            completed = true
            vaticanCompletions += 1
            vaticanCooldownEnds = Date().addingTimeInterval(VaticanSiegeInfo.cooldown)
            addChronicle("Осада Ватикана завершена: Престол пал! +\(Fmt.n(reward)) влияния, эссенция бездны +\(def.essenceReward)", icon: "crown.fill")
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
        } else {
            addChronicle("Осада Ватикана: фаза «\(def.name)» сломлена. +\(Fmt.n(reward)) влияния, эссенция бездны +\(def.essenceReward)", icon: def.symbol)
            if hapticsOn { Haptics.purchase() }
        }
        needsSave = true
        return VaticanStormResult(phaseName: def.name,
                                  influenceReward: reward,
                                  essenceReward: def.essenceReward,
                                  completed: completed)
    }

    private func refreshVaticanSiege(now: Date = Date()) {
        guard vaticanCompleted else { return }
        guard let end = vaticanCooldownEnds else {
            vaticanPhase = 0
            needsSave = true
            return
        }
        if end <= now {
            vaticanPhase = 0
            vaticanCooldownEnds = nil
            addChronicle("Осада Ватикана снова доступна: защитники отстроили стены", icon: "shield.fill")
            needsSave = true
        }
    }

    // MARK: Тёмная казна: обмен ресурсов

    private var treasuryDay: Int {
        FestivalCalendar.dayNumber(since: startedAt)
    }

    func treasuryInfluencePerTrophy() -> Double {
        DarkTreasury.influencePerTrophy(day: treasuryDay)
    }

    func treasuryTrophiesPerEssence() -> Int {
        DarkTreasury.trophiesPerEssence(day: treasuryDay)
    }

    func treasuryInfluencePerEssence() -> Double {
        DarkTreasury.influencePerEssence(day: treasuryDay)
    }

    func canExchangeInfluenceForTrophy() -> Bool {
        influence >= treasuryInfluencePerTrophy()
    }

    @discardableResult
    func exchangeInfluenceForTrophy() -> Bool {
        let cost = treasuryInfluencePerTrophy()
        guard influence >= cost else { return false }
        influence -= cost
        raidTrophies += 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    func canExchangeTrophiesForEssence() -> Bool {
        raidTrophies >= treasuryTrophiesPerEssence()
    }

    @discardableResult
    func exchangeTrophiesForEssence() -> Bool {
        let cost = treasuryTrophiesPerEssence()
        guard raidTrophies >= cost else { return false }
        raidTrophies -= cost
        abyssEssence += 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    func canExchangeEssenceForInfluence() -> Bool {
        abyssEssence >= 1
    }

    @discardableResult
    func exchangeEssenceForInfluence() -> Bool {
        guard abyssEssence >= 1 else { return false }
        abyssEssence -= 1
        let gain = treasuryInfluencePerEssence()
        influence += gain
        totalInfluence += gain
        runInfluence += gain
        weeklyInfluence += gain
        weeklyIncomeBySource["events", default: 0] += gain
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Дела инквизиции: ересь внутри

    static let maxHeresyCases = 3
    static let heresySuccessChance = 0.75
    static let heresyPenaltyDuration: TimeInterval = 15 * 60
    static let heresyPenaltyFactor = 0.5
    static let maxInvestigators = 3
    static let investigatorInterval: TimeInterval = 120
    static let investigatorSuccessChance = 0.6

    /// Множитель дохода страны: ниже 1, пока в ней не дожата ересь.
    func heresyIncomeFactor(_ countryID: String, now: Date = Date()) -> Double {
        guard let penalty = heresyPenalties[countryID], penalty.endsAt > now else { return 1 }
        return penalty.incomeFactor
    }

    func heresyRemaining(_ heresy: HeresyCase, now: Date = Date()) -> TimeInterval {
        max(0, heresy.expiresAt.timeIntervalSince(now))
    }

    func heresyProgress(_ heresy: HeresyCase, now: Date = Date()) -> Double {
        let total = max(1, heresy.expiresAt.timeIntervalSince(heresy.startedAt))
        return max(0, min(1, 1 - heresyRemaining(heresy, now: now) / total))
    }

    func penaltyRemaining(_ penalty: HeresyPenalty, now: Date = Date()) -> TimeInterval {
        max(0, penalty.endsAt.timeIntervalSince(now))
    }

    func canSendInquisitors(_ heresy: HeresyCase) -> Bool {
        heresyCases.contains(where: { $0.id == heresy.id }) && influence >= heresy.cost
    }

    @discardableResult
    func sendInquisitors(to caseID: UUID) -> HeresyResult? {
        guard let index = heresyCases.firstIndex(where: { $0.id == caseID }) else { return nil }
        let heresy = heresyCases[index]
        guard influence >= heresy.cost, let country = CountryDef.def(heresy.countryID) else { return nil }
        let template = HeresyTrialTemplate.def(heresy.templateID)
        let title = template?.title ?? "Ересь"
        let symbol = template?.symbol ?? "exclamationmark.triangle.fill"
        influence -= heresy.cost
        heresyCases.remove(at: index)
        let success = Double.random(in: 0..<1) < heresySuccessChanceValue
        var rewardKind: HeresyRewardKind?
        var rewardText = ""
        if success {
            let reward = grantHeresyReward(heresy)
            rewardKind = reward.kind
            rewardText = reward.text
            addChronicle("Дело инквизиции закрыто: «\(title)» в \(country.name). Награда: \(rewardText)", icon: symbol)
            rollShrineDrop(chance: ReliquaryRule.inquisitionDropChance, source: "дело инквизиции")
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
        } else {
            addChronicle("Инквизиторы не нашли еретиков в \(country.name): «\(title)» ускользнула", icon: "exclamationmark.triangle.fill")
            if hapticsOn { Haptics.warning() }
        }
        needsSave = true
        let text = success
            ? "Инквизиторы выжгли ересь. Награда: \(rewardText)"
            : "Еретики ускользнули. Влияние потрачено впустую."
        return HeresyResult(success: success, title: title, countryName: country.name, text: text, rewardKind: rewardKind)
    }

    private func applyHeresyPenalty(for countryID: String, now: Date = Date()) {
        heresyPenalties[countryID] = HeresyPenalty(countryID: countryID,
                                                   endsAt: now.addingTimeInterval(Self.heresyPenaltyDuration),
                                                   incomeFactor: Self.heresyPenaltyFactor)
        if let def = CountryDef.def(countryID) {
            addChronicle("Ересь в стране \(def.name) осталась без ответа: доход страны снижен вдвое на \(Fmt.duration(Self.heresyPenaltyDuration))", icon: "exclamationmark.triangle.fill")
        }
    }

    // MARK: Дознаватели инквизиции

    func investigatorCost() -> Double {
        // Статичная цена: растёт только от числа уже нанятых дознавателей.
        ceil(120 * pow(2.0, Double(heresyInvestigators)))
    }

    func investigatorRaidRemaining(now: Date = Date()) -> TimeInterval {
        guard let next = nextInvestigatorRaidAt else { return Self.investigatorInterval }
        return max(0, next.timeIntervalSince(now))
    }

    func canHireInvestigator() -> Bool {
        heresyInvestigators < Self.maxInvestigators && influence >= investigatorCost()
    }

    @discardableResult
    func hireInvestigator() -> Bool {
        guard canHireInvestigator() else { return false }
        influence -= investigatorCost()
        heresyInvestigators += 1
        if nextInvestigatorRaidAt == nil {
            nextInvestigatorRaidAt = Date().addingTimeInterval(Self.investigatorInterval)
        }
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        addChronicle("Нанят дознаватель инквизиции (\(heresyInvestigators) из \(Self.maxInvestigators))", icon: "binoculars.fill")
        return true
    }

    /// Одна облава: каждый дознаватель пытается закрыть своё самое срочное дело.
    private func performInvestigatorRaid() {
        let targets = heresyCases.sorted { $0.expiresAt < $1.expiresAt }.prefix(heresyInvestigators)
        for heresy in targets {
            guard heresyCases.contains(where: { $0.id == heresy.id }),
                  let country = CountryDef.def(heresy.countryID) else { continue }
            let template = HeresyTrialTemplate.def(heresy.templateID)
            let title = template?.title ?? "Ересь"
            let symbol = template?.symbol ?? "exclamationmark.triangle.fill"
            let success = Double.random(in: 0..<1) < investigatorSuccessChanceValue
            if success {
                heresyCases.removeAll { $0.id == heresy.id }
                let reward = grantHeresyReward(heresy)
                addChronicle("Дознаватели закрыли дело: «\(title)» в \(country.name). Награда: \(reward.text)", icon: symbol)
                rollShrineDrop(chance: ReliquaryRule.inquisitionDropChance, source: "дело инквизиции")
                if effectsOn { SoundManager.shared.playBell() }
                if hapticsOn { Haptics.success() }
            } else {
                addChronicle("Дознаватели вернулись ни с чем: «\(title)» в \(country.name) остаётся в работе", icon: "binoculars.fill")
            }
        }
        needsSave = true
    }

    private func grantHeresyReward(_ heresy: HeresyCase) -> (kind: HeresyRewardKind, text: String) {
        let roll = Double.random(in: 0..<1)
        if roll < 0.55 {
            let baseIncome = CountryDef.def(heresy.countryID).map { countryBaseIncome($0) } ?? 0
            let fixed = max(20, min(heresy.cost * 2, ceil(baseIncome * 600)))
            let gain = SideReward.influence(fixed: fixed, incomeSeconds: 8, income: incomePerSecond)
            influence += gain
            totalInfluence += gain
            runInfluence += gain
            weeklyInfluence += gain
            weeklyIncomeBySource["events", default: 0] += gain
            return (.influence, "+\(Fmt.n(gain)) влияния")
        } else if roll < 0.80 {
            let bonus = max(8, ceil(incomePerSecond * 45))
            usdt += bonus
            return (.usdt, "+\(Fmt.rate(bonus)) USDT")
        } else {
            let gain = max(4, ceil(followers * 0.06), followersPerSecond * 90)
            followers += gain
            totalFollowersGained += gain
            peakFollowers = max(peakFollowers, followers)
            return (.followers, "+\(Fmt.n(gain)) учеников")
        }
    }

    private func spawnHeresyCase(now: Date = Date()) {
        let countries = ownedCountries.compactMap { CountryDef.def($0) }
        let busy = Set(heresyCases.map(\.countryID))
        let free = countries.filter { !busy.contains($0.id) }
        guard let country = free.randomElement(),
              let template = HeresyTrialTemplate.all.randomElement() else { return }
        let duration = Double.random(in: 600...1200)
        let cost = ceil(max(countryPriceBase(country) * 133, 10))
        let heresy = HeresyCase(id: UUID(),
                                countryID: country.id,
                                templateID: template.id,
                                startedAt: now,
                                expiresAt: now.addingTimeInterval(duration),
                                cost: cost)
        heresyCases.append(heresy)
        addChronicle("Ересь в стране \(country.name): «\(template.title)». Дело ждёт инквизиторов", icon: template.symbol)
    }

    private func refreshHeresies(now: Date = Date()) {
        var changed = false
        let droppedCases = heresyCases.filter { !ownedCountries.contains($0.countryID) }
        if !droppedCases.isEmpty {
            heresyCases.removeAll { !ownedCountries.contains($0.countryID) }
            changed = true
        }
        let droppedPenalties = heresyPenalties.filter { !ownedCountries.contains($0.key) }
        if !droppedPenalties.isEmpty {
            for key in droppedPenalties.keys { heresyPenalties.removeValue(forKey: key) }
            changed = true
        }
        let expiredPenalties = heresyPenalties.filter { $0.value.endsAt <= now }
        if !expiredPenalties.isEmpty {
            for key in expiredPenalties.keys { heresyPenalties.removeValue(forKey: key) }
            changed = true
        }
        let expired = heresyCases.filter { $0.expiresAt <= now }
        if !expired.isEmpty {
            for heresy in expired {
                heresyCases.removeAll { $0.id == heresy.id }
                applyHeresyPenalty(for: heresy.countryID, now: now)
            }
            changed = true
        }
        if heresyInvestigators > 0 {
            if let next = nextInvestigatorRaidAt {
                if now >= next {
                    if !heresyCases.isEmpty {
                        performInvestigatorRaid()
                    }
                    nextInvestigatorRaidAt = now.addingTimeInterval(Self.investigatorInterval)
                    changed = true
                }
            } else {
                nextInvestigatorRaidAt = now.addingTimeInterval(Self.investigatorInterval)
                changed = true
            }
        }
        if ownedCountries.isEmpty {
            if !heresyCases.isEmpty || !heresyPenalties.isEmpty {
                heresyCases = []
                heresyPenalties = [:]
                changed = true
            }
            nextHeresyAt = now.addingTimeInterval(60)
        } else if heresyCases.count < Self.maxHeresyCases, now >= nextHeresyAt {
            spawnHeresyCase(now: now)
            nextHeresyAt = now.addingTimeInterval(Double.random(in: 240...480))
            changed = true
        }
        if changed { needsSave = true }
    }

    // MARK: Фамильяры бездны

    func familiarLevel(_ id: FamiliarID) -> Int {
        min(FamiliarDef.def(id)?.maxLevel ?? 0, max(0, familiarLevels[id] ?? 0))
    }

    var familiarTotalLevels: Int {
        FamiliarID.allCases.reduce(0) { $0 + familiarLevel($1) }
    }

    func familiarCost(_ def: FamiliarDef) -> Int {
        def.cost(forNextLevel: familiarLevel(def.id))
    }

    func canUpgradeFamiliar(_ def: FamiliarDef) -> Bool {
        let level = familiarLevel(def.id)
        guard level < def.maxLevel else { return false }
        let cost = familiarCost(def)
        switch def.payKind {
        case .essence:
            return abyssEssence >= cost
        case .trophies:
            return raidTrophies >= cost
        }
    }

    @discardableResult
    func upgradeFamiliar(_ id: FamiliarID) -> Bool {
        guard let def = FamiliarDef.def(id), canUpgradeFamiliar(def) else { return false }
        let cost = familiarCost(def)
        switch def.payKind {
        case .essence:
            abyssEssence -= cost
        case .trophies:
            raidTrophies -= cost
        }
        let newLevel = familiarLevel(id) + 1
        familiarLevels[id] = newLevel
        needsSave = true
        addChronicle(newLevel == 1
                     ? "Приручён фамильяр: \(def.name)"
                     : "Фамильяр \(def.name) укреплён до уровня \(newLevel)",
                     icon: "pawprint.fill")
        if hapticsOn { Haptics.purchase() }
        return true
    }

    var familiarTapMultiplier: Double { 1 + 0.10 * Double(familiarLevel(.imp)) }
    var familiarEventMultiplier: Double { 1 + 0.05 * Double(familiarLevel(.raven)) }
    var familiarRaidMultiplier: Double { 1 + 0.10 * Double(familiarLevel(.hound)) }
    var familiarEssenceMultiplier: Double { 1 + 0.15 * Double(familiarLevel(.serpent)) }
    var familiarCountryMultiplier: Double { 1 + 0.08 * Double(familiarLevel(.cat)) }
    var familiarInquisitionBonus: Double { 0.05 * Double(familiarLevel(.owl)) }

    var heresySuccessChanceValue: Double {
        min(0.98, Self.heresySuccessChance + familiarInquisitionBonus + reliquaryInquisitionBonus + peopleInquisitionBonus + inquisitorPositionBonus)
    }

    var investigatorSuccessChanceValue: Double {
        min(0.98, Self.investigatorSuccessChance + familiarInquisitionBonus + reliquaryInquisitionBonus + peopleInquisitionBonus + inquisitorPositionBonus)
    }

    private func scaledDefeatEssence(_ base: Int) -> Int {
        max(base, Int((Double(base) * familiarEssenceMultiplier).rounded(.up)))
    }

    // MARK: Чёрный рынок реликвий

    var blackMarketIncomeActive: Bool {
        (blackMarketIncomeEnds ?? .distantPast) > Date()
    }

    var blackMarketRaidActive: Bool {
        (blackMarketRaidEnds ?? .distantPast) > Date()
    }

    var blackMarketIncomeRemaining: TimeInterval {
        max(0, (blackMarketIncomeEnds ?? .distantPast).timeIntervalSinceNow)
    }

    var blackMarketRaidRemaining: TimeInterval {
        max(0, (blackMarketRaidEnds ?? .distantPast).timeIntervalSinceNow)
    }

    var blackMarketIncomeMultiplier: Double {
        blackMarketIncomeActive ? 2.0 : 1.0
    }

    var blackMarketRaidMultiplier: Double {
        blackMarketIncomeActive ? 2.0 : 1.0
    }

    func blackMarketSecondsUntilRefresh(now: Date = Date()) -> TimeInterval {
        FestivalCalendar.secondsUntilNextDay(now: now)
    }

    func blackMarketPurchasedCount() -> Int {
        blackMarketPurchased.count
    }

    func blackMarketLotBought(_ def: BlackMarketLotDef) -> Bool {
        blackMarketPurchased.contains(def.id.rawValue)
    }

    func canBuyBlackMarketLot(_ def: BlackMarketLotDef) -> Bool {
        guard !blackMarketLotBought(def) else { return false }
        switch def.priceKind {
        case .influence:
            return influence >= Double(def.price)
        case .usdt:
            return usdt >= Double(def.price)
        }
    }

    func blackMarketInfluenceReward() -> Double {
        let fixed = ceil(40 * (1 + Double(sectRankIndex)))
        return SideReward.influence(fixed: fixed, incomeSeconds: 45, income: incomePerSecond)
    }

    @discardableResult
    func buyBlackMarketLot(_ id: BlackMarketLotID) -> Bool {
        refreshBlackMarketDay()
        guard let def = BlackMarketLotDef.def(id), canBuyBlackMarketLot(def) else { return false }
        switch def.priceKind {
        case .influence:
            influence -= Double(def.price)
        case .usdt:
            usdt -= Double(def.price)
        }
        var rewardNote = ""
        noteBeyondActivity(0.4)
        bumpAchievementCounter("marketBuys")
        switch id {
        case .bloodCandle:
            let gain = blackMarketInfluenceReward()
            influence += gain
            totalInfluence += gain
            runInfluence += gain
            weeklyInfluence += gain
            weeklyIncomeBySource["events", default: 0] += gain
            rewardNote = " — +\(Fmt.n(gain)) влияния"
        case .terrorSeal:
            blackMarketIncomeEnds = Date().addingTimeInterval(15 * 60)
            rewardNote = " — доход ×2 на 15 минут"
        case .trophyCrate:
            let gain = max(3, ceil(followers * 0.10), followersPerSecond * 120)
            followers += gain
            totalFollowersGained += gain
            peakFollowers = max(peakFollowers, followers)
            _ = rollShrineDrop(chance: 0.35, source: "чёрный рынок")
            rewardNote = " — +\(Fmt.n(gain)) учеников"
        case .darkExchange:
            let gain = max(25, ceil(incomePerSecond * 90))
            usdt += gain
            rewardNote = " — +\(Fmt.rate(gain)) USDT"
        }
        blackMarketPurchased.append(id.rawValue)
        needsSave = true
        addChronicle("Чёрный рынок: куплено «\(def.name)»\(rewardNote)", icon: def.symbol)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func refreshBlackMarketDay(now: Date = Date()) {
        let day = FestivalCalendar.dayNumber(since: startedAt, now: now)
        if blackMarketDay != day {
            blackMarketDay = day
            blackMarketPurchased = []
            needsSave = true
        }
    }

    // MARK: Знамения бездны

    var omenAvailable: Bool { omenChosen == nil }

    var omenIncomeActive: Bool {
        (omenIncomeEnds ?? .distantPast) > Date()
    }

    var omenTapActive: Bool {
        (omenTapEnds ?? .distantPast) > Date()
    }

    var omenIncomeRemaining: TimeInterval {
        max(0, (omenIncomeEnds ?? .distantPast).timeIntervalSinceNow)
    }

    var omenTapRemaining: TimeInterval {
        max(0, (omenTapEnds ?? .distantPast).timeIntervalSinceNow)
    }

    var omenIncomeMultiplier: Double { omenIncomeActive ? 2.0 : 1.0 }
    var omenTapMultiplier: Double { omenTapActive ? 2.0 : 1.0 }

    func secondsUntilNextOmen(now: Date = Date()) -> TimeInterval {
        FestivalCalendar.secondsUntilNextDay(now: now)
    }

    @discardableResult
    func chooseOmen(_ id: OmenID) -> Bool {
        refreshOmens()
        guard omenChosen == nil, omenOffer.contains(id), let def = OmenDef.def(id) else { return false }
        omenChosen = id
        switch id {
        case .bloodDawn, .mapShadow:
            let gain = omenInfluenceReward(id)
            influence += gain
            totalInfluence += gain
            runInfluence += gain
            weeklyInfluence += gain
            weeklyIncomeBySource["events", default: 0] += gain
        case .abyssWhisper:
            let bonus = max(25, ceil(incomePerSecond * 60))
            usdt += bonus
        case .abyssHunger:
            let gain = max(4, ceil(followers * 0.10), followersPerSecond * 120)
            followers += gain
            totalFollowersGained += gain
            peakFollowers = max(peakFollowers, followers)
        }
        needsSave = true
        addChronicle("Знамение бездны: «\(def.name)» — \(omenRewardPreviewText(id))", icon: def.symbol)
        rollShrineDrop(chance: ReliquaryRule.omenDropChance, source: "знамение бездны")
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return true
    }

    /// Фиксированная часть награды знамения по рангу секты (уровень системы).
    var omenFixedInfluence: Double {
        ceil(20 * (1 + Double(sectRankIndex)))
    }

    /// Награда знамения: фиксированная часть по рангу плюс ограниченный процент дохода.
    func omenInfluenceReward(_ id: OmenID) -> Double {
        switch id {
        case .bloodDawn:
            return SideReward.influence(fixed: omenFixedInfluence * 1.5, incomeSeconds: 45, income: incomePerSecond)
        case .mapShadow:
            return SideReward.influence(fixed: omenFixedInfluence, incomeSeconds: 30, income: incomePerSecond)
        default:
            return 0
        }
    }

    func omenRewardPreviewText(_ id: OmenID) -> String {
        switch id {
        case .bloodDawn, .mapShadow:
            return "+\(Fmt.n(omenInfluenceReward(id))) влияния"
        case .abyssWhisper:
            return "+\(Fmt.rate(max(25, ceil(incomePerSecond * 60)))) USDT"
        case .abyssHunger:
            return "+\(Fmt.n(max(4, ceil(followers * 0.10), followersPerSecond * 120))) учеников"
        }
    }

    private func refreshOmens(now: Date = Date()) {
        let day = FestivalCalendar.dayNumber(since: startedAt, now: now)
        if omenDay != day || omenOffer.count != 3 {
            omenDay = day
            let rolled = Array(OmenDef.all.map(\.id).shuffled().prefix(3))
            omenOffer = rolled.isEmpty ? Array(OmenDef.all.map(\.id).prefix(3)) : rolled
            omenChosen = nil
            needsSave = true
        }
    }

    // MARK: Жертвенник

    var sacrificeInfluenceCost: Double {
        ceil(max(SacrificeRule.minInfluenceCost,
                 incomePerSecond * SacrificeRule.influenceCostSeconds))
    }

    var sacrificeUsdtCost: Double {
        ceil(max(SacrificeRule.minUsdtCost, incomePerSecond * SacrificeRule.usdtCostSeconds))
    }

    var sacrificeFollowerCost: Double {
        ceil(max(SacrificeRule.minFollowerCost, followers * SacrificeRule.followerCostShare))
    }

    func sacrificePriceText(_ def: SacrificeOfferingDef) -> String {
        switch def.costKind {
        case .influence: return "\(Fmt.n(sacrificeInfluenceCost)) влияния"
        case .usdt: return "\(Fmt.rate(sacrificeUsdtCost)) USDT"
        case .followers: return "\(Fmt.n(sacrificeFollowerCost)) учеников"
        }
    }

    func canAffordSacrifice(_ def: SacrificeOfferingDef) -> Bool {
        switch def.costKind {
        case .influence: return influence >= sacrificeInfluenceCost
        case .usdt: return usdt >= sacrificeUsdtCost
        case .followers: return followers >= sacrificeFollowerCost
        }
    }

    func secondsUntilNextSacrifice(now: Date = Date()) -> TimeInterval {
        FestivalCalendar.secondsUntilNextDay(now: now)
    }

    func sacrificePermanentBonus(_ id: String) -> Double {
        sacrificeBonuses[id] ?? 0
    }

    func sacrificeBoostRemaining(_ id: String, now: Date = Date()) -> TimeInterval {
        max(0, (sacrificeBoosts[id] ?? .distantPast).timeIntervalSince(now))
    }

    func sacrificeBoostActive(_ id: String, now: Date = Date()) -> Bool {
        sacrificeBoostRemaining(id, now: now) > 0
    }

    var sacrificeTapMultiplier: Double {
        sacrificeBoostActive("tapPower") ? 2.0 : 1.0
    }

    var sacrificeRaidMultiplier: Double {
        sacrificeIncomeMultiplier
    }

    var sacrificeIncomeMultiplier: Double {
        (1 + sacrificePermanentBonus("incomePower"))
            * (sacrificeBoostActive("incomePower") ? 2.0 : 1.0)
    }

    var sacrificeFollowerIncomeMultiplier: Double {
        (1 + sacrificePermanentBonus("followerIncome"))
            * (sacrificeBoostActive("followerIncome") ? 2.0 : 1.0)
    }

    var sacrificeCountryIncomeMultiplier: Double {
        1 + sacrificePermanentBonus("countryIncome")
    }

    var sacrificeGiftPowerPercent: Int {
        let permanent = sacrificeBonuses.values.reduce(0.0, +)
        let temporary = SacrificeBoostDef.all.reduce(0.0) { sum, def in
            sum + (sacrificeBoostActive(def.id) ? (def.multiplier - 1) : 0)
        }
        return Int(((permanent + temporary) * 100).rounded())
    }

    @discardableResult
    func offerSacrifice(_ id: String, gift: SacrificeGiftKind, now: Date = Date()) -> Bool {
        refreshSacrifices(now: now)
        guard sacrificeOfferedToday == nil,
              let def = SacrificeOfferingDef.def(id),
              canAffordSacrifice(def) else { return false }
        switch def.costKind {
        case .influence:
            influence -= sacrificeInfluenceCost
        case .usdt:
            usdt -= sacrificeUsdtCost
        case .followers:
            let loss = min(followers, sacrificeFollowerCost)
            followers -= loss
        }
        sacrificeOfferedToday = id
        sacrificeGiftToday = gift
        switch gift {
        case .temporary:
            sacrificeBoosts[def.boost.id] = now.addingTimeInterval(SacrificeRule.boostDuration)
            addChronicle("Подношение «\(def.name)»: дар «\(def.boost.name)» — \(def.boost.desc)", icon: def.boost.symbol)
        case .permanent:
            let current = sacrificePermanentBonus(def.permanent.id)
            sacrificeBonuses[def.permanent.id] = current + SacrificeRule.permanentBonus
            addChronicle("Подношение «\(def.name)»: вечный дар «\(def.permanent.name)» — \(def.permanent.desc)", icon: def.permanent.symbol)
        }
        needsSave = true
        noteBeyondActivity(0.8)
        bumpAchievementCounter("sacrifices")
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return true
    }

    private func refreshSacrifices(now: Date = Date()) {
        let day = FestivalCalendar.dayNumber(since: startedAt, now: now)
        var changed = false
        if sacrificeDay != day {
            sacrificeDay = day
            if sacrificeOfferedToday != nil || sacrificeGiftToday != nil {
                sacrificeOfferedToday = nil
                sacrificeGiftToday = nil
            }
            changed = true
        }
        let expired = sacrificeBoosts.filter { $0.value <= now }
        if !expired.isEmpty {
            for key in expired.keys { sacrificeBoosts.removeValue(forKey: key) }
            changed = true
        }
        if changed { needsSave = true }
    }

    // MARK: Тот, кто за пределами

    var beyondIncomeMultiplier: Double {
        (beyondIncomeEnds ?? .distantPast) > Date() ? beyondIncomeFactor : 1.0
    }

    func beyondIncomeRemaining(now: Date = Date()) -> TimeInterval {
        max(0, (beyondIncomeEnds ?? .distantPast).timeIntervalSince(now))
    }

    var beyondDistortionActive: Bool {
        beyondDistortionKind != nil && (beyondDistortionEnds ?? .distantPast) > Date()
    }

    func beyondDistortionRemaining(now: Date = Date()) -> TimeInterval {
        max(0, (beyondDistortionEnds ?? .distantPast).timeIntervalSince(now))
    }

    var beyondAttentionPercent: Int {
        Int(beyondAttention.rounded())
    }

    /// Переставляет буквы в заголовке на время искажения.
    func beyondDistortedHeading(_ text: String, now: Date = Date()) -> String {
        guard beyondDistortionActive, beyondDistortionKind == .scramble else { return text }
        let chars = Array(text)
        guard chars.count >= 3 else { return text }
        let bucket = Int(now.timeIntervalSinceReferenceDate * 4)
        var seed = UInt64(bitPattern: Int64(bucket &* 2654435761)) &+ UInt64(chars.count)
        func next() -> UInt64 {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return seed
        }
        var result = chars
        let swaps = max(2, min(5, chars.count / 4))
        for _ in 0..<swaps {
            let r = next()
            let i = Int(r % UInt64(chars.count))
            let j = Int((r >> 17) % UInt64(chars.count))
            if i != j, result[i] != " ", result[j] != " " {
                result.swapAt(i, j)
            }
        }
        return String(result)
    }

    func setBeyondFrequency(_ frequency: BeyondFrequency) {
        guard beyondFrequency != frequency else { return }
        beyondFrequency = frequency
        nextBeyondCheckAt = Date().addingTimeInterval(frequency == .off ? 3600 : beyondInterventionInterval())
        needsSave = true
        save()
    }

    private func noteBeyondActivity(_ amount: Double) {
        guard amount > 0 else { return }
        beyondLastActivityAt = Date()
        let next = min(BeyondRule.maxAttention, max(0, beyondAttention + amount))
        if abs(next - beyondAttention) > 0.0001 {
            beyondAttention = next
            needsSave = true
        }
    }

    private func expireBeyond(now: Date = Date()) {
        var changed = false
        if let ends = beyondIncomeEnds, ends <= now {
            beyondIncomeEnds = nil
            beyondIncomeFactor = 1.0
            changed = true
        }
        if let ends = beyondDistortionEnds, ends <= now {
            beyondDistortionEnds = nil
            beyondDistortionKind = nil
            changed = true
        }
        if changed { needsSave = true }
    }

    private func simulateBeyond(dt: Double, now: Date = Date()) {
        expireBeyond(now: now)
        if beyondAttention > 0, now.timeIntervalSince(beyondLastActivityAt) > BeyondRule.idleBeforeDecay {
            beyondAttention = max(0, beyondAttention - BeyondRule.decayPerSecond * dt)
            if beyondAttention < 0.0001 { beyondAttention = 0 }
            needsSave = true
        }
        guard beyondFrequency != .off else {
            if nextBeyondCheckAt < now { nextBeyondCheckAt = now.addingTimeInterval(30) }
            return
        }
        guard now >= nextBeyondCheckAt else { return }
        if beyondVisit != nil || pendingEvent != nil {
            nextBeyondCheckAt = now.addingTimeInterval(15)
            return
        }
        guard beyondAttention >= BeyondRule.interventionThreshold else {
            nextBeyondCheckAt = now.addingTimeInterval(20)
            return
        }
        triggerBeyondIntervention(now: now)
    }

    private func beyondInterventionInterval() -> TimeInterval {
        switch beyondFrequency {
        case .normal: return Double.random(in: BeyondRule.normalInterval)
        case .rare: return Double.random(in: BeyondRule.rareInterval)
        case .off: return 3600
        }
    }

    private func triggerBeyondIntervention(now: Date = Date()) {
        let canVisit = beyondAttention >= BeyondRule.visitThreshold && beyondVisit == nil
        let roll = Double.random(in: 0..<1)
        var chosen = "whisper"
        if roll < 0.25 { chosen = "income" }
        else if roll < 0.50 { chosen = "whisper" }
        else if roll < 0.70 { chosen = "distortion" }
        else if roll < 0.85 { chosen = "event" }
        else { chosen = canVisit ? "visit" : "whisper" }
        switch chosen {
        case "income":
            let magnitude = Double.random(in: BeyondRule.incomeMagnitude)
            let factor = 1 + magnitude
            let duration = Double.random(in: BeyondRule.incomeDuration)
            beyondIncomeFactor = factor
            beyondIncomeEnds = now.addingTimeInterval(duration)
            let pct = Int((magnitude * 100).rounded())
            let mins = max(1, Int((duration / 60).rounded()))
            addChronicle("Тот, кто за пределами, дышит рядом: доход +\(pct)% на \(mins) мин", icon: "eye.fill")
        case "distortion":
            let kind = BeyondDistortionKind.allCases.randomElement() ?? .flicker
            beyondDistortionKind = kind
            beyondDistortionEnds = now.addingTimeInterval(Double.random(in: BeyondRule.distortionDuration))
            beyondWhisperCount += 1
            let text: String
            switch kind {
            case .flicker: text = "мир на миг задрожал и погас"
            case .eye: text = "в частицах открылся лишний глаз"
            case .scramble: text = "буквы в заголовках переставились сами"
            }
            addChronicle("Тот, кто за пределами, коснулся взглядом: \(text)", icon: "eye.fill")
        case "event":
            beyondEventArmed = true
            beyondWhisperCount += 1
            addChronicle("Тот, кто за пределами, усмехнулся: «Следующий всплеск будет немного не твоим»", icon: "eye.fill")
        case "visit":
            let visit = BeyondVisit(text: makeBeyondVisitText(), createdAt: now)
            beyondVisit = visit
        default:
            beyondWhisperCount += 1
            addChronicle(makeBeyondWhisper(), icon: "eye.fill")
        }
        beyondInterventionsCount += 1
        beyondAttention = max(0, beyondAttention - Double.random(in: 2...5))
        nextBeyondCheckAt = now.addingTimeInterval(beyondInterventionInterval())
        needsSave = true
    }

    private func makeBeyondWhisper() -> String {
        let templates: [String] = [
            "Тот, кто за пределами, шепчет: «\(totalTaps) проповедей… Я слышал каждую».",
            "Тот, кто за пределами, считает: «\(ownedCountries.count) стран под твоим знаком. Мне видно все».",
            "Тот, кто за пределами, усмехается: «\(totalRaidsDefeated) разгромленных сект. Ты не устал?».",
            "Тот, кто за пределами, помнит: «\(rebirths) перерождений. Я помню твои прежние имена».",
            "Тот, кто за пределами, стучит изнутри: «Ты провёл здесь \(Fmt.duration(playSeconds)). Я жду дольше».",
            "Тот, кто за пределами, повторяет: «Не смотри в отражение, когда молишься».",
            "Тот, кто за пределами, шепчет: «Свеча, которую ты зажёг, горит не для меня».",
            "Тот, кто за пределами, считает твои тени: «Их стало на одну больше».",
        ]
        return templates.randomElement() ?? templates[0]
    }

    private func makeBeyondVisitText() -> String {
        let hint = makeBeyondWhisper()
        return "\(hint)\n\nТот, кто за пределами, остановил время и ждёт ответа. Принять знак или отвернуться?"
    }

    @discardableResult
    func resolveBeyondVisit(accept: Bool) -> Bool {
        guard let visit = beyondVisit else { return false }
        beyondVisit = nil
        if accept {
            beyondAcceptedSigns += 1
            beyondAttention = max(0, beyondAttention - 8)
            addChronicle("Знак принят. Тот, кто за пределами, на мгновение отвёл взгляд", icon: "eye.fill")
        } else {
            beyondTurnedAway += 1
            beyondAttention = max(0, beyondAttention - 18)
            addChronicle("Ты отвернулся от знака. Тот, кто за пределами, запомнил это", icon: "eye.fill")
        }
        beyondVisitHistory.insert(BeyondVisitRecord(date: Date(), accepted: accept, text: visit.text), at: 0)
        if beyondVisitHistory.count > BeyondRule.maxVisitHistory {
            beyondVisitHistory.removeLast(beyondVisitHistory.count - BeyondRule.maxVisitHistory)
        }
        nextBeyondCheckAt = Date().addingTimeInterval(beyondInterventionInterval())
        needsSave = true
        if hapticsOn { accept ? Haptics.success() : Haptics.warning() }
        return true
    }

    // MARK: Испытания бездны

    var abyssTrialCycleMultiplier: Double {
        pow(3.0, Double(abyssTrialCycle))
    }

    func abyssTrialRequiredPower(_ def: AbyssFloorDef) -> Double {
        ceil(RaidPowerCurve.basePower(forStageInfluence: def.stageInfluence) * abyssTrialCycleMultiplier)
    }

    func abyssTrialInfluenceReward(_ def: AbyssFloorDef) -> Double {
        let fixed = ProgressionBalance.referenceIncome(forTotalInfluence: def.stageInfluence)
            * def.rewardSeconds
            * abyssTrialCycleMultiplier
        return SideReward.influence(fixed: ceil(fixed), incomeSeconds: def.incomeSeconds, income: incomePerSecond)
    }

    func canAttemptAbyssTrial(_ def: AbyssFloorDef) -> Bool {
        def.index == abyssTrialFloor
            && raidPower >= abyssTrialRequiredPower(def)
            && abyssEssence >= def.essenceCost
    }

    @discardableResult
    func attemptAbyssTrial() -> AbyssTrialResult? {
        guard let def = AbyssFloorDef.def(abyssTrialFloor) else { return nil }
        let need = abyssTrialRequiredPower(def)
        guard raidPower >= need, abyssEssence >= def.essenceCost else { return nil }
        abyssEssence -= def.essenceCost
        noteBeyondActivity(1.5)
        let reward = abyssTrialInfluenceReward(def)
        let essenceGain = def.essenceReward
        let trophies = def.trophyReward
        influence += reward
        totalInfluence += reward
        runInfluence += reward
        weeklyInfluence += reward
        weeklyIncomeBySource["raids", default: 0] += reward
        abyssEssence += essenceGain
        raidTrophies += trophies
        abyssTrialFloor += 1
        var cycleReset = false
        if abyssTrialFloor >= AbyssFloorDef.all.count {
            abyssTrialFloor = 0
            abyssTrialCycle += 1
            cycleReset = true
        }
        needsSave = true
        let cycleNote = cycleReset ? ". Цикл бездны усилился втрое!" : ""
        addChronicle("Испытание бездны пройдено: «\(def.name)» — +\(Fmt.n(reward)) влияния, эссенция +\(essenceGain), трофей +\(trophies)\(cycleNote)", icon: def.symbol)
        rollShrineDrop(chance: ReliquaryRule.abyssDropChance, source: "испытание бездны")
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return AbyssTrialResult(floorName: def.name,
                                influenceReward: reward,
                                essenceReward: essenceGain,
                                trophyReward: trophies,
                                cycleReset: cycleReset,
                                nextCycle: abyssTrialCycle)
    }

    // MARK: Силы Пакта и эпохи мира

    func pactPowerCooldownRemaining(_ def: PactPowerDef, now: Date = Date()) -> TimeInterval {
        max(0, (pactPowerCooldowns[def.id.rawValue] ?? .distantPast).timeIntervalSince(now))
    }

    var pactBlessingActive: Bool {
        (pactBlessingEnds ?? .distantPast) > Date()
    }

    var pactBlessingRemaining: TimeInterval {
        max(0, (pactBlessingEnds ?? .distantPast).timeIntervalSinceNow)
    }

    func canCastPactPower(_ def: PactPowerDef) -> Bool {
        guard pactPowerCooldownRemaining(def) <= 0 else { return false }
        switch def.id {
        case .lightning:
            return rivalInfluence > 0
        case .plague:
            return RaidTargetDef.all.contains { raidState($0.id).power > 0 }
        case .goldenRain, .blessing:
            return true
        case .purification:
            return !heresyCases.isEmpty
        }
    }

    @discardableResult
    func castPactPower(_ id: PactPowerID) -> String? {
        guard let def = PactPowerDef.def(id), canCastPactPower(def) else { return nil }
        pactPowerCooldowns[id.rawValue] = Date().addingTimeInterval(def.cooldown)
        let message: String
        switch id {
        case .lightning:
            rivalInfluence = max(0, rivalInfluence * 0.85)
            message = "Молния Пакта ударила по \(rivalName): их влияние −15%"
        case .plague:
            for target in RaidTargetDef.all {
                var st = raidState(target.id)
                guard st.power > 0 else { continue }
                st.power = max(0, st.power * 0.88)
                st.followers = max(0, st.followers * 0.88)
                st.morale = max(0, st.morale - 10)
                raidTargets[target.id] = st
            }
            message = "Чума поразила чужие секты: их сила и паства −12%, вера пала"
        case .goldenRain:
            let gain = ceil(max(incomePerSecond * 45, tapValue * 15, 10))
            influence += gain
            totalInfluence += gain
            runInfluence += gain
            weeklyInfluence += gain
            weeklyIncomeBySource["events", default: 0] += gain
            message = "Золотой дождь: в казну упало +\(Fmt.n(gain)) влияния"
        case .blessing:
            pactBlessingEnds = Date().addingTimeInterval(8 * 60)
            message = "Благословение Пакта: доход стран ×1,5 на 8 минут"
        case .purification:
            let cases = heresyCases
            heresyCases.removeAll()
            for heresy in cases {
                _ = grantHeresyReward(heresy)
            }
            message = "Огненный столп выжег ересь: закрыто дел — \(cases.count)"
        }
        addChronicle(message, icon: def.symbol)
        needsSave = true
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return message
    }

    // MARK: Эпохи мира

    static let worldEraDuration: TimeInterval = 3 * 3600

    var worldEra: WorldEraDef {
        let count = WorldEraDef.all.count
        let index = Int(playSeconds / Self.worldEraDuration) % count
        return WorldEraDef.all[max(0, min(count - 1, index))]
    }

    var worldEraSecondsRemaining: TimeInterval {
        let phase = playSeconds.truncatingRemainder(dividingBy: Self.worldEraDuration)
        return max(0, Self.worldEraDuration - phase)
    }

    var worldEraRaidMultiplier: Double { worldEra.id == .ash ? 1.3 : 1.0 }
    var worldEraCountryMultiplier: Double { worldEra.id == .gold ? 1.25 : 1.0 }
    var worldEraEventMultiplier: Double { worldEra.id == .wonders ? 1.5 : 1.0 }

    // MARK: Секта: профиль, ранг, люди и вера

    static let defaultSectName = "Тёмный Пакт"
    static let defaultLeaderName = "Безымянный жрец"
    static let defaultSectEmblem = "flame.fill"

    var sectRankIndex: Int {
        SectRankDef.index(for: totalInfluence)
    }

    var sectRank: SectRankDef {
        SectRankDef.all[min(sectRankIndex, SectRankDef.all.count - 1)]
    }

    var nextSectRank: SectRankDef? {
        let next = sectRankIndex + 1
        return next < SectRankDef.all.count ? SectRankDef.all[next] : nil
    }

    /// Бонус ранга: +5% ко всему доходу за каждый ранг.
    var sectRankMultiplier: Double {
        1 + 0.05 * Double(sectRankIndex)
    }

    var sectRankProgress: Double {
        guard let next = nextSectRank else { return 1 }
        let current = sectRank.threshold
        let span = max(1, next.threshold - current)
        return max(0, min(1, (totalInfluence - current) / span))
    }

    func sectRankRemaining() -> Double {
        guard let next = nextSectRank else { return 0 }
        return max(0, next.threshold - totalInfluence)
    }

    @discardableResult
    func updateSectProfile(sectName newName: String, leaderName newLeader: String, emblem: String) -> Bool {
        let name = String(newName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(24))
        let leader = String(newLeader.trimmingCharacters(in: .whitespacesAndNewlines).prefix(24))
        sectName = name.isEmpty ? Self.defaultSectName : name
        leaderName = leader.isEmpty ? Self.defaultLeaderName : leader
        sectEmblem = SectEmblemOptions.all.contains(emblem) ? emblem : Self.defaultSectEmblem
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Люди секты

    func personFaithFactor(_ person: SectPerson) -> Double {
        (0.5 + 0.5 * min(100, max(0, person.faith)) / 100) * alchemyFaithMultiplier
    }

    /// Дар человека в долях (0.03 = +3%) с учётом веры, черт, ступени и навыков.
    func personBonusValue(_ person: SectPerson) -> Double {
        (PersonRoleDef.def(person.roleTier)?.baseBonus ?? 0) * personFaithFactor(person)
            * personTraitMultiplier(person) * personStageMultiplier(person) * personSkillMultiplier(person)
    }

    private func personTraitMultiplier(_ person: SectPerson) -> Double {
        let traits = person.cardTraits
        guard !traits.isEmpty else { return 1 }
        return traits.map(\.bonusMultiplier).reduce(1, +) / Double(traits.count)
    }

    func personStageMultiplier(_ person: SectPerson) -> Double {
        PersonStageDef.def(person.cardStage)?.bonusMultiplier ?? 1
    }

    func personSkillMultiplier(_ person: SectPerson) -> Double {
        1 + PersonSkillDef.bonusPerLevel * Double(personTotalSkillLevels(person))
    }

    func peopleBonus(_ kind: PersonBonusKind) -> Double {
        let busy = assignedPersonIDs
        return sectPeople.reduce(0) { partial, person in
            person.kind == kind && !busy.contains(person.id) ? partial + personBonusValue(person) : partial
        }
    }

    var peopleIncomeMultiplier: Double { 1 + peopleBonus(.income) }
    var peopleTapMultiplier: Double { 1 + peopleBonus(.tap) }
    var peopleCountryMultiplier: Double { 1 + peopleBonus(.country) }
    var peopleRaidMultiplier: Double { 1 + peopleBonus(.raid) }
    var peopleEventMultiplier: Double { 1 + peopleBonus(.events) }
    var peopleInquisitionBonus: Double { peopleBonus(.inquisition) }
    var peopleMissionsBonus: Double { peopleBonus(.missions) }
    var peopleTempleDefenseBonus: Double { peopleBonus(.templeDefense) }

    var averagePeopleFaith: Double {
        guard !sectPeople.isEmpty else { return 0 }
        return sectPeople.reduce(0) { $0 + $1.faith } / Double(sectPeople.count)
    }

    /// Настроение общины (0...100): общий дух секты, который меняют события,
    /// вера людей, сомневающиеся и раскол.
    var communityMood: Double {
        guard !sectPeople.isEmpty else { return 50 }
        return max(0, min(100, sectMood))
    }

    /// Влияние настроения на доход: от ×1,0 при унынии до ×1,25 при подъёме.
    var moodIncomeMultiplier: Double {
        SectLifeInfo.moodIncomeMinFactor
            + (SectLifeInfo.moodIncomeMaxFactor - SectLifeInfo.moodIncomeMinFactor) * communityMood / 100
    }

    /// Влияние настроения на скорость обучения: от ×0,8 до ×1,2.
    var moodTrainingSpeedMultiplier: Double {
        SectLifeInfo.moodTrainingMinFactor
            + (SectLifeInfo.moodTrainingMaxFactor - SectLifeInfo.moodTrainingMinFactor) * communityMood / 100
    }

    /// Влияние настроения на шанс ухода людей: ×1,5 при унынии и ×0,5 при подъёме.
    var moodLeaveChanceMultiplier: Double {
        SectLifeInfo.moodLeaveChanceMaxFactor
            - (SectLifeInfo.moodLeaveChanceMaxFactor - SectLifeInfo.moodLeaveChanceMinFactor) * communityMood / 100
    }

    var sectEventIncomeMultiplier: Double {
        guard let boost = sectEventBoost, boost.isActive() else { return 1 }
        return max(1, boost.incomeMultiplier)
    }

    var sectEventTrainingMultiplier: Double {
        guard let boost = sectEventBoost, boost.isActive() else { return 1 }
        return max(1, boost.trainingMultiplier)
    }

    var sectLifeIncomeMultiplier: Double { moodIncomeMultiplier * sectEventIncomeMultiplier }

    var sectEventBoostRemaining: TimeInterval {
        max(0, sectEventBoost?.remaining() ?? 0)
    }

    var pendingSectEventDef: SectLifeEventDef? {
        guard let pendingSectEvent else { return nil }
        return SectLifeEventDef.def(pendingSectEvent.defID)
    }

    func secondsUntilNextSectEvent(now: Date = Date()) -> TimeInterval {
        max(0, nextSectEventAt.timeIntervalSince(now))
    }

    /// Занятые должности общины.
    var occupiedSectPositions: Int { positionAssignments.count }
    var activeSectConflicts: Int { activeConflicts.count }

    var nextPersonFollowersNeeded: Double {
        SectPeopleInfo.joinFollowersThreshold(count: sectPeople.count)
    }

    var nextPersonInfluenceNeeded: Double {
        SectPeopleInfo.joinInfluenceThreshold(count: sectPeople.count)
    }

    // MARK: Личные дела людей

    func activeAffair(for person: SectPerson) -> PersonalAffair? {
        activeAffairs.first(where: { $0.personID == person.id })
    }

    func personHasActiveAffair(_ person: SectPerson) -> Bool {
        activeAffair(for: person) != nil
    }

    var activeAffairCount: Int { activeAffairs.count }

    private func personalAffairCost() -> Double {
        ceil(max(15, incomePerSecond * 15))
    }

    private func refreshPersonalAffairs(now: Date = Date()) {
        let ids = Set(sectPeople.map(\.id))
        if activeAffairs.contains(where: { !ids.contains($0.personID) }) {
            activeAffairs.removeAll { !ids.contains($0.personID) }
            needsSave = true
        }
        guard now >= nextAffairAt else { return }
        guard !sectPeople.isEmpty else {
            nextAffairAt = now.addingTimeInterval(Double.random(in: 120...240))
            return
        }
        let busy = Set(activeAffairs.map(\.personID))
        let candidates = sectPeople.filter { !busy.contains($0.id) }
        if let person = candidates.randomElement(),
           let kind = PersonalAffairKind.allCases.randomElement() {
            let affair = PersonalAffair(id: UUID(), personID: person.id, kind: kind,
                                        createdAt: now, cost: personalAffairCost())
            activeAffairs.append(affair)
            let content = kind.content(for: person, cost: affair.cost)
            addChronicle("Личное дело: \(person.name) приходит с просьбой — «\(content.title)»", icon: "scroll.fill")
            needsSave = true
            nextAffairAt = now.addingTimeInterval(Double.random(in: 150...330))
        } else {
            nextAffairAt = now.addingTimeInterval(Double.random(in: 90...180))
        }
    }

    /// Решение по личному делу: выполнить просьбу за влияние или отказать.
    /// Возвращает текст итога для показа игроку.
    @discardableResult
    func resolvePersonalAffair(_ id: UUID, fulfill: Bool) -> String? {
        guard let index = activeAffairs.firstIndex(where: { $0.id == id }) else { return nil }
        let affair = activeAffairs[index]
        guard let personIndex = sectPeople.firstIndex(where: { $0.id == affair.personID }) else {
            activeAffairs.remove(at: index)
            needsSave = true
            return nil
        }
        if fulfill, influence < affair.cost { return nil }
        let person = sectPeople[personIndex]
        let content = affair.kind.content(for: person, cost: affair.cost)
        let consequence = affair.kind.consequence(for: person, fulfill: fulfill)
        if fulfill { influence -= affair.cost }
        activeAffairs.remove(at: index)

        let newFaith = max(0, min(100, person.faith + consequence.faithDelta))
        let newLoyalty = max(0, min(100, person.cardLoyalty + consequence.loyaltyDelta))
        if consequence.allFaithDelta != 0 {
            for i in sectPeople.indices where i != personIndex {
                sectPeople[i].faith = max(0, min(100, sectPeople[i].faith + consequence.allFaithDelta))
            }
        }
        sectPeople[personIndex].faith = newFaith
        sectPeople[personIndex].loyalty = newLoyalty

        var resultText = consequence.resultText
        if consequence.revealWeakness {
            resultText += " Тайная слабость раскрыта: \(person.cardWeakness)."
        }
        let decisionText = fulfill ? "Просьба выполнена" : "Отказано"
        let leaveRoll = Double.random(in: 0..<1) < min(0.95, consequence.leaveChance * 0.25 * moodLeaveChanceMultiplier)
            || newLoyalty <= 3 || newFaith <= 3
        if leaveRoll {
            let gone = sectPeople.remove(at: personIndex)
            activeAffairs.removeAll { $0.personID == gone.id }
            resultText += " \(gone.name) покидает секту."
            addChronicle("Личное дело «\(content.title)» (\(gone.name)): \(decisionText.lowercased()). \(resultText)", icon: "person.fill.xmark")
            if hapticsOn { Haptics.warning() }
        } else {
            var history = sectPeople[personIndex].affairHistory ?? []
            history.insert(PersonAffairRecord(id: UUID(), date: Date(), title: content.title,
                                              decision: decisionText, result: resultText), at: 0)
            if history.count > 20 { history.removeLast(history.count - 20) }
            sectPeople[personIndex].affairHistory = history
            addChronicle("Личное дело «\(content.title)» (\(person.name)): \(decisionText.lowercased()). Вера \(Int(newFaith.rounded()))%, лояльность \(Int(newLoyalty.rounded()))%.", icon: "scroll.fill")
            if fulfill {
                if effectsOn { SoundManager.shared.playBell() }
                if hapticsOn { Haptics.success() }
            } else if hapticsOn {
                Haptics.warning()
            }
        }
        needsSave = true
        return resultText
    }

    // MARK: Должности секты

    func assignedPerson(for position: SectPositionID) -> SectPerson? {
        guard let id = positionAssignments[position] else { return nil }
        return sectPeople.first(where: { $0.id == id })
    }

    func position(of personID: UUID) -> SectPositionID? {
        positionAssignments.first(where: { $0.value == personID })?.key
    }

    /// Назначает человека на должность; снимает его с прежней должности,
    /// а если место занято — заменяет прежнего назначенного.
    @discardableResult
    func assignPerson(_ personID: UUID, to position: SectPositionID) -> Bool {
        guard sectPeople.contains(where: { $0.id == personID }) else { return false }
        if let old = self.position(of: personID) {
            positionAssignments.removeValue(forKey: old)
        }
        positionAssignments[position] = personID
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    @discardableResult
    func unassignPosition(_ position: SectPositionID) -> Bool {
        guard positionAssignments[position] != nil else { return false }
        positionAssignments.removeValue(forKey: position)
        needsSave = true
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    /// Сила должности зависит от роли, черт характера, ступени, навыков и веры человека.
    func positionFactor(for person: SectPerson) -> Double {
        let normalized = personBonusValue(person)
        return 0.5 + min(1.5, normalized * 6)
    }

    func positionEffect(_ position: SectPositionID) -> Double {
        guard let person = assignedPerson(for: position) else { return 0 }
        return position.baseEffect * positionFactor(for: person)
    }

    var abbotFaithPerSecond: Double { positionEffect(.abbot) * 0.02 }
    var preacherPositionMultiplier: Double { 1 + positionEffect(.preacher) }
    var treasurerPositionMultiplier: Double { 1 + positionEffect(.treasurer) }
    var reliquaryKeeperPositionMultiplier: Double { 1 + positionEffect(.reliquaryKeeper) }
    var inquisitorPositionBonus: Double { positionEffect(.inquisitor) }
    var missionaryPositionSpeed: Double { positionEffect(.missionary) }

    private func refreshPositionAssignments() {
        let ids = Set(sectPeople.map(\.id))
        let stale = positionAssignments.filter { !ids.contains($0.value) }
        guard !stale.isEmpty else { return }
        for key in stale.keys { positionAssignments.removeValue(forKey: key) }
        needsSave = true
    }

    // MARK: Поручения людей секты

    func assignment(for personID: UUID) -> SectAssignment? {
        sectAssignments.first(where: { $0.personID == personID })
    }

    var assignedPersonIDs: Set<UUID> {
        Set(sectAssignments.map(\.personID))
    }

    var activeAssignmentCount: Int { sectAssignments.count }

    func freePeopleForAssignment() -> [SectPerson] {
        let busy = assignedPersonIDs
        return sectPeople.filter { !busy.contains($0.id) }
    }

    func canStartAssignment(personID: UUID) -> Bool {
        sectAssignments.count < SectAssignmentRule.maxActive
            && sectPeople.contains(where: { $0.id == personID })
            && assignment(for: personID) == nil
    }

    @discardableResult
    func startAssignment(kind: SectAssignmentKind, personID: UUID, duration: TimeInterval, now: Date = Date()) -> Bool {
        guard canStartAssignment(personID: personID),
              let person = sectPeople.first(where: { $0.id == personID }) else { return false }
        let allowed = SectAssignmentRule.durations
        let chosen = allowed.min(by: { abs($0 - duration) < abs($1 - duration) }) ?? allowed[0]
        let assignment = SectAssignment(personID: person.id, personName: person.name, kind: kind,
                                        startedAt: now, endsAt: now.addingTimeInterval(chosen))
        sectAssignments.append(assignment)
        needsSave = true
        addChronicle("\(person.name) отправлен(а) на поручение «\(kind.title)»", icon: kind.symbol)
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    private func enqueueRewardOffer(_ offer: RewardOffer) {
        if rewardOffers.count >= RewardOfferRule.maxOffers {
            rewardOffers.removeFirst(rewardOffers.count - RewardOfferRule.maxOffers + 1)
        }
        rewardOffers.append(offer)
        needsSave = true
    }

    /// Завершает поручения, срок которых уже вышел (в том числе пока игра была закрыта),
    /// и кладёт награды в очередь уведомлений с кнопкой «Забрать».
    func refreshAssignments(now: Date = Date()) {
        guard !sectAssignments.isEmpty else { return }
        let ids = Set(sectPeople.map(\.id))
        if sectAssignments.contains(where: { !ids.contains($0.personID) }) {
            sectAssignments.removeAll { !ids.contains($0.personID) }
            needsSave = true
        }
        let due = sectAssignments.filter { now >= $0.endsAt }.sorted { $0.endsAt < $1.endsAt }
        guard !due.isEmpty else { return }
        sectAssignments.removeAll { now >= $0.endsAt }
        for assignment in due {
            completeAssignment(assignment, now: now)
        }
        needsSave = true
    }

    private func completeAssignment(_ assignment: SectAssignment, now: Date) {
        guard let person = sectPeople.first(where: { $0.id == assignment.personID }) else { return }
        let hours = SectAssignmentRule.hours(assignment.endsAt.timeIntervalSince(assignment.startedAt))
        let stage = person.cardStage
        let skills = personTotalSkillLevels(person)
        let mult = SectAssignmentRule.rewardMultiplier(stage: stage, totalSkillLevels: skills)
        let offer: RewardOffer
        switch assignment.kind {
        case .sermon:
            let gain = max(80, incomePerSecond * 90 * hours) * mult
            offer = RewardOffer(kind: .influence, amount: ceil(gain), createdAt: now)
        case .tithe:
            let gain = max(8, incomePerSecond * 75 * hours) * mult
            offer = RewardOffer(kind: .usdt, amount: ceil(gain), createdAt: now)
        case .relicHunt:
            let chance = min(0.9, (0.22 + 0.025 * Double(stage) + 0.015 * Double(skills))
                * (1 + 0.15 * (hours - 1)))
            if Double.random(in: 0..<1) < chance, let relic = uncollectedRelicIDs.randomElement() {
                offer = RewardOffer(kind: .relic, amount: 0, payload: relic.rawValue, createdAt: now)
            } else if Double.random(in: 0..<1) < 0.35 {
                let boostKind: RewardOfferKind = Bool.random() ? .tapBoost : .incomeBoost
                offer = RewardOffer(kind: boostKind, amount: RewardOfferRule.boostDuration, createdAt: now)
            } else {
                let gain = max(60, incomePerSecond * 60 * hours) * mult
                offer = RewardOffer(kind: .influence, amount: ceil(gain), createdAt: now)
            }
        case .mentoring:
            let faith = min(40, (5 + 1.2 * Double(stage) + 0.8 * Double(skills)) * (1 + 0.15 * (hours - 1)))
            offer = RewardOffer(kind: .sectFaith, amount: ceil(faith), payload: person.id.uuidString, createdAt: now)
        }
        enqueueRewardOffer(offer)
        addChronicle("Поручение выполнено: \(assignment.personName) — «\(assignment.title)»", icon: assignment.symbol)
        if hapticsOn { Haptics.success() }
    }

    // MARK: Обучение людей

    func personStage(_ person: SectPerson) -> Int { person.cardStage }
    func personSkillIDs(_ person: SectPerson) -> [String] { person.cardSkillIDs }
    func personSkillLevel(_ person: SectPerson, skillID: String) -> Int { person.cardSkillLevel(skillID) }
    func personTotalSkillLevels(_ person: SectPerson) -> Int {
        person.cardSkillIDs.reduce(0) { $0 + person.cardSkillLevel($1) }
    }

    func activeTraining(for person: SectPerson) -> PersonTraining? {
        activeTrainings.first(where: { $0.personID == person.id })
    }

    var activeTrainingCount: Int { activeTrainings.count }

    /// Дешёвая статичная цена обучения: зависит только от ступени,
    /// а не от дохода игрока. Ступеней десять, растёт мягко.
    func stageTrainingCost(for person: SectPerson) -> Double {
        ceil(80 * pow(1.32, Double(person.cardStage)))
    }

    func stageTrainingDuration(for person: SectPerson) -> TimeInterval {
        let base = 120 + 45 * Double(person.cardStage)
        let speed = max(0.5, moodTrainingSpeedMultiplier * sectEventTrainingMultiplier)
        return base / speed
    }

    func skillTrainingCost(for person: SectPerson, skillID: String) -> Double {
        let level = person.cardSkillLevel(skillID)
        return ceil(60 * pow(1.28, Double(level)))
    }

    func skillTrainingDuration(for person: SectPerson, skillID: String) -> TimeInterval {
        let base = 90 + 30 * Double(person.cardSkillLevel(skillID))
        let speed = max(0.5, moodTrainingSpeedMultiplier * sectEventTrainingMultiplier)
        return base / speed
    }

    @discardableResult
    func startStageTraining(_ personID: UUID) -> Bool {
        guard let index = sectPeople.firstIndex(where: { $0.id == personID }) else { return false }
        let person = sectPeople[index]
        guard person.cardStage < PersonStageDef.maxTier,
              activeTraining(for: person) == nil else { return false }
        let cost = stageTrainingCost(for: person)
        guard influence >= cost else { return false }
        influence -= cost
        let now = Date()
        let training = PersonTraining(id: UUID(), personID: personID, kind: .stage, skillID: nil,
                                      startedAt: now,
                                      endsAt: now.addingTimeInterval(stageTrainingDuration(for: person)),
                                      cost: cost)
        activeTrainings.append(training)
        let nextStage = PersonStageDef.def(person.cardStage + 1)?.name ?? "Жрец"
        addChronicle("\(person.name) начинает обучение на ступень «\(nextStage)»", icon: "book.fill")
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    @discardableResult
    func startSkillTraining(_ personID: UUID, skillID: String) -> Bool {
        guard let index = sectPeople.firstIndex(where: { $0.id == personID }) else { return false }
        let person = sectPeople[index]
        guard person.cardSkillIDs.contains(skillID),
              let skill = PersonSkillDef.def(skillID),
              person.cardSkillLevel(skillID) < PersonSkillDef.maxLevel,
              activeTraining(for: person) == nil else { return false }
        let cost = skillTrainingCost(for: person, skillID: skillID)
        guard influence >= cost else { return false }
        influence -= cost
        let now = Date()
        let training = PersonTraining(id: UUID(), personID: personID, kind: .skill, skillID: skillID,
                                      startedAt: now,
                                      endsAt: now.addingTimeInterval(skillTrainingDuration(for: person, skillID: skillID)),
                                      cost: cost)
        activeTrainings.append(training)
        addChronicle("\(person.name) учится навыку «\(skill.name)»", icon: "book.fill")
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func unlockTrainingTrait(for person: inout SectPerson) -> PersonTraitDef? {
        let existing = Set(person.cardTraits.map(\.id))
        let available = PersonTraitDef.all.filter { !existing.contains($0.id) }
        guard let trait = available.randomElement() else { return nil }
        var ids = person.traitIDs ?? []
        if ids.isEmpty, let old = person.traitID { ids = [old] }
        ids.append(trait.id)
        person.traitIDs = ids
        if person.traitID == nil { person.traitID = trait.id }
        return trait
    }

    private func refreshTrainings(now: Date = Date()) {
        let ids = Set(sectPeople.map(\.id))
        if activeTrainings.contains(where: { !ids.contains($0.personID) }) {
            activeTrainings.removeAll { !ids.contains($0.personID) }
            needsSave = true
        }
        let due = activeTrainings.filter { $0.endsAt <= now }.sorted { $0.endsAt < $1.endsAt }
        guard !due.isEmpty else { return }
        for training in due {
            activeTrainings.removeAll { $0.id == training.id }
            guard let index = sectPeople.firstIndex(where: { $0.id == training.personID }) else { continue }
            let person = sectPeople[index]
            switch training.kind {
            case .stage:
                let newStage = min(PersonStageDef.maxTier, person.cardStage + 1)
                sectPeople[index].stage = newStage
                sectPeople[index].faith = min(100, person.faith + 12)
                let stageName = PersonStageDef.def(newStage)?.name ?? "Жрец"
                var message = "\(person.name) завершает обучение и получает ступень «\(stageName)»"
                if let trait = unlockTrainingTrait(for: &sectPeople[index]) {
                    message += " Новая черта: \(trait.name)."
                }
                addChronicle(message, icon: "book.fill")
            case .skill:
                let skillID = training.skillID ?? ""
                let skillName = PersonSkillDef.def(skillID)?.name ?? "навык"
                let newLevel = min(PersonSkillDef.maxLevel, person.cardSkillLevel(skillID) + 1)
                var levels = sectPeople[index].skillLevels ?? [:]
                levels[skillID] = newLevel
                sectPeople[index].skillLevels = levels
                sectPeople[index].faith = min(100, person.faith + 6)
                var message = "\(person.name) осваивает навык «\(skillName)» до уровня \(newLevel)"
                if let trait = unlockTrainingTrait(for: &sectPeople[index]) {
                    message += " Новая черта: \(trait.name)."
                }
                addChronicle(message, icon: "book.fill")
            }
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
            needsSave = true
        }
    }

    // MARK: Связи людей

    func relationPartner(for relation: PersonRelationship, of personID: UUID) -> UUID? {
        if relation.personA == personID { return relation.personB }
        if relation.personB == personID { return relation.personA }
        return nil
    }

    func relations(for person: SectPerson) -> [PersonRelationship] {
        relationships.filter { $0.personA == person.id || $0.personB == person.id }
    }

    private func pairKey(_ a: UUID, _ b: UUID) -> String {
        a.uuidString < b.uuidString ? "\(a.uuidString)|\(b.uuidString)" : "\(b.uuidString)|\(a.uuidString)"
    }

    private func relationshipExists(_ a: UUID, _ b: UUID) -> Bool {
        relationships.contains { ($0.personA == a && $0.personB == b) || ($0.personA == b && $0.personB == a) }
    }

    private func relationshipCount(_ personID: UUID, kind: PersonRelationKind) -> Int {
        relationships.reduce(0) { partial, relation in
            guard relation.kind == kind else { return partial }
            return partial + ((relation.personA == personID || relation.personB == personID) ? 1 : 0)
        }
    }

    private func isMentored(_ personID: UUID) -> Bool {
        relationships.contains { $0.kind == .mentorship && $0.personB == personID }
    }

    /// Наставник ускоряет обучение ученика: +25% к вере от заданий веры.
    func mentorLearningMultiplier(for personID: UUID) -> Double {
        isMentored(personID) ? 1.25 : 1.0
    }

    private func addRelationship(between person: SectPerson, and other: SectPerson, now: Date = Date()) {
        guard person.id != other.id, !relationshipExists(person.id, other.id) else { return }
        let roll = Double.random(in: 0..<1)
        let kind: PersonRelationKind
        if person.roleTier != other.roleTier && roll < 0.35 {
            kind = .mentorship
        } else {
            kind = roll < 0.68 ? .friendship : .rivalry
        }
        let a: UUID
        let b: UUID
        if kind == .mentorship {
            if person.roleTier > other.roleTier {
                a = person.id; b = other.id
            } else {
                a = other.id; b = person.id
            }
        } else {
            a = person.id; b = other.id
        }
        relationships.append(PersonRelationship(id: UUID(), personA: a, personB: b, kind: kind, since: now))
    }

    private func linkNewPerson(_ person: SectPerson, now: Date = Date()) {
        let others = sectPeople.filter { $0.id != person.id }
        guard !others.isEmpty else { return }
        let count = min(others.count, Int.random(in: 1...2))
        for other in others.shuffled().prefix(count) {
            addRelationship(between: person, and: other, now: now)
        }
    }

    private func backfillRelationships() {
        for person in sectPeople where !relationships.contains(where: { $0.personA == person.id || $0.personB == person.id }) {
            let others = sectPeople.filter { $0.id != person.id && !relationshipExists(person.id, $0.id) }
            if let other = others.randomElement() {
                addRelationship(between: person, and: other)
            }
        }
    }

    func personName(_ id: UUID) -> String {
        sectPeople.first(where: { $0.id == id })?.name ?? "Неизвестный"
    }

    private func refreshRelationships(now: Date = Date()) {
        let ids = Set(sectPeople.map(\.id))
        var changed = false
        if relationships.contains(where: { !ids.contains($0.personA) || !ids.contains($0.personB) }) {
            relationships.removeAll { !ids.contains($0.personA) || !ids.contains($0.personB) }
            changed = true
        }
        if activeConflicts.contains(where: { !ids.contains($0.personA) || !ids.contains($0.personB) }) {
            activeConflicts.removeAll { !ids.contains($0.personA) || !ids.contains($0.personB) }
            changed = true
        }
        if let split = communitySplit {
            let a = split.groupA.filter { ids.contains($0) }
            let b = split.groupB.filter { ids.contains($0) }
            if a.isEmpty || b.isEmpty {
                communitySplit = nil
                changed = true
            } else if a.count != split.groupA.count || b.count != split.groupB.count {
                communitySplit = CommunitySplit(groupA: a, groupB: b, startedAt: split.startedAt)
                changed = true
            }
        }
        if changed { needsSave = true }
        guard now >= nextConflictAt else { return }
        guard !sectPeople.isEmpty else {
            nextConflictAt = now.addingTimeInterval(Double.random(in: 150...300))
            return
        }
        let busyPairs = Set(activeConflicts.map { pairKey($0.personA, $0.personB) })
        let candidates = relationships.filter { relation in
            relation.kind == .rivalry
                && ids.contains(relation.personA) && ids.contains(relation.personB)
                && !busyPairs.contains(pairKey(relation.personA, relation.personB))
        }
        if activeConflicts.count < 2, let pair = candidates.randomElement(),
           Double.random(in: 0..<1) < 0.6 {
            activeConflicts.append(PersonConflict(id: UUID(), personA: pair.personA,
                                                  personB: pair.personB, startedAt: now))
            addChronicle("Вражда переросла в открытый конфликт: \(personName(pair.personA)) и \(personName(pair.personB)) ждут твоего решения", icon: "bolt.fill")
            needsSave = true
            nextConflictAt = now.addingTimeInterval(Double.random(in: 180...360))
        } else {
            nextConflictAt = now.addingTimeInterval(Double.random(in: 120...300))
        }
    }

    /// Выбор стороны в открытом конфликте: меняет веру обоих и может расколоть общину.
    @discardableResult
    func resolveConflict(_ id: UUID, supporting personID: UUID) -> String? {
        guard let index = activeConflicts.firstIndex(where: { $0.id == id }) else { return nil }
        let conflict = activeConflicts[index]
        guard personID == conflict.personA || personID == conflict.personB else { return nil }
        activeConflicts.remove(at: index)
        let otherID = personID == conflict.personA ? conflict.personB : conflict.personA
        guard let supIndex = sectPeople.firstIndex(where: { $0.id == personID }),
              let otherIndex = sectPeople.firstIndex(where: { $0.id == otherID }) else {
            needsSave = true
            return nil
        }
        let supported = sectPeople[supIndex]
        let other = sectPeople[otherIndex]
        sectPeople[supIndex].faith = min(100, supported.faith + 8)
        sectPeople[supIndex].loyalty = min(100, supported.cardLoyalty + 6)
        sectPeople[otherIndex].faith = max(0, other.faith - 12)
        sectPeople[otherIndex].loyalty = max(0, other.cardLoyalty - 10)

        var resultText = "Ты поддержал \(supported.name): вера и лояльность выросли, а \(other.name) затаил обиду."
        let splitChance = 0.25 + (averagePeopleFaith < 45 ? 0.15 : 0)
        if communitySplit == nil, sectPeople.count >= 4, Double.random(in: 0..<1) < splitChance {
            var groupA: [UUID] = [personID]
            var groupB: [UUID] = [otherID]
            for person in sectPeople where person.id != personID && person.id != otherID {
                let scoreA = relationScore(person.id, toward: personID)
                let scoreB = relationScore(person.id, toward: otherID)
                if scoreA > scoreB {
                    groupA.append(person.id)
                } else if scoreB > scoreA {
                    groupB.append(person.id)
                } else if Bool.random() {
                    groupA.append(person.id)
                } else {
                    groupB.append(person.id)
                }
            }
            communitySplit = CommunitySplit(groupA: groupA, groupB: groupB, startedAt: Date())
            resultText += " Община раскололась на две группы!"
        }
        addChronicle("Конфликт решён: поддержан \(supported.name). \(resultText)", icon: "bolt.fill")
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return resultText
    }

    private func relationScore(_ candidate: UUID, toward target: UUID) -> Int {
        var score = 0
        for relation in relationships {
            let connected = (relation.personA == candidate && relation.personB == target)
                || (relation.personA == target && relation.personB == candidate)
            guard connected else { continue }
            score += relation.kind == .rivalry ? -1 : 1
        }
        return score
    }

    private func refreshPeople(dt: Double, now: Date = Date()) {
        var changed = false
        if sectPeople.isEmpty {
            nextFaithIncidentAt = now.addingTimeInterval(Double.random(in: 300...600))
        } else {
            let decay = SectPeopleInfo.faithDecayPerSecond * dt
            if decay > 0 {
                let abbotAura = abbotFaithPerSecond
                for i in sectPeople.indices {
                    let person = sectPeople[i]
                    let traitDecay = PersonTraitDef.def(person.traitID)?.faithDecayMultiplier ?? 1
                    let friends = relationshipCount(person.id, kind: .friendship)
                    let rivals = relationshipCount(person.id, kind: .rivalry)
                    let mentored = isMentored(person.id) ? 0.15 : 0
                    var factor = max(0.25, 1 - 0.3 * Double(friends) + 0.35 * Double(rivals) - mentored)
                    if communitySplit != nil { factor *= 1.2 }
                    var delta = -decay * traitDecay * factor
                    if friends > 0, person.faith < 95 {
                        delta += 0.004 * Double(friends) * dt
                    }
                    sectPeople[i].faith = max(0, min(100, person.faith + delta + abbotAura * dt))
                }
                changed = true
            }
            let leaving = sectPeople.filter { $0.faith <= 0 }
            if !leaving.isEmpty {
                sectPeople.removeAll { $0.faith <= 0 }
                let names = leaving.map(\.name)
                if names.count == 1 {
                    addChronicle("«\(names[0])» покидает секту: вера иссякла", icon: "person.fill.xmark")
                } else {
                    let shown = names.prefix(3).joined(separator: ", ")
                    let suffix = names.count > 3 ? " и ещё \(names.count - 3)" : ""
                    addChronicle("Вера иссякла — секту покидают \(names.count) \(SectPeopleInfo.peopleWord(names.count)): \(shown)\(suffix)", icon: "person.fill.xmark")
                }
                changed = true
            }
            if !sectPeople.isEmpty, now >= nextFaithIncidentAt {
                triggerFaithIncident()
                nextFaithIncidentAt = now.addingTimeInterval(Double.random(in: 1800...3600))
                changed = true
            } else if sectPeople.isEmpty {
                nextFaithIncidentAt = now.addingTimeInterval(Double.random(in: 600...1200))
            }
        }
        if sectPeople.count < sectPeopleLimit,
           (followers >= nextPersonFollowersNeeded || totalInfluence >= nextPersonInfluenceNeeded),
           now >= nextPersonAt {
            let person = SectPeopleInfo.generate(now: now)
            sectPeople.append(person)
            linkNewPerson(person, now: now)
            nextPersonAt = now.addingTimeInterval(Double.random(in: 300...720))
            let role = PersonRoleDef.def(person.roleTier)?.name ?? "Послушник"
            let bonus = personBonusValue(person) * 100
            addChronicle("В секту вступил новый человек: \(person.name) — \(role), дар: +\(Fmt.n(bonus, decimals: 1))% \(person.kind.bonusLabel)", icon: roleSymbol(person))
            changed = true
        }
        if changed { needsSave = true }
    }

    private func roleSymbol(_ person: SectPerson) -> String {
        PersonRoleDef.def(person.roleTier)?.symbol ?? "person.fill"
    }

    private func triggerFaithIncident() {
        guard let def = FaithIncidentDef.all.randomElement(), !sectPeople.isEmpty else { return }
        for i in sectPeople.indices {
            sectPeople[i].faith = max(0, sectPeople[i].faith - def.faithLoss * 0.6)
        }
        var leavers: [SectPerson] = []
        switch def.rule {
        case .threshold(let limit):
            leavers = sectPeople.filter { $0.faith < limit }
        case .fraction(_):
            // Происшествие само по себе почти никого не уводит: уходят лишь те,
            // чья вера уже совсем пошатнулась.
            let vulnerable = sectPeople.filter { $0.faith < 35 }
            leavers = vulnerable.isEmpty ? [] : Array(vulnerable.prefix(1))
        }
        let ids = Set(leavers.map(\.id))
        if !ids.isEmpty {
            sectPeople.removeAll { ids.contains($0.id) }
        }
        let notice = FaithIncidentNotice(id: UUID(),
                                         title: def.title,
                                         desc: def.desc,
                                         symbol: def.symbol,
                                         leftCount: leavers.count,
                                         leftNames: leavers.map(\.name))
        faithIncident = notice
        if leavers.isEmpty {
            addChronicle("Происшествие: «\(def.title)» — вера людей пошатнулась, но никто не ушёл", icon: def.symbol)
        } else {
            let names = leavers.map(\.name)
            let shown = names.prefix(3).joined(separator: ", ")
            let suffix = names.count > 3 ? " и ещё \(names.count - 3)" : ""
            addChronicle("Происшествие: «\(def.title)» — секту покинули \(names.count) \(SectPeopleInfo.peopleWord(names.count)): \(shown)\(suffix)", icon: def.symbol)
        }
        needsSave = true
        if hapticsOn { Haptics.warning() }
    }

    // MARK: Задания веры

    func faithTaskCost(_ def: FaithTaskDef) -> Double {
        ceil(max(incomePerSecond * def.costSeconds, def.minCost))
    }

    func faithTaskCooldownRemaining(_ def: FaithTaskDef) -> TimeInterval {
        max(0, (faithTaskCooldowns[def.id.rawValue] ?? .distantPast).timeIntervalSinceNow)
    }

    func canPerformFaithTask(_ def: FaithTaskDef) -> Bool {
        !sectPeople.isEmpty
            && faithTaskCooldownRemaining(def) <= 0
            && influence >= faithTaskCost(def)
    }

    @discardableResult
    func performFaithTask(_ id: FaithTaskID) -> Bool {
        guard let def = FaithTaskDef.def(id), canPerformFaithTask(def) else { return false }
        influence -= faithTaskCost(def)
        applyFaithGain(def)
        faithTaskCooldowns[id.rawValue] = Date().addingTimeInterval(def.cooldown)
        needsSave = true
        addChronicle("Задание веры выполнено: «\(def.name)» — вера людей окрепла", icon: def.symbol)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func applyFaithGain(_ def: FaithTaskDef) {
        guard !sectPeople.isEmpty else { return }
        switch def.mode {
        case .all:
            for i in sectPeople.indices {
                let gain = def.faithGain * mentorLearningMultiplier(for: sectPeople[i].id)
                sectPeople[i].faith = min(100, sectPeople[i].faith + gain)
            }
        case .lowest:
            let order = sectPeople.indices.sorted { sectPeople[$0].faith < sectPeople[$1].faith }
            for i in order.prefix(SectPeopleInfo.lowestFaithTaskCount) {
                let gain = def.faithGain * mentorLearningMultiplier(for: sectPeople[i].id)
                sectPeople[i].faith = min(100, sectPeople[i].faith + gain)
            }
        }
    }

    private func checkCountryCapture(_ id: String, wasCapturedBefore: Bool) {
        guard let def = CountryDef.def(id) else { return }
        guard !wasCapturedBefore, isCountryCaptured(id) else { return }
        let specialty = def.specialtyDef
        addChronicle("Страна \(def.name) полностью под Пактом! Доход страны +50%, особый бонус: +10% к эффекту сферы «\(specialty.name)»", icon: "flag.fill")
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        if !finaleUnlocked, capturedCountryCount == CountryDef.all.count {
            finaleUnlocked = true
            addChronicle("Все страны под Пактом! Открыт финал: «Земля под Пактом» — смотри на карте мира", icon: "crown.fill")
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
        }
        needsSave = true
    }

    /// Средний захват сферы по всем странам мира в процентах (для статистики).
    func sphereWorldAverage(_ sphere: SphereID) -> Double {
        let total = CountryDef.all.reduce(0) { $0 + sphereSegments($1.id, sphere) }
        return Double(total) / Double(CountryDef.all.count * SphereID.segments) * 100
    }

    // MARK: СМИ

    func mediaOutletLevel(_ id: String) -> Int { mediaLevels[id] ?? 0 }

    func isMediaOutletUnlocked(_ def: MediaOutletDef) -> Bool {
        totalInfluence >= def.unlockAt
    }

    func buyMediaOutlet(_ id: String) -> Bool {
        guard let def = MediaOutletDef.def(id), isMediaOutletUnlocked(def) else { return false }
        let lvl = mediaOutletLevel(id)
        guard lvl < def.maxLevel else { return false }
        let cost = def.cost(lvl)
        guard usdt >= cost else { return false }
        usdt -= cost
        mediaLevels[id] = lvl + 1
        needsSave = true
        if lvl == 0 {
            addChronicle("Открыто СМИ: \(def.name)", icon: def.symbol)
        }
        if hapticsOn { Haptics.purchase() }
        return true
    }

    var mediaReach: Double {
        MediaOutletDef.all.reduce(mediaReachUpgrade) { $0 + $1.reachPerLevel * Double(mediaOutletLevel($1.id)) }
    }

    var mediaBoost: Double {
        1 + MediaOutletDef.all.reduce(0.0) { $0 + $1.boostPerLevel * Double(mediaOutletLevel($1.id)) }
    }

    var mediaTotalLevels: Int {
        MediaOutletDef.all.reduce(0) { $0 + mediaOutletLevel($1.id) }
    }

    // MARK: Звёзды

    func starLevel(_ id: String) -> Int { starLevels[id] ?? 0 }

    func isStarUnlocked(_ def: StarDef) -> Bool {
        totalInfluence >= def.unlockAt
    }

    func buyStar(_ id: String) -> Bool {
        guard let def = StarDef.def(id), isStarUnlocked(def) else { return false }
        let lvl = starLevel(id)
        guard lvl < def.maxLevel else { return false }
        let cost = def.cost(lvl)
        guard usdt >= cost else { return false }
        usdt -= cost
        starLevels[id] = lvl + 1
        needsSave = true
        if lvl == 0 {
            addChronicle("Завербована звезда: \(def.name)", icon: def.symbol)
        }
        if hapticsOn { Haptics.purchase() }
        return true
    }

    var starsTotalLevels: Int {
        StarDef.all.reduce(0) { $0 + starLevel($1.id) }
    }

    var starPower: Double {
        Double(starsTotalLevels) * (1 + starPowerUpgradeAdd)
    }

    // MARK: Проклятия побеждённых сект

    static func sectCurseKind(for def: RaidTargetDef) -> SectCurseKind {
        let index = RaidTargetDef.all.firstIndex(where: { $0.id == def.id }) ?? 0
        return SectCurseKind.allCases[index % SectCurseKind.allCases.count]
    }

    static func sectCurseBaseDuration(for targetID: String) -> TimeInterval {
        let index = RaidTargetDef.all.firstIndex(where: { $0.id == targetID }) ?? 0
        let span = Self.sectCurseBaseMinutesRange.upperBound - Self.sectCurseBaseMinutesRange.lowerBound + 1
        let minutes = Self.sectCurseBaseMinutesRange.lowerBound + (index % span)
        return TimeInterval(minutes * 60)
    }

    var activeSectCurses: [SectCurse] {
        let now = Date()
        return sectCurses.values
            .filter { $0.endsAt > now }
            .sorted { $0.endsAt < $1.endsAt }
    }

    func activeSectCurse(_ targetID: String, now: Date = Date()) -> SectCurse? {
        guard let curse = sectCurses[targetID], curse.endsAt > now else { return nil }
        return curse
    }

    private func sectCursePenalty(ofKind kind: SectCurseKind, now: Date = Date()) -> Double {
        let total = sectCurses.values
            .filter { $0.kind == kind && $0.endsAt > now }
            .reduce(0.0) { $0 + $1.penalty }
        return min(0.9, total)
    }

    var sectCurseFollowerIncomeFactor: Double {
        1 - sectCursePenalty(ofKind: .fadedFlocks)
    }

    var sectCurseFollowerRateFactor: Double {
        1 - sectCursePenalty(ofKind: .emptyPews)
    }

    var sectCurseRaidPowerFactor: Double {
        1 - sectCursePenalty(ofKind: .shakingRanks)
    }

    func canRemoveSectCurse(_ targetID: String, withTrophies: Bool) -> Bool {
        guard activeSectCurse(targetID) != nil else { return false }
        return withTrophies
            ? raidTrophies >= Self.sectCurseRemovalTrophyCost
            : abyssEssence >= Self.sectCurseRemovalEssenceCost
    }

    @discardableResult
    func removeSectCurse(_ targetID: String, withTrophies: Bool) -> Bool {
        guard let curse = activeSectCurse(targetID) else { return false }
        let paymentText: String
        if withTrophies {
            guard raidTrophies >= Self.sectCurseRemovalTrophyCost else { return false }
            raidTrophies -= Self.sectCurseRemovalTrophyCost
            paymentText = "1 трофей"
        } else {
            guard abyssEssence >= Self.sectCurseRemovalEssenceCost else { return false }
            abyssEssence -= Self.sectCurseRemovalEssenceCost
            paymentText = "1 эссенцию бездны"
        }
        sectCurses.removeValue(forKey: targetID)
        addChronicle("Проклятие «\(curse.kind.name)» снято с секты за \(paymentText)", icon: "sparkles")
        needsSave = true
        if hapticsOn { Haptics.success() }
        return true
    }

    @discardableResult
    private func applySectCurse(for def: RaidTargetDef, tier: Int, now: Date = Date()) -> String {
        let kind = Self.sectCurseKind(for: def)
        let baseDuration = Self.sectCurseBaseDuration(for: def.id)
        let clampedTier = max(1, tier)
        let existing = sectCurses[def.id]
        let wasActive = existing.map { $0.endsAt > now } ?? false
        var curse = existing ?? SectCurse(kind: kind,
                                          targetID: def.id,
                                          targetName: def.name,
                                          tier: clampedTier,
                                          endsAt: now)
        curse.kind = kind
        curse.targetID = def.id
        curse.targetName = def.name
        curse.tier = max(1, clampedTier)
        if wasActive {
            curse.endsAt = max(now, curse.endsAt).addingTimeInterval(baseDuration * Self.sectCurseRepeatDurationStep)
        } else {
            let repeatIndex = max(0, clampedTier - 1)
            let duration = baseDuration * (1 + Self.sectCurseRepeatDurationStep * Double(repeatIndex))
            curse.endsAt = now.addingTimeInterval(duration)
        }
        sectCurses[def.id] = curse
        let effect = kind.effectText(percent: curse.penaltyPercent)
        let remaining = Fmt.duration(curse.remaining(now: now))
        if wasActive {
            addChronicle("Проклятие «\(kind.name)» усилилось после разгрома \(def.name): \(effect) на \(remaining)", icon: "exclamationmark.triangle.fill")
        } else if clampedTier > 1 {
            addChronicle("Проклятие «\(kind.name)» снова пало на секту после разгрома \(def.name): \(effect) на \(remaining) (усилено повтором)", icon: "exclamationmark.triangle.fill")
        } else {
            addChronicle("Проклятие «\(kind.name)» пало на секту после разгрома \(def.name): \(effect) на \(remaining)", icon: "exclamationmark.triangle.fill")
        }
        needsSave = true
        return "Проклятие «\(kind.name)»: \(effect) на \(remaining)"
    }

    private func refreshSectCurses(now: Date = Date()) {
        let expired = sectCurses.filter { $0.value.endsAt <= now }
        guard !expired.isEmpty else { return }
        for (targetID, curse) in expired {
            sectCurses.removeValue(forKey: targetID)
            addChronicle("Проклятие «\(curse.kind.name)» рассеялось", icon: "sparkles")
        }
        needsSave = true
    }

    // MARK: Рейды на другие секты

    func raidState(_ id: String) -> RaidTargetState {
        if let st = raidTargets[id] { return st }
        if let def = RaidTargetDef.def(id) { return .initial(def) }
        return RaidTargetState(power: 0, followers: 0, archives: 0, morale: 0, reputation: 0, defeated: 0)
    }

    var raidPower: Double {
        let econ = max(tapValue * 40, incomePerSecond * RaidPowerCurve.incomeSeconds)
        let boost = (1 + raidPowerUpgradeAdd)
            * orderRaidMultiplier
            * festivalRaidMultiplier
            * cryptRaidMultiplier
            * cathedralRaidMultiplier
            * abyssRaidMultiplier
            * (1 + (mediaBoost - 1) * 0.15)
            * warPrestigeMultiplier
            * raidRitualBoost
            * peopleRaidMultiplier
            * worldEraRaidMultiplier
            * blackMarketRaidMultiplier
            * familiarRaidMultiplier
            * reliquaryRaidMultiplier
            * powerSphereMultiplier
            * buildingsRaidMultiplier
            * raidRewardRaidMultiplier
            * sectCurseRaidPowerFactor
            * sacrificeRaidMultiplier
        return econ * boost
    }

    /// Предел силы цели: у чужих сект — потолок текущей волны, у главного соперника — пик его волны.
    func raidTargetMaxPower(_ targetID: String) -> Double {
        if targetID == RaidTargetDef.mainRivalID {
            return max(rivalWavePower, raidState(targetID).power, 1)
        }
        guard let def = RaidTargetDef.def(targetID) else { return 1 }
        return def.maxPower(defeated: raidState(targetID).defeated)
    }

    func raidOperationDefs(for targetID: String) -> [RaidTargetOperationDef] {
        guard let def = RaidTargetDef.def(targetID) else { return [] }
        return def.operations
    }

    func raidOperationDef(_ opID: RaidOpID, targetID: String) -> RaidTargetOperationDef? {
        raidOperationDefs(for: targetID).first(where: { $0.op == opID })
    }

    func raidOperationCost(_ op: RaidTargetOperationDef, targetID: String) -> Double {
        guard RaidTargetDef.def(targetID) != nil else { return .infinity }
        let base = raidTargetMaxPower(targetID) * op.costFactor
        return ceil(base * (1 - costDiscount))
    }

    func raidOperationAffinity(_ targetID: String, op: RaidOpID) -> RaidOpAffinity? {
        guard targetID != RaidTargetDef.mainRivalID else { return nil }
        return RaidTargetDef.def(targetID)?.operationAffinity(for: op)
    }

    func raidSuccessChance(_ op: RaidTargetOperationDef, targetID: String) -> Double {
        let st = raidState(targetID)
        let defense = max(st.power, 1) * op.difficulty
        let p = raidPower / (raidPower + defense)
        let affinityDelta = raidOperationAffinity(targetID, op: op.op)?.chanceDelta ?? 0
        return min(0.95, max(0.05, p + affinityDelta))
    }

    private func raidCooldownKey(_ targetID: String, _ op: RaidOpID) -> String {
        "\(targetID)|\(op.rawValue)"
    }

    func raidCooldownRemaining(targetID: String, op: RaidOpID) -> TimeInterval {
        max(0, (raidCooldowns[raidCooldownKey(targetID, op)] ?? .distantPast).timeIntervalSinceNow)
    }

    func raidRequirementText(_ op: RaidOperationDef) -> String? {
        if op.requiresMedia > 0, mediaReach < op.requiresMedia {
            return "Нужен медиа-охват \(Fmt.n(op.requiresMedia))"
        }
        if op.requiresStar > 0, starsTotalLevels < op.requiresStar {
            return "Нужна хотя бы одна звезда"
        }
        return nil
    }

    func raidWeakening(_ targetID: String) -> Double {
        guard let def = RaidTargetDef.def(targetID) else { return 0 }
        let st = raidState(targetID)
        return st.weakening(def: def, maxPower: raidTargetMaxPower(targetID))
    }

    func raidStage(_ targetID: String) -> RaidWeakeningStage {
        RaidWeakeningStage.stage(for: raidWeakening(targetID))
    }

    private func raidOperationUnlocked(_ op: RaidTargetOperationDef, def: RaidTargetDef,
                                       state st: RaidTargetState, maxPower: Double) -> Bool {
        switch op.unlock {
        case .always:
            return true
        case .afterSuccess(let previous, let count):
            return (st.opSuccesses?[previous.rawValue] ?? 0) >= count
        case .stage(let value):
            return st.stage(def: def, maxPower: maxPower).rawValue >= max(0, min(3, value))
        case .archivesDestroyed(let count):
            let maxArchives = max(def.baseArchives + st.defeated, 1)
            return (maxArchives - min(st.archives, maxArchives)) >= count
        case .faithBelow(let value):
            return st.morale <= value * 100
        case .followersBelow(let value):
            return st.followers <= max(maxPower * 4, 1) * value
        case .powerBelow(let value):
            return st.power <= max(maxPower, 1) * value
        }
    }

    func isRaidOperationUnlocked(_ op: RaidTargetOperationDef, targetID: String) -> Bool {
        guard let def = RaidTargetDef.def(targetID) else { return false }
        return raidOperationUnlocked(op, def: def, state: raidState(targetID),
                                     maxPower: raidTargetMaxPower(targetID))
    }

    func raidOperationLockReason(_ op: RaidTargetOperationDef, targetID: String) -> String? {
        guard let def = RaidTargetDef.def(targetID) else { return "Цель недоступна" }
        if !raidOperationUnlocked(op, def: def, state: raidState(targetID),
                                  maxPower: raidTargetMaxPower(targetID)) {
            return op.unlock.requirementText()
        }
        return raidRequirementText(op.baseDef)
    }

    @discardableResult
    func performRaidOperation(_ opID: RaidOpID, targetID: String) -> RaidOutcome? {
        guard let def = RaidTargetDef.def(targetID),
              let op = raidOperationDef(opID, targetID: targetID) else { return nil }
        let isMainRival = targetID == RaidTargetDef.mainRivalID
        guard isRaidOperationUnlocked(op, targetID: targetID) else { return nil }
        guard raidRequirementText(op.baseDef) == nil else { return nil }
        let cooldownKey = raidCooldownKey(targetID, opID)
        guard (raidCooldowns[cooldownKey] ?? .distantPast).timeIntervalSinceNow <= 0 else { return nil }
        var st = raidState(targetID)
        guard st.power > 0 || isMainRival else { return nil }
        let cost = raidOperationCost(op, targetID: targetID)
        guard influence >= cost else { return nil }

        let maxP = raidTargetMaxPower(targetID)
        let maxF = max(maxP * 4, 1)
        let maxA = max(def.baseArchives + st.defeated, 1)
        let targetName = isMainRival ? rivalName : def.name
        let stageBefore = st.stage(def: def, maxPower: maxP)
        let weakeningBefore = st.weakening(def: def, maxPower: maxP)
        let unlockedBefore = Set(def.operations
            .filter { raidOperationUnlocked($0, def: def, state: st, maxPower: maxP) }
            .map(\.op))

        influence -= cost
        raidCooldowns[cooldownKey] = Date().addingTimeInterval(op.cooldown)

        let success = Double.random(in: 0..<1) <= raidSuccessChance(op, targetID: targetID)
        var loot: Double = 0
        var gainedFollowers: Double = 0
        var trophiesGained = 0
        var essenceGain = 0
        var counterText: String?
        var counterEffect: String?
        var consequences: [String] = []

        // Награда операции: фиксированная часть по уровню цели плюс
        // ограниченный процент дохода (не больше 20 секунд дохода за операцию).
        func operationReward(fixed: Double, incomeSeconds: Double, factor: Double) -> Double {
            SideReward.influence(fixed: fixed * factor,
                                 incomeSeconds: min(SideReward.maxIncomeSeconds, incomeSeconds * factor),
                                 income: incomePerSecond)
        }

        if success {
            let weakness = dossierWeaknessBonus(targetID, op: op.op)
            let affinityMul = raidOperationAffinity(targetID, op: op.op)?.effectMultiplier ?? 1.0
            let mult = weakness * affinityMul
            if op.powerDamage > 0 {
                st.power -= maxP * op.powerDamage * mult
                consequences.append("Сила −\(Fmt.rate(op.powerDamage * mult * 100))%")
            }
            if op.followersDamage > 0 {
                let amount = maxF * op.followersDamage * mult
                if op.op == .indoctrinate {
                    let convert = min(st.followers, amount)
                    st.followers -= convert
                    gainedFollowers += convert
                    consequences.append("Паства −\(Fmt.rate(op.followersDamage * mult * 100))%, к тебе ушло \(Fmt.n(convert, decimals: 1)) учеников")
                } else {
                    st.followers -= amount
                    consequences.append("Паства −\(Fmt.rate(op.followersDamage * mult * 100))%")
                }
            }
            if op.archiveDamage > 0 {
                let before = st.archives
                st.archives = max(0, st.archives - op.archiveDamage)
                if before > st.archives {
                    consequences.append("Архивы −\(before - st.archives)")
                }
            }
            if op.moraleDamage > 0 {
                st.morale -= op.moraleDamage * mult
                consequences.append("Вера паствы −\(Fmt.rate(op.moraleDamage * mult))")
            }
            if op.reputationDamage > 0 {
                let repBoost: Double
                switch op.op {
                case .blackPR: repBoost = mediaBoost
                case .exposure: repBoost = 1 + starPower * 0.05
                default: repBoost = 1
                }
                st.reputation -= op.reputationDamage * repBoost * mult
                consequences.append("Репутация −\(Fmt.rate(op.reputationDamage * repBoost * mult))")
            }
            if op.lootFactor > 0 {
                loot = operationReward(fixed: maxP * op.lootFactor,
                                       incomeSeconds: min(1.5, max(0.4, op.lootFactor * 60)),
                                       factor: mult)
            }
            if op.trophyReward > 0 { trophiesGained += op.trophyReward }
            if op.essenceReward > 0 { essenceGain += op.essenceReward }
            st.opSuccesses = st.opSuccesses ?? [:]
            st.opSuccesses?[opID.rawValue, default: 0] += 1
        } else {
            // Контрмера секты: провал не наносит урона, а цель восстанавливает часть сил.
            let cm = def.countermeasure
            counterText = cm.text
            counterEffect = cm.effectSummary
            st.power = min(maxP, st.power + maxP * cm.powerRestore)
            st.followers = min(maxF, st.followers + maxF * cm.followerRestore)
            st.archives = min(maxA, st.archives + cm.archiveRestore)
            st.morale = min(100, st.morale + cm.moraleRestore)
            st.reputation = min(100, st.reputation + cm.reputationRestore)
        }

        st.power = max(0, st.power)
        st.followers = max(0, st.followers)
        st.morale = max(0, min(100, st.morale))
        st.reputation = max(0, min(100, st.reputation))
        st.archives = max(0, min(maxA, st.archives))

        let postWeakening = st.weakening(def: def, maxPower: maxP)
        let postStage = RaidWeakeningStage.stage(for: postWeakening)
        var defeated = false
        var totalLoot = loot
        var rewardNote = ""
        var curseNote: String?
        if st.power <= maxP * 0.01 || postWeakening >= 0.80 {
            defeated = true
            totalLoot += SideReward.influence(fixed: maxP * 0.2, incomeSeconds: 4, income: incomePerSecond)
            st.defeated += 1
            let newMax = isMainRival ? maxP * 3 : def.maxPower(defeated: st.defeated)
            st.power = newMax
            st.followers = newMax * 4
            st.archives = def.baseArchives + st.defeated
            st.morale = 100
            st.reputation = 100
            trophiesGained += 1
            totalRaidsDefeated += 1
            if isMainRival {
                rivalWavePower = newMax
                essenceGain += scaledDefeatEssence(min(6, 2 + st.defeated))
                addChronicle("\(targetName) разгромлены! Новая волна сильнее втрое, трофей +2% дохода, эссенция бездны +\(essenceGain)", icon: "shield.fill")
            } else {
                essenceGain += scaledDefeatEssence((RaidTargetDef.all.firstIndex(where: { $0.id == def.id }) ?? 0) + 1)
                addChronicle("\(def.name) разгромлена! Новая волна сильнее втрое, трофей +2% дохода, эссенция бездны +\(essenceGain)", icon: "shield.fill")
                curseNote = applySectCurse(for: def, tier: st.defeated)
                if let reward = def.uniqueReward, !claimedRaidRewards.contains(def.id) {
                    claimedRaidRewards.insert(def.id)
                    switch reward.kind {
                    case .tap, .income, .followers, .raidPower:
                        break
                    case .trophies(let amount):
                        trophiesGained += amount
                    case .essence(let amount):
                        essenceGain += amount
                    }
                    rewardNote = "Уникальная награда: «\(reward.name)» — \(reward.desc)"
                    addChronicle("Уникальная награда за разгром \(def.name): «\(reward.name)» — \(reward.desc)", icon: reward.symbol)
                }
            }
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
        } else {
            if hapticsOn { success ? Haptics.purchase() : Haptics.warning() }
        }

        raidTargets[targetID] = st

        let finalMaxPower = isMainRival ? max(rivalWavePower, st.power, 1) : def.maxPower(defeated: st.defeated)
        let unlockedNames = def.operations
            .filter { !unlockedBefore.contains($0.op)
                && raidOperationUnlocked($0, def: def, state: st, maxPower: finalMaxPower) }
            .map(\.name)
        if !unlockedNames.isEmpty {
            addChronicle("Открыты новые операции против \(targetName): \(unlockedNames.joined(separator: ", "))", icon: "lock.open.fill")
        }
        if trophiesGained > 0 {
            raidTrophies += trophiesGained
            addChronicle("Трофей добыт: «\(op.name)» против \(targetName), +\(trophiesGained) трофея", icon: "diamond.fill")
        }
        if essenceGain > 0 {
            abyssEssence += essenceGain
        }
        if totalLoot > 0 {
            influence += totalLoot
            totalInfluence += totalLoot
            runInfluence += totalLoot
            weeklyInfluence += totalLoot
            weeklyIncomeBySource["raids", default: 0] += totalLoot
        }
        if gainedFollowers > 0 {
            followers += gainedFollowers
            totalFollowersGained += gainedFollowers
            peakFollowers = max(peakFollowers, followers)
        }
        if success { totalRaidsWon += 1 } else { totalRaidsLost += 1 }
        weeklyAttacks += 1
        needsSave = true
        noteBeyondActivity(success ? (defeated ? 2.4 : 0.6) : 0.15)

        let resultText: String
        if defeated {
            let defeatTitle = isMainRival ? "Соперник разгромлен" : "Секта разгромлена"
            var parts = ["\(defeatTitle)!", "Добыча: +\(Fmt.n(totalLoot)) влияния"]
            if essenceGain > 0 { parts.append("эссенция бездны +\(essenceGain)") }
            if trophiesGained > 0 { parts.append("трофеи +\(trophiesGained)") }
            if !rewardNote.isEmpty { parts.append(rewardNote) }
            resultText = parts.joined(separator: " · ")
        } else if success {
            var parts = consequences
            parts.append("Добыча: +\(Fmt.n(totalLoot)) влияния")
            if essenceGain > 0 { parts.append("эссенция +\(essenceGain)") }
            if trophiesGained > 0 { parts.append("трофеи +\(trophiesGained)") }
            if !unlockedNames.isEmpty { parts.append("Открыты операции: \(unlockedNames.joined(separator: ", "))") }
            resultText = parts.joined(separator: " · ")
        } else {
            var parts = ["Операция сорвалась."]
            if let counterText {
                let effect = counterEffect ?? ""
                parts.append("«\(targetName)»: \(counterText)\(effect.isEmpty ? "" : " (\(effect))")")
            }
            resultText = parts.joined(separator: " ")
        }
        return RaidOutcome(success: success,
                           operationName: op.name,
                           targetName: targetName,
                           text: resultText,
                           influenceGain: totalLoot,
                           followersGain: gainedFollowers,
                           trophy: trophiesGained > 0,
                           defeated: defeated,
                           isMainRival: isMainRival,
                           opID: opID,
                           targetID: targetID,
                           essenceGain: essenceGain,
                           trophyGain: trophiesGained,
                           weakeningBefore: weakeningBefore,
                           weakeningAfter: defeated ? 1 : postWeakening,
                           stageBefore: stageBefore,
                           stageAfter: defeated ? .onEdge : postStage,
                           countermeasureText: counterText,
                           countermeasureEffect: counterEffect,
                           unlockedOperations: unlockedNames,
                           consequences: consequences,
                           curseNote: curseNote)
    }

    private func simulateRaids(dt: Double) {
        var states = raidTargets
        var changed = false
        for def in RaidTargetDef.all {
            guard var st = states[def.id] else { continue }
            let maxP = def.maxPower(defeated: st.defeated)
            let archiveFactor = st.archives > 0 ? 1.0 : 0.35
            let newPower = min(maxP, st.power + maxP * 0.000004 * archiveFactor * dt)
            let newMorale = min(100, st.morale + 0.008 * dt)
            let newRep = min(100, st.reputation + 0.004 * dt)
            if newPower != st.power || newMorale != st.morale || newRep != st.reputation {
                st.power = newPower
                st.morale = newMorale
                st.reputation = newRep
                states[def.id] = st
                changed = true
            }
        }
        if changed {
            raidTargets = states
            needsSave = true
        }
    }

    // MARK: Реликвии

    func relicCollected(_ id: RelicID) -> Bool { collectedRelics.contains(id) }

    func relicMet(_ def: RelicDef) -> Bool {
        switch def.kind {
        case .taps: return Double(totalTaps) >= def.threshold
        case .influence: return totalInfluence >= def.threshold
        case .followers: return max(followers, peakFollowers) >= def.threshold
        case .media: return mediaReach >= def.threshold
        case .raids: return Double(totalRaidsWon) >= def.threshold
        case .countries: return Double(countryCount) >= def.threshold
        case .worldCrown: return false
        }
    }

    func relicProgressText(_ def: RelicDef) -> String {
        switch def.kind {
        case .taps: return "\(Fmt.n(Double(totalTaps))) / \(Fmt.n(def.threshold))"
        case .influence: return "\(Fmt.n(totalInfluence)) / \(Fmt.n(def.threshold))"
        case .followers: return "\(Fmt.n(max(followers, peakFollowers))) / \(Fmt.n(def.threshold))"
        case .media: return "\(Fmt.n(mediaReach)) / \(Fmt.n(def.threshold))"
        case .raids: return "\(Fmt.n(Double(totalRaidsWon))) / \(Fmt.n(def.threshold))"
        case .countries: return "\(countryCount) / \(Fmt.n(def.threshold))"
        case .worldCrown: return "Финал"
        }
    }

    @discardableResult
    func collectRelic(_ id: RelicID) -> Bool {
        guard let def = RelicDef.def(id),
              !collectedRelics.contains(id),
              relicMet(def)
        else { return false }
        collectedRelics.insert(id)
        needsSave = true
        if effectsOn { SoundManager.shared.playBell() }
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

    /// Базовый порог первой печати за забег.
    static let sealThresholdBase = 5_000_000.0
    /// Престиж открывается не раньше чем через столько секунд после начала забега.
    static let rebirthUnlockSeconds: TimeInterval = 4 * 24 * 3600

    /// Сколько осталось до открытия перерождения в текущем забеге.
    var prestigeUnlockRemaining: TimeInterval {
        max(0, Self.rebirthUnlockSeconds - Date().timeIntervalSince(runStartedAt))
    }

    var isPrestigeUnlocked: Bool { prestigeUnlockRemaining <= 0 }

    /// Печатей за перерождение: одна за каждое удвоение влияния за забег
    /// (5М, 10М, 20М, 40М…), а не за каждый порядок величины.
    /// До открытия престижа печати не начисляются.
    func sealsForRebirth() -> Int {
        guard isPrestigeUnlocked, runInfluence >= Self.sealThresholdBase else { return 0 }
        let doublings = floor(log2(runInfluence / Self.sealThresholdBase))
        return Int(min(60, max(0, doublings))) + 1
    }

    /// Точный порог влияния за забег для следующей печати.
    func nextSealThreshold() -> Double {
        guard runInfluence >= Self.sealThresholdBase else { return Self.sealThresholdBase }
        let doublings = floor(log2(runInfluence / Self.sealThresholdBase))
        return Self.sealThresholdBase * pow(2.0, min(60, doublings + 1))
    }

    /// Сколько влияния за забег осталось до следующей печати.
    func influenceToNextSeal() -> Double {
        max(0, nextSealThreshold() - runInfluence)
    }

    func rebirth() {
        let earned = sealsForRebirth()
        guard earned > 0 else { return }
        seals += earned
        rebirths += 1
        noteBeyondActivity(15.0)
        influence = 0
        usdt = max(0, startCapital)
        followers = 0
        levels = [:]
        cachedUpgradeTotals = nil
        upgradeCooldowns = [:]
        ritualEnds = [:]
        cooldownEnds = [:]
        let others = RivalArchetype.allCases.filter { $0 != rivalArchetype }
        rivalArchetype = others.randomElement() ?? .prophets
        resetMainRivalTarget(power: max(rivalInfluence * 1.5, 25))
        rivalStartBoostUntil = Date().addingTimeInterval(600)
        nextRivalActionAt = Date().addingTimeInterval(Double.random(in: rivalPersona.actionInterval))
        let rivalText = "Соперник переродился: \(rivalName) выходят на охоту быстрее"
        rivalFeed.insert(ChronicleEntry(id: UUID(), date: Date(), text: rivalText, icon: "moon.stars.fill"), at: 0)
        if rivalFeed.count > 20 {
            rivalFeed.removeLast(rivalFeed.count - 20)
        }
        addChronicle(rivalText, icon: "moon.stars.fill")
        ownedCountries = []
        branches = [:]
        branchStructureLevels = [:]
        branchStructureEnds = [:]
        sphereSegments = [:]
        missions = []
        missionCompletedCountries = []
        runInfluence = 0
        runStartedAt = Date()
        channelLevels = [:]
        mediaLevels = [:]
        starLevels = [:]
        orderLevels = [:]
        acolytes = 0
        clearLegates()
        borderGuards = [:]
        borderGuardEnds = [:]
        heresyCases = []
        heresyPenalties = [:]
        sectPeople = []
        activeAffairs = []
        relationships = []
        activeConflicts = []
        communitySplit = nil
        positionAssignments = [:]
        activeTrainings = []
        sectAssignments = []
        sectMood = 50
        sectReputation = 50
        sectEventBoost = nil
        pendingSectEvent = nil
        nextSectEventAt = Date().addingTimeInterval(Double.random(in: 120...240))
        nextMoodLeaveCheckAt = Date().addingTimeInterval(Double.random(in: 60...120))
        nextConflictAt = Date().addingTimeInterval(Double.random(in: 150...300))
        nextAffairAt = Date().addingTimeInterval(Double.random(in: 120...240))
        faithTaskCooldowns = [:]
        faithIncident = nil
        livingTempleNotes = []
        livingTempleCooldowns = [:]
        livingTempleLastVisit = nil
        pactBlessingEnds = nil
        blackMarketIncomeEnds = nil
        blackMarketRaidEnds = nil
        templeShields = 0
        templeRaidPenaltyEnds = nil
        sectCurses = [:]
        nextTempleRaidAt = Date().addingTimeInterval(Double.random(in: Self.templeRaidMinInterval...Self.templeRaidMaxInterval))
        offlineGains = nil
        needsSave = true
        save()
        addChronicle("Перерождение №\(rebirths): +\(earned) печатей", icon: "arrow.triangle.2.circlepath")
        if hapticsOn { Haptics.success() }
    }

    // MARK: Каналы

    func channelLevel(_ id: ChannelID) -> Int { channelLevels[id] ?? 0 }

    var channelTotalLevels: Int {
        ChannelID.allCases.reduce(0) { $0 + channelLevel($1) }
    }

    /// Всплески приходят чаще: каналы, улучшения и обряд «Медиа-шторм».
    /// Нижняя граница удерживает частоту в бюджете побочных систем (до 15% дохода в час).
    var eventIntervalMultiplier: Double {
        max(0.35, pow(0.92, Double(channelTotalLevels)) * eventRateUpgradeMul * eventIntervalRitualMul)
    }

    private var eventUpgradeLevels: Int {
        UpgradeDef.all.reduce(0) { sum, def in
            switch def.effect {
            case .eventRewardAdd, .eventRateMul: return sum + level(def.id)
            default: return sum
            }
        }
    }

    /// Уровень системы всплесков: каналы и улучшения наград и частоты событий.
    var eventSystemLevel: Int {
        channelTotalLevels + eventUpgradeLevels
    }

    /// Награды всплесков крупнее: каналы, отдел пропаганды, медиаимперия, обряд, праздник и Зеркало проповедника.
    /// Множитель ограничен, чтобы награды не росли бесконтрольно.
    var eventRewardMultiplier: Double {
        min(3.0, (1 + 0.12 * Double(channelTotalLevels)) * (1 + eventRewardUpgradeAdd) * mediaBoost * eventRewardRitualBoost * festivalEventMultiplier * cryptEventMultiplier * peopleEventMultiplier * worldEraEventMultiplier * familiarEventMultiplier * reliquaryEventMultiplier * mediaSphereMultiplier * starsSphereMultiplier * buildingsEventMultiplier)
    }

    @discardableResult
    func buyChannel(_ id: ChannelID) -> Bool {
        guard let def = ChannelDef.all.first(where: { $0.id == id }),
              level("internet") > 0,
              channelLevel(id) < def.maxLevel,
              usdt >= def.cost(channelLevel(id))
        else { return false }
        usdt -= def.cost(channelLevel(id))
        channelLevels[id, default: 0] += 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Служки

    func acolyteCost() -> Double {
        let seconds = min(ProgressionBalance.maxPurchaseSeconds, 90 + 10 * Double(acolytes))
        return max(ProgressionBalance.minUsdtPrice, incomePerSecond * seconds)
    }

    @discardableResult
    func hireAcolyte() -> Bool {
        let cost = acolyteCost()
        guard usdt >= cost else { return false }
        usdt -= cost
        acolytes += 1
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Звук

    func applySoundSettings() {
        SoundManager.shared.updateAmbient(on: ambientOn, volume: ambientVolume)
        needsSave = true
    }

    // MARK: Настройки анимаций и фона

    private func syncAppearanceSettings() {
        ThemeManager.backgroundAnimationIntensity = min(1, max(0, backgroundAnimationIntensity))
        ThemeManager.particleIntensity = min(1, max(0, particleIntensity))
        ThemeManager.cardAppearSpeed = min(1, max(0, cardAppearSpeed))
        ThemeManager.buttonGlowEnabled = buttonGlowEnabled
        ThemeManager.borderGlowEnabled = borderGlowEnabled
        ThemeManager.crtEffectEnabled = crtEffectEnabled
        ThemeManager.reduceMotionEnabled = reduceMotionEnabled
    }

    /// Применяет настройки анимаций сразу и помечает сохранение.
    func applyAppearanceSettings(saveNow: Bool = false) {
        backgroundAnimationIntensity = min(1, max(0, backgroundAnimationIntensity))
        particleIntensity = min(1, max(0, particleIntensity))
        cardAppearSpeed = min(1, max(0, cardAppearSpeed))
        syncAppearanceSettings()
        needsSave = true
        if saveNow { save() }
    }

    // MARK: Масштаб интерфейса

    private func syncInterfaceSettings() {
        ThemeManager.interfaceScale = min(1.30, max(0.85, interfaceScale))
        ThemeManager.compactInterface = compactInterface
    }

    func applyInterfaceSettings(saveNow: Bool = false) {
        interfaceScale = min(1.30, max(0.85, interfaceScale))
        syncInterfaceSettings()
        needsSave = true
        if saveNow { save() }
    }

    func resetInterfaceScale() {
        interfaceScale = 1.0
        applyInterfaceSettings(saveNow: true)
    }

    // MARK: Темы

    func themeUnlocked(_ t: GameTheme) -> Bool {
        t.isUnlocked(self) || unlockedThemes.contains(t.rawValue)
    }

    var unlockedThemeCount: Int {
        GameTheme.allCases.filter { themeUnlocked($0) }.count
    }

    func selectTheme(_ t: GameTheme) {
        guard themeUnlocked(t) else { return }
        theme = t
        ThemeManager.currentTheme = t
        ThemeManager.current = designStyle == .modern ? t.palette.glass : t.palette
        unlockedThemes.insert(t.rawValue)
        if hapticsOn { Haptics.purchase() }
        needsSave = true
    }

    func setDesignStyle(_ style: AppDesignStyle) {
        guard designStyle != style else { return }
        designStyle = style
        ThemeManager.style = style
        ThemeManager.currentTheme = theme
        ThemeManager.current = style == .modern ? theme.palette.glass : theme.palette
        if hapticsOn { Haptics.purchase() }
        needsSave = true
    }

    private func refreshThemes(announce: Bool) {
        for t in GameTheme.allCases where !unlockedThemes.contains(t.rawValue) && t.isUnlocked(self) {
            unlockedThemes.insert(t.rawValue)
            if announce {
                addChronicle("Открыта тема оформления: «\(t.name)»", icon: "paintpalette.fill")
                if hapticsOn { Haptics.success() }
            }
            needsSave = true
        }
    }

    // MARK: Соперничающая секта

    var rivalPersona: RivalPersona {
        RivalPersona.forArchetype(rivalArchetype)
    }

    var rivalName: String { rivalPersona.name }

    var rivalStunned: Bool {
        (rivalStunnedUntil ?? .distantPast) > Date()
    }

    /// Новая волна главного соперника: сила, паства и архивы начинают с чистого листа.
    private func resetMainRivalTarget(power: Double) {
        let value = max(0, power)
        var st = RaidTargetState.initial(RaidTargetDef.mainRival)
        st.power = value
        st.followers = value * 4
        raidTargets[RaidTargetDef.mainRivalID] = st
        rivalWavePower = value
    }

    static let crusadeBoosts: [Double] = [2.0, 2.5, 3.0, 4.0, 5.0]

    func attackCost() -> Double {
        ceil(max(rivalInfluence * 0.25, 200))
    }

    private func rivalRate() -> Double {
        if rivalStunned {
            return -max(0.1, rivalInfluence * 0.0003) * ProgressionBalance.moneyScale
        }
        var rate = max(0.5, rivalInfluence * 0.001)
        rate *= rivalPersona.rateFactor
        if (rivalStartBoostUntil ?? .distantPast) > Date() {
            rate *= 1.5
        }
        if (raidTargets[RaidTargetDef.mainRivalID]?.archives ?? 0) <= 0 {
            rate *= 0.35
        }
        return rate * ProgressionBalance.moneyScale
    }

    private func captureNeed(for def: CountryDef) -> Double {
        countryBaseIncome(def) * 900 * rivalPersona.captureNeedFactor
    }

    /// Скорость роста соперника с учётом стражей границ у его цели.
    private func currentRivalRate() -> Double {
        let base = rivalRate()
        guard base > 0 else { return base }
        guard let target = rivalTargetCountry() else { return base }
        if isCountryProtectedByGuards(target) { return base }
        return base * borderGuardSlowdown(target) * branchShelterSlowdown(countryID: target)
    }

    private func simulateRival(dt: Double) {
        let before = rivalInfluence
        let after = max(0, before + currentRivalRate() * dt)
        var st = raidTargets[RaidTargetDef.mainRivalID] ?? .initial(RaidTargetDef.mainRival)
        let gain = max(0, after - before)
        if gain > 0 {
            st.followers += gain * 4
        }
        st.morale = min(100, st.morale + 0.008 * dt)
        st.reputation = min(100, st.reputation + 0.004 * dt)
        st.power = after
        raidTargets[RaidTargetDef.mainRivalID] = st
        if after > rivalWavePower { rivalWavePower = after }
        guard !rivalStunned else { return }
        let now = Date()
        if now >= nextRivalActionAt {
            rivalAction()
            nextRivalActionAt = now + Double.random(in: rivalPersona.actionInterval)
        }
        if let target = rivalTargetCountry(), let def = CountryDef.def(target) {
            if isCountryProtectedByGuards(target) { return }
            let need = captureNeed(for: def)
            if rivalInfluence >= need {
                captureCountry(target, need: need)
            }
        }
    }

    private func rivalAction() {
        let pool = rivalPersona.actions
        let total = pool.reduce(0.0) { $0 + $1.weight }
        var roll = Double.random(in: 0..<total)
        var picked = pool[0]
        for action in pool {
            roll -= action.weight
            if roll < 0 {
                picked = action
                break
            }
        }
        let newInfluence = max(0, rivalInfluence * picked.factor)
        var st = raidTargets[RaidTargetDef.mainRivalID] ?? .initial(RaidTargetDef.mainRival)
        st.power = newInfluence
        if picked.factor > 1 {
            st.followers *= picked.factor
        }
        raidTargets[RaidTargetDef.mainRivalID] = st
        if newInfluence > rivalWavePower { rivalWavePower = newInfluence }
        let text = "\(rivalName) \(picked.text)"
        weeklyRivalActions += 1
        rivalFeed.insert(ChronicleEntry(id: UUID(), date: Date(), text: text, icon: "flag.fill"), at: 0)
        if rivalFeed.count > 20 {
            rivalFeed.removeLast(rivalFeed.count - 20)
        }
        addChronicle(text, icon: "flag.fill")
        needsSave = true
    }

    private func rivalTargetCountry() -> String? {
        ownedCountries
            .compactMap { CountryDef.def($0) }
            .min(by: { $0.income < $1.income })?
            .id
    }

    private func captureCountry(_ id: String, need: Double) {
        guard let def = CountryDef.def(id) else { return }
        ownedCountries.remove(id)
        branches[id] = 0
        clearBranchStructures(countryID: id)
        legateCountries.remove(id)
        legateNextAt.removeValue(forKey: id)
        borderGuards.removeValue(forKey: id)
        borderGuardEnds.removeValue(forKey: id)
        for sphere in SphereID.allCases {
            let key = sphereKey(id, sphere)
            if let value = sphereSegments[key] { sphereSegments[key] = value / 2 }
        }
        rivalInfluence -= need * 0.5
        weeklyRivalActions += 1
        let text = "Соперник захватил страну \(def.name)!"
        rivalFeed.insert(ChronicleEntry(id: UUID(), date: Date(), text: text, icon: "map.fill"), at: 0)
        if rivalFeed.count > 20 {
            rivalFeed.removeLast(rivalFeed.count - 20)
        }
        addChronicle(text, icon: "map.fill")
        needsSave = true
    }

    /// Время до захвата соперником самой дешёвой твоей страны. nil — захватывать нечего.
    func captureCountdown() -> (country: CountryDef, seconds: TimeInterval)? {
        guard let target = rivalTargetCountry(), let def = CountryDef.def(target) else { return nil }
        let need = captureNeed(for: def)
        let diff = need - rivalInfluence
        if diff <= 0 { return (def, 0) }
        return (def, diff / currentRivalRate())
    }

    /// Смена лика перерождает соперника: он теряет большую часть влияния.
    @discardableResult
    func chooseArchetype(_ id: RivalArchetype) -> Bool {
        guard rivalArchetype != id else { return false }
        rivalArchetype = id
        resetMainRivalTarget(power: max(rivalInfluence * 0.25, 5))
        nextRivalActionAt = Date().addingTimeInterval(Double.random(in: rivalPersona.actionInterval))
        let text = "Соперник сменил лик: теперь это \(rivalName)"
        rivalFeed.insert(ChronicleEntry(id: UUID(), date: Date(), text: text, icon: "theatermasks.fill"), at: 0)
        if rivalFeed.count > 20 {
            rivalFeed.removeLast(rivalFeed.count - 20)
        }
        addChronicle(text, icon: "theatermasks.fill")
        needsSave = true
        if hapticsOn { Haptics.purchase() }
        return true
    }

    @discardableResult
    func attackRival() -> Bool {
        let cost = attackCost()
        guard influence >= cost else { return false }
        influence -= cost
        rivalInfluence = max(0, rivalInfluence * 0.6)
        attackBoostEnds = Date().addingTimeInterval(3600)
        weeklyAttacks += 1
        needsSave = true
        let text = "Ты атаковал соперника: он потерял 40% влияния, доход секты ×2 на час"
        rivalFeed.insert(ChronicleEntry(id: UUID(), date: Date(), text: text, icon: "shield.fill"), at: 0)
        if rivalFeed.count > 20 {
            rivalFeed.removeLast(rivalFeed.count - 20)
        }
        addChronicle(text, icon: "shield.fill")
        if hapticsOn { Haptics.purchase() }
        return true
    }

    // MARK: Крестовый поход (главный соперник)

    func crusadeCost() -> Double {
        ceil(max(rivalInfluence * (0.4 + 0.4 * Double(crusadeStep)), 500))
    }

    @discardableResult
    func launchCrusadeStep() -> Bool {
        guard crusadeStep < Self.crusadeBoosts.count else { return false }
        let cost = crusadeCost()
        guard influence >= cost else { return false }
        influence -= cost
        rivalInfluence = max(0, rivalInfluence * 0.55)
        let boost = Self.crusadeBoosts[crusadeStep]
        crusadeBoostEnds = Date().addingTimeInterval(3600)
        crusadeBoostValue = boost
        crusadeStep += 1
        weeklyAttacks += 1
        needsSave = true
        if crusadeStep >= Self.crusadeBoosts.count {
            rivalInfluence = max(0, rivalInfluence * 0.1)
            rivalStunnedUntil = Date().addingTimeInterval(6 * 3600)
            let victoryText = "Крестовый поход завершён: \(rivalName) выбиты в минус на 6 часов!"
            rivalFeed.insert(ChronicleEntry(id: UUID(), date: Date(), text: victoryText, icon: "shield.fill"), at: 0)
            if rivalFeed.count > 20 {
                rivalFeed.removeLast(rivalFeed.count - 20)
            }
            addChronicle(victoryText, icon: "shield.fill")
            crusadeStep = 0
            if hapticsOn { Haptics.success() }
        } else {
            let text = "Крестовый поход, шаг \(crusadeStep)/5: доход ×\(Fmt.rate(boost)) на час"
            rivalFeed.insert(ChronicleEntry(id: UUID(), date: Date(), text: text, icon: "shield.fill"), at: 0)
            if rivalFeed.count > 20 {
                rivalFeed.removeLast(rivalFeed.count - 20)
            }
            addChronicle(text, icon: "shield.fill")
            if hapticsOn { Haptics.purchase() }
        }
        return true
    }

    // MARK: Еженедельный отчёт

    private func checkWeekRollover() {
        let weekLength: TimeInterval = 7 * 24 * 3600
        let weekNow = max(0, Int(Date().timeIntervalSince(startedAt) / weekLength))
        guard weekNow > currentWeekNumber else { return }
        let report = WeeklyReport(
            weekNumber: currentWeekNumber,
            influence: weeklyInfluence,
            taps: weeklyTaps,
            attacks: weeklyAttacks,
            rivalActions: weeklyRivalActions,
            incomeBySource: weeklyIncomeBySource
        )
        weeklyReports.insert(report, at: 0)
        if weeklyReports.count > 2 {
            weeklyReports.removeLast(weeklyReports.count - 2)
        }
        weeklyTaps = 0
        weeklyInfluence = 0
        weeklyAttacks = 0
        weeklyRivalActions = 0
        for key in weeklyIncomeBySource.keys {
            weeklyIncomeBySource[key] = 0
        }
        currentWeekNumber = weekNow
        needsSave = true
    }

    private func trackWeeklyIncome(_ dt: Double) {
        let mult = sectLifeIncomeMultiplier * raidRewardIncomeMultiplier * alchemyIncomeMultiplier
        let parts: [(String, Double)] = [
            ("followers", followerIncomePerSecond * mult),
            ("countries", countryIncomePerSecond * mult),
            ("media", mediaIncomePerSecond * mult),
            ("acolytes", acolyteIncomePerSecond * mult),
        ]
        var touched = false
        for (key, value) in parts where value > 0 {
            weeklyIncomeBySource[key, default: 0] += value * dt
            touched = true
        }
        if touched { needsSave = true }
    }

    // MARK: События и летопись

    private func eventFixedReward(_ factor: Double) -> Double {
        ceil(4 * (1 + 0.06 * Double(eventSystemLevel)) * factor)
    }

    private func eventFixedFollowers(_ factor: Double) -> Double {
        0.5 * (1 + 0.05 * Double(eventSystemLevel)) * factor
    }

    /// Награда события: фиксированная часть по уровню системы плюс
    /// ограниченный процент дохода (не больше 20 секунд дохода за событие).
    private func eventInfluenceReward(fixedFactor: Double, incomeSeconds: Double) -> Double {
        let fixed = eventFixedReward(fixedFactor) * eventRewardMultiplier
        let seconds = min(SideReward.maxIncomeSeconds, incomeSeconds * eventRewardMultiplier)
        return SideReward.influence(fixed: fixed, incomeSeconds: seconds, income: incomePerSecond)
    }

    private func eventFollowerReward(fixedFactor: Double, rateSeconds: Double) -> Double {
        let fixed = eventFixedFollowers(fixedFactor) * eventRewardMultiplier
        let seconds = min(SideReward.maxIncomeSeconds, rateSeconds * eventRewardMultiplier)
        return SideReward.followers(fixed: fixed, rateSeconds: seconds, rate: followersPerSecond)
    }

    private func choice(_ label: String, _ influence: Double, _ followers: Double) -> EventChoice {
        EventChoice(
            label: label,
            influence: influence,
            followersDelta: followers
        )
    }

    private func makeEvent() -> PendingEvent {
        let event = makeBaseEvent()
        guard beyondEventArmed else { return event }
        beyondEventArmed = false
        needsSave = true
        guard event.choices.count >= 2 else { return event }
        let labels = [
            "Ответить тому, кто за пределами",
            "Подчиниться чужому взгляду",
            "Зажечь свечу для Того, кто за пределами",
            "Сделать вид, что не заметил глаза",
        ]
        var choices = event.choices
        let original = choices[1]
        choices[1] = EventChoice(label: labels.randomElement() ?? labels[0],
                                 influence: original.influence,
                                 followersDelta: original.followersDelta)
        addChronicle("Тот, кто за пределами, подменил вариант всплеска «\(event.title)»", icon: "eye.fill")
        return PendingEvent(title: event.title,
                            body: event.body + " По краю кадра кто-то смотрит.",
                            symbol: event.symbol,
                            choices: choices)
    }

    private func makeBaseEvent() -> PendingEvent {
        switch Int.random(in: 0..<8) {
        case 0:
            return PendingEvent(title: "Набег просмотров",
                                body: "Ролик ночной проповеди разлетелся по сети.",
                                symbol: "play.rectangle.fill",
                                choices: [
                                    choice("Закрепить пост",
                                           eventInfluenceReward(fixedFactor: 1.4, incomeSeconds: 1.5),
                                           eventFollowerReward(fixedFactor: 1.5, rateSeconds: 6)),
                                    choice("Продать рекламное место",
                                           eventInfluenceReward(fixedFactor: 2.0, incomeSeconds: 2.5),
                                           -followers * 0.08),
                                ])
        case 1:
            return PendingEvent(title: "Псарня скептиков",
                                body: "Интернет-скептики роются в прошлом секты.",
                                symbol: "eye.slash.fill",
                                choices: [
                                    choice("Выступить с ответом",
                                           eventInfluenceReward(fixedFactor: 1.2, incomeSeconds: 1.5),
                                           -followers * 0.05),
                                    choice("Сделать вид, что не слышали",
                                           -eventInfluenceReward(fixedFactor: 0.5, incomeSeconds: 0.5),
                                           eventFollowerReward(fixedFactor: 1.6, rateSeconds: 7)),
                                ])
        case 2:
            return PendingEvent(title: "Буйство толпы",
                                body: "Толпа любопытных собралась у храма.",
                                symbol: "person.3.fill",
                                choices: [
                                    choice("Открыть двери",
                                           -eventInfluenceReward(fixedFactor: 0.7, incomeSeconds: 0.8),
                                           eventFollowerReward(fixedFactor: 2.0, rateSeconds: 8)),
                                    choice("Запереться и молиться",
                                           eventInfluenceReward(fixedFactor: 1.0, incomeSeconds: 1.2),
                                           eventFollowerReward(fixedFactor: 0.8, rateSeconds: 3)),
                                ])
        case 3:
            return PendingEvent(title: "Репортаж с телеканала",
                                body: "Телеканал снимает репортаж о «странной общине».",
                                symbol: "video.fill",
                                choices: [
                                    choice("Дать интервью",
                                           eventInfluenceReward(fixedFactor: 1.8, incomeSeconds: 2.2),
                                           -followers * 0.06),
                                    choice("Откупиться от эфира",
                                           -eventInfluenceReward(fixedFactor: 0.8, incomeSeconds: 1.0),
                                           eventFollowerReward(fixedFactor: 1.5, rateSeconds: 6)),
                                ])
        case 4:
            return PendingEvent(title: "Чужой культ рядом",
                                body: "По соседству завёлся конкурирующий культ.",
                                symbol: "flame.circle.fill",
                                choices: [
                                    choice("Предать их алтарь огню",
                                           eventInfluenceReward(fixedFactor: 1.5, incomeSeconds: 1.8),
                                           -followers * 0.04),
                                    choice("Переманить паству",
                                           -eventInfluenceReward(fixedFactor: 0.7, incomeSeconds: 0.8),
                                           eventFollowerReward(fixedFactor: 1.8, rateSeconds: 7)),
                                ])
        case 5:
            return PendingEvent(title: "Скандал со звездой",
                                body: "Знаменитость заметили выходящей из храма.",
                                symbol: "star.fill",
                                choices: [
                                    choice("Устроить шоу для прессы",
                                           eventInfluenceReward(fixedFactor: 2.0, incomeSeconds: 2.5),
                                           eventFollowerReward(fixedFactor: 1.6, rateSeconds: 6)),
                                    choice("Скрыть всё",
                                           eventInfluenceReward(fixedFactor: 0.8, incomeSeconds: 1.0),
                                           -followers * 0.02),
                                ])
        case 6:
            return PendingEvent(title: "Вирусный ролик",
                                body: "Кто-то снял ваш обряд на телефон.",
                                symbol: "bolt.fill",
                                choices: [
                                    choice("Подлить масла в огонь",
                                           eventInfluenceReward(fixedFactor: 1.5, incomeSeconds: 1.8),
                                           eventFollowerReward(fixedFactor: 1.8, rateSeconds: 8)),
                                    choice("Требовать удаления",
                                           -eventInfluenceReward(fixedFactor: 0.5, incomeSeconds: 0.6),
                                           eventFollowerReward(fixedFactor: 0.8, rateSeconds: 3)),
                                ])
        default:
            return PendingEvent(title: "Утечка архива",
                                body: "Кто-то выложил внутренние документы секты.",
                                symbol: "doc.text.fill",
                                choices: [
                                    choice("Отрицать всё",
                                           eventInfluenceReward(fixedFactor: 1.2, incomeSeconds: 1.4),
                                           -followers * 0.05),
                                    choice("Покаяться публично",
                                           -eventInfluenceReward(fixedFactor: 0.6, incomeSeconds: 0.7),
                                           eventFollowerReward(fixedFactor: 1.5, rateSeconds: 6)),
                                ])
        }
    }

    func resolveEvent(_ index: Int) {
        guard let event = pendingEvent, event.choices.indices.contains(index) else { return }
        let choice = event.choices[index]
        influence += choice.influence
        totalInfluence += choice.influence
        runInfluence += choice.influence
        weeklyInfluence += choice.influence
        if choice.influence > 0 {
            weeklyIncomeBySource["events", default: 0] += choice.influence
        }
        let delta = choice.followersDelta
        followers = max(0, followers + delta)
        if delta > 0 {
            totalFollowersGained += delta
            peakFollowers = max(peakFollowers, followers)
        }
        pendingEvent = nil
        totalEvents += 1
        needsSave = true

        var parts: [String] = []
        if choice.influence != 0 {
            parts.append("\(choice.influence > 0 ? "+" : "−")\(Fmt.n(abs(choice.influence))) влияния")
        }
        if choice.followersDelta != 0 {
            parts.append("\(choice.followersDelta > 0 ? "+" : "−")\(Fmt.n(abs(choice.followersDelta), decimals: 1)) учеников")
        }
        let result = parts.isEmpty ? "без последствий" : parts.joined(separator: ", ")
        addChronicle("Всплеск: \(event.title) — «\(choice.label)»: \(result)", icon: event.symbol)
        if hapticsOn { Haptics.tapBeat() }
    }

    func addChronicle(_ text: String, icon: String? = nil) {
        chronicle.insert(ChronicleEntry(id: UUID(), date: Date(), text: text, icon: icon), at: 0)
        if chronicle.count > 60 {
            chronicle.removeLast(chronicle.count - 60)
        }
        needsSave = true
    }

    // MARK: События жизни секты

    private func sectEventInfluenceDelta(seconds: Double) -> Double {
        guard seconds != 0 else { return 0 }
        let incomeSeconds = min(SideReward.maxIncomeSeconds, abs(seconds))
        let amount = max(10, ceil(incomePerSecond * incomeSeconds))
        return seconds > 0 ? amount : -amount
    }

    private func spawnSectEvent(now: Date = Date()) {
        let pool = SectLifeEventDef.all.filter { sectPeople.count >= $0.minPeople }
        guard let def = pool.randomElement() else {
            nextSectEventAt = now.addingTimeInterval(Double.random(in: 90...180))
            return
        }
        let deltas = def.choices.map { sectEventInfluenceDelta(seconds: $0.influenceSeconds) }
        pendingSectEvent = PendingSectEvent(id: UUID(), defID: def.id, influenceDeltas: deltas, createdAt: now)
        addChronicle("Событие общины: \(def.title)", icon: def.symbol)
        if hapticsOn { Haptics.tapBeat() }
        needsSave = true
    }

    /// Решение по событию общины. Возвращает текст итога для показа игроку.
    @discardableResult
    func resolveSectEvent(_ choiceIndex: Int) -> String? {
        guard let pending = pendingSectEvent,
              let def = SectLifeEventDef.def(pending.defID),
              def.choices.indices.contains(choiceIndex),
              pending.influenceDeltas.indices.contains(choiceIndex) else { return nil }
        let choice = def.choices[choiceIndex]
        let influenceDelta = pending.influenceDeltas[choiceIndex]
        if influenceDelta < 0, influence < -influenceDelta { return nil }
        let now = Date()
        influence += influenceDelta
        totalInfluence += influenceDelta
        runInfluence += influenceDelta
        weeklyInfluence += influenceDelta
        if influenceDelta > 0 {
            weeklyIncomeBySource["events", default: 0] += influenceDelta
        }
        sectMood = max(0, min(100, sectMood + choice.moodDelta))
        if choice.faithDelta != 0 {
            for i in sectPeople.indices {
                sectPeople[i].faith = max(0, min(100, sectPeople[i].faith + choice.faithDelta))
            }
        }
        sectReputation = max(0, min(100, sectReputation + choice.reputationDelta))
        if let boost = choice.boost {
            sectEventBoost = SectEventBoost(id: UUID(), title: boost.title, symbol: boost.symbol,
                                            incomeMultiplier: boost.incomeMultiplier,
                                            trainingMultiplier: boost.trainingMultiplier,
                                            endsAt: now.addingTimeInterval(boost.duration))
        }
        var parts: [String] = []
        if choice.moodDelta != 0 { parts.append("настроение \(signedDelta(choice.moodDelta))") }
        if choice.faithDelta != 0 { parts.append("вера \(signedDelta(choice.faithDelta))") }
        if influenceDelta != 0 {
            parts.append("\(influenceDelta > 0 ? "+" : "−")\(Fmt.n(abs(influenceDelta))) влияния")
        }
        if choice.reputationDelta != 0 { parts.append("репутация \(signedDelta(choice.reputationDelta))") }
        if let boost = choice.boost {
            parts.append("бонус «\(boost.title)» на \(Fmt.duration(boost.duration))")
        }
        let summary = parts.isEmpty ? "без последствий" : parts.joined(separator: ", ")
        let resultText = "\(choice.resultText) (\(summary))"
        pendingSectEvent = nil
        nextSectEventAt = now.addingTimeInterval(Double.random(in: 180...360))
        addChronicle("Событие общины: \(def.title) — «\(choice.label)»: \(resultText)", icon: def.symbol)
        needsSave = true
        let positive = choice.moodDelta + choice.faithDelta + choice.reputationDelta >= 0
        if effectsOn && positive { SoundManager.shared.playBell() }
        if hapticsOn {
            if positive { Haptics.success() } else { Haptics.warning() }
        }
        return resultText
    }

    private func signedDelta(_ value: Double) -> String {
        "\(value > 0 ? "+" : "−")\(Int(abs(value).rounded()))"
    }

    private func refreshSectLife(dt: Double, now: Date = Date()) {
        var changed = false
        if let boost = sectEventBoost, boost.endsAt <= now {
            sectEventBoost = nil
            addChronicle("Бонус общины «\(boost.title)» закончился", icon: boost.symbol)
            changed = true
        }
        if sectPeople.isEmpty {
            let diff = 50 - sectMood
            if abs(diff) > 0.05 {
                let step = min(abs(diff), dt * 0.05)
                sectMood = max(0, min(100, sectMood + (diff > 0 ? step : -step)))
            }
        } else {
            let natural = SectLifeInfo.naturalMood(people: sectPeople, hasSplit: communitySplit != nil)
            let diff = natural - sectMood
            if abs(diff) > 0.05 {
                let step = min(abs(diff), dt * 0.02)
                sectMood = max(0, min(100, sectMood + (diff > 0 ? step : -step)))
            }
        }
        if pendingSectEvent == nil, now >= nextSectEventAt {
            if sectPeople.isEmpty {
                nextSectEventAt = now.addingTimeInterval(Double.random(in: 90...180))
            } else {
                spawnSectEvent(now: now)
                changed = true
            }
        }
        if now >= nextMoodLeaveCheckAt {
            // Люди покидают секту редко: раз в 5–10 минут и лишь при упавшем духе.
            nextMoodLeaveCheckAt = now.addingTimeInterval(Double.random(in: 300...600))
            if !sectPeople.isEmpty {
                let lowPressure = max(0, (50 - communityMood) / 50) * 0.03
                let chance = min(0.08, 0.003 + lowPressure)
                if Double.random(in: 0..<1) < chance,
                   let leaver = sectPeople.min(by: { $0.faith < $1.faith }),
                   leaver.faith < 35 {
                    let leaverID = leaver.id
                    sectPeople.removeAll { $0.id == leaverID }
                    activeAffairs.removeAll { $0.personID == leaverID }
                    activeTrainings.removeAll { $0.personID == leaverID }
                    positionAssignments = positionAssignments.filter { $0.value != leaverID }
                    sectMood = max(0, sectMood - 4)
                    addChronicle("Настроение общины давит: \(leaver.name) покидает секту", icon: "person.fill.xmark")
                    changed = true
                }
            }
        }
        if changed { needsSave = true }
    }

    // MARK: Достижения

    @MainActor
    func achievementStatValue(_ stat: AchievementStat, param: String?) -> Double {
        switch stat {
        case .taps: return Double(totalTaps)
        case .tapValue: return tapValue
        case .followersPerTap: return followersPerTap
        case .rituals: return Double(totalRituals)
        case .followers: return followers
        case .followersPerSecond: return followersPerSecond
        case .followersGained: return totalFollowersGained
        case .acolytes: return Double(acolytes)
        case .sectPeople: return Double(sectPeople.count)
        case .countries: return Double(ownedCountries.count)
        case .capturedCountries: return Double(capturedCountryCount)
        case .spheresBought: return Double(totalSpheresBought)
        case .branches: return Double(branches.values.reduce(0, +))
        case .missionsDone: return Double(missionCompletedCountries.count)
        case .cathedralsBuilt: return Double(CathedralDef.all.filter { isCathedralBuilt($0.countryID) }.count)
        case .raidWins: return Double(totalRaidsWon)
        case .raidDefeated: return Double(totalRaidsDefeated)
        case .trophies: return Double(raidTrophies)
        case .raidPower: return raidPower
        case .raidUniqueRewards: return Double(claimedRaidRewards.count)
        case .dossierAgents: return Double(dossierAgents.values.reduce(0, +))
        case .essence: return Double(abyssEssence)
        case .abyssBlessings: return Double(abyssBlessings.count)
        case .abyssFloors: return Double(abyssTrialCycle * 5 + abyssTrialFloor)
        case .abyssCycles: return Double(abyssTrialCycle)
        case .familiarLevels: return Double(familiarLevels.values.reduce(0, +))
        case .relics: return Double(collectedRelics.count)
        case .shrines: return Double(shrineInventory.keys.count)
        case .reliquaryFilled: return Double(reliquarySlots.compactMap { $0 }.count)
        case .shrineUpgrades: return Double(shrineUpgrades.values.reduce(0, +))
        case .cryptLevels: return Double(cryptLevels.values.reduce(0, +))
        case .rebirths: return Double(rebirths)
        case .seals: return Double(seals)
        case .prestigeLevels: return Double(prestigeLevels.values.reduce(0, +))
        case .sectLimit: return Double(sectPeopleLimit)
        case .legates: return Double(legatesHired)
        case .totalInfluence: return totalInfluence
        case .runInfluence: return runInfluence
        case .income: return incomePerSecond
        case .buildingsDone: return Double(completedBuildings.count)
        case .orderLevels: return Double(orderLevels.values.reduce(0, +))
        case .mediaReach: return mediaReach
        case .mediaLevels: return Double(mediaLevels.values.reduce(0, +))
        case .mediaOwned: return Double(mediaLevels.values.filter { $0 > 0 }.count)
        case .starLevels: return Double(starsTotalLevels)
        case .mediaBoost: return mediaBoost
        case .events: return Double(totalEvents)
        case .playSeconds: return playSeconds
        case .themesUnlocked: return Double(unlockedThemeCount)
        case .themeUnlocked:
            guard let raw = param, let t = GameTheme(rawValue: raw) else { return 0 }
            return themeUnlocked(t) ? 1 : 0
        case .themeSelected:
            return theme.rawValue == param ? 1 : 0
        case .counter:
            return Double(achievementCounter(param ?? ""))
        case .beyondInterventions: return Double(beyondInterventionsCount)
        case .beyondWhispers: return Double(beyondWhisperCount)
        case .beyondAccepted: return Double(beyondAcceptedSigns)
        case .beyondTurnedAway: return Double(beyondTurnedAway)
        case .beyondVisits: return Double(beyondVisitHistory.count)
        case .beyondAttention: return beyondAttention
        }
    }

    func achievementDef(_ id: String) -> AchievementDef? {
        AchievementCatalog.def(id)
    }

    func achievementClaimed(_ id: String) -> Bool {
        claimedAchievements.contains(id)
    }

    @MainActor
    func achievementMet(_ id: String) -> Bool {
        guard let def = AchievementCatalog.def(id) else { return false }
        return def.isMet(self)
    }

    func achievementCounter(_ key: String) -> Int {
        achievementCounters[key] ?? 0
    }

    func bumpAchievementCounter(_ key: String, by: Int = 1) {
        guard by != 0 else { return }
        achievementCounters[key, default: 0] += by
        needsSave = true
    }

    func achievementRewardClaimed(_ category: AchievementCategory) -> Bool {
        claimedAchievementCategoryRewards.contains(category)
    }

    func canClaimAchievementCategoryReward(_ category: AchievementCategory) -> Bool {
        guard !claimedAchievementCategoryRewards.contains(category) else { return false }
        let defs = AchievementCatalog.defs(in: category)
        guard !defs.isEmpty else { return false }
        return defs.allSatisfy { claimedAchievements.contains($0.id) }
    }

    var achievementTitles: [String] {
        AchievementCategory.allCases
            .filter { claimedAchievementCategoryRewards.contains($0) }
            .map { AchievementCatalog.categoryDef($0).rewardTitle }
    }

    var achievementBadges: [AchievementCategoryDef] {
        AchievementCategory.allCases
            .filter { claimedAchievementCategoryRewards.contains($0) }
            .map { AchievementCatalog.categoryDef($0) }
    }

    var achievementActiveTitle: String? {
        achievementTitles.last
    }

    @MainActor
    private func applyAchievementReward(_ reward: AchievementReward) {
        if reward.influence > 0 {
            influence += reward.influence
            totalInfluence += reward.influence
            runInfluence += reward.influence
            weeklyInfluence += reward.influence
            weeklyIncomeBySource["achievements", default: 0] += reward.influence
        }
        if reward.followers > 0 {
            followers += reward.followers
            totalFollowersGained += reward.followers
            peakFollowers = max(peakFollowers, followers)
        }
        if reward.usdt > 0 {
            usdt += reward.usdt
        }
        if let raw = reward.relicID, let relic = RelicID(rawValue: raw) {
            collectedRelics.insert(relic)
        }
    }

    @discardableResult
    @MainActor
    func claimAchievement(_ id: String) -> Bool {
        guard let def = AchievementCatalog.def(id),
              !claimedAchievements.contains(id),
              def.isMet(self)
        else { return false }
        claimedAchievements.insert(id)
        applyAchievementReward(def.reward)
        needsSave = true
        addChronicle("Достижение: \(def.name) — \(def.reward.text)", icon: "star.fill")
        if hapticsOn { Haptics.success() }
        return true
    }

    @discardableResult
    @MainActor
    func claimAchievementCategoryReward(_ category: AchievementCategory) -> Bool {
        guard canClaimAchievementCategoryReward(category) else { return false }
        let cdef = AchievementCatalog.categoryDef(category)
        claimedAchievementCategoryRewards.insert(category)
        applyAchievementReward(cdef.reward)
        needsSave = true
        addChronicle("Категория достижений «\(cdef.title)» пройдена: \(cdef.reward.text), титул «\(cdef.rewardTitle)», значок «\(cdef.rewardBadgeName)»", icon: cdef.symbol)
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return true
    }

    func grantFoolReward(_ reward: FoolReward) {
        switch reward.kind {
        case .influence:
            let amount = Double(reward.amount)
            influence += amount
            totalInfluence += amount
            runInfluence += amount
            weeklyInfluence += amount
            weeklyIncomeBySource["events", default: 0] += amount
        case .followers:
            let amount = Double(reward.amount)
            followers += amount
            totalFollowersGained += amount
            peakFollowers = max(peakFollowers, followers)
        case .usdt:
            usdt += Double(reward.amount)
        }
        needsSave = true
    }

    // MARK: Уведомления-награды

    /// Проверяет, не пора ли показать новое уведомление с наградой.
    /// Офлайн можно накопить до двух предложений, в игре — по одному за раз.
    func refreshRewardOffers(now: Date = Date(), offline: Bool = false) {
        guard now >= nextRewardOfferAt else { return }
        let limit = offline ? RewardOfferRule.maxOfflineOffers : 1
        var made = 0
        while rewardOffers.count < RewardOfferRule.maxOffers, made < limit {
            guard let offer = makeRewardOffer(now: now) else { break }
            rewardOffers.append(offer)
            made += 1
        }
        nextRewardOfferAt = now.addingTimeInterval(RewardOfferRule.nextInterval())
        if made > 0 { needsSave = true }
    }

    private func makeRewardOffer(now: Date) -> RewardOffer? {
        var pool: [(RewardOfferKind, Double)] = [
            (.influence, 26), (.usdt, 22), (.followers, 18),
            (.tapBoost, 12), (.incomeBoost, 12), (.relic, 10),
        ]
        if uncollectedRelicIDs.isEmpty { pool.removeAll { $0.0 == .relic } }
        let total = pool.reduce(0.0) { $0 + $1.1 }
        var roll = Double.random(in: 0..<total)
        var kind = RewardOfferKind.influence
        for entry in pool {
            roll -= entry.1
            if roll < 0 { kind = entry.0; break }
        }
        switch kind {
        case .influence:
            let gain = SideReward.influence(fixed: ceil(60 * (1 + Double(sectRankIndex))),
                                            incomeSeconds: 90, income: incomePerSecond) * 1.5
            return RewardOffer(kind: .influence, amount: max(50, ceil(gain)), createdAt: now)
        case .usdt:
            let gain = max(6, ceil(incomePerSecond * 150))
            return RewardOffer(kind: .usdt, amount: gain, createdAt: now)
        case .followers:
            let gain = max(4, ceil(followers * 0.12), followersPerSecond * 180)
            return RewardOffer(kind: .followers, amount: ceil(gain), createdAt: now)
        case .relic:
            guard let relic = uncollectedRelicIDs.randomElement() else { return nil }
            return RewardOffer(kind: .relic, amount: 0, payload: relic.rawValue, createdAt: now)
        case .tapBoost, .incomeBoost:
            return RewardOffer(kind: kind, amount: RewardOfferRule.boostDuration, createdAt: now)
        case .sectFaith:
            return nil
        case .elixir:
            return nil
        }
    }

    private var uncollectedRelicIDs: [RelicID] {
        RelicID.allCases.filter { $0 != .worldCrown && !collectedRelics.contains($0) }
    }

    func rewardOfferRemaining(_ kind: RewardOfferKind, now: Date = Date()) -> TimeInterval {
        switch kind {
        case .tapBoost: return max(0, (rewardTapBoostEnds ?? .distantPast).timeIntervalSince(now))
        case .incomeBoost: return max(0, (rewardIncomeBoostEnds ?? .distantPast).timeIntervalSince(now))
        default: return 0
        }
    }

    @discardableResult
    func claimRewardOffer(_ id: UUID, now: Date = Date()) -> Bool {
        guard let index = rewardOffers.firstIndex(where: { $0.id == id }) else { return false }
        let offer = rewardOffers.remove(at: index)
        switch offer.kind {
        case .influence:
            let gain = offer.amount
            influence += gain
            totalInfluence += gain
            runInfluence += gain
            weeklyInfluence += gain
            weeklyIncomeBySource["rewards", default: 0] += gain
        case .usdt:
            usdt += offer.amount
        case .followers:
            followers += offer.amount
            totalFollowersGained += offer.amount
            peakFollowers = max(peakFollowers, followers)
        case .relic:
            if let raw = offer.payload, let relic = RelicID(rawValue: raw) {
                collectedRelics.insert(relic)
            }
        case .tapBoost:
            let end = now.addingTimeInterval(offer.amount)
            rewardTapBoostEnds = max(rewardTapBoostEnds ?? .distantPast, end)
        case .incomeBoost:
            let end = now.addingTimeInterval(offer.amount)
            rewardIncomeBoostEnds = max(rewardIncomeBoostEnds ?? .distantPast, end)
        case .sectFaith:
            let excluded = offer.payload.flatMap { UUID(uuidString: $0) }
            for index in sectPeople.indices where sectPeople[index].id != excluded {
                sectPeople[index].faith = min(100, sectPeople[index].faith + offer.amount)
            }
        case .elixir:
            if let def = offer.elixir {
                applyElixir(def, now: now)
            }
        }
        needsSave = true
        addChronicle("Награда получена: «\(offer.title)» — \(offer.detail)", icon: offer.symbol)
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return true
    }

    // MARK: Алхимическая лаборатория

    var alchemySlotCount: Int { alchemySecondSlotUnlocked ? AlchemyRule.slots : 1 }

    var alchemyTapActive: Bool { (alchemyTapBoostEnds ?? .distantPast) > Date() }
    var alchemyIncomeActive: Bool { (alchemyIncomeBoostEnds ?? .distantPast) > Date() }
    var alchemyFaithActive: Bool { (alchemyFaithBoostEnds ?? .distantPast) > Date() }
    var alchemyTapRemaining: TimeInterval { max(0, (alchemyTapBoostEnds ?? .distantPast).timeIntervalSinceNow) }
    var alchemyIncomeRemaining: TimeInterval { max(0, (alchemyIncomeBoostEnds ?? .distantPast).timeIntervalSinceNow) }
    var alchemyFaithRemaining: TimeInterval { max(0, (alchemyFaithBoostEnds ?? .distantPast).timeIntervalSinceNow) }
    var alchemyTapMultiplier: Double { alchemyTapActive ? 3.0 : 1.0 }
    var alchemyIncomeMultiplier: Double { alchemyIncomeActive ? 2.0 : 1.0 }
    var alchemyFaithMultiplier: Double { alchemyFaithActive ? 2.0 : 1.0 }

    func alchemySlotUnlocked(_ slot: Int) -> Bool {
        slot == 0 || alchemySecondSlotUnlocked
    }

    func alchemyBrew(in slot: Int) -> AlchemyBrew? {
        alchemyBrews.first(where: { $0.slot == slot })
    }

    func canAffordAlchemy(_ id: AlchemyElixirID) -> Bool {
        switch id.priceKind {
        case .usdt: return usdt >= id.price
        case .influence: return influence >= id.price
        }
    }

    func canUnlockAlchemySecondSlot() -> Bool {
        !alchemySecondSlotUnlocked && usdt >= AlchemyRule.secondSlotCost
    }

    @discardableResult
    func unlockAlchemySecondSlot() -> Bool {
        guard canUnlockAlchemySecondSlot() else { return false }
        usdt -= AlchemyRule.secondSlotCost
        alchemySecondSlotUnlocked = true
        needsSave = true
        addChronicle("Алхимическая лаборатория: открыт второй слот варки", icon: "testtube.2")
        if hapticsOn { Haptics.purchase() }
        return true
    }

    func canStartAlchemy(_ id: AlchemyElixirID, slot: Int) -> Bool {
        guard alchemySlotUnlocked(slot), alchemyBrew(in: slot) == nil else { return false }
        return canAffordAlchemy(id)
    }

    @discardableResult
    func startAlchemy(_ id: AlchemyElixirID, slot: Int, now: Date = Date()) -> Bool {
        guard canStartAlchemy(id, slot: slot) else { return false }
        switch id.priceKind {
        case .usdt: usdt -= id.price
        case .influence: influence -= id.price
        }
        alchemyBrews.append(AlchemyBrew(slot: slot, elixir: id,
                                        startedAt: now,
                                        endsAt: now.addingTimeInterval(id.brewDuration)))
        needsSave = true
        addChronicle("В лаборатории начата варка: «\(id.name)»", icon: id.symbol)
        if hapticsOn { Haptics.purchase() }
        return true
    }

    /// Завершает варки, срок которых уже вышел (в том числе офлайн), и кладёт
    /// готовый эликсир в очередь уведомлений с кнопкой «Забрать».
    func refreshAlchemy(now: Date = Date()) {
        guard !alchemyBrews.isEmpty else { return }
        let due = alchemyBrews.filter { now >= $0.endsAt }.sorted { $0.endsAt < $1.endsAt }
        guard !due.isEmpty else { return }
        alchemyBrews.removeAll { now >= $0.endsAt }
        for brew in due {
            enqueueRewardOffer(RewardOffer(kind: .elixir, amount: 0,
                                           payload: brew.elixir.rawValue, createdAt: now))
            addChronicle("Эликсир готов: «\(brew.name)» — забери в уведомлении", icon: brew.symbol)
        }
        needsSave = true
        if hapticsOn { Haptics.success() }
    }

    private func applyElixir(_ id: AlchemyElixirID, now: Date) {
        switch id {
        case .fury:
            alchemyTapBoostEnds = max(alchemyTapBoostEnds ?? .distantPast,
                                      now.addingTimeInterval(id.effectDuration))
        case .treasury:
            alchemyIncomeBoostEnds = max(alchemyIncomeBoostEnds ?? .distantPast,
                                         now.addingTimeInterval(id.effectDuration))
        case .faith:
            alchemyFaithBoostEnds = max(alchemyFaithBoostEnds ?? .distantPast,
                                        now.addingTimeInterval(id.effectDuration))
        case .devotion:
            for index in sectPeople.indices {
                sectPeople[index].loyalty = min(100, sectPeople[index].cardLoyalty + AlchemyRule.loyaltyGain)
            }
        }
    }

    // MARK: Живой храм

    func livingTempleCooldownRemaining(_ key: String, now: Date = Date()) -> TimeInterval {
        guard let until = livingTempleCooldowns[key] else { return 0 }
        return max(0, until.timeIntervalSince(now))
    }

    /// Человек в поручении: его нет в храме, пока он не вернётся.
    func livingTemplePersonIsAway(_ personID: UUID) -> Bool {
        assignment(for: personID) != nil
    }

    func canLivingTempleTalk(_ personID: UUID, now: Date = Date()) -> Bool {
        sectPeople.contains(where: { $0.id == personID })
            && !livingTemplePersonIsAway(personID)
            && livingTempleCooldownRemaining(LivingTempleRule.talkKey(personID), now: now) <= 0
    }

    func canLivingTempleTeach(_ personID: UUID, now: Date = Date()) -> Bool {
        sectPeople.contains(where: { $0.id == personID })
            && !livingTemplePersonIsAway(personID)
            && livingTempleCooldownRemaining(LivingTempleRule.teachKey(personID), now: now) <= 0
    }

    func canLivingTempleLightCandles(now: Date = Date()) -> Bool {
        !sectPeople.isEmpty && livingTempleCooldownRemaining(LivingTempleRule.candlesKey, now: now) <= 0
    }

    /// Разговор с человеком из храма: возвращает отклик для интерфейса.
    @discardableResult
    func livingTempleTalk(_ personID: UUID, now: Date = Date()) -> String? {
        guard canLivingTempleTalk(personID, now: now),
              let index = sectPeople.firstIndex(where: { $0.id == personID }) else { return nil }
        let name = sectPeople[index].name
        sectPeople[index].loyalty = min(100, sectPeople[index].cardLoyalty + LivingTempleRule.talkLoyaltyGain)
        sectPeople[index].faith = min(100, sectPeople[index].faith + LivingTempleRule.talkFaithGain)
        livingTempleCooldowns[LivingTempleRule.talkKey(personID)] = now.addingTimeInterval(LivingTempleRule.talkCooldown)
        needsSave = true
        if hapticsOn { Haptics.tapBeat() }
        return "\(name) выслушан(а): преданность +\(Int(LivingTempleRule.talkLoyaltyGain)), вера +\(Int(LivingTempleRule.talkFaithGain))."
    }

    /// Наставление: укрепляет веру, но реже разговора.
    @discardableResult
    func livingTempleTeach(_ personID: UUID, now: Date = Date()) -> String? {
        guard canLivingTempleTeach(personID, now: now),
              let index = sectPeople.firstIndex(where: { $0.id == personID }) else { return nil }
        let name = sectPeople[index].name
        sectPeople[index].faith = min(100, sectPeople[index].faith + LivingTempleRule.teachFaithGain)
        livingTempleCooldowns[LivingTempleRule.teachKey(personID)] = now.addingTimeInterval(LivingTempleRule.teachCooldown)
        needsSave = true
        if hapticsOn { Haptics.success() }
        return "\(name) получил(а) наставление: вера +\(Int(LivingTempleRule.teachFaithGain))."
    }

    /// Свечи перед алтарём: поднимают дух общины и веру каждого.
    @discardableResult
    func livingTempleLightCandles(now: Date = Date()) -> String? {
        guard canLivingTempleLightCandles(now: now) else { return nil }
        sectMood = max(0, min(100, sectMood + LivingTempleRule.candlesMoodGain))
        for index in sectPeople.indices {
            sectPeople[index].faith = max(0, min(100, sectPeople[index].faith + LivingTempleRule.candlesFaithGain))
        }
        livingTempleCooldowns[LivingTempleRule.candlesKey] = now.addingTimeInterval(LivingTempleRule.candlesCooldown)
        needsSave = true
        if hapticsOn { Haptics.success() }
        if effectsOn { SoundManager.shared.playBell() }
        return "Свечи зажжены: настроение общины +\(Int(LivingTempleRule.candlesMoodGain)), вера всех +\(Int(LivingTempleRule.candlesFaithGain))."
    }

    func markLivingTempleVisited(now: Date = Date()) {
        livingTempleLastVisit = now
        needsSave = true
    }

    /// Записи летописи после прошлого визита в храм — для сводки «Пока тебя не было».
    func livingTempleDigest(since date: Date) -> [ChronicleEntry] {
        Array(chronicle.filter { $0.date > date }.prefix(5))
    }

    /// Пересобирает сводку наблюдений по настоящему состоянию секты.
    /// Существующие записи сохраняют id и дату, чтобы список не дёргался.
    func observeLivingTemple(now: Date = Date()) {
        var active: [LivingTempleNote] = []
        let peopleByID = Dictionary(sectPeople.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

        for person in sectPeople {
            if person.faith < 30 {
                active.append(LivingTempleNote(key: "faith_\(person.id.uuidString)", icon: "flame.fill",
                                               text: "\(person.name) теряет веру: \(Int(person.faith.rounded()))% — сомневается и может уйти",
                                               personID: person.id))
            }
            if person.cardLoyalty < 35 {
                active.append(LivingTempleNote(key: "loyalty_\(person.id.uuidString)", icon: "heart.fill",
                                               text: "\(person.name) охладел к Пакту: преданность \(Int(person.cardLoyalty.rounded()))%",
                                               personID: person.id))
            }
        }
        for affair in activeAffairs {
            guard let person = peopleByID[affair.personID] else { continue }
            let title = affair.kind.content(for: person, cost: affair.cost).title
            active.append(LivingTempleNote(key: "affair_\(affair.id.uuidString)", icon: "eye.fill",
                                           text: "\(person.name): личное дело «\(title)» ждёт твоего решения",
                                           personID: person.id))
        }
        for training in activeTrainings {
            guard let person = peopleByID[training.personID] else { continue }
            active.append(LivingTempleNote(key: "training_\(training.id.uuidString)", icon: "book.fill",
                                           text: "\(person.name) обучается: \(training.title) — осталось \(Fmt.duration(training.remaining(now: now)))",
                                           personID: person.id))
        }
        for assignment in sectAssignments where assignment.remaining(now: now) > 0 {
            active.append(LivingTempleNote(key: "assignment_\(assignment.id.uuidString)", icon: assignment.symbol,
                                           text: "\(assignment.personName) в поручении «\(assignment.title)» — вернётся через \(Fmt.duration(assignment.remaining(now: now)))",
                                           personID: assignment.personID))
        }
        let newestRelationships = relationships.sorted { $0.since > $1.since }.prefix(5)
        for relationship in newestRelationships {
            let a = peopleByID[relationship.personA]?.name ?? "Кто-то"
            let b = peopleByID[relationship.personB]?.name ?? "Кто-то"
            let text: String
            switch relationship.kind {
            case .friendship: text = "\(a) и \(b) сдружились: вместе держат веру крепче"
            case .rivalry: text = "\(a) и \(b) враждуют: \(relationship.kind.detail.lowercased())"
            case .mentorship: text = "\(a) наставляет \(b): учёба идёт быстрее"
            }
            active.append(LivingTempleNote(key: "rel_\(relationship.id.uuidString)", icon: relationship.kind.symbol,
                                           text: text, personID: relationship.personB))
        }
        for brew in alchemyBrews.prefix(3) where brew.remaining(now: now) > 0 {
            active.append(LivingTempleNote(key: "brew_\(brew.id.uuidString)", icon: brew.symbol,
                                           text: "В лаборатории варится «\(brew.name)» — готово через \(Fmt.duration(brew.remaining(now: now)))"))
        }
        let buildingStarts = buildingStartDates.sorted { $0.value < $1.value }.prefix(3)
        for (id, startedAt) in buildingStarts {
            guard let def = BuildingDef.def(id) else { continue }
            let progress = def.progressState(startedAt: startedAt, now: now)
            guard !progress.isComplete else { continue }
            active.append(LivingTempleNote(key: "build_\(id)", icon: "hammer.fill",
                                           text: "Идёт стройка: \(def.name) — \(Int((progress.totalFraction * 100).rounded()))%"))
        }

        var merged: [LivingTempleNote] = []
        var used = Set<UUID>()
        for note in active {
            if let existing = livingTempleNotes.first(where: { $0.key == note.key && !used.contains($0.id) }) {
                var updated = existing
                updated.icon = note.icon
                updated.text = note.text
                used.insert(existing.id)
                merged.append(updated)
            } else {
                merged.append(note)
            }
        }
        let result = Array(merged.prefix(LivingTempleRule.maxNotes))
        if result != livingTempleNotes {
            livingTempleNotes = result
            needsSave = true
        }
        if livingTempleCooldowns.contains(where: { $0.value <= now }) {
            livingTempleCooldowns = livingTempleCooldowns.filter { $0.value > now }
        }
    }

    // MARK: Скины персонажей

    var selectedLeader: CharacterRosterEntry { CharacterCatalog.leaderEntry(selectedLeaderID) }
    var selectedLeaderSkin: CharacterSkinDef {
        CharacterCatalog.leaderSkin(leaderID: selectedLeaderID, skinID: selectedLeaderSkinID)
    }

    @discardableResult
    func selectLeader(id: String, skinID: String?) -> Bool {
        guard let entry = CharacterCatalog.leaders.first(where: { $0.id == id }) else { return false }
        selectedLeaderID = entry.id
        selectedLeaderSkinID = CharacterCatalog.skin(skinID, in: entry.skins).id
        needsSave = true
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    func durakSkin(for opponentID: String) -> CharacterSkinDef {
        let skins = CharacterCatalog.durakSkins(for: opponentID)
        return CharacterCatalog.skin(foolProfile.opponentSkins?[opponentID], in: skins)
    }

    @discardableResult
    func setDurakSkin(opponentID: String, skinID: String) -> Bool {
        guard FoolCharacter.def(opponentID) != nil else { return false }
        let skin = CharacterCatalog.skin(skinID, in: CharacterCatalog.durakSkins(for: opponentID))
        var profile = foolProfile
        var map = profile.opponentSkins ?? [:]
        map[opponentID] = skin.id
        profile.opponentSkins = map
        foolProfile = profile
        needsSave = true
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    @discardableResult
    func setPersonSkin(_ personID: UUID, skinID: String) -> Bool {
        guard let index = sectPeople.firstIndex(where: { $0.id == personID }) else { return false }
        let skin = CharacterCatalog.skin(skinID, in: CharacterCatalog.sectSkins(for: sectPeople[index]))
        sectPeople[index].skinID = skin.id
        needsSave = true
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    // MARK: Действия

    func tap() {
        let gained = tapValue
        influence += gained
        totalInfluence += gained
        runInfluence += gained
        let f = followersPerTap
        followers += f
        if f > 0 {
            totalFollowersGained += f
            peakFollowers = max(peakFollowers, followers)
        }
        totalTaps += 1
        weeklyTaps += 1
        weeklyInfluence += gained
        weeklyIncomeBySource["taps", default: 0] += gained
        needsSave = true
        noteBeyondActivity(0.03)
        if hapticsOn { Haptics.tapBeat() }
    }

    func tick(_ dt: Double) {
        pruneExpired()
        let currentIncome = incomePerSecond
        let inc = currentIncome * dt
        if inc > 0 {
            usdt += inc
            needsSave = true
        }
        let followersRate = followersPerSecond
        let f = followersRate * dt
        if f > 0 {
            followers += f
            totalFollowersGained += f
            peakFollowers = max(peakFollowers, followers)
            needsSave = true
        }
        playSeconds += dt
        let passiveInfluence = passiveInfluencePerSecond * dt
        if passiveInfluence > 0 {
            influence += passiveInfluence
            totalInfluence += passiveInfluence
            runInfluence += passiveInfluence
            weeklyInfluence += passiveInfluence
            needsSave = true
        }
        if currentIncome > bestIncome { bestIncome = currentIncome }
        if followers > peakFollowers { peakFollowers = followers }
        trackWeeklyIncome(dt)
        simulateLegates()
        refreshFestival()
        refreshBroadcast()
        refreshPilgrimages()
        refreshHeresies()
        refreshPeople(dt: dt)
        refreshPersonalAffairs()
        refreshRelationships()
        refreshPositionAssignments()
        refreshTrainings()
        refreshAssignments()
        refreshAlchemy()
        refreshSectLife(dt: dt)
        refreshBlackMarketDay()
        refreshOmens()
        refreshSacrifices()
        refreshMissions()
        refreshBuildings()
        refreshBranchStructures()
        checkWeekRollover()
        simulateBeyond(dt: dt)
        refreshRewardOffers(now: Date())
        themeCheckTicks += 1
        if themeCheckTicks >= 4 {
            themeCheckTicks = 0
            refreshThemes(announce: true)
        }
        badgeRefreshTicks += 1
        if badgeRefreshTicks >= 4 {
            badgeRefreshTicks = 0
            refreshBadges()
        }
        ticksSinceSave += 1
        if needsSave && ticksSinceSave >= 20 {
            ticksSinceSave = 0
            save()
        }

        let now = Date()
        if followersRate > 0 {
            if pendingEvent == nil && now >= nextEventAt {
                pendingEvent = makeEvent()
                nextEventAt = now + Double.random(in: 150...300) * eventIntervalMultiplier
                if effectsOn { SoundManager.shared.playBell() }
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
        usdt = 0
        followers = 0
        totalInfluence = 0
        totalTaps = 0
        levels = [:]
        cachedUpgradeTotals = nil
        upgradeCooldowns = [:]
        ritualEnds = [:]
        cooldownEnds = [:]
        ownedCountries = []
        branches = [:]
        sphereSegments = [:]
        collectedRelics = []
        seals = 0
        prestigeLevels = [:]
        rebirths = 0
        runInfluence = 0
        channelLevels = [:]
        acolytes = 0
        mediaLevels = [:]
        starLevels = [:]
        offlineGains = nil
        pendingEvent = nil
        chronicle = []
        claimedAchievements = []
        claimedAchievementCategoryRewards = []
        achievementCounters = [:]
        badgeSeen = [:]
        badgeSignalsCache = [:]
        badgeCounts = [:]
        badgeRefreshTicks = 0
        foolProfile = FoolProfile()
        foolMatch = nil
        foolDaily = nil
        rivalInfluence = 0
        rivalWavePower = 0
        rivalFeed = []
        attackBoostEnds = nil
        rivalArchetype = .prophets
        rivalStartBoostUntil = nil
        crusadeStep = 0
        crusadeBoostEnds = nil
        crusadeBoostValue = nil
        rivalStunnedUntil = nil
        weeklyTaps = 0
        weeklyInfluence = 0
        weeklyAttacks = 0
        weeklyRivalActions = 0
        weeklyIncomeBySource = Self.emptyWeeklySources()
        currentWeekNumber = 0
        weeklyReports = []
        finaleUnlocked = false
        totalFollowersGained = 0
        totalRituals = 0
        totalEvents = 0
        totalRaidsWon = 0
        totalRaidsLost = 0
        totalRaidsDefeated = 0
        totalSpheresBought = 0
        playSeconds = 0
        offlineInfluenceTotal = 0
        bestIncome = 0
        peakFollowers = 0
        raidTargets = [:]
        raidCooldowns = [:]
        raidTrophies = 0
        claimedRaidRewards = []
        sectCurses = [:]
        clearLegates()
        borderGuards = [:]
        borderGuardEnds = [:]
        abyssEssence = 0
        abyssBlessings = []
        pilgrimages = [:]
        vaticanPhase = 0
        vaticanCompletions = 0
        vaticanCooldownEnds = nil
        heresyCases = []
        heresyPenalties = [:]
        nextHeresyAt = Date().addingTimeInterval(90)
        heresyInvestigators = 0
        nextInvestigatorRaidAt = nil
        pactPowerCooldowns = [:]
        pactBlessingEnds = nil
        blackMarketPurchased = []
        blackMarketIncomeEnds = nil
        blackMarketRaidEnds = nil
        blackMarketDay = 0
        omenOffer = []
        omenChosen = nil
        omenIncomeEnds = nil
        omenTapEnds = nil
        omenDay = -1
        sacrificeOfferedToday = nil
        sacrificeGiftToday = nil
        sacrificeBoosts = [:]
        sacrificeBonuses = [:]
        sacrificeDay = -1
        beyondAttention = 0
        beyondIncomeFactor = 1.0
        beyondIncomeEnds = nil
        beyondDistortionKind = nil
        beyondDistortionEnds = nil
        beyondEventArmed = false
        beyondVisit = nil
        beyondVisitHistory = []
        beyondAcceptedSigns = 0
        beyondTurnedAway = 0
        beyondWhisperCount = 0
        beyondInterventionsCount = 0
        nextBeyondCheckAt = Date().addingTimeInterval(30)
        beyondLastActivityAt = Date()
        abyssTrialCycle = 0
        abyssTrialFloor = 0
        missions = []
        missionCompletedCountries = []
        reliquarySlots = Array(repeating: nil, count: ReliquaryRule.slotCount)
        shrineInventory = [:]
        shrineUpgrades = [:]
        templeShields = 0
        templeRaidPenaltyEnds = nil
        nextTempleRaidAt = Date().addingTimeInterval(Double.random(in: Self.templeRaidMinInterval...Self.templeRaidMaxInterval))
        familiarLevels = [:]
        sectPeople = []
        activeAffairs = []
        relationships = []
        activeConflicts = []
        communitySplit = nil
        positionAssignments = [:]
        activeTrainings = []
        sectAssignments = []
        sectMood = 50
        sectReputation = 50
        sectEventBoost = nil
        pendingSectEvent = nil
        nextSectEventAt = Date().addingTimeInterval(Double.random(in: 120...240))
        nextMoodLeaveCheckAt = Date().addingTimeInterval(Double.random(in: 60...120))
        faithTaskCooldowns = [:]
        faithIncident = nil
        livingTempleNotes = []
        livingTempleCooldowns = [:]
        livingTempleLastVisit = nil
        nextPersonAt = Date().addingTimeInterval(30)
        nextAffairAt = Date().addingTimeInterval(Double.random(in: 120...240))
        nextConflictAt = Date().addingTimeInterval(Double.random(in: 150...300))
        nextFaithIncidentAt = Date().addingTimeInterval(Double.random(in: 1800...3600))
        orderLevels = [:]
        festivalCelebratedDay = nil
        cryptLevels = [:]
        dossierAgents = [:]
        cathedralStages = [:]
        completedBuildings = []
        buildingStartDates = [:]
        branchStructureLevels = [:]
        branchStructureEnds = [:]
        broadcastAttemptsLeft = Self.broadcastMaxAttempts
        broadcastCombo = 0
        broadcastNextAt = Date()
        ensureRaidTargets()
        rewardOffers = []
        rewardTapBoostEnds = nil
        rewardIncomeBoostEnds = nil
        nextRewardOfferAt = Date().addingTimeInterval(Double.random(in: 90...150))
        alchemyBrews = []
        alchemySecondSlotUnlocked = false
        alchemyTapBoostEnds = nil
        alchemyIncomeBoostEnds = nil
        alchemyFaithBoostEnds = nil
        selectedLeaderID = CharacterCatalog.leaders[0].id
        selectedLeaderSkinID = CharacterCatalog.leaders[0].skins[0].id
        theme = .crimsonPact
        ThemeManager.currentTheme = .crimsonPact
        ThemeManager.current = designStyle == .modern ? GameTheme.crimsonPact.palette.glass : GameTheme.crimsonPact.palette
        unlockedThemes = ["crimsonPact"]
        startedAt = Date()
        runStartedAt = Date()
        refreshFestival()
        refreshBadges()
        needsSave = true
        save()
        if hapticsOn { Haptics.warning() }
    }

    // MARK: Финал: Земля под Пактом

    @discardableResult
    func acceptCrownRelic() -> Bool {
        guard finaleUnlocked, !collectedRelics.contains(.worldCrown) else { return false }
        collectedRelics.insert(.worldCrown)
        needsSave = true
        addChronicle("Принята Корона Мира: +100% ко всему доходу навсегда", icon: "crown.fill")
        if effectsOn { SoundManager.shared.playBell() }
        if hapticsOn { Haptics.success() }
        return true
    }

    // MARK: Строения секты

    func isBuildingBuilt(_ id: String) -> Bool { completedBuildings.contains(id) }

    /// В секте всегда не больше десяти избранных — стены и лимиты больше не раздувают общину.
    var sectPeopleLimit: Int {
        SectPeopleInfo.baseMaxPeople
    }

    /// Первое ещё не построенное сооружение цепочки — оно следующее поднимет предел.
    var nextBuildingDef: BuildingDef? {
        BuildingDef.all.first { !completedBuildings.contains($0.id) }
    }

    /// Открыто ли сооружение: первое доступно сразу, каждое следующее — после предыдущей стройки.
    func isBuildingUnlocked(_ def: BuildingDef) -> Bool {
        if completedBuildings.contains(def.id) || buildingStartDates[def.id] != nil {
            return true
        }
        guard let index = BuildingDef.all.firstIndex(where: { $0.id == def.id }) else { return false }
        guard index > 0 else { return true }
        return completedBuildings.contains(BuildingDef.all[index - 1].id)
    }

    func buildingBonus(_ effect: BuildingEffect) -> Double {
        BuildingDef.all.reduce(0) { sum, def in
            guard completedBuildings.contains(def.id), def.effect == effect else { return sum }
            return sum + def.bonus
        }
    }

    var buildingsFollowerIncomeMultiplier: Double { 1 + buildingBonus(.followerIncome) }
    var buildingsFollowerRateMultiplier: Double { 1 + buildingBonus(.followerRate) }
    var buildingsMediaMultiplier: Double { 1 + buildingBonus(.mediaIncome) }
    var buildingsTapMultiplier: Double { 1 + buildingBonus(.tap) }
    var buildingsEventMultiplier: Double { 1 + buildingBonus(.eventReward) }
    var buildingsCountryMultiplier: Double { 1 + buildingBonus(.countryIncome) }
    var buildingsRaidMultiplier: Double { 1 + buildingBonus(.raidPower) }
    var buildingsIncomeMultiplier: Double { 1 + buildingBonus(.income) }

    func canStartBuilding(_ def: BuildingDef) -> Bool {
        isBuildingUnlocked(def)
            && !completedBuildings.contains(def.id)
            && buildingStartDates[def.id] == nil
            && influence >= def.cost
    }

    @discardableResult
    func startBuilding(_ id: String) -> Bool {
        guard let def = BuildingDef.def(id), canStartBuilding(def) else { return false }
        influence -= def.cost
        buildingStartDates[id] = Date()
        needsSave = true
        noteBeyondActivity(1.0)
        addChronicle("Начата стройка: \(def.name) — \(def.phases) фаз впереди", icon: "hammer.fill")
        if hapticsOn { Haptics.purchase() }
        return true
    }

    private func refreshBuildings(now: Date = Date()) {
        guard !buildingStartDates.isEmpty else { return }
        var finished: [String] = []
        for (id, startedAt) in buildingStartDates {
            guard let def = BuildingDef.def(id) else {
                finished.append(id)
                continue
            }
            if def.progressState(startedAt: startedAt, now: now).isComplete {
                finished.append(id)
            }
        }
        guard !finished.isEmpty else { return }
        for id in finished {
            buildingStartDates.removeValue(forKey: id)
            guard let def = BuildingDef.def(id), !completedBuildings.contains(id) else { continue }
            completedBuildings.insert(id)
            addChronicle("Стройка завершена: \(def.name) — \(def.effectText())", icon: "hammer.fill")
            if hapticsOn { Haptics.success() }
        }
        needsSave = true
    }

    // MARK: Оффлайн-доход

    func applyOffline() {
        let now = Date()
        refreshBuildings(now: now)
        refreshBranchStructures(now: now)
        refreshAssignments(now: now)
        refreshAlchemy(now: now)
        let raw = now.timeIntervalSince(lastSaved)
        guard raw > 60 else {
            lastSaved = now
            return
        }
        let dt = min(raw, offlineCap)
        let inc = incomePerSecond * dt * offlineRate
        let f = followersPerSecond * dt * offlineRate
        usdt += inc
        followers += f
        totalFollowersGained += f
        peakFollowers = max(peakFollowers, followers)
        offlineInfluenceTotal += inc
        if inc >= 1 || f >= 1 {
            offlineGains = OfflineGains(usdt: inc, followers: f, seconds: dt)
            if hapticsOn { Haptics.success() }
        }
        let rivalGain = currentRivalRate() * dt
        if rivalGain > 0 {
            var st = raidTargets[RaidTargetDef.mainRivalID] ?? .initial(RaidTargetDef.mainRival)
            st.power = max(0, st.power + rivalGain)
            st.followers += rivalGain * 4
            raidTargets[RaidTargetDef.mainRivalID] = st
            if st.power > rivalWavePower { rivalWavePower = st.power }
        } else {
            rivalInfluence = max(0, rivalInfluence + rivalGain)
        }
        needsSave = true
        save()
    }

    // MARK: Сохранение / загрузка

    func save() {
        var re: [String: Date] = [:]
        for (id, value) in ritualEnds { re[id.rawValue] = value }
        var cd: [String: Date] = [:]
        for (id, value) in cooldownEnds { cd[id.rawValue] = value }
        let data = SaveData(
            influence: influence,
            followers: followers,
            totalInfluence: totalInfluence,
            totalTaps: totalTaps,
            levels: levels,
            ritualEnds: re,
            cooldownEnds: cd,
            ownedCountries: ownedCountries.map { $0 },
            ownedRegions: nil,
            branches: branches,
            sphereSegments: sphereSegments,
            collectedRelics: collectedRelics.map(\.rawValue),
            seals: seals,
            prestigeLevels: prestigeLevels.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            rebirths: rebirths,
            runInfluence: runInfluence,
            runStartedAt: runStartedAt,
            chronicle: chronicle,
            claimedAchievements: claimedAchievements.map { $0 },
            channelLevels: channelLevels.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            acolytes: acolytes,
            mediaLevels: mediaLevels,
            starLevels: starLevels,
            theme: theme.rawValue,
            unlockedThemes: Array(unlockedThemes),
            raidTargets: raidTargets,
            raidCooldowns: raidCooldowns,
            raidTrophies: raidTrophies,
            ambientOn: ambientOn,
            effectsOn: effectsOn,
            ambientVolume: ambientVolume,
            rivalInfluence: rivalInfluence,
            rivalWavePower: rivalWavePower,
            rivalFeed: rivalFeed,
            attackBoostEnds: attackBoostEnds,
            rivalArchetype: rivalArchetype.rawValue,
            rivalStartBoostUntil: rivalStartBoostUntil,
            crusadeStep: crusadeStep,
            crusadeBoostEnds: crusadeBoostEnds,
            crusadeBoostValue: crusadeBoostValue,
            rivalStunnedUntil: rivalStunnedUntil,
            weeklyTaps: weeklyTaps,
            weeklyInfluence: weeklyInfluence,
            weeklyAttacks: weeklyAttacks,
            weeklyRivalActions: weeklyRivalActions,
            weeklyIncomeBySource: weeklyIncomeBySource,
            currentWeekNumber: currentWeekNumber,
            weeklyReports: weeklyReports,
            finaleUnlocked: finaleUnlocked,
            hapticsOn: hapticsOn,
            startedAt: startedAt,
            lastSaved: Date(),
            totalFollowersGained: totalFollowersGained,
            totalRituals: totalRituals,
            totalEvents: totalEvents,
            totalRaidsWon: totalRaidsWon,
            totalRaidsLost: totalRaidsLost,
            totalRaidsDefeated: totalRaidsDefeated,
            totalSpheresBought: totalSpheresBought,
            playSeconds: playSeconds,
            offlineInfluenceTotal: offlineInfluenceTotal,
            bestIncome: bestIncome,
            peakFollowers: peakFollowers,
            legatesHired: legatesHired,
            legateCountries: Array(legateCountries),
            legateNextAt: legateNextAt,
            orderLevels: orderLevels.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            festivalCelebratedDay: festivalCelebratedDay,
            cryptLevels: cryptLevels.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            dossierAgents: dossierAgents,
            cathedralStages: cathedralStages,
            upgradeCooldowns: upgradeCooldowns,
            broadcastAttemptsLeft: broadcastAttemptsLeft,
            broadcastNextAt: broadcastNextAt,
            broadcastCombo: broadcastCombo,
            borderGuards: borderGuards,
            borderGuardEnds: borderGuardEnds,
            abyssEssence: abyssEssence,
            abyssBlessings: Array(abyssBlessings),
            pilgrimages: pilgrimages,
            vaticanPhase: vaticanPhase,
            vaticanCompletions: vaticanCompletions,
            vaticanCooldownEnds: vaticanCooldownEnds,
            heresyCases: heresyCases,
            heresyPenalties: heresyPenalties,
            sectName: sectName,
            leaderName: leaderName,
            sectEmblem: sectEmblem,
            sectPeople: sectPeople,
            activeAffairs: activeAffairs.isEmpty ? nil : activeAffairs,
            relationships: relationships.isEmpty ? nil : relationships,
            activeConflicts: activeConflicts.isEmpty ? nil : activeConflicts,
            communitySplit: communitySplit,
            positionAssignments: positionAssignments.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value.uuidString },
            activeTrainings: activeTrainings.isEmpty ? nil : activeTrainings,
            sectAssignments: sectAssignments.isEmpty ? nil : sectAssignments,
            sectMood: sectMood,
            sectReputation: sectReputation,
            sectEventBoost: sectEventBoost,
            pendingSectEvent: pendingSectEvent,
            nextSectEventAt: nextSectEventAt,
            faithTaskCooldowns: faithTaskCooldowns,
            inquisitionInvestigators: heresyInvestigators,
            inquisitionNextRaidAt: nextInvestigatorRaidAt,
            pactPowerCooldowns: pactPowerCooldowns,
            pactBlessingEnds: pactBlessingEnds,
            blackMarketDay: blackMarketDay,
            blackMarketPurchased: blackMarketPurchased,
            blackMarketIncomeEnds: blackMarketIncomeEnds,
            blackMarketRaidEnds: blackMarketRaidEnds,
            familiarLevels: familiarLevels.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            designStyle: designStyle.rawValue,
            designStyleVersion: designStyleVersion,
            omenDay: omenDay,
            omenOfferIDs: omenOffer.map(\.rawValue),
            omenChosenID: omenChosen?.rawValue,
            omenIncomeEnds: omenIncomeEnds,
            omenTapEnds: omenTapEnds,
            abyssTrialCycle: abyssTrialCycle,
            abyssTrialFloor: abyssTrialFloor,
            missions: missions.isEmpty ? nil : missions,
            missionCompletedCountries: missionCompletedCountries.isEmpty ? nil : Array(missionCompletedCountries),
            reliquarySlots: reliquarySlots.map { $0?.rawValue },
            shrineCopies: shrineInventory.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            shrineUpgrades: shrineUpgrades.reduce(into: [:]) { $0[$1.key.rawValue] = $1.value },
            templeShields: templeShields,
            nextTempleRaidAt: nextTempleRaidAt,
            templeRaidPenaltyEnds: templeRaidPenaltyEnds,
            usdt: usdt,
            completedBuildings: Array(completedBuildings),
            buildingStartDates: buildingStartDates,
            branchStructureLevels: branchStructureLevels,
            branchStructureEnds: branchStructureEnds,
            claimedRaidRewards: Array(claimedRaidRewards),
            sectCurses: sectCurses.isEmpty ? nil : sectCurses,
            sacrificeDay: sacrificeDay,
            sacrificeOfferedToday: sacrificeOfferedToday,
            sacrificeGiftToday: sacrificeGiftToday?.rawValue,
            sacrificeBoosts: sacrificeBoosts.isEmpty ? nil : sacrificeBoosts,
            sacrificeBonuses: sacrificeBonuses.isEmpty ? nil : sacrificeBonuses,
            beyondAttention: beyondAttention,
            beyondFrequency: beyondFrequency.rawValue,
            beyondIncomeFactor: beyondIncomeFactor,
            beyondIncomeEnds: beyondIncomeEnds,
            beyondDistortionKind: beyondDistortionKind?.rawValue,
            beyondDistortionEnds: beyondDistortionEnds,
            beyondEventArmed: beyondEventArmed,
            beyondVisit: beyondVisit,
            beyondVisitHistory: beyondVisitHistory.isEmpty ? nil : beyondVisitHistory,
            beyondAcceptedSigns: beyondAcceptedSigns,
            beyondTurnedAway: beyondTurnedAway,
            beyondWhisperCount: beyondWhisperCount,
            beyondInterventionsCount: beyondInterventionsCount,
            beyondNextCheckAt: nextBeyondCheckAt,
            claimedAchievementCategoryRewards: claimedAchievementCategoryRewards.map(\.rawValue),
            achievementCounters: achievementCounters.isEmpty ? nil : achievementCounters,
            badgeSeen: badgeSeen.isEmpty ? nil : badgeSeen,
            foolProfile: foolProfile,
            foolMatch: foolMatch,
            foolDaily: foolDaily,
            appearanceBackgroundAnimations: backgroundAnimationIntensity,
            appearanceParticles: particleIntensity,
            appearanceCardSpeed: cardAppearSpeed,
            appearanceButtonGlow: buttonGlowEnabled,
            appearanceBorderGlow: borderGlowEnabled,
            appearanceCRT: crtEffectEnabled,
            appearanceReduceMotion: reduceMotionEnabled,
            interfaceScale: interfaceScale,
            compactInterface: compactInterface,
            alchemyBrews: alchemyBrews.isEmpty ? nil : alchemyBrews,
            alchemySecondSlotUnlocked: alchemySecondSlotUnlocked,
            alchemyTapBoostEnds: alchemyTapBoostEnds,
            alchemyIncomeBoostEnds: alchemyIncomeBoostEnds,
            alchemyFaithBoostEnds: alchemyFaithBoostEnds,
            rewardOffers: rewardOffers.isEmpty ? nil : rewardOffers,
            rewardTapBoostEnds: rewardTapBoostEnds,
            rewardIncomeBoostEnds: rewardIncomeBoostEnds,
            nextRewardOfferAt: nextRewardOfferAt,
            selectedLeaderID: selectedLeaderID,
            selectedLeaderSkinID: selectedLeaderSkinID,
            livingTempleNotes: livingTempleNotes.isEmpty ? nil : livingTempleNotes,
            livingTempleCooldowns: livingTempleCooldowns.isEmpty ? nil : livingTempleCooldowns,
            livingTempleLastVisit: livingTempleLastVisit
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
