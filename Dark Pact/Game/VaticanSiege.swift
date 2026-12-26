import Foundation

// MARK: - Осада Ватикана: три фазы финального рейда

struct VaticanPhaseDef: Identifiable {
    let id: Int
    let name: String
    let desc: String
    let symbol: String
    let basePower: Double
    let baseCost: Double
    let baseReward: Double
    let essenceReward: Int

    static let all: [VaticanPhaseDef] = [
        VaticanPhaseDef(id: 0, name: "Святая гвардия",
                        desc: "Первые защитники Ватикана. Их строй ломается под натиском тьмы.",
                        symbol: "shield.fill",
                        basePower: 25_000_000, baseCost: 7_500_000,
                        baseReward: 50_000_000, essenceReward: 2),
        VaticanPhaseDef(id: 1, name: "Библиотека",
                        desc: "Хранилище чужих писаний. Его стены должны замолчать.",
                        symbol: "books.vertical.fill",
                        basePower: 125_000_000, baseCost: 50_000_000,
                        baseReward: 300_000_000, essenceReward: 3),
        VaticanPhaseDef(id: 2, name: "Престол",
                        desc: "Последний оплот старой веры. За ним — весь мир.",
                        symbol: "crown.fill",
                        basePower: 625_000_000, baseCost: 250_000_000,
                        baseReward: 1_500_000_000, essenceReward: 5),
    ]
}

enum VaticanSiegeInfo {
    /// Осада открывается после постройки пяти великих соборов.
    static let unlockCathedrals = 5
    /// Недельный откат после взятия Престола.
    static let cooldown: TimeInterval = 7 * 24 * 3600
    /// Каждая следующая осада в два раза тяжелее и щедрее.
    static let cycleFactor = 2.0
}

/// Итог одного штурма фазы.
struct VaticanStormResult: Identifiable {
    let id = UUID()
    let phaseName: String
    let influenceReward: Double
    let essenceReward: Int
    let completed: Bool
}
