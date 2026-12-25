import Foundation

// MARK: - Связи людей секты

enum PersonRelationKind: String, Codable, CaseIterable {
    case friendship, rivalry, mentorship

    var title: String {
        switch self {
        case .friendship: return "Дружба"
        case .rivalry: return "Вражда"
        case .mentorship: return "Наставничество"
        }
    }

    var symbol: String {
        switch self {
        case .friendship: return "heart.fill"
        case .rivalry: return "bolt.fill"
        case .mentorship: return "book.fill"
        }
    }

    var detail: String {
        switch self {
        case .friendship: return "Друг поддерживает веру рядом"
        case .rivalry: return "Вражда снижает веру и может перерасти в ссору"
        case .mentorship: return "Наставник ускоряет обучение ученика"
        }
    }
}

/// Связь между двумя людьми. Для наставничества personA — наставник, personB — ученик.
struct PersonRelationship: Codable, Equatable, Identifiable {
    let id: UUID
    let personA: UUID
    let personB: UUID
    let kind: PersonRelationKind
    let since: Date
}

/// Открытый конфликт между враждующими людьми, ждущий решения игрока.
struct PersonConflict: Codable, Equatable, Identifiable {
    let id: UUID
    let personA: UUID
    let personB: UUID
    let startedAt: Date
}

/// Раскол общины на две группы после конфликта.
struct CommunitySplit: Codable, Equatable {
    var groupA: [UUID]
    var groupB: [UUID]
    let startedAt: Date
}
