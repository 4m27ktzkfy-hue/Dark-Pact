import Foundation

// MARK: - Ересь в обращённых странах

/// Разновидность ереси: описание дела и его символ.
struct HeresyTrialTemplate: Identifiable {
    let id: String
    let title: String
    let desc: String
    let symbol: String

    static func def(_ id: String) -> HeresyTrialTemplate? {
        all.first(where: { $0.id == id })
    }

    static let all: [HeresyTrialTemplate] = [
        HeresyTrialTemplate(id: "doubleFaith", title: "Двоеверие",
                            desc: "Верные тайком молятся старым иконам и путают Пакт с прежним культом. Инквизиторы должны выжечь ересь, пока она не расползлась по стране.",
                            symbol: "flame.fill"),
        HeresyTrialTemplate(id: "falseProphet", title: "Лжепророк",
                            desc: "Самозваный проповедник собирает толпы и говорит, что слышит волю Пакта лучше твоих жрецов.",
                            symbol: "person.fill"),
        HeresyTrialTemplate(id: "bloodRite", title: "Кровавый обряд",
                            desc: "В подвалах режут скот и людей по чужому обряду. Народ шепчется, что Пакт требует слишком многого.",
                            symbol: "drop.fill"),
        HeresyTrialTemplate(id: "hiddenChoir", title: "Тайный хор",
                            desc: "По ночам в храмах звучат гимны на незнакомом языке. Еретики поют о «настоящем» хозяине мира.",
                            symbol: "music.note"),
        HeresyTrialTemplate(id: "reliquaryCult", title: "Культ реликвария",
                            desc: "Вокруг старой реликвии сложился культ: ей поклоняются больше, чем самому Пакту.",
                            symbol: "shippingbox.fill"),
        HeresyTrialTemplate(id: "merchantHeresy", title: "Купеческая ересь",
                            desc: "Богатые купцы платят жрецам, чтобы те толковали учение в их пользу. Вера стала товаром.",
                            symbol: "banknote.fill"),
        HeresyTrialTemplate(id: "silentSchism", title: "Тихий раскол",
                            desc: "Часть паствы перестала ходить на службы и собирается по домам. Они называют себя «истинной ветвью».",
                            symbol: "person.2.fill"),
        HeresyTrialTemplate(id: "oldGods", title: "Возврат старых богов",
                            desc: "На площадях снова ставят идолов, а проповедники Пакта вдруг забывают слова. Старое не желает уходить.",
                            symbol: "moon.fill"),
    ]
}

/// Активное дело инквизиции. Живёт до expiresAt; если не успеть — доход страны падает.
struct HeresyCase: Codable, Equatable, Identifiable {
    let id: UUID
    let countryID: String
    let templateID: String
    let startedAt: Date
    let expiresAt: Date
    let cost: Double
}

/// Последствие пропущенного дела: временное снижение дохода страны.
struct HeresyPenalty: Codable, Equatable {
    let countryID: String
    let endsAt: Date
    let incomeFactor: Double
}

/// Итог отправки инквизиторов — показывается всплывающей карточкой.
struct HeresyResult: Identifiable {
    let id = UUID()
    let success: Bool
    let title: String
    let countryName: String
    let text: String
    let rewardKind: HeresyRewardKind?
}

enum HeresyRewardKind: String, Codable {
    case influence, trophy, essence
}
