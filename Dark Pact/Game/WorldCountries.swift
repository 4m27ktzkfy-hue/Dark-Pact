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
    /// Во что превращается бонус сферы: каждая сфера усиливает свою область.
    let bonusText: String
    /// Доля от 240 секунд дохода страны для первой операции.
    let costFactor: Double

    static func def(_ id: SphereID) -> SphereDef {
        all.first(where: { $0.id == id })!
    }

    static let all: [SphereDef] = [
        SphereDef(id: .streets, name: "Улица",
                  desc: "Народные кварталы и уличные проповеди.",
                  symbol: "figure.walk",
                  bonusText: "к силе проповеди и доходу учеников",
                  costFactor: 0.70),
        SphereDef(id: .faith, name: "Вера",
                  desc: "Храмы и культы под знаменем Пакта.",
                  symbol: "flame.fill",
                  bonusText: "ко всему доходу",
                  costFactor: 0.80),
        SphereDef(id: .media, name: "СМИ",
                  desc: "Газеты, каналы и ленты новостей.",
                  symbol: "megaphone.fill",
                  bonusText: "к доходу СМИ и наградам всплесков",
                  costFactor: 0.90),
        SphereDef(id: .money, name: "Бизнес",
                  desc: "Банки, заводы и торговые сети.",
                  symbol: "banknote.fill",
                  bonusText: "к доходу стран",
                  costFactor: 1.05),
        SphereDef(id: .power, name: "Власть",
                  desc: "Парламенты, суды и силовые структуры.",
                  symbol: "building.columns.fill",
                  bonusText: "к силе проповеди",
                  costFactor: 1.20),
        SphereDef(id: .stars, name: "Звёзды",
                  desc: "Кумиры, артисты и телеведущие.",
                  symbol: "star.fill",
                  bonusText: "к наградам событий",
                  costFactor: 1.30),
    ]
}

// MARK: - Реальные страны

struct CountryDef: Identifiable {
    let id: String
    let name: String
    let desc: String
    let symbol: String
    /// Базовый доход страны в USDT/с без множителей.
    let income: Double
    let cities: [String]
    let difficulty: Double
    let mapX: Int
    let mapY: Int
    let mapW: Int
    let mapH: Int
    /// Особая сфера страны: её филиалы и захват усиливают именно её.
    let specialty: SphereID

    var specialtyDef: SphereDef { SphereDef.def(specialty) }

    var rect: (x: Int, y: Int, w: Int, h: Int) { (mapX, mapY, mapW, mapH) }

    /// Окупаемость захвата: 48 часов пассивного дохода страны × сложность.
    /// У простых стран 48–60 часов, у самых сложных — дольше.
    static let basePaybackHours: Double = 48.0
    var paybackHours: Double { CountryDef.basePaybackHours * difficulty }
    var paybackSeconds: TimeInterval { paybackHours * 3600 }

    /// Условный этап влияния (для наград паломничества): растёт ×3 от страны к стране.
    var stageInfluence: Double {
        let index = CountryDef.all.firstIndex(where: { $0.id == id }) ?? 0
        return 2_400 * pow(3, Double(index))
    }

