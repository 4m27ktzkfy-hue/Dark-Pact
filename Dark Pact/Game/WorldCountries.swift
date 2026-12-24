import SwiftUI

// MARK: - Сферы влияния внутри стран

enum SphereID: String, CaseIterable, Identifiable {
    case streets, faith, media, money, power, stars

    var id: String { rawValue }

    static let segments = 20
}

struct SphereDef: Identifiable {
    let id: SphereID
    let name: String
    let desc: String
    let symbol: String
    let costFactor: Double

    static func def(_ id: SphereID) -> SphereDef {
        all.first(where: { $0.id == id })!
    }

    static let all: [SphereDef] = [
        SphereDef(id: .streets, name: "Улица",
                  desc: "Народные кварталы и уличные проповеди.",
                  symbol: "figure.walk", costFactor: 0.55),
        SphereDef(id: .faith, name: "Вера",
                  desc: "Храмы и культы под знаменем Пакта.",
                  symbol: "flame.fill", costFactor: 0.85),
        SphereDef(id: .media, name: "СМИ",
                  desc: "Газеты, каналы и ленты новостей.",
                  symbol: "megaphone.fill", costFactor: 1.05),
        SphereDef(id: .money, name: "Бизнес",
                  desc: "Банки, заводы и торговые сети.",
                  symbol: "banknote.fill", costFactor: 1.25),
        SphereDef(id: .power, name: "Власть",
                  desc: "Парламенты, суды и силовые структуры.",
                  symbol: "building.columns.fill", costFactor: 1.55),
        SphereDef(id: .stars, name: "Звёзды",
                  desc: "Кумиры, артисты и телеведущие.",
                  symbol: "star.fill", costFactor: 1.85),
    ]
}

// MARK: - Реальные страны

struct CountryDef: Identifiable {
    let id: String
    let name: String
    let desc: String
    let symbol: String
    let cost: Double
    let income: Double
    let cities: [String]
    let difficulty: Double
    let mapX: Int
    let mapY: Int
    let mapW: Int
    let mapH: Int

    var rect: (x: Int, y: Int, w: Int, h: Int) { (mapX, mapY, mapW, mapH) }

