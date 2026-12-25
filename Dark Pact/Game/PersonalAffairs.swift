import Foundation

// MARK: - Личные дела людей секты

enum PersonalAffairKind: String, Codable, CaseIterable {
    case villageCandles, secretTemple, oldDebt, hiddenFear, communityFeast, secretPast

    func content(for person: SectPerson, cost: Double) -> PersonalAffairContent {
        let city = person.cardCity
        let craft = person.cardCraft
        let weakness = person.cardWeakness
        let trait = person.cardTraits.first?.name ?? "странность"
        switch self {
        case .villageCandles:
            return PersonalAffairContent(
                title: "Свечи для родного города",
                text: "Просит \(Fmt.n(cost)) влияния на свечи для храма в городе \(city). Говорит, что там всё ещё помнят Пакт.",
                fulfillLabel: "Дать на свечи",
                refuseLabel: "Отказать")
        case .secretTemple:
            return PersonalAffairContent(
                title: "Тайный поход в чужой храм",
                text: "По ночам уходит молиться в чужой храм и просит \(Fmt.n(cost)) влияния, чтобы скрыть это. Слабость «\(weakness)» толкает искать защиты у чужих алтарей.",
                fulfillLabel: "Скрыть тайну",
                refuseLabel: "Отказать")
        case .oldDebt:
            return PersonalAffairContent(
                title: "Старый долг",
                text: "Бывшие товарищи по ремеслу (\(craft)) требуют вернуть старый долг. Просит \(Fmt.n(cost)) влияния, чтобы расплатиться.",
                fulfillLabel: "Закрыть долг",
                refuseLabel: "Отказать")
        case .hiddenFear:
            return PersonalAffairContent(
                title: "Слабость не даёт спать",
                text: "Просит \(Fmt.n(cost)) влияния на оберег и свечи: слабость «\(weakness)» не даёт спокойно спать по ночам.",
                fulfillLabel: "Купить оберег",
                refuseLabel: "Отказать")
        case .communityFeast:
            return PersonalAffairContent(
                title: "Праздник для общины",
                text: "Затевает общий праздник в память о родном городе \(city) и просит \(Fmt.n(cost)) влияния на вино и свечи.",
                fulfillLabel: "Устроить праздник",
                refuseLabel: "Отказать")
        case .secretPast:
            return PersonalAffairContent(
                title: "Тайна прошлого",
                text: "Скрывает тайну из прошлого в городе \(city); черта «\(trait)» мешает держать язык за зубами. Просит \(Fmt.n(cost)) влияния, чтобы замять слухи.",
                fulfillLabel: "Замять слухи",
                refuseLabel: "Отказать")
        }
    }

    func consequence(for person: SectPerson, fulfill: Bool) -> PersonalAffairConsequence {
        let city = person.cardCity
        let weakness = person.cardWeakness
        switch self {
        case .villageCandles:
            return fulfill
                ? PersonalAffairConsequence(faithDelta: 8, loyaltyDelta: 12, allFaithDelta: 0,
                                            revealWeakness: false, leaveChance: 0,
                                            resultText: "Свечи зажжены в городе \(city): вера и преданность человека окрепли.")
                : PersonalAffairConsequence(faithDelta: -10, loyaltyDelta: -14, allFaithDelta: 0,
                                            revealWeakness: false, leaveChance: 0.15,
                                            resultText: "Просьба о свечах осталась без ответа: человек замкнулся в себе.")
        case .secretTemple:
            return fulfill
                ? PersonalAffairConsequence(faithDelta: 5, loyaltyDelta: 16, allFaithDelta: 0,
                                            revealWeakness: true, leaveChance: 0,
                                            resultText: "Тайные походы удалось скрыть, но слабость «\(weakness)» стала известна общине.")
                : PersonalAffairConsequence(faithDelta: -8, loyaltyDelta: -18, allFaithDelta: 0,
                                            revealWeakness: true, leaveChance: 0.25,
                                            resultText: "О чужих молитвах узнали: слабость «\(weakness)» раскрыта, вера и лояльность пошатнулись.")
        case .oldDebt:
            return fulfill
                ? PersonalAffairConsequence(faithDelta: 5, loyaltyDelta: 15, allFaithDelta: 0,
                                            revealWeakness: false, leaveChance: 0,
                                            resultText: "Долг закрыт: человек впервые за долгое время выдохнул спокойно.")
                : PersonalAffairConsequence(faithDelta: -6, loyaltyDelta: -16, allFaithDelta: 0,
                                            revealWeakness: false, leaveChance: 0.20,
                                            resultText: "Долг так и остался висеть: человек стал мрачнее.")
        case .hiddenFear:
            return fulfill
                ? PersonalAffairConsequence(faithDelta: 7, loyaltyDelta: 10, allFaithDelta: 0,
                                            revealWeakness: true, leaveChance: 0,
                                            resultText: "Оберег и свечи куплены: слабость «\(weakness)» больше не тревожит ночами.")
                : PersonalAffairConsequence(faithDelta: -9, loyaltyDelta: -10, allFaithDelta: 0,
                                            revealWeakness: false, leaveChance: 0.20,
                                            resultText: "Просьба о помощи осталась без ответа: вера дала трещину.")
        case .communityFeast:
            return fulfill
                ? PersonalAffairConsequence(faithDelta: 6, loyaltyDelta: 8, allFaithDelta: 4,
                                            revealWeakness: false, leaveChance: 0,
                                            resultText: "Праздник удался на славу: вся община укрепилась в вере.")
                : PersonalAffairConsequence(faithDelta: -7, loyaltyDelta: -8, allFaithDelta: 0,
                                            revealWeakness: false, leaveChance: 0.10,
                                            resultText: "Праздник отменился: в общине повисло уныние.")
        case .secretPast:
            return fulfill
                ? PersonalAffairConsequence(faithDelta: 4, loyaltyDelta: 18, allFaithDelta: 0,
                                            revealWeakness: true, leaveChance: 0,
                                            resultText: "Слухи замяты: преданность человека крепка, а тайная слабость раскрыта.")
                : PersonalAffairConsequence(faithDelta: -6, loyaltyDelta: -22, allFaithDelta: 0,
                                            revealWeakness: true, leaveChance: 0.35,
                                            resultText: "О тайне прошлого узнали: человек может не выдержать позора.")
        }
    }
}

struct PersonalAffairContent {
    let title: String
    let text: String
    let fulfillLabel: String
    let refuseLabel: String
}

struct PersonalAffairConsequence {
    let faithDelta: Double
    let loyaltyDelta: Double
    let allFaithDelta: Double
    let revealWeakness: Bool
    let leaveChance: Double
    let resultText: String
}

/// Активное личное дело человека; хранится в сохранении до решения игрока.
struct PersonalAffair: Codable, Equatable, Identifiable {
    let id: UUID
    let personID: UUID
    let kind: PersonalAffairKind
    let createdAt: Date
    let cost: Double
}

/// Запись о принятом решении в истории карточки человека.
struct PersonAffairRecord: Codable, Equatable, Identifiable {
    let id: UUID
    let date: Date
    let title: String
    let decision: String
    let result: String
}
