import SwiftUI

// MARK: - Строения секты

enum BuildingEffect: String, CaseIterable {
    case followerIncome, followerRate, mediaIncome, tap, eventReward, countryIncome, raidPower, income
}

enum BuildingSilhouette {
    case hall, dormitory, scriptorium, seminary, bellTower, crypt, chapel, citadel

    /// Пиксельная сетка 11×11 для силуэта сооружения.
    var glyph: [String] {
        switch self {
        case .hall:
            return [
                "...........",
                ".....#.....",
                "....###....",
                "...#####...",
                "..#######..",
                ".#########.",
                "###########",
                "#.#.#.#.#.#",
                "###########",
                "#.#.#.#.#.#",
                "###########",
            ]
        case .dormitory:
            return [
                "...........",
                "...........",
                ".#########.",
                "###########",
                "##.#.#.#.##",
                "###########",
                "##.#.#.#.##",
                "###########",
                "##.#.#.#.##",
                "###########",
                "###########",
            ]
        case .scriptorium:
            return [
                ".....#.....",
                "....###....",
                ".....#.....",
                "..#######..",
                ".#########.",
                "###########",
                "##.......##",
                "###.###.###",
                "##.......##",
                "###########",
                "###########",
            ]
        case .seminary:
            return [
                ".....#.....",
                "....###....",
                "...#####...",
                "..#######..",
                ".#########.",
                "###########",
                "##.#.#.#.##",
                "###########",
                "##.#.#.#.##",
                "###########",
                "###########",
            ]
        case .bellTower:
            return [
                ".....#.....",
                "....###....",
                "...#.#.#...",
                "....###....",
                "....###....",
                "...#####...",
                "....###....",
                "....###....",
                "....###....",
                "...#####...",
                "###########",
            ]
        case .crypt:
            return [
                "...........",
                "...........",
                "...........",
                "###########",
                "#.........#",
                "#..#####..#",
                "#.##...##.#",
                "#.#.....#.#",
                "#.#.....#.#",
                "#.#.....#.#",
                "###########",
            ]
        case .chapel:
            return [
                ".....#.....",
                ".....#.....",
                "....###....",
                "...#####...",
                "..#######..",
                ".#########.",
                "###########",
                "###.#.#.###",
                "###########",
                "###.#.#.###",
                "###########",
            ]
        case .citadel:
            return [
                "#.#.#.#.#.#",
                "###########",
                "##.......##",
                "##.#.#.#.##",
                "###########",
                "#####.#####",
                "#####.#####",
                "#####.#.###",
                "#####.#.###",
                "###########",
                "###########",
            ]
        }
    }

    var systemSymbol: String {
        switch self {
        case .hall: return "fork.knife"
        case .dormitory: return "bed.double.fill"
        case .scriptorium: return "book.closed.fill"
        case .seminary: return "graduationcap.fill"
        case .bellTower: return "bell.fill"
        case .crypt: return "archivebox.fill"
        case .chapel: return "building.columns.fill"
        case .citadel: return "building.2.fill"
        }
    }
}

struct BuildingDef: Identifiable {
    let id: String
    let name: String
    let flavor: String
    let effect: BuildingEffect
    let bonus: Double
    let cost: Double
    /// Длительности фаз в часах; всего 4–6 фаз по 3–8 часов (15–45 часов).
    let phaseHours: [Double]
    let silhouette: BuildingSilhouette
    /// Предел людей в секте после завершения этой стройки.
    let peopleLimitAfter: Int

    var phases: Int { phaseHours.count }

    var phaseDurations: [TimeInterval] { phaseHours.map { $0 * 3600 } }

    var totalDuration: TimeInterval { phaseDurations.reduce(0, +) }

    var peopleCapGain: Int {
        let before = previousDef?.peopleLimitAfter ?? SectPeopleInfo.baseMaxPeople
        return max(0, peopleLimitAfter - before)
    }

    var previousDef: BuildingDef? {
        guard let index = BuildingDef.all.firstIndex(where: { $0.id == id }), index > 0 else { return nil }
        return BuildingDef.all[index - 1]
    }

    func effectText() -> String {
        let pct = Fmt.rate(bonus * 100)
        switch effect {
        case .followerIncome: return "+\(pct)% к доходу учеников"
        case .followerRate: return "+\(pct)% к притоку учеников"
        case .mediaIncome: return "+\(pct)% к доходу СМИ"
        case .tap: return "+\(pct)% к силе проповеди"
        case .eventReward: return "+\(pct)% к наградам событий"
        case .countryIncome: return "+\(pct)% к доходу стран"
        case .raidPower: return "+\(pct)% к силе проповеди"
        case .income: return "+\(pct)% ко всему доходу"
        }
    }

