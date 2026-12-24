import SwiftUI

// MARK: - Кастомизация профиля секты

enum SectEmblemOptions {
    static let all: [String] = [
        "flame.fill", "moon.stars.fill", "sparkles", "eye.fill",
        "crown.fill", "skull.fill", "drop.fill", "bolt.fill",
        "shield.fill", "star.fill", "sun.max.fill", "moon.fill",
    ]
}

// MARK: - Ранги секты

struct SectRankDef: Identifiable {
    let index: Int
    let title: String
    let desc: String
    /// Сколько всего влияния нужно накопить за игру для этого ранга.
    let threshold: Double
    let symbol: String

    var id: Int { index }

    var bonusText: String {
        index == 0 ? "Бонуса пока нет" : "+\(index * 5)% ко всему доходу"
    }

    static let all: [SectRankDef] = [
        SectRankDef(index: 0, title: "Уличный кружок", desc: "Горстка верных и одна свеча.",
                    threshold: 0, symbol: "person.2.fill"),
        SectRankDef(index: 1, title: "Тайное собрание", desc: "О тебе уже шепчутся в подвалах.",
                    threshold: 25_000, symbol: "moon.fill"),
        SectRankDef(index: 2, title: "Дом молитвы", desc: "У секты есть свой угол и свои правила.",
                    threshold: 250_000, symbol: "building.columns"),
        SectRankDef(index: 3, title: "Культ", desc: "Имя Пакта произносят с опаской.",
                    threshold: 2_000_000, symbol: "flame.fill"),
        SectRankDef(index: 4, title: "Тёмная секта", desc: "Тебя знают далеко за пределами города.",
                    threshold: 20_000_000, symbol: "eye.fill"),
        SectRankDef(index: 5, title: "Орден Пакта", desc: "В твоих рядах — люди с именами и властью.",
                    threshold: 200_000_000, symbol: "shield.fill"),
        SectRankDef(index: 6, title: "Церковь Тьмы", desc: "Тебе молятся в чужих странах.",
                    threshold: 5_000_000_000, symbol: "crown.fill"),
        SectRankDef(index: 7, title: "Империя Пакта", desc: "Правители боятся твоих проповедников.",
                    threshold: 100_000_000_000, symbol: "globe.europe.africa.fill"),
        SectRankDef(index: 8, title: "Эра Пакта", desc: "Целые народы живут по твоим заветам.",
                    threshold: 1_000_000_000_000, symbol: "sun.max.fill"),
        SectRankDef(index: 9, title: "Вечный Пакт", desc: "Легенда, которой боятся даже звёзды.",
                    threshold: 100_000_000_000_000, symbol: "sparkles"),
    ]

    static func index(for totalInfluence: Double) -> Int {
        var result = 0
        for def in all where totalInfluence >= def.threshold {
            result = def.index
        }
        return result
    }
}

// MARK: - Люди секты

enum PersonBonusKind: String, CaseIterable, Codable {
    case income, tap, country, raid, events

    var title: String {
        switch self {
        case .income: return "Доход"
        case .tap: return "Проповедь"
        case .country: return "Страны"
        case .raid: return "Рейды"
        case .events: return "События"
        }
    }

    var bonusLabel: String {
        switch self {
        case .income: return "к доходу"
        case .tap: return "к силе проповеди"
        case .country: return "к доходу стран"
        case .raid: return "к силе рейдов"
        case .events: return "к наградам событий"
        }
    }

    var symbol: String {
        switch self {
        case .income: return "flame.fill"
        case .tap: return "hand.tap.fill"
        case .country: return "map.fill"
        case .raid: return "shield.fill"
        case .events: return "megaphone.fill"
        }
    }

    var tint: Color {
        switch self {
        case .income: return .inkAmberHi
        case .tap: return .inkAmber
        case .country: return .inkAmberHi
        case .raid: return .inkRedBright
        case .events: return .inkBone
        }
    }
}

struct PersonRoleDef: Identifiable {
    let tier: Int
    let name: String
    let symbol: String
    /// Дар за уровень веры 100% (доля: 0.03 = +3%).
    let baseBonus: Double
    let weight: Double

    var id: Int { tier }