    static let all: [CountryDef] = [
        CountryDef(id: "russia", name: "Россия",
                   desc: "Просторы, где верят тихо и до конца.",
                   symbol: "snowflake", cost: 2_400, income: 2.4,
                   cities: ["Москва", "Санкт-Петербург", "Новосибирск"],
                   difficulty: 1.00, mapX: 20, mapY: 1, mapW: 8, mapH: 3),
        CountryDef(id: "germany", name: "Германия",
                   desc: "Порядок, пиво и очень серьёзные собрания.",
                   symbol: "building.columns.fill", cost: 14_000, income: 11,
                   cities: ["Берлин", "Мюнхен", "Гамбург"],
                   difficulty: 1.05, mapX: 15, mapY: 6, mapW: 2, mapH: 2),
        CountryDef(id: "france", name: "Франция",
                   desc: "Революции здесь начинаются с листовок.",
                   symbol: "flag.fill", cost: 90_000, income: 55,
                   cities: ["Париж", "Марсель", "Лион"],
                   difficulty: 1.10, mapX: 14, mapY: 8, mapW: 2, mapH: 2),
        CountryDef(id: "uk", name: "Великобритания",
                   desc: "Туман, клубы и старые тайные общества.",
                   symbol: "cloud.fog.fill", cost: 450_000, income: 230,
                   cities: ["Лондон", "Манчестер", "Глазго"],
                   difficulty: 1.15, mapX: 13, mapY: 6, mapW: 2, mapH: 2),
        CountryDef(id: "italy", name: "Италия",
                   desc: "Колыбель чужих богов — и идеальное место для своих.",
                   symbol: "building.columns", cost: 2_000_000, income: 900,
                   cities: ["Рим", "Милан", "Неаполь"],
                   difficulty: 1.20, mapX: 16, mapY: 8, mapW: 2, mapH: 2),
        CountryDef(id: "usa", name: "США",
                   desc: "Сорок миллионов глаз и ни одного вопроса.",
                   symbol: "star.circle.fill", cost: 9_000_000, income: 3_800,
                   cities: ["Нью-Йорк", "Лос-Анджелес", "Чикаго"],
                   difficulty: 1.30, mapX: 4, mapY: 4, mapW: 5, mapH: 2),
        CountryDef(id: "brazil", name: "Бразилия",
                   desc: "Карнавал веры длится круглый год.",
                   symbol: "leaf.fill", cost: 40_000_000, income: 15_000,
                   cities: ["Сан-Паулу", "Рио-де-Жанейро", "Бразилиа"],
                   difficulty: 1.32, mapX: 6, mapY: 10, mapW: 2, mapH: 3),
        CountryDef(id: "turkey", name: "Турция",
                   desc: "Перекрёсток, где встречаются все проповедники.",
                   symbol: "moon.stars.fill", cost: 180_000_000, income: 60_000,
                   cities: ["Стамбул", "Анкара", "Измир"],
                   difficulty: 1.36, mapX: 20, mapY: 7, mapW: 2, mapH: 2),
        CountryDef(id: "egypt", name: "Египет",
                   desc: "Тысячелетние пирамиды ждут нового культа.",
                   symbol: "sun.haze.fill", cost: 800_000_000, income: 240_000,
                   cities: ["Каир", "Александрия", "Луксор"],
                   difficulty: 1.40, mapX: 15, mapY: 10, mapW: 2, mapH: 2),
        CountryDef(id: "india", name: "Индия",
                   desc: "Миллиард душ и тысяча готовых ритуалов.",
                   symbol: "sparkles", cost: 3_500_000_000, income: 950_000,
                   cities: ["Мумбаи", "Дели", "Калькутта"],
                   difficulty: 1.46, mapX: 22, mapY: 7, mapW: 2, mapH: 3),
        CountryDef(id: "china", name: "Китай",
                   desc: "Дисциплина, масштаб и тень на каждом углу.",
                   symbol: "building.2.fill", cost: 15_000_000_000, income: 3_800_000,
                   cities: ["Пекин", "Шанхай", "Гонконг"],
                   difficulty: 1.52, mapX: 24, mapY: 5, mapW: 3, mapH: 3),
        CountryDef(id: "japan", name: "Япония",
                   desc: "Здесь новые культы вырастают за одну ночь.",
                   symbol: "circle.circle.fill", cost: 70_000_000_000, income: 16_000_000,
                   cities: ["Токио", "Осака", "Киото"],
                   difficulty: 1.58, mapX: 28, mapY: 5, mapW: 2, mapH: 2),
        CountryDef(id: "australia", name: "Австралия",
                   desc: "Последний континент, который ещё не слышал Пакта.",
                   symbol: "sun.max.fill", cost: 300_000_000_000, income: 65_000_000,
                   cities: ["Сидней", "Мельбурн", "Канберра"],
                   difficulty: 1.65, mapX: 25, mapY: 13, mapW: 4, mapH: 3),
    ]

    static func def(_ id: String) -> CountryDef? {
        all.first(where: { $0.id == id })
    }
}

// MARK: - Пиксельная разметка мира (32 x 18)

enum WorldMapLayout {
    static let cols = 32
    static let rows = 18

    /// Маска суши для стилизованной карты: '#' — земля, '.' — море.
    static let mask: [String] = [
        "................................",
        "....####............#####.......",
        "...######..........#########....",
        "...#######.........###########..",
        "....#####..........############.",
        ".....####...........##########..",
        "......###.....##....###########.",
        "......##......###....##########.",
        "......#.......####....#########.",
        "......##......####.....########.",
        "......###.....####.......#####..",
        ".......###....####........###...",
        ".......####....###..............",
        "........###....###......#####...",
        ".........##.....###.....######..",
        ".........#......###......#####..",
        ".........#.......#.............#",
        "................................",
    ]

    /// Старые регионы сохранений v1.0, переехавшие в реальные страны.
    static let legacyMap: [String: String] = [
        "capital": "russia",
        "suburbs": "germany",
        "harbor": "france",
        "mountainKeep": "uk",
        "wasteland": "italy",
        "outlands": "usa",
    ]
}
