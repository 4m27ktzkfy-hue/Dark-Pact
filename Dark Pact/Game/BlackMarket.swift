import SwiftUI

// MARK: - Чёрный рынок реликвий

enum BlackMarketLotID: String, CaseIterable, Identifiable {
    case bloodCandle, terrorSeal, trophyCrate, darkExchange

    var id: String { rawValue }
}

enum BlackMarketPriceKind {
    case trophies, essence
}

struct BlackMarketLotDef: Identifiable {
    let id: BlackMarketLotID
    let name: String
    let desc: String
    let symbol: String
    let priceKind: BlackMarketPriceKind
    let price: Int
    let tint: Color

    static func def(_ id: BlackMarketLotID) -> BlackMarketLotDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [BlackMarketLotDef] = [
        BlackMarketLotDef(id: .bloodCandle, name: "Кровавая свеча",
                          desc: "Разовый приток влияния: фиксированная награда и 45 секунд дохода.",
                          symbol: "flame.fill", priceKind: .trophies, price: 4,
                          tint: .inkRedBright),
        BlackMarketLotDef(id: .terrorSeal, name: "Печать террора",
                          desc: "×1,5 к силе рейдов на 15 минут.",
                          symbol: "shield.fill", priceKind: .essence, price: 1,
                          tint: .inkRed),
        BlackMarketLotDef(id: .trophyCrate, name: "Ящик трофеев",
                          desc: "+2 трофея за 1 эссенцию.",
                          symbol: "shippingbox.fill", priceKind: .essence, price: 1,
                          tint: .inkAmberHi),
        BlackMarketLotDef(id: .darkExchange, name: "Тёмный обмен",
                          desc: "+1 эссенция бездны за 3 трофея.",
                          symbol: "arrow.left.arrow.right", priceKind: .trophies, price: 3,
                          tint: .inkAmber),
    ]
}
