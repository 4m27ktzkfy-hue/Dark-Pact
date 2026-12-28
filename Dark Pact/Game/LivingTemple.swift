import Foundation

// MARK: - Живой храм

/// Наблюдение, попавшее в сводку храма. Записи выводятся из настоящего
/// состояния секты и не хранят собственных правил игры.
struct LivingTempleNote: Codable, Equatable, Identifiable {
    let id: UUID
    let key: String
    var icon: String
    var text: String
    let personID: UUID?
    var date: Date

    init(id: UUID = UUID(), key: String, icon: String, text: String,
         personID: UUID? = nil, date: Date = Date()) {
        self.id = id
        self.key = key
        self.icon = icon
        self.text = text
        self.personID = personID
        self.date = date
    }
}

/// Числа и правила «Живого храма»: откаты вмешательств и размер сводки.
enum LivingTempleRule {
    static let talkCooldown: TimeInterval = 45
    static let teachCooldown: TimeInterval = 90
    static let candlesCooldown: TimeInterval = 120
    static let maxNotes = 18

    static let talkLoyaltyGain: Double = 4
    static let talkFaithGain: Double = 3
    static let teachFaithGain: Double = 7
    static let candlesMoodGain: Double = 4
    static let candlesFaithGain: Double = 1

    static let candlesKey = "candles"
    static func talkKey(_ personID: UUID) -> String { "talk_\(personID.uuidString)" }
    static func teachKey(_ personID: UUID) -> String { "teach_\(personID.uuidString)" }
}
