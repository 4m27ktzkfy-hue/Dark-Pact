import Foundation
import SwiftUI

// MARK: - Уведомления-награды на экране игры

/// Вид награды, которую можно забрать прямо с игрового экрана.
enum RewardOfferKind: String, Codable, CaseIterable {
    case influence
    case usdt
    case followers
    case relic
    case tapBoost
    case incomeBoost
    case sectFaith
    case elixir

    var title: String {
        switch self {
        case .influence: return "Дар влияния"
        case .usdt: return "Тёмная казна"
        case .followers: return "Новые души"
        case .relic: return "Найдена реликвия"
        case .tapBoost: return "Пламя проповеди"
        case .incomeBoost: return "Волна изобилия"
        case .sectFaith: return "Общее попечение"
        case .elixir: return "Готовый эликсир"
        }
    }

    var defaultDescription: String {
        switch self {
        case .influence: return "Разовый приток влияния в казну секты."
        case .usdt: return "USDT поступает на счёт секты."
        case .followers: return "В секту приходят новые ученики."
        case .relic: return "Древняя реликвия ждёт своего часа."
        case .tapBoost: return "Сила проповеди ×2 на 10 минут."
        case .incomeBoost: return "Весь доход ×2 на 10 минут."
        case .sectFaith: return "Вера людей секты укрепляется."
        case .elixir: return "Сваренный в лаборатории эликсир ждёт, когда его заберут."
        }
    }

    var symbol: String {
        switch self {
        case .influence: return "flame.fill"
        case .usdt: return "dollarsign.circle.fill"
        case .followers: return "person.2.fill"
        case .relic: return "shippingbox.fill"
        case .tapBoost: return "hand.tap.fill"
        case .incomeBoost: return "chart.line.uptrend.xyaxis"
        case .sectFaith: return "heart.fill"
        case .elixir: return "testtube.2"
        }
    }

    var tint: Color {
        switch self {
        case .influence: return .inkAmber
        case .usdt: return .inkUsdt
        case .followers: return .inkAmberHi
        case .relic: return .inkPurple
        case .tapBoost: return .inkRedBright
        case .incomeBoost: return .inkAmberHi
        case .sectFaith: return .inkAmberHi
        case .elixir: return .inkAmberHi
        }
    }
}

/// Сохраняемое уведомление с наградой и кнопкой «ЗАБРАТЬ».
struct RewardOffer: Codable, Identifiable, Equatable {
    let id: UUID
    let kind: RewardOfferKind
    let amount: Double
    let payload: String?
    let createdAt: Date

    init(id: UUID = UUID(), kind: RewardOfferKind, amount: Double, payload: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.kind = kind
        self.amount = amount
        self.payload = payload
        self.createdAt = createdAt
    }

    var elixir: AlchemyElixirID? {
        guard kind == .elixir, let payload else { return nil }
        return AlchemyElixirID(rawValue: payload)
    }

    var title: String { elixir?.name ?? kind.title }
    var symbol: String { elixir?.symbol ?? kind.symbol }
    var tint: Color { elixir?.tint ?? kind.tint }

    var detail: String {
        switch kind {
        case .influence:
            return "+\(Fmt.n(amount)) влияния"
        case .usdt:
            return "+\(Fmt.rate(amount)) USDT"
        case .followers:
            return "+\(Fmt.n(amount)) учеников"
        case .relic:
            if let raw = payload, let relic = RelicID(rawValue: raw), let def = RelicDef.def(relic) {
                return "Реликвия «\(def.name)»: +\(Fmt.rate(def.bonus * 100))% ко всему доходу"
            }
            return "Редкая реликвия"
        case .tapBoost:
            return "×2 к силе проповеди на \(Fmt.duration(amount))"
        case .incomeBoost:
            return "×2 ко всему доходу на \(Fmt.duration(amount))"
        case .sectFaith:
            return "+\(Fmt.n(amount)) веры всем остальным людям секты"
        case .elixir:
            if let def = elixir { return def.effectText }
            return "Эликсир готов"
        }
    }
}

enum RewardOfferRule {
    static let maxOffers = 3
    static let baseInterval: ClosedRange<Double> = 240...420
    static let boostDuration: TimeInterval = 10 * 60
    static let maxOfflineOffers = 2
    static let boostMultiplier: Double = 2.0

    static func nextInterval() -> TimeInterval {
        Double.random(in: baseInterval)
    }
}
