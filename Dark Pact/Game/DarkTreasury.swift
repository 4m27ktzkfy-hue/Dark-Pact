import Foundation

/// Курсы Тёмной казны: фиксированная основа, слегка меняющаяся раз в день.
enum DarkTreasury {
    static let baseInfluencePerTrophy: Double = 500_000
    static let baseTrophiesPerEssence: Double = 4
    static let baseInfluencePerEssence: Double = 10_000_000

    /// Детерминированная «дрожь» курса в диапазоне 0.8...1.2, меняется каждый день.
    static func jitter(day: Int, salt: Double) -> Double {
        let x = sin(Double(day) * 12.9898 + salt) * 43758.5453
        let frac = x - floor(x)
        return 0.8 + 0.4 * frac
    }

    static func influencePerTrophy(day: Int) -> Double {
        ceil(baseInfluencePerTrophy * jitter(day: day, salt: 1.3))
    }

    static func trophiesPerEssence(day: Int) -> Int {
        max(1, Int((baseTrophiesPerEssence * jitter(day: day, salt: 5.1)).rounded()))
    }

    static func influencePerEssence(day: Int) -> Double {
        ceil(baseInfluencePerEssence * jitter(day: day, salt: 9.7))
    }
}
