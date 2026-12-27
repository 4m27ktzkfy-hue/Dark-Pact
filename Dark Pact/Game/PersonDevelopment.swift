import Foundation

// MARK: - Развитие людей секты

struct PersonStageDef: Identifiable {
    let tier: Int
    let name: String
    let symbol: String
    let desc: String

    var id: Int { tier }

    var bonusMultiplier: Double { 1 + 0.12 * Double(tier) }

    static let maxTier = 9

    static let all: [PersonStageDef] = [
        PersonStageDef(tier: 0, name: "Послушник", symbol: "person.fill",
                       desc: "Только вступил на путь Пакта."),
        PersonStageDef(tier: 1, name: "Служник", symbol: "hand.raised.fill",
                       desc: "Помогает у алтаря и учится обрядам."),
        PersonStageDef(tier: 2, name: "Чтец", symbol: "book.fill",
                       desc: "Знает тексты Пакта лучше многих жрецов."),
        PersonStageDef(tier: 3, name: "Жрец", symbol: "flame.fill",
                       desc: "Проводит обряды и наставляет новичков."),
        PersonStageDef(tier: 4, name: "Проповедник", symbol: "megaphone.fill",
                       desc: "Его слово ведёт за собой улицы."),
        PersonStageDef(tier: 5, name: "Настоятель", symbol: "building.columns.fill",
                       desc: "Держит на себе целую общину."),
        PersonStageDef(tier: 6, name: "Епископ", symbol: "crown.fill",
                       desc: "Высший сан общины, ведёт за собой людей."),
        PersonStageDef(tier: 7, name: "Иерарх", symbol: "star.circle.fill",
                       desc: "Его слушают настоятели и жрецы."),
        PersonStageDef(tier: 8, name: "Избранник Пакта", symbol: "sparkles",
                       desc: "Отмечен самой тьмой."),
        PersonStageDef(tier: 9, name: "Голос Пакта", symbol: "eye.fill",
                       desc: "Живое воплощение воли секты."),
    ]

    static func def(_ tier: Int) -> PersonStageDef? {
        all.first(where: { $0.tier == tier })
    }
}

struct PersonSkillDef: Identifiable {
    let id: String
    let name: String
    let desc: String
    let symbol: String

    static let maxLevel = 5
    static let bonusPerLevel = 0.06

    static func def(_ id: String?) -> PersonSkillDef? {
        guard let id else { return nil }
        return all.first(where: { $0.id == id })
    }

    static let all: [PersonSkillDef] = [
        PersonSkillDef(id: "scripture", name: "Начётничество",
                       desc: "Знание текстов и обрядов Пакта.",
                       symbol: "book.fill"),
        PersonSkillDef(id: "eloquence", name: "Красноречие",
                       desc: "Убедительная проповедь и работа с толпой.",
                       symbol: "megaphone.fill"),
        PersonSkillDef(id: "humility", name: "Смирение",
                       desc: "Умение слышать других и хранить тайны.",
                       symbol: "leaf.fill"),
        PersonSkillDef(id: "cunning", name: "Хитрость",
                       desc: "Интриги, слухи и скрытые дела.",
                       symbol: "eye.fill"),
        PersonSkillDef(id: "zeal", name: "Рвение",
                       desc: "Усердие в обрядах и служении.",
                       symbol: "flame.fill"),
        PersonSkillDef(id: "fortitude", name: "Стойкость",
                       desc: "Твёрдость под ударами судьбы.",
                       symbol: "shield.fill"),
    ]
}

enum PersonTrainingKind: String, Codable {
    case stage, skill
}

/// Идущее обучение человека; сохраняется между сессиями.
struct PersonTraining: Codable, Equatable, Identifiable {
    let id: UUID
    let personID: UUID
    let kind: PersonTrainingKind
    let skillID: String?
    let startedAt: Date
    let endsAt: Date
    let cost: Double

    var title: String {
        switch kind {
        case .stage: return "Повышение ступени"
        case .skill: return PersonSkillDef.def(skillID)?.name ?? "Навык"
        }
    }

    func progress(now: Date) -> Double {
        let total = max(1, endsAt.timeIntervalSince(startedAt))
        let left = max(0, endsAt.timeIntervalSince(now))
        return max(0, min(1, 1 - left / total))
    }

    func remaining(now: Date) -> TimeInterval {
        max(0, endsAt.timeIntervalSince(now))
    }
}
