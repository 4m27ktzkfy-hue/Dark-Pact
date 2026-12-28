import Foundation
import SwiftUI

// MARK: - Алхимическая лаборатория

/// Вид эликсира, который можно сварить в лаборатории.
/// Цены фиксированные и не зависят от дохода игрока.
enum AlchemyElixirID: String, CaseIterable, Codable, Identifiable {
    case fury, treasury, faith, devotion

    var id: String { rawValue }

    var name: String {
        switch self {
        case .fury: return "Эликсир ярости"
        case .treasury: return "Эликсир казны"
        case .faith: return "Эликсир веры"
        case .devotion: return "Эликсир преданности"
        }
    }

    var desc: String {
        switch self {
        case .fury: return "Алая настойка из жгучих трав. Каждое касание алтаря бьёт втрое сильнее."
        case .treasury: return "Густая золотая жидкость. Казна Пакта удваивается на четверть часа."
        case .faith: return "Дымчатый настой. Дары каждого члена секты усиливаются вдвое на четверть часа."
        case .devotion: return "Сладкая приманка для верных. Все члены секты привязываются к Пакту крепче."
        }
    }

    var effectText: String {
        switch self {
        case .fury: return "Сила проповеди ×3 на 10 минут"
        case .treasury: return "Весь доход USDT ×2 на 15 минут"
        case .faith: return "Вера людей секты ×2 на 15 минут"
        case .devotion: return "+20 преданности всей секте"
        }
    }

    var symbol: String {
        switch self {
        case .fury: return "bolt.fill"
        case .treasury: return "dollarsign.circle.fill"
        case .faith: return "flame.fill"
        case .devotion: return "heart.fill"
        }
    }

    var tint: Color {
        switch self {
        case .fury: return .inkRedBright
        case .treasury: return .inkUsdt
        case .faith: return .inkAmber
        case .devotion: return .inkAmberHi
        }
    }

    /// Время варки в реальном времени.
    var brewDuration: TimeInterval {
        switch self {
        case .fury: return 10 * 60
        case .treasury: return 30 * 60
        case .faith: return 15 * 60
        case .devotion: return 5 * 60
        }
    }

    /// Длительность эффекта после получения; 0 — эффект применяется сразу.
    var effectDuration: TimeInterval {
        switch self {
        case .fury: return 10 * 60
        case .treasury: return 15 * 60
        case .faith: return 15 * 60
        case .devotion: return 0
        }
    }

    var priceKind: AlchemyPriceKind {
        switch self {
        case .fury, .treasury, .faith: return .usdt
        case .devotion: return .influence
        }
    }

    var price: Double {
        switch self {
        case .fury: return 250
        case .treasury: return 500
        case .faith: return 300
        case .devotion: return 1500
        }
    }

    var priceText: String {
        switch priceKind {
        case .usdt: return "\(Fmt.rate(price)) USDT"
        case .influence: return "\(Fmt.n(price)) влияния"
        }
    }
}

enum AlchemyPriceKind {
    case usdt, influence
}

enum AlchemyRule {
    static let slots = 2
    static let secondSlotCost: Double = 1200
    static let loyaltyGain: Double = 20
}

/// Идущая варка в одном из слотов лаборатории.
struct AlchemyBrew: Codable, Equatable, Identifiable {
    let id: UUID
    let slot: Int
    let elixir: AlchemyElixirID
    let startedAt: Date
    let endsAt: Date

    init(id: UUID = UUID(), slot: Int, elixir: AlchemyElixirID, startedAt: Date, endsAt: Date) {
        self.id = id
        self.slot = slot
        self.elixir = elixir
        self.startedAt = startedAt
        self.endsAt = endsAt
    }

    var name: String { elixir.name }
    var symbol: String { elixir.symbol }

    func remaining(now: Date = Date()) -> TimeInterval {
        max(0, endsAt.timeIntervalSince(now))
    }

    func progress(now: Date = Date()) -> Double {
        let total = max(1, endsAt.timeIntervalSince(startedAt))
        let left = max(0, endsAt.timeIntervalSince(now))
        return max(0, min(1, 1 - left / total))
    }
}
