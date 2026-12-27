import Foundation

/// Идущее паломничество по маршруту между соборами.
struct PilgrimageProgress: Codable, Equatable {
    var startedAt: Date
    var endsAt: Date
    var rewardInfluence: Double
    var usdtReward: Double
}

/// Маршрут паломников между двумя возведёнными соборами.
struct PilgrimRoute: Identifiable {
    let id: String
    let fromCountryID: String
    let toCountryID: String
    let duration: TimeInterval
    let cost: Double
    let influenceReward: Double
    let usdtReward: Double
}
