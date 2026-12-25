import Foundation

// MARK: - Должности секты

enum SectPositionID: String, CaseIterable, Identifiable, Codable {
    case abbot, preacher, treasurer, reliquaryKeeper, inquisitor, missionary

    var id: String { rawValue }

    var title: String {
        switch self {
        case .abbot: return "Настоятель"
        case .preacher: return "Проповедник"
        case .treasurer: return "Казначей"
        case .reliquaryKeeper: return "Смотритель реликвария"
        case .inquisitor: return "Инквизитор"
        case .missionary: return "Миссионер"
        }
    }

    var symbol: String {
        switch self {
        case .abbot: return "crown.fill"
        case .preacher: return "megaphone.fill"
        case .treasurer: return "banknote.fill"
        case .reliquaryKeeper: return "shippingbox.fill"
        case .inquisitor: return "magnifyingglass"
        case .missionary: return "paperplane.fill"
        }
    }

    var desc: String {
        switch self {
        case .abbot: return "Повышает веру всех людей общины."
        case .preacher: return "Усиливает силу проповеди."
        case .treasurer: return "Увеличивает доход секты."
        case .reliquaryKeeper: return "Усиливает бонусы святынь в реликварии."
        case .inquisitor: return "Повышает шанс успеха дел инквизиции."
        case .missionary: return "Ускоряет миссии в чужие страны."
        }
    }

    /// Базовый эффект при среднем человеке (множитель должности 1,0).
    var baseEffect: Double {
        switch self {
        case .abbot: return 0.15
        case .preacher: return 0.10
        case .treasurer: return 0.08
        case .reliquaryKeeper: return 0.12
        case .inquisitor: return 0.06
        case .missionary: return 0.15
        }
    }

    /// Текст текущего эффекта с конкретным числом.
    func effectText(_ value: Double) -> String {
        switch self {
        case .abbot:
            return "Вера всех +\(Fmt.n(value * 0.02 * 60, decimals: 2))% в минуту"
        case .preacher:
            return "+\(Fmt.n(value * 100, decimals: 1))% к силе проповеди"
        case .treasurer:
            return "+\(Fmt.n(value * 100, decimals: 1))% к доходу"
        case .reliquaryKeeper:
            return "+\(Fmt.n(value * 100, decimals: 1))% к бонусам святынь"
        case .inquisitor:
            return "+\(Fmt.n(value * 100, decimals: 1))% к шансу дел инквизиции"
        case .missionary:
            return "+\(Fmt.n(value * 100, decimals: 1))% к скорости миссий"
        }
    }
}
