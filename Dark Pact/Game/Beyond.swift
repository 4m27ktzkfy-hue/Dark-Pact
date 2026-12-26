import Foundation

// MARK: - Тот, кто за пределами

/// Частота вмешательств сущности (настройка в «Ещё»).
enum BeyondFrequency: String, CaseIterable, Identifiable, Codable {
    case normal, rare, off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .normal: return "Обычно"
        case .rare: return "Реже"
        case .off: return "Выкл."
        }
    }

    var detail: String {
        switch self {
        case .normal: return "Сущность изредка вмешивается при высоком внимании."
        case .rare: return "Вмешательства реже, внимание копится как обычно."
        case .off: return "Внимание копится, но сущность не вмешивается."
        }
    }
}

/// Вид искажения интерфейса на несколько секунд.
enum BeyondDistortionKind: String, CaseIterable, Codable {
    case flicker, eye, scramble
}

/// Открытый «визит» сущности с выбором из двух вариантов.
struct BeyondVisit: Codable, Equatable, Identifiable {
    var id: UUID = UUID()
    let text: String
    let createdAt: Date
}

/// Запись о последнем визите (хранится в сейве).
struct BeyondVisitRecord: Codable, Equatable, Identifiable {
    var id: UUID = UUID()
    let date: Date
    let accepted: Bool
    let text: String
}

enum BeyondRule {
    static let maxAttention: Double = 100
    static let interventionThreshold: Double = 60
    static let visitThreshold: Double = 70
    static let decayPerSecond: Double = 0.02
    static let idleBeforeDecay: TimeInterval = 8
    static let maxVisitHistory = 6
    static let normalInterval: ClosedRange<TimeInterval> = 60...120
    static let rareInterval: ClosedRange<TimeInterval> = 200...360
    static let incomeDuration: ClosedRange<TimeInterval> = 120...240
    static let incomeMagnitude: ClosedRange<Double> = 0.10...0.25
    static let distortionDuration: ClosedRange<TimeInterval> = 3...5
}
