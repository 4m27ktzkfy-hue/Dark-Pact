import Foundation
import SwiftUI

// MARK: - Праздники и посты недельного календаря

enum FestivalKind {
    case countryIncome, followerIncome, tapPower, followerRate, raidPower, eventReward, allIncome
}

enum FestivalCelebration {
    case influence, followers
}

struct FestivalDef: Identifiable {
    let id: Int              // 0 — понедельник ... 6 — воскресенье
    let name: String
    let shortDay: String     // ПН, ВТ, ...
    let dayName: String      // Понедельник, ...
    let bonusText: String
    let flavor: String
    let symbol: String
    let kind: FestivalKind
    let multiplier: Double
    let isFeast: Bool
    let celebration: FestivalCelebration

    static let all: [FestivalDef] = [
        FestivalDef(id: 0, name: "Пост пепла", shortDay: "ПН", dayName: "Понедельник",
                    bonusText: "+50% к доходу стран",
                    flavor: "Пепел удобряет почву: страны мира приносят больше обычного.",
                    symbol: "smoke.fill", kind: .countryIncome, multiplier: 1.5,
                    isFeast: false, celebration: .influence),
        FestivalDef(id: 1, name: "День десятины", shortDay: "ВТ", dayName: "Вторник",
                    bonusText: "+50% к доходу учеников",
                    flavor: "Каждый ученик несёт в казну больше, чем вчера.",
                    symbol: "percent", kind: .followerIncome, multiplier: 1.5,
                    isFeast: true, celebration: .followers),
        FestivalDef(id: 2, name: "Ночь свечей", shortDay: "СР", dayName: "Среда",
                    bonusText: "×2 к силе проповеди",
                    flavor: "Тьма отступает, и слова звучат вдвое громче.",
                    symbol: "flame.fill", kind: .tapPower, multiplier: 2.0,
                    isFeast: true, celebration: .influence),
        FestivalDef(id: 3, name: "Великое бдение", shortDay: "ЧТ", dayName: "Четверг",
                    bonusText: "×2 к ученикам в секунду",
                    flavor: "Секта не спит — и ряды её растут вдвое быстрее.",
                    symbol: "moon.stars.fill", kind: .followerRate, multiplier: 2.0,
                    isFeast: true, celebration: .followers),
        FestivalDef(id: 4, name: "Кровавая пятница", shortDay: "ПТ", dayName: "Пятница",
                    bonusText: "×2 к силе рейдов",
                    flavor: "В этот день чужие алтари горят ярче.",
                    symbol: "shield.fill", kind: .raidPower, multiplier: 2.0,
                    isFeast: false, celebration: .influence),
        FestivalDef(id: 5, name: "Суббота пророков", shortDay: "СБ", dayName: "Суббота",
                    bonusText: "×2 к наградам всплесков",
                    flavor: "Слухи и видения разлетаются вдвое быстрее.",
                    symbol: "megaphone.fill", kind: .eventReward, multiplier: 2.0,
                    isFeast: true, celebration: .followers),
        FestivalDef(id: 6, name: "Воскресенье Пакта", shortDay: "ВС", dayName: "Воскресенье",
                    bonusText: "+50% ко всему доходу",
                    flavor: "День, когда вся секта празднует силу договора.",
                    symbol: "crown.fill", kind: .allIncome, multiplier: 1.5,
                    isFeast: true, celebration: .followers),
    ]

    static func def(_ index: Int) -> FestivalDef {
        all[((index % 7) + 7) % 7]
    }
}

// MARK: - Расчёт дня недели от даты старта секты

enum FestivalCalendar {
    /// Сколько календарных дней прошло с даты старта секты.
    static func dayNumber(since start: Date, now: Date = Date()) -> Int {
        let cal = Calendar.current
        let from = cal.startOfDay(for: start)
        let to = cal.startOfDay(for: now)
        let days = cal.dateComponents([.day], from: from, to: to).day ?? 0
        return max(0, days)
    }

    /// День недели: 0 — понедельник ... 6 — воскресенье. Отсчёт идёт от даты старта секты.
    static func weekdayIndex(since start: Date, now: Date = Date()) -> Int {
        let cal = Calendar.current
        let startWeekday = cal.component(.weekday, from: start) // 1 = вс ... 7 = сб
        let mondayBased = (startWeekday + 5) % 7
        return (mondayBased + dayNumber(since: start, now: now)) % 7
    }

    /// Секунд до полуночи — смены праздника.
    static func secondsUntilNextDay(now: Date = Date()) -> TimeInterval {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        guard let tomorrow = cal.date(byAdding: .day, value: 1, to: today) else { return 0 }
        return max(0, tomorrow.timeIntervalSince(now))
    }
}

/// Итог обряда «Отметить праздник».
struct FestivalReward: Identifiable {
    let id = UUID()
    let festivalName: String
    let influence: Double
    let followers: Double
}
