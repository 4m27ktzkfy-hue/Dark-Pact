import SwiftUI

// MARK: - Чёрный рынок реликвий

enum BlackMarketLotID: String, CaseIterable, Identifiable {
    case bloodCandle, terrorSeal, trophyCrate, darkExchange

    var id: String { rawValue }
}

enum BlackMarketPriceKind {
    case influence, usdt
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
                          symbol: "flame.fill", priceKind: .usdt, price: 150,
                          tint: .inkRedBright),
        BlackMarketLotDef(id: .terrorSeal, name: "Печать изобилия",
                          desc: "×2 ко всему доходу на 15 минут.",
                          symbol: "chart.line.uptrend.xyaxis", priceKind: .usdt, price: 400,
                          tint: .inkAmberHi),
        BlackMarketLotDef(id: .trophyCrate, name: "Ларец реликвий",
                          desc: "+10% к текущей пастве и шанс 35% найти святыню для реликвария.",
                          symbol: "shippingbox.fill", priceKind: .influence, price: 8_000,
                          tint: .inkPurple),
        BlackMarketLotDef(id: .darkExchange, name: "Тёмный обмен",
                          desc: "USDT в обмен на влияние: разовый приток за 90 секунд дохода.",
                          symbol: "arrow.left.arrow.right", priceKind: .influence, price: 4_000,
                          tint: .inkAmber),
    ]
}