    static let all: [PersonRoleDef] = [
        PersonRoleDef(tier: 1, name: "Послушник", symbol: "person.fill", baseBonus: 0.03, weight: 60),
        PersonRoleDef(tier: 2, name: "Служитель", symbol: "person.crop.circle.fill", baseBonus: 0.06, weight: 25),
        PersonRoleDef(tier: 3, name: "Проповедник", symbol: "megaphone.fill", baseBonus: 0.10, weight: 12),
        PersonRoleDef(tier: 4, name: "Избранный Пакта", symbol: "star.fill", baseBonus: 0.18, weight: 3),
    ]

    static func def(_ tier: Int) -> PersonRoleDef? {
        all.first(where: { $0.tier == tier })
    }

    static func random() -> PersonRoleDef {
        let total = all.reduce(0.0) { $0 + $1.weight }
        var roll = Double.random(in: 0..<total)
        for role in all {
            roll -= role.weight
            if roll < 0 { return role }
        }
        return all[0]
    }
}

/// Черта характера человека: меняет силу дара и скорость угасания веры.
struct PersonTraitDef: Identifiable {
    let id: String
    let name: String
    let desc: String
    let symbol: String
    let bonusMultiplier: Double
    let faithDecayMultiplier: Double
    let weight: Double

    static func def(_ id: String?) -> PersonTraitDef? {
        guard let id else { return nil }
        return all.first(where: { $0.id == id })
    }

    static let all: [PersonTraitDef] = [
        PersonTraitDef(id: "fanatic", name: "Фанатик", desc: "дар ×1,3, вера тает медленнее",
                       symbol: "flame.fill", bonusMultiplier: 1.3, faithDecayMultiplier: 0.75, weight: 10),
        PersonTraitDef(id: "humble", name: "Смиренный", desc: "вера тает почти вдвое медленнее",
                       symbol: "leaf.fill", bonusMultiplier: 1.0, faithDecayMultiplier: 0.55, weight: 10),
        PersonTraitDef(id: "charismatic", name: "Харизматичный", desc: "дар ×1,25",
                       symbol: "star.fill", bonusMultiplier: 1.25, faithDecayMultiplier: 1.0, weight: 8),
        PersonTraitDef(id: "doubtful", name: "Сомневающийся", desc: "дар ×0,8, вера тает быстрее",
                       symbol: "questionmark.circle.fill", bonusMultiplier: 0.8, faithDecayMultiplier: 1.5, weight: 8),
        PersonTraitDef(id: "visionary", name: "Провидец", desc: "дар ×1,5",
                       symbol: "eye.fill", bonusMultiplier: 1.5, faithDecayMultiplier: 1.0, weight: 4),
    ]

    /// Случайная черта; с шансом около 60% её нет вовсе.
    static func random() -> PersonTraitDef? {
        let noneWeight = 60.0
        let total = noneWeight + all.reduce(0.0) { $0 + $1.weight }
        var roll = Double.random(in: 0..<total)
        if roll < noneWeight { return nil }
        roll -= noneWeight
        for trait in all {
            roll -= trait.weight
            if roll < 0 { return trait }
        }
        return nil
    }
}

/// Случайный человек в секте: имя, роль, дар и вера.
struct SectPerson: Codable, Equatable, Identifiable {
    let id: UUID
    let name: String
    let roleTier: Int
    let kind: PersonBonusKind
    var faith: Double
    let joinedAt: Date
    var traitID: String?
}

enum SectPeopleInfo {
    static let maxPeople = 100
    static let faithDecayPerSecond: Double = 0.012
    static let lowestFaithTaskCount = 10

    /// Сколько учеников нужно, чтобы в секту пришёл следующий человек.
    static func joinThreshold(count: Int) -> Double {
        ceil(40 * pow(1.12, Double(max(0, count))))
    }

    static func peopleWord(_ n: Int) -> String {
        let mod100 = n % 100
        if mod100 >= 12 && mod100 <= 14 { return "человек" }
        switch n % 10 {
        case 2, 3, 4: return "человека"
        default: return "человек"
        }
    }

    private static let firstNames: [String] = [
        "Иван", "Пётр", "Алексей", "Марья", "Ольга", "Яков", "Семён", "Анна",
        "Варвара", "Григорий", "Фома", "Матрёна", "Ефрем", "Зоя", "Тихон", "Агата",
        "Лука", "Милана", "Кирилл", "Дарья", "Артём", "Елена", "Родион", "Назар",
    ]