    /// Доходы стран растут ×3 от страны к стране, а цена захвата считается от дохода
    /// страны и сложности (окупаемость 48–79 часов пассивного дохода). Особые сферы
    /// распределены так, чтобы у каждой сферы было по 2–3 страны.
    static let all: [CountryDef] = [
        CountryDef(id: "russia", name: "Россия",
                   desc: "Просторы, где верят тихо и до конца.",
                   symbol: "snowflake", income: 0.5,
                   cities: ["Москва", "Санкт-Петербург", "Новосибирск", "Екатеринбург",
                            "Казань", "Нижний Новгород", "Челябинск", "Самара",
                            "Омск", "Ростов-на-Дону", "Уфа", "Красноярск",
                            "Пермь", "Воронеж", "Волгоград", "Краснодар",
                            "Саратов", "Тюмень", "Тольятти", "Ижевск"],
                   difficulty: 1.00, mapX: 20, mapY: 1, mapW: 8, mapH: 3,
                   specialty: .faith),
        CountryDef(id: "germany", name: "Германия",
                   desc: "Порядок, пиво и очень серьёзные собрания.",
                   symbol: "building.columns.fill", income: 1.5,
                   cities: ["Берлин", "Мюнхен", "Гамбург", "Кёльн",
                            "Франкфурт-на-Майне", "Штутгарт", "Дюссельдорф", "Дортмунд",
                            "Эссен", "Лейпциг", "Дрезден", "Нюрнберг"],
                   difficulty: 1.05, mapX: 15, mapY: 6, mapW: 2, mapH: 2,
                   specialty: .money),
        CountryDef(id: "france", name: "Франция",
                   desc: "Революции здесь начинаются с листовок.",
                   symbol: "flag.fill", income: 4.5,
                   cities: ["Париж", "Марсель", "Лион", "Тулуза",
                            "Ницца", "Нант", "Страсбург", "Монпелье",
                            "Бордо", "Лилль"],
                   difficulty: 1.10, mapX: 14, mapY: 8, mapW: 2, mapH: 2,
                   specialty: .media),
        CountryDef(id: "uk", name: "Великобритания",
                   desc: "Туман, клубы и старые тайные общества.",
                   symbol: "cloud.fog.fill", income: 13.5,
                   cities: ["Лондон", "Манчестер", "Глазго", "Бирмингем",
                            "Ливерпуль", "Лидс", "Шеффилд", "Бристоль",
                            "Эдинбург", "Кардифф"],
                   difficulty: 1.15, mapX: 13, mapY: 6, mapW: 2, mapH: 2,
                   specialty: .media),
        CountryDef(id: "italy", name: "Италия",
                   desc: "Колыбель чужих богов — и идеальное место для своих.",
                   symbol: "building.columns", income: 40.5,
                   cities: ["Рим", "Милан", "Неаполь", "Турин",
                            "Палермо", "Генуя", "Болонья", "Флоренция",
                            "Бари", "Венеция"],
                   difficulty: 1.20, mapX: 16, mapY: 8, mapW: 2, mapH: 2,
                   specialty: .faith),
        CountryDef(id: "usa", name: "США",
                   desc: "Сорок миллионов глаз и ни одного вопроса.",
                   symbol: "star.circle.fill", income: 121.5,
                   cities: ["Нью-Йорк", "Лос-Анджелес", "Чикаго", "Хьюстон",
                            "Финикс", "Филадельфия", "Сан-Антонио", "Сан-Диего",
                            "Даллас", "Сан-Хосе", "Остин", "Джексонвилл",
                            "Форт-Уэрт", "Колумбус", "Шарлотт", "Сан-Франциско",
                            "Индианаполис", "Сиэтл", "Денвер", "Вашингтон"],
                   difficulty: 1.30, mapX: 4, mapY: 4, mapW: 5, mapH: 2,
                   specialty: .stars),
        CountryDef(id: "brazil", name: "Бразилия",
                   desc: "Карнавал веры длится круглый год.",
                   symbol: "leaf.fill", income: 364.5,
                   cities: ["Сан-Паулу", "Рио-де-Жанейро", "Бразилиа", "Салвадор",
                            "Форталеза", "Белу-Оризонти", "Манаус", "Куритиба",
                            "Ресифи", "Порту-Алегри", "Белен", "Гояния",
                            "Гуарульюс", "Кампинас", "Сан-Луис"],
                   difficulty: 1.32, mapX: 6, mapY: 10, mapW: 2, mapH: 3,
                   specialty: .streets),
        CountryDef(id: "turkey", name: "Турция",
                   desc: "Перекрёсток, где встречаются все проповедники.",
                   symbol: "moon.stars.fill", income: 1_093.5,
                   cities: ["Стамбул", "Анкара", "Измир", "Бурса",
                            "Анталья", "Адана", "Конья", "Газиантеп"],
                   difficulty: 1.36, mapX: 20, mapY: 7, mapW: 2, mapH: 2,
                   specialty: .faith),
        CountryDef(id: "egypt", name: "Египет",
                   desc: "Тысячелетние пирамиды ждут нового культа.",
                   symbol: "sun.haze.fill", income: 3_280.5,
                   cities: ["Каир", "Александрия", "Луксор", "Гиза",
                            "Порт-Саид", "Суэц"],
                   difficulty: 1.40, mapX: 15, mapY: 10, mapW: 2, mapH: 2,
                   specialty: .power),
        CountryDef(id: "india", name: "Индия",
                   desc: "Миллиард душ и тысяча готовых ритуалов.",
                   symbol: "sparkles", income: 9_841.5,
                   cities: ["Мумбаи", "Дели", "Калькутта", "Бангалор",
                            "Хайдарабад", "Ченнаи", "Ахмадабад", "Пуна",
                            "Сурат", "Джайпур", "Лакхнау", "Канпур",
                            "Нагпур", "Индаур", "Тхане", "Бхопал",
                            "Вишакхапатнам", "Патна", "Вадодара", "Лудхияна"],
                   difficulty: 1.46, mapX: 22, mapY: 7, mapW: 2, mapH: 3,
                   specialty: .streets),
        CountryDef(id: "china", name: "Китай",
                   desc: "Дисциплина, масштаб и тень на каждом углу.",
                   symbol: "building.2.fill", income: 29_524.5,
                   cities: ["Пекин", "Шанхай", "Гонконг", "Гуанчжоу",
                            "Шэньчжэнь", "Чэнду", "Чунцин", "Тяньцзинь",
                            "Ухань", "Сиань", "Ханчжоу", "Нанкин",
                            "Шэньян", "Харбин", "Циндао", "Далянь",
                            "Сямынь", "Куньмин", "Чанша", "Сучжоу"],
                   difficulty: 1.52, mapX: 24, mapY: 5, mapW: 3, mapH: 3,
                   specialty: .power),
        CountryDef(id: "japan", name: "Япония",
                   desc: "Здесь новые культы вырастают за одну ночь.",
                   symbol: "circle.circle.fill", income: 88_573.5,
                   cities: ["Токио", "Осака", "Киото", "Иокогама",
                            "Нагоя", "Саппоро", "Фукуока", "Кобе",
                            "Хиросима", "Сендай", "Кавасаки", "Сайтама",
                            "Тиба", "Кумамото", "Ниигата"],
                   difficulty: 1.58, mapX: 28, mapY: 5, mapW: 2, mapH: 2,
                   specialty: .stars),
        CountryDef(id: "australia", name: "Австралия",
                   desc: "Последний континент, который ещё не слышал Пакта.",
                   symbol: "sun.max.fill", income: 265_720.5,
                   cities: ["Сидней", "Мельбурн", "Канберра", "Брисбен",
                            "Перт", "Аделаида", "Хобарт"],
                   difficulty: 1.65, mapX: 25, mapY: 13, mapW: 4, mapH: 3,
                   specialty: .money),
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
