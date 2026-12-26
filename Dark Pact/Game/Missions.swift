import Foundation

// MARK: - Миссии в чужие страны

struct MissionProgress: Codable, Equatable, Identifiable {
    let countryID: String
    let startedAt: Date
    let endsAt: Date
    let cost: Double
    let chance: Double

    var id: String { countryID }

    var totalDuration: TimeInterval {
        max(1, endsAt.timeIntervalSince(startedAt))
    }

    func remaining(now: Date) -> TimeInterval {
        max(0, endsAt.timeIntervalSince(now))
    }

    func progress(now: Date) -> Double {
        let ratio = 1 - remaining(now: now) / totalDuration
        return max(0, min(1, ratio))
    }

    func isFinished(now: Date) -> Bool {
        now >= endsAt
    }

    /// Целые минуты до завершения (минимум одна).
    func remainingMinutes(now: Date) -> Int {
        max(1, Int(ceil(remaining(now: now) / 60)))
    }
}

enum MissionRule {
    static let maxActive = 3
    static let discountFactor = 0.85
    static let sphereRewardSegments = 1
    static let sphereRewardCount = 2

    static let costSeconds = 480.0
    static let minCost = 400.0
    static let baseDuration = 720.0
    static let durationStep = 120.0
    static let maxDurationSteps = 10
    static let baseChance = 0.95
    static let chancePerDifficulty = 0.75
    static let minChance = 0.35
    static let maxChance = 0.90

    /// Цена миссии — 8 минут базового дохода страны-цели с учётом её сложности.
    static func cost(income: Double, difficulty: Double) -> Double {
        ceil(max(income * costSeconds * difficulty, minCost))
    }

    static func duration(for def: CountryDef) -> TimeInterval {
        let index = CountryDef.all.firstIndex(where: { $0.id == def.id }) ?? 0
        return baseDuration + Double(min(index, maxDurationSteps)) * durationStep
    }

    static func successChance(for def: CountryDef) -> Double {
        let raw = baseChance - (def.difficulty - 1.0) * chancePerDifficulty
        return min(maxChance, max(minChance, raw))
    }

    static func difficultyText(for def: CountryDef) -> String {
        String(format: "×%.2f", def.difficulty).replacingOccurrences(of: ".", with: ",")
    }
}
