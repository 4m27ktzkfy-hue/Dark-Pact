import Foundation

// MARK: - Настроение общины

enum SectLifeInfo {
    static let moodIncomeMinFactor = 1.0
    static let moodIncomeMaxFactor = 1.25
    static let moodTrainingMinFactor = 0.8
    static let moodTrainingMaxFactor = 1.2
    static let moodLeaveChanceMinFactor = 0.5
    static let moodLeaveChanceMaxFactor = 1.5

    /// Естественное настроение общины по вере людей, сомневающимся и расколу.
    static func naturalMood(people: [SectPerson], hasSplit: Bool) -> Double {
        guard !people.isEmpty else { return 50 }
        let average = people.reduce(0) { $0 + $1.faith } / Double(people.count)
        let doubtful = people.filter { $0.faith < 30 }.count
        var mood = average - Double(doubtful) * 6
        if hasSplit { mood -= 8 }
        return max(0, min(100, mood))
    }
}

// MARK: - Кратковременный бонус события

struct SectEventBoostDef {
    let title: String
    let symbol: String
    let incomeMultiplier: Double
    let trainingMultiplier: Double
    let duration: TimeInterval
}

struct SectEventBoost: Codable, Equatable, Identifiable {
    let id: UUID
    let title: String
    let symbol: String
    let incomeMultiplier: Double
    let trainingMultiplier: Double
    let endsAt: Date

    func remaining(now: Date = Date()) -> TimeInterval {
        max(0, endsAt.timeIntervalSince(now))
    }

    func isActive(now: Date = Date()) -> Bool {
        endsAt > now
    }
}

// MARK: - События жизни секты

struct SectEventChoiceDef: Identifiable {
    let id: String
    let label: String
    let detail: String
    let moodDelta: Double
    let faithDelta: Double
    /// Влияние в секундах текущего дохода: больше нуля — награда, меньше — плата.
    let influenceSeconds: Double
    let reputationDelta: Double
    let boost: SectEventBoostDef?
    let resultText: String
}

