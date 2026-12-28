import Foundation

// MARK: - Поручения людей секты

/// Куда можно отправить человека из секты. Поручение длится 1–8 часов,
/// а награда зависит от ступени и навыков человека.
enum SectAssignmentKind: String, CaseIterable, Codable, Identifiable {
    case sermon, tithe, relicHunt, mentoring

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sermon: return "Проповедь в городе"
        case .tithe: return "Сбор дани"
        case .relicHunt: return "Поиск реликвий"
        case .mentoring: return "Присмотр за послушниками"
        }
    }

    var desc: String {
        switch self {
        case .sermon: return "Человек идёт на улицы и обращает новых верующих."
        case .tithe: return "Обходит дома и собирает подношения в казну секты."
        case .relicHunt: return "Ищет забытые святыни: может принести реликвию или иную награду."
        case .mentoring: return "Присматривает за остальными и укрепляет их веру."
        }
    }

    var symbol: String {
        switch self {
        case .sermon: return "megaphone.fill"
        case .tithe: return "dollarsign.circle.fill"
        case .relicHunt: return "shippingbox.fill"
        case .mentoring: return "heart.fill"
        }
    }

    var rewardText: String {
        switch self {
        case .sermon: return "Награда: влияние"
        case .tithe: return "Награда: USDT"
        case .relicHunt: return "Награда: шанс на реликвию или иную награду"
        case .mentoring: return "Награда: вера всем остальным людям секты"
        }
    }
}

struct SectAssignment: Codable, Equatable, Identifiable {
    let id: UUID
    let personID: UUID
    let personName: String
    let kind: SectAssignmentKind
    let startedAt: Date
    let endsAt: Date

    init(id: UUID = UUID(), personID: UUID, personName: String,
         kind: SectAssignmentKind, startedAt: Date, endsAt: Date) {
        self.id = id
        self.personID = personID
        self.personName = personName
        self.kind = kind
        self.startedAt = startedAt
        self.endsAt = endsAt
    }

    var title: String { kind.title }
    var symbol: String { kind.symbol }

    func remaining(now: Date = Date()) -> TimeInterval {
        max(0, endsAt.timeIntervalSince(now))
    }

    func progress(now: Date = Date()) -> Double {
        let total = max(1, endsAt.timeIntervalSince(startedAt))
        let left = max(0, endsAt.timeIntervalSince(now))
        return max(0, min(1, 1 - left / total))
    }
}

enum SectAssignmentRule {
    static let maxActive = 3
    static let durations: [TimeInterval] = [3600, 2.0 * 3600, 4.0 * 3600, 8.0 * 3600]

    static func durationTitle(_ seconds: TimeInterval) -> String {
        "\(Int((seconds / 3600).rounded())) ч"
    }

    static func hours(_ duration: TimeInterval) -> Double {
        max(0.25, duration / 3600)
    }

    /// Чем выше ступень и навыки человека, тем щедрее его поручение.
    static func rewardMultiplier(stage: Int, totalSkillLevels: Int) -> Double {
        (1 + 0.12 * Double(max(0, stage))) * (1 + 0.06 * Double(max(0, totalSkillLevels)))
    }
}