    var accent: Color {
        switch effect {
        case .followerIncome, .followerRate: return .inkAmberHi
        case .mediaIncome, .eventReward: return .inkAmber
        case .tap: return .inkRedBright
        case .countryIncome, .income: return .inkAmberHi
        case .raidPower: return .inkRedBright
        }
    }

    static func def(_ id: String) -> BuildingDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [BuildingDef] = [
        BuildingDef(id: "refectory", name: "Трапезная",
                    flavor: "Длинные столы и общая молитва перед каждой миской.",
                    effect: .followerIncome, bonus: 0.05, cost: 2_500,
                    phaseHours: [3.75, 3.75, 3.75, 3.75], silhouette: .hall,
                    peopleLimitAfter: 300),
        BuildingDef(id: "dormitory", name: "Общежитие",
                    flavor: "Койки в три яруса — зато свои, не на улице.",
                    effect: .followerRate, bonus: 0.08, cost: 6_000,
                    phaseHours: [3.75, 5, 5, 6.25], silhouette: .dormitory,
                    peopleLimitAfter: 450),
        BuildingDef(id: "scriptorium", name: "Скрипторий",
                    flavor: "Переписчики трудятся ночами, чтобы слова Пакта звучали громче.",
                    effect: .mediaIncome, bonus: 0.08, cost: 15_000,
                    phaseHours: [5, 5, 5, 5, 5], silhouette: .scriptorium,
                    peopleLimitAfter: 700),
        BuildingDef(id: "seminary", name: "Семинария",
                    flavor: "Здесь учат проповедовать так, чтобы не оставалось сомнений.",
                    effect: .tap, bonus: 0.06, cost: 40_000,
                    phaseHours: [5, 6.25, 6.25, 7.5], silhouette: .seminary,
                    peopleLimitAfter: 1000),
        BuildingDef(id: "bellTower", name: "Колокольня",
                    flavor: "Её звон слышен даже тем, кто ещё не знает о Пакте.",
                    effect: .eventReward, bonus: 0.08, cost: 100_000,
                    phaseHours: [5, 5, 5, 5, 5], silhouette: .bellTower,
                    peopleLimitAfter: 1400),
        BuildingDef(id: "chapel", name: "Часовня",
                    flavor: "Скромный алтарь для чужих земель, где ещё не ступала твоя тень.",
                    effect: .countryIncome, bonus: 0.08, cost: 250_000,
                    phaseHours: [5, 6.25, 6.25, 6.25, 6.25], silhouette: .chapel,
                    peopleLimitAfter: 1900),
        BuildingDef(id: "dungeons", name: "Сокровищница",
                    flavor: "Толстые стены, крепкие двери и очень тихие коридоры.",
                    effect: .raidPower, bonus: 0.10, cost: 350_000,
                    phaseHours: [5, 7.5, 7.5, 7.5, 7.5], silhouette: .crypt,
                    peopleLimitAfter: 2400),
        BuildingDef(id: "citadel", name: "Цитадель",
                    flavor: "Последний оплот Пакта, венец всех прошлых строек.",
                    effect: .income, bonus: 0.08, cost: 900_000,
                    phaseHours: [7.5, 7.5, 7.5, 7.5, 7.5, 7.5], silhouette: .citadel,
                    peopleLimitAfter: 3000),
    ]
}

/// Текущее состояние стройки: номер фазы, прогресс фазы и остаток времени.
struct BuildingProgressState: Equatable {
    let completedPhases: Int
    let phaseFraction: Double
    let phaseRemaining: TimeInterval
    let totalFraction: Double
    let isComplete: Bool
}

extension BuildingDef {
    func progressState(startedAt: Date, now: Date) -> BuildingProgressState {
        let elapsed = max(0, now.timeIntervalSince(startedAt))
        guard totalDuration > 0 else {
            return BuildingProgressState(completedPhases: phases, phaseFraction: 1,
                                         phaseRemaining: 0, totalFraction: 1, isComplete: true)
        }
        var remaining = elapsed
        for (index, duration) in phaseDurations.enumerated() {
            if remaining >= duration {
                remaining -= duration
                continue
            }
            let fraction = duration > 0 ? remaining / duration : 1
            return BuildingProgressState(completedPhases: index,
                                         phaseFraction: min(1, max(0, fraction)),
                                         phaseRemaining: max(0, duration - remaining),
                                         totalFraction: min(1, elapsed / totalDuration),
                                         isComplete: false)
        }
        return BuildingProgressState(completedPhases: phases,
                                     phaseFraction: 1,
                                     phaseRemaining: 0,
                                     totalFraction: 1,
                                     isComplete: true)
    }
}