struct SectLifeEventDef: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let body: String
    let minPeople: Int
    let choices: [SectEventChoiceDef]

    static func def(_ id: String) -> SectLifeEventDef? {
        all.first(where: { $0.id == id })
    }

    private static func boost(_ title: String, _ symbol: String,
                              income: Double = 1.0, training: Double = 1.0,
                              duration: TimeInterval) -> SectEventBoostDef {
        SectEventBoostDef(title: title, symbol: symbol,
                          incomeMultiplier: income, trainingMultiplier: training,
                          duration: duration)
    }

    static let all: [SectLifeEventDef] = [
        SectLifeEventDef(
            id: "candles", title: "Праздник свечей", symbol: "flame.fill",
            body: "Община просит устроить праздник свечей в честь Пакта. Шумное торжество сплотит верных, но обойдётся в влияние.",
            minPeople: 1,
            choices: [
                SectEventChoiceDef(
                    id: "candles_lavish", label: "Устроить пышный праздник",
                    detail: "Свечи, хлеб и вино для всей общины.",
                    moodDelta: 18, faithDelta: 6, influenceSeconds: -15, reputationDelta: 5,
                    boost: boost("Праздничный подъём", "flame.fill", income: 1.25, training: 1.20, duration: 240),
                    resultText: "Праздник удался на славу — община ликует."),
                SectEventChoiceDef(
                    id: "candles_modest", label: "Скромно помолиться",
                    detail: "Несколько свечей у алтаря.",
                    moodDelta: 5, faithDelta: 2, influenceSeconds: 0, reputationDelta: 1,
                    boost: nil,
                    resultText: "Тихая молитва успокоила общину."),
                SectEventChoiceDef(
                    id: "candles_ban", label: "Запретить праздник",
                    detail: "Строгость и экономия.",
                    moodDelta: -12, faithDelta: -4, influenceSeconds: 0, reputationDelta: -3,
                    boost: nil,
                    resultText: "Запрет обидел верных."),
            ]),
        SectLifeEventDef(
            id: "wedding", title: "Свадьба в общине", symbol: "heart.fill",
            body: "Двое из общины просят благословить их союз. От твоего решения зависит, каким запомнится этот день.",
            minPeople: 2,
            choices: [
                SectEventChoiceDef(
                    id: "wedding_feast", label: "Сыграть свадьбу",
                    detail: "Благословение у алтаря и общий пир.",
                    moodDelta: 15, faithDelta: 4, influenceSeconds: -12, reputationDelta: 4,
                    boost: boost("Свадебный пир", "heart.fill", income: 1.2, duration: 180),
                    resultText: "Свадьба сплотила общину."),
                SectEventChoiceDef(
                    id: "wedding_simple", label: "Скромный обряд",
                    detail: "Короткое благословение без гостей.",
                    moodDelta: 4, faithDelta: 2, influenceSeconds: 0, reputationDelta: 1,
                    boost: nil,
                    resultText: "Скромный обряд прошёл тихо."),
                SectEventChoiceDef(
                    id: "wedding_ban", label: "Запретить союз",
                    detail: "Строгость превыше всего.",
                    moodDelta: -10, faithDelta: -5, influenceSeconds: 0, reputationDelta: -4,
                    boost: nil,
                    resultText: "Запрет вызвал ропот."),
            ]),
        SectLifeEventDef(
            id: "funeral", title: "Похороны верного", symbol: "moon.fill",
            body: "Один из верных скончался. Община ждёт, как проводить его в последний путь.",
            minPeople: 1,
            choices: [
                SectEventChoiceDef(
                    id: "funeral_honor", label: "Достойные проводы",
                    detail: "Свечи, молитвы и могила у храма.",
                    moodDelta: 8, faithDelta: 6, influenceSeconds: -10, reputationDelta: 5,
                    boost: nil,
                    resultText: "Проводы укрепили веру живых."),
                SectEventChoiceDef(
                    id: "funeral_night", label: "Тайно ночью",
                    detail: "Без лишних глаз и слов.",
                    moodDelta: -5, faithDelta: -2, influenceSeconds: 0, reputationDelta: -3,
                    boost: nil,
                    resultText: "Ночные похороны оставили тяжёлый осадок."),
                SectEventChoiceDef(
                    id: "funeral_pit", label: "Бросить в общую яму",
                    detail: "Быстро и дёшево.",
                    moodDelta: -14, faithDelta: -7, influenceSeconds: 0, reputationDelta: -8,
                    boost: nil,
                    resultText: "Скупость нанесла удар по общине."),
            ]),
        SectLifeEventDef(
            id: "denunciation", title: "Донос соседей", symbol: "envelope.fill",
            body: "Соседи донесли властям о ночных собраниях. Доносчик ждёт награды, а община — ответа.",
            minPeople: 1,
            choices: [
                SectEventChoiceDef(
                    id: "denunciation_pay", label: "Заплатить доносчику",
                    detail: "Золото закрывает рты.",
                    moodDelta: -3, faithDelta: -1, influenceSeconds: -10, reputationDelta: 8,
                    boost: nil,
                    resultText: "Доносчик остался доволен, слухи утихли."),
                SectEventChoiceDef(
                    id: "denunciation_punish", label: "Наказать доносчика",
                    detail: "Пусть другие думают дважды.",
                    moodDelta: 7, faithDelta: 3, influenceSeconds: 0, reputationDelta: -5,
                    boost: nil,
                    resultText: "Община одобряет твёрдость."),
                SectEventChoiceDef(
                    id: "denunciation_deny", label: "Отрицать всё",
                    detail: "Никаких собраний не было.",
                    moodDelta: -4, faithDelta: 0, influenceSeconds: -6, reputationDelta: -4,
                    boost: nil,
                    resultText: "Отпираться оказалось дорого."),
            ]),
        SectLifeEventDef(
            id: "gathering", title: "Тайное собрание", symbol: "eye.fill",
            body: "Верные хотят собраться после полуночи для особого обряда. Тайна манит, но может привлечь лишние глаза.",
            minPeople: 1,
            choices: [
                SectEventChoiceDef(
                    id: "gathering_vigil", label: "Провести всенощную",
                    detail: "Молитвы до рассвета.",
                    moodDelta: 10, faithDelta: 8, influenceSeconds: 0, reputationDelta: -2,
                    boost: boost("Ночное рвение", "eye.fill", training: 1.3, duration: 300),
                    resultText: "Всенощная укрепила дух общины."),
                SectEventChoiceDef(
                    id: "gathering_feast", label: "Устроить тайную трапезу",
                    detail: "Тёмный пир в подвале храма.",
                    moodDelta: 14, faithDelta: 3, influenceSeconds: -12, reputationDelta: -1,
                    boost: boost("Тайная трапеза", "cup.and.saucer.fill", income: 1.3, duration: 300),
                    resultText: "Тайная трапеза взбодрила верных."),
                SectEventChoiceDef(
                    id: "gathering_dispel", label: "Разогнать тайных гостей",
                    detail: "Порядок важнее тайн.",
                    moodDelta: -8, faithDelta: -4, influenceSeconds: 0, reputationDelta: 3,
                    boost: nil,
                    resultText: "Гости разошлись обиженными."),
            ]),
        SectLifeEventDef(
            id: "anniversary", title: "Годовщина секты", symbol: "crown.fill",
            body: "Община вспоминает день основания секты. Праздник может сплотить всех — или напомнить о пустой казне.",
            minPeople: 1,
            choices: [
                SectEventChoiceDef(
                    id: "anniversary_grand", label: "Отметить с размахом",
                    detail: "Торжество на весь квартал.",
                    moodDelta: 20, faithDelta: 5, influenceSeconds: -20, reputationDelta: 6,
                    boost: boost("Торжество Пакта", "crown.fill", income: 1.3, training: 1.15, duration: 240),
                    resultText: "Годовщина запомнится надолго."),
                SectEventChoiceDef(
                    id: "anniversary_dinner", label: "Тихий ужин",
                    detail: "Скромный стол для своих.",
                    moodDelta: 8, faithDelta: 2, influenceSeconds: -6, reputationDelta: 2,
                    boost: nil,
                    resultText: "Тихий ужин согрел общину."),
                SectEventChoiceDef(
                    id: "anniversary_forget", label: "Забыть о дате",
                    detail: "Не до праздников.",
                    moodDelta: -10, faithDelta: -3, influenceSeconds: 0, reputationDelta: -3,
                    boost: nil,
                    resultText: "Забытая дата обидела верных."),
            ]),
        SectLifeEventDef(
            id: "miracle", title: "Слух о чуде", symbol: "sparkles",
            body: "По улицам разнёсся слух, что у алтаря Пакта случилось чудо. Люди приходят посмотреть.",
            minPeople: 1,
            choices: [
                SectEventChoiceDef(
                    id: "miracle_rumor", label: "Распустить слух дальше",
                    detail: "Молва работает на секту.",
                    moodDelta: 8, faithDelta: 5, influenceSeconds: 10, reputationDelta: 4,
                    boost: boost("Молва о чуде", "sparkles", income: 1.25, duration: 240),
                    resultText: "Слух разлетелся по городу, а пожертвования потекли в казну."),
                SectEventChoiceDef(
                    id: "miracle_rite", label: "Провести обряд исцеления",
                    detail: "Показать чудо воочию.",
                    moodDelta: 6, faithDelta: 8, influenceSeconds: -10, reputationDelta: 5,
                    boost: boost("Обряд исцеления", "sparkles", income: 1.2, training: 1.1, duration: 240),
                    resultText: "Обряд произвёл впечатление на горожан."),
                SectEventChoiceDef(
                    id: "miracle_deny", label: "Отрицать чудо",
                    detail: "Меньше шума — меньше внимания.",
                    moodDelta: -3, faithDelta: -2, influenceSeconds: 0, reputationDelta: -1,
                    boost: nil,
                    resultText: "Люди ушли разочарованными."),
            ]),
        SectLifeEventDef(
            id: "quarrel", title: "Ссора у алтаря", symbol: "bolt.fill",
            body: "Двое верных поссорились прямо во время обряда. Община ждёт, как ты рассудишь.",
            minPeople: 2,
            choices: [
                SectEventChoiceDef(
                    id: "quarrel_judge", label: "Рассудить по совести",
                    detail: "Выслушать обоих и помирить.",
                    moodDelta: 6, faithDelta: 3, influenceSeconds: 0, reputationDelta: 3,
                    boost: nil,
                    resultText: "Ссора утихла, община выдохнула."),
                SectEventChoiceDef(
                    id: "quarrel_court", label: "Устроить суд общины",
                    detail: "Показательный разбор при всех.",
                    moodDelta: 10, faithDelta: 4, influenceSeconds: -8, reputationDelta: 6,
                    boost: boost("Суд общины", "scroll.fill", training: 1.2, duration: 180),
                    resultText: "Суд общины укрепил порядок."),
                SectEventChoiceDef(
                    id: "quarrel_punish", label: "Наказать обоих",
                    detail: "Виноваты оба.",
                    moodDelta: -8, faithDelta: -3, influenceSeconds: 0, reputationDelta: -2,
                    boost: nil,
                    resultText: "Наказание озлобило верных."),
            ]),
    ]
}

/// Событие общины, ожидающее решения игрока; сохраняется между сессиями.
struct PendingSectEvent: Codable, Equatable, Identifiable {
    let id: UUID
    let defID: String
    let influenceDeltas: [Double]
    let createdAt: Date
}
