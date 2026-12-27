import Foundation

// MARK: - Реликварий: коллекция святынь

enum ShrineBonusKind: String, CaseIterable {
    case income
    case raidPower
    case inquisition
    case eventReward

    var title: String {
        switch self {
        case .income: return "Доход"
        case .raidPower: return "Сила проповеди"
        case .inquisition: return "Шанс инквизиции"
        case .eventReward: return "Награды событий"
        }
    }
}

enum ShrineID: String, CaseIterable, Identifiable {
    case tear
    case nail
    case ash
    case candle
    case cross
    case chalice
    case eye
    case bell
    case crown
    case key
    case seal
    case halo

    var id: String { rawValue }
}

struct ShrineDef: Identifiable {
    let id: ShrineID
    let name: String
    let bonusKind: ShrineBonusKind
    let bonusValue: Double
    let dismantleEssence: Int
    let glyph: [String]

    static let maxUpgradeLevel = 3
    /// Цена усиления в влиянии — статичная и мягкая.
    static let upgradeCosts = [25_000, 75_000, 200_000]
    static let dismantleInfluencePerPoint = 12_000
    static let upgradeBonusStep = 0.5

    /// Цена усиления до следующего уровня (влияние) или nil на максимуме.
    static func upgradeCost(toReach level: Int) -> Int? {
        guard level >= 0, level < upgradeCosts.count else { return nil }
        return upgradeCosts[level]
    }

    var dismantleInfluence: Int { dismantleEssence * Self.dismantleInfluencePerPoint }

    /// Бонус святыни с учётом уровня усиления: +50% от базового за каждый уровень.
    func bonusValue(atLevel level: Int) -> Double {
        let clamped = max(0, min(Self.maxUpgradeLevel, level))
        return bonusValue * (1 + Self.upgradeBonusStep * Double(clamped))
    }

    func bonusText(atLevel level: Int) -> String {
        let percent = Fmt.rate(bonusValue(atLevel: level) * 100)
        switch bonusKind {
        case .income:
            return "+\(percent)% к доходу"
        case .raidPower:
            return "+\(percent)% к силе проповеди"
        case .inquisition:
            return "+\(percent)% к шансу инквизиции"
        case .eventReward:
            return "+\(percent)% к наградам событий"
        }
    }

    var bonusText: String { bonusText(atLevel: 0) }

    static func def(_ id: ShrineID) -> ShrineDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [ShrineDef] = [
        ShrineDef(id: .tear, name: "Слеза бездны", bonusKind: .income, bonusValue: 0.06,
                  dismantleEssence: 2, glyph: [
                    "...#...",
                    "..#.#..",
                    "..#.#..",
                    ".#...#.",
                    ".#...#.",
                    "..#.#..",
                    "...#...",
                  ]),
        ShrineDef(id: .nail, name: "Кровавый гвоздь", bonusKind: .raidPower, bonusValue: 0.08,
                  dismantleEssence: 2, glyph: [
                    "..###..",
                    "...#...",
                    "...#...",
                    "...#...",
                    "...#...",
                    "...#...",
                    "..###..",
                  ]),
        ShrineDef(id: .ash, name: "Пепел мученика", bonusKind: .eventReward, bonusValue: 0.06,
                  dismantleEssence: 2, glyph: [
                    "...#...",
                    "..#.#..",
                    "..###..",
                    ".#####.",
                    ".##.##.",
                    "..###..",
                    "...#...",
                  ]),
        ShrineDef(id: .candle, name: "Чёрная свеча", bonusKind: .income, bonusValue: 0.04,
                  dismantleEssence: 2, glyph: [
                    "...#...",
                    "..#.#..",
                    "..###..",
                    "...#...",
                    "...#...",
                    "...#...",
                    "..###..",
                  ]),
        ShrineDef(id: .cross, name: "Крест отступника", bonusKind: .income, bonusValue: 0.08,
                  dismantleEssence: 3, glyph: [
                    "...#...",
                    "...#...",
                    "...#...",
                    "#######",
                    "...#...",
                    "...#...",
                    "...#...",
                  ]),
        ShrineDef(id: .chalice, name: "Чаша пролитой крови", bonusKind: .raidPower, bonusValue: 0.10,
                  dismantleEssence: 3, glyph: [
                    "#######",
                    ".#####.",
                    "..###..",
                    "...#...",
                    "...#...",
                    "...#...",
                    "..###..",
                  ]),
        ShrineDef(id: .eye, name: "Око святого", bonusKind: .inquisition, bonusValue: 0.05,
                  dismantleEssence: 2, glyph: [
                    ".......",
                    "..###..",
                    ".#####.",
                    "##.#.##",
                    ".#####.",
                    "..###..",
                    ".......",
                  ]),
        ShrineDef(id: .bell, name: "Язык колокола", bonusKind: .eventReward, bonusValue: 0.08,
                  dismantleEssence: 3, glyph: [
                    "...#...",
                    "..###..",
                    "..###..",
                    ".#####.",
                    ".#####.",
                    "#######",
                    "...#...",
                  ]),
        ShrineDef(id: .crown, name: "Терновый венец", bonusKind: .income, bonusValue: 0.10,
                  dismantleEssence: 3, glyph: [
                    ".......",
                    "#.#.#.#",
                    ".#####.",
                    "#.#.#.#",
                    ".#####.",
                    "#.#.#.#",
                    ".......",
                  ]),
        ShrineDef(id: .key, name: "Ключ от склепа", bonusKind: .raidPower, bonusValue: 0.12,
                  dismantleEssence: 3, glyph: [
                    "..###..",
                    ".#...#.",
                    ".#...#.",
                    "..###..",
                    "...#...",
                    "...#...",
                    "..##...",
                  ]),
        ShrineDef(id: .seal, name: "Пепельная печать", bonusKind: .inquisition, bonusValue: 0.06,
                  dismantleEssence: 3, glyph: [
                    ".#####.",
                    "#######",
                    "###.###",
                    "##...##",
                    "###.###",
                    "#######",
                    ".#####.",
                  ]),
        ShrineDef(id: .halo, name: "Ржавый нимб", bonusKind: .eventReward, bonusValue: 0.10,
                  dismantleEssence: 3, glyph: [
                    "..###..",
                    ".#...#.",
                    "#.....#",
                    "#.....#",
                    "#.....#",
                    ".#...#.",
                    "..###..",
                  ]),
    ]
}

enum ReliquaryRule {
    static let slotCount = 4

    /// Шанс, что успешное испытание бездны подарит святыню.
    static let abyssDropChance = 0.5
    /// Шанс, что закрытое дело инквизиции подарит святыню.
    static let inquisitionDropChance = 0.3
    /// Шанс, что выбранное знамение бездны подарит святыню.
    static let omenDropChance = 0.35
}
