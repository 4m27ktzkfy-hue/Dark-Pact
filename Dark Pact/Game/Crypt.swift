import SwiftUI

// MARK: - Рецепты ковки в Крипте

enum CryptRecipeID: String, CaseIterable, Identifiable {
    case inquisitorSeal, preacherMirror, legateBrand

    var id: String { rawValue }
}

struct CryptRecipeDef: Identifiable {
    let id: CryptRecipeID
    let name: String
    let desc: String
    let symbol: String
    let tint: Color
    let bonusPerLevel: Double
    let bonusText: String
    let trophyCosts: [Int]
    let influenceCosts: [Double]
    let maxLevel: Int

    func trophyCost(_ level: Int) -> Int {
        guard level >= 0, level < trophyCosts.count else { return trophyCosts.last ?? 0 }
        return trophyCosts[level]
    }

    func influenceCost(_ level: Int) -> Double {
        guard level >= 0, level < influenceCosts.count else { return influenceCosts.last ?? 0 }
        return influenceCosts[level]
    }

    func bonusLine(_ level: Int) -> String {
        "+\(Fmt.rate(bonusPerLevel * Double(level) * 100))% \(bonusText)"
    }

    static func def(_ id: CryptRecipeID) -> CryptRecipeDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [CryptRecipeDef] = [
        CryptRecipeDef(id: .inquisitorSeal, name: "Печать инквизитора",
                       desc: "Раскалённая печать, которой клеймят отряды перед рейдом.",
                       symbol: "seal.fill", tint: .inkRedBright,
                       bonusPerLevel: 0.10, bonusText: "к силе рейдов",
                       trophyCosts: [1, 2, 3],
                       influenceCosts: [30_000, 250_000, 2_000_000], maxLevel: 3),
        CryptRecipeDef(id: .preacherMirror, name: "Зеркало проповедника",
                       desc: "В нём каждое слово отражается вдвое громче.",
                       symbol: "circle.rectangle.dashed", tint: .inkAmber,
                       bonusPerLevel: 0.15, bonusText: "к наградам всплесков",
                       trophyCosts: [1, 2, 3],
                       influenceCosts: [25_000, 220_000, 1_800_000], maxLevel: 3),
        CryptRecipeDef(id: .legateBrand, name: "Клеймо легата",
                       desc: "Знак наместника: чужие сферы поддаются быстрее.",
                       symbol: "key.fill", tint: .inkAmberHi,
                       bonusPerLevel: 0.10, bonusText: "к эффективности операций в странах",
                       trophyCosts: [1, 2, 3],
                       influenceCosts: [35_000, 300_000, 2_500_000], maxLevel: 3),
    ]
}
