import Foundation

/// Итог одной попытки в прямом эфире.
struct BroadcastResult: Identifiable {
    let id = UUID()
    /// 0...1 — чем ближе к центру зелёной зоны, тем выше; 0 при промахе.
    let accuracy: Double
    let isHit: Bool
    let isPerfect: Bool
    let influence: Double
    let followers: Double
    let attemptsLeft: Int
    let combo: Int
}