    private static let lastNames: [String] = [
        "Пепельный", "Тихий", "Кривой", "Свечной", "Чёрный", "Костлявый",
        "Слепой", "Немой", "Ржавый", "Тёмный", "Кровавый", "Седой",
        "Полуночный", "Голодный", "Бледный", "Хромой", "Последний", "Молчаливый",
        "Опальный", "Дымный", "Лунный", "Сумрачный",
    ]

    static func generateName() -> String {
        "\(firstNames.randomElement() ?? "Иван") \(lastNames.randomElement() ?? "Тёмный")"
    }

    static func generate(now: Date = Date()) -> SectPerson {
        let role = PersonRoleDef.random()
        let kind = PersonBonusKind.allCases.randomElement() ?? .income
        let trait = PersonTraitDef.random()
        return SectPerson(id: UUID(),
                          name: generateName(),
                          roleTier: role.tier,
                          kind: kind,
                          faith: Double.random(in: 70...95),
                          joinedAt: now,
                          traitID: trait?.id)
    }
}

// MARK: - Задания веры

enum FaithTaskID: String, CaseIterable, Identifiable {
    case sermon, vigil, procession, feast

    var id: String { rawValue }
}

enum FaithTaskMode {
    case all
    case lowest
}

struct FaithTaskDef: Identifiable {
    let id: FaithTaskID
    let name: String
    let desc: String
    let symbol: String
    let cooldown: TimeInterval
    let costSeconds: Double
    let minCost: Double
    let faithGain: Double
    let mode: FaithTaskMode

    static func def(_ id: FaithTaskID) -> FaithTaskDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [FaithTaskDef] = [
        FaithTaskDef(id: .sermon, name: "Общая проповедь",
                     desc: "Собери верных у алтаря и напомни, зачем они здесь.",
                     symbol: "flame.fill", cooldown: 180, costSeconds: 20, minCost: 30,
                     faithGain: 12, mode: .all),
        FaithTaskDef(id: .vigil, name: "Ночное бдение",
                     desc: "Проведи ночь с теми, в ком вера уже шатается.",
                     symbol: "moon.stars.fill", cooldown: 300, costSeconds: 32, minCost: 50,
                     faithGain: 25, mode: .lowest),
        FaithTaskDef(id: .procession, name: "Крестный ход",
                     desc: "Пусть весь город видит, что Пакт силён.",
                     symbol: "figure.walk", cooldown: 600, costSeconds: 60, minCost: 90,
                     faithGain: 30, mode: .all),
        FaithTaskDef(id: .feast, name: "Праздник Пакта",
                     desc: "Хлеб, вино и общая клятва — вера крепнет надолго.",
                     symbol: "cup.and.saucer.fill", cooldown: 900, costSeconds: 120, minCost: 180,
                     faithGain: 45, mode: .all),
    ]
}

// MARK: - Редкие происшествия в секте

enum FaithIncidentRule {
    case threshold(Double)
    case fraction(Double)
}

struct FaithIncidentDef: Identifiable {
    let id: String
    let title: String
    let desc: String
    let symbol: String
    let faithLoss: Double
    let rule: FaithIncidentRule

    static let all: [FaithIncidentDef] = [
        FaithIncidentDef(id: "scandal", title: "Скандал в прессе",
                         desc: "Газеты пишут о тёмных делах секты. Вера шатается, а самые слабые духом уходят.",
                         symbol: "newspaper.fill", faithLoss: 20, rule: .threshold(30)),
        FaithIncidentDef(id: "rumor", title: "Слух о ереси",
                         desc: "По секте ползёт слух, что жрецы продались. Часть людей не выдерживает.",
                         symbol: "exclamationmark.bubble.fill", faithLoss: 18, rule: .fraction(0.15)),
        FaithIncidentDef(id: "famine", title: "Голод и мор",
                         desc: "Голод бьёт по городам, и люди ищут, кого винить. Ты — удобный ответ.",
                         symbol: "cloud.bolt.fill", faithLoss: 25, rule: .threshold(40)),
        FaithIncidentDef(id: "nightDoubt", title: "Ночь сомнений",
                         desc: "Одна ночь — и будто все разом усомнились в Пакте.",
                         symbol: "moon.fill", faithLoss: 30, rule: .fraction(0.25)),
    ]
}

struct FaithIncidentNotice: Identifiable {
    let id: UUID
    let title: String
    let desc: String
    let symbol: String
    let leftCount: Int
    let leftNames: [String]
}
