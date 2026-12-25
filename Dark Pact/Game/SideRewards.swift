import Foundation

// MARK: - Единая кривая силы рейда

/// Общая кривая для силы игрока, целей рейдов и этажей бездны:
/// сила рейда опирается на 120 секунд дохода, цели — на эталонный доход
/// того же этапа развития (ProgressionBalance), без разрозненных констант.
enum RaidPowerCurve {
    /// Сколько секунд дохода составляет базовая сила рейда.
    static let incomeSeconds = 120.0

    /// Эталонная сила рейда на этапе накопленного влияния `total`.
    static func basePower(forStageInfluence total: Double) -> Double {
        ceil(ProgressionBalance.referenceIncome(forTotalInfluence: total) * incomeSeconds)
    }

    /// Следующая волна цели сильнее втрое.
    static func wavePower(base: Double, level: Int) -> Double {
        base * pow(3.0, Double(max(0, level)))
    }
}

// MARK: - Награды побочных систем

/// Награда побочной системы: фиксированная часть по её уровню
/// плюс ограниченный процент текущего дохода (не больше 60 секунд дохода
/// за одно событие). Это не даёт наградам расти бесконтрольно.
enum SideReward {
    static let maxIncomeSeconds = 60.0
    /// Целевой предел доли дохода секты, которую даёт побочная система за час.
    static let hourlyShareCap = 0.15
    static var hourlyIncomeSecondsCap: Double { 3600.0 * hourlyShareCap }

    static func influence(fixed: Double, incomeSeconds: Double, income: Double) -> Double {
        let seconds = min(maxIncomeSeconds, max(0, incomeSeconds))
        return ceil(max(0, fixed) + max(0, income) * seconds)
    }

    static func followers(fixed: Double, rateSeconds: Double, rate: Double) -> Double {
        let seconds = min(maxIncomeSeconds, max(0, rateSeconds))
        return ceil(max(0, fixed) + max(0, rate) * seconds)
    }
}
