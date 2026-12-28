import Foundation

// MARK: - Карты

enum FoolSuit: String, Codable, CaseIterable {
    case spades, hearts, diamonds, clubs

    var glyph: String {
        switch self {
        case .spades: return "♠"
        case .hearts: return "♥"
        case .diamonds: return "♦"
        case .clubs: return "♣"
        }
    }

    var symbolName: String {
        switch self {
        case .spades: return "suit.spade.fill"
        case .hearts: return "suit.heart.fill"
        case .diamonds: return "suit.diamond.fill"
        case .clubs: return "suit.club.fill"
        }
    }

    var isRed: Bool { self == .hearts || self == .diamonds }

    var title: String {
        switch self {
        case .spades: return "пики"
        case .hearts: return "черви"
        case .diamonds: return "бубны"
        case .clubs: return "трефы"
        }
    }
}

struct FoolCard: Codable, Equatable, Hashable, Identifiable {
    let suit: FoolSuit
    let rank: Int

    var id: String { "\(suit.rawValue)-\(rank)" }

    var rankLabel: String {
        switch rank {
        case 11: return "В"
        case 12: return "Д"
        case 13: return "К"
        case 14: return "Т"
        default: return String(rank)
        }
    }

    func canBeat(_ other: FoolCard, trump: FoolSuit?) -> Bool {
        if suit == other.suit { return rank > other.rank }
        guard let trump else { return false }
        return suit == trump && other.suit != trump
    }

    func strength(trump: FoolSuit?) -> Int {
        (trump == suit ? 20 : 0) + rank
    }
}

struct FoolTableSlot: Codable, Equatable, Identifiable {
    var attack: FoolCard
    var defense: FoolCard?
    var id: String { attack.id }
}

enum FoolRewardKind: String, Codable {
    case influence, followers, usdt
}

struct FoolReward: Equatable {
    let kind: FoolRewardKind
    let amount: Int

    var text: String {
        switch kind {
        case .influence: return "+\(Fmt.n(Double(amount))) влияния"
        case .followers: return "+\(Fmt.n(Double(amount))) учеников"
        case .usdt: return "+\(amount) USDT"
        }
    }
}

// MARK: - Чудаки и незнакомцы за столом

struct FoolAIStyle: Codable, Equatable {
    let title: String
    let addCards: Double
    let trumpUse: Double
    let transfer: Double
}

struct FoolCharacter: Identifiable {
    let id: String
    let name: String
    let title: String
    let bio: String
    let rewardKind: FoolRewardKind
    let baseReward: Int
    let style: FoolAIStyle
    let portrait: [String]
    let greetings: [String]
    let hotStreakGreetings: [String]
    let attackLines: [String]
    let beatLines: [String]
    let takeLines: [String]
    let winLines: [String]
    let loseLines: [String]
    let loseStreakLines: [String]

    static func def(_ id: String) -> FoolCharacter? { all.first(where: { $0.id == id }) }
    static let all: [FoolCharacter] = [
        FoolCharacter(
            id: "widow", name: "Марьяна Тихая", title: "Пепельная вдова",
            bio: "Старая гадалка с пепельной свечой. Бережёт козыри и не любит рисковать.",
            rewardKind: .influence, baseReward: 80,
            style: FoolAIStyle(title: "Осторожная", addCards: 0.35, trumpUse: 0.25, transfer: 0.20),
            portrait: [
                ".........",
                "..aaaaa..",
                ".ahhhhha.",
                ".ahsssha.",
                ".aseessa.",
                ".asssssa.",
                "..aaaaa..",
                ".ccccccc.",
                "ccccccccc",
            ],
            greetings: ["Не спеши, милок. Карты сами скажут, кто останется в дураках.", "Свеча горит тихо, а колода помнит всех."],
            hotStreakGreetings: ["Опять победы? Тьма загордилась — поглядим, надолго ли.", "Твоя серия длиннее моей тени. Соберу её в узелок."],
            attackLines: ["С этой карты и начнём.", "Пепел к пеплу, карта к карте."],
            beatLines: ["Побила — и не дрогнула.", "Тише, милок, я ещё не всё сказала."],
            takeLines: ["Что ж, возьму. Зато козырь при мне.", "Пускай рука тяжелеет, зато голова ясная."],
            winLines: ["Вот и сглаз снят. В другой раз слушай старших.", "Дурак ты, милок. Но живой."],
            loseLines: ["Ай да молодец. Пепел мой развеял.", "Не ожидала. Забери своё влияние честно."],
            loseStreakLines: ["Серия растёт, как пламя. Боюсь, скоро и меня перегоришь.", "Ну всё, милок, в следующий раз я так просто не отдамся."]
        ),
        FoolCharacter(
            id: "prov", name: "Толстяк Пров", title: "Купец из притона",
            bio: "Бойкий торговец, привыкший подкидывать всё, что плохо лежит, и не скупиться на атаку.",
            rewardKind: .usdt, baseReward: 4,
            style: FoolAIStyle(title: "Азартный", addCards: 0.85, trumpUse: 0.55, transfer: 0.35),
            portrait: [
                ".........",
                "..hhhhh..",
                ".hhhhhhh.",
                ".hsssssh.",
                ".sseessa.",
                ".sssssss.",
                "..sssss..",
                ".ccccccc.",
                "ccccccccc",
            ],
            greetings: ["Ставь на стол, не стесняйся! У Прова карты всегда с прибылью.", "Хе-хе, поглядим, кто кому должен останется."],
            hotStreakGreetings: ["Слышал, ты серию набил? Сейчас я её по курсу обнулю.", "Богатенький стал? Одолжи мне победу, я верну."],
            attackLines: ["Подкидываю! Считай, что это аванс.", "Эй, плати по счетам!"],
            beatLines: ["Куплено-оплачено.", "Хорошая карта — хорошая сделка."],
            takeLines: ["Беру товар оптом!", "Эх, пригодится в хозяйстве."],
            winLines: ["Ха! Знай наших: коммерция — тоже искусство.", "Вот тебе и процент с процентом."],
            loseLines: ["Да ты меня по миру пустил! Ладно, вот твои трофеи.", "Убыток — тоже опыт. Следующая партия моя."],
            loseStreakLines: ["Ты, брат, уже на целый капитал наиграл! Придётся занять у совести.", "Ещё раз выиграешь — придётся тебя в долю брать."]
        ),
        FoolCharacter(
            id: "jester", name: "Пиковый Шут", title: "Шут без колоды",
            bio: "Хитрый шут обожает неожиданные переводы и любит пускать козыри в ход раньше срока.",
            rewardKind: .usdt, baseReward: 8,
            style: FoolAIStyle(title: "Хитрый", addCards: 0.55, trumpUse: 0.75, transfer: 0.75),
            portrait: [
                "..a...a..",
                "..aa.aa..",
                "...hhh...",
                "..hsssh..",
                "..seess..",
                "..sssss..",
                "...aaa...",
                ".cccaccc.",
                "ccccccccc",
            ],
            greetings: ["Ха-ха! Садись, я уже перепутал колоду в твою честь.", "Дурак — это не тот, кто проиграл, а тот, кто не смеялся."],
            hotStreakGreetings: ["О-о, серия! Я как раз учу новый фокус с переводом.", "Побеждаешь подряд? Сейчас карты улыбнутся по-моему."],
            attackLines: ["Смотри, что вытащил из рукава!", "Переводить будешь, или как?"],
            beatLines: ["А вот и фокус-покус.", "Пики в пляс пошли!"],
            takeLines: ["Забираю! Шут ведь всегда с добычей.", "Ой, сколько блестящего..."],
            winLines: ["Ха-ха! Вот тебе и весь фокус.", "В следующий раз приноси колоду побольше."],
            loseLines: ["Ну и ладно! Зато я первый придумал тебя проиграть.", "Забирай, забирай. Шут не плачет — шут смеётся."],
            loseStreakLines: ["Серия — это тоже фокус, но у тебя он пока не кончается.", "Ха! Ещё немного — и я начну перед тобой кланяться."]
        ),
        FoolCharacter(
            id: "luka", name: "Слепой Лука", title: "Нищий гадальщик",
            bio: "Слепой старик слышит карты на ощупь. Терпелив, козыри спит и не спешит подкидывать.",
            rewardKind: .followers, baseReward: 8,
            style: FoolAIStyle(title: "Терпеливый", addCards: 0.30, trumpUse: 0.15, transfer: 0.30),
            portrait: [
                ".........",
                "...hhh...",
                "..hhhhh..",
                "..hsssh..",
                "..eeeee..",
                "..sssss..",
                "...ccc...",
                ".ccccccc.",
                "ccccccccc",
            ],
            greetings: ["Я не вижу карт, зато вижу, как ты нервничаешь.", "Садись рядом, дитя. Колода сама расскажет."],
            hotStreakGreetings: ["Серия твоя громкая, как колокол. Слепому слышно.", "Много побед — много шума. Посмотрим, что скажут карты."],
            attackLines: ["Слышу, как шелестит эта карта.", "Тихо. Это моя атака."],
            beatLines: ["Чувствую масть. Бью.", "Не обманешь, я знаю её стук."],
            takeLines: ["Возьму, не жалко. Бедным быть привык.", "Пусть будет. Зато не ошибся на ощупь."],
            winLines: ["Слепой увидел больше тебя. Бывает.", "Не печалься, дитя. Просто в другой раз слушай карты."],
            loseLines: ["Видно, карты сегодня говорят твоим голосом.", "Хорошая рука. Отдал бы и последнюю."],
            loseStreakLines: ["Серия твоя светит даже сквозь мою повязку.", "Ох, разошёлся! Не ослепни от славы, дитя."]
        ),
        FoolCharacter(
            id: "mora", name: "Панна Мора", title: "Ведьма с моноклем",
            bio: "Расчётливая ведьма считает каждую карту и обожает переводить атаку в чужие руки.",
            rewardKind: .influence, baseReward: 100,
            style: FoolAIStyle(title: "Расчётливая", addCards: 0.65, trumpUse: 0.45, transfer: 0.55),
            portrait: [
                ".........",
                "..h.h.h..",
                ".hhhhhhh.",
                ".hsssssh.",
                ".sseeess.",
                ".asssssa.",
                "..aaaaa..",
                ".ccccccc.",
                "ccccccccc",
            ],
            greetings: ["Монокль показывает, что ты проиграешь. Но я могу и ошибаться.", "Садись. Только не трогай мои карты руками."],
            hotStreakGreetings: ["Серия? Как мило. Сейчас посчитаю, где она заканчивается.", "Победы идут подряд — значит, пора их остудить."],
            attackLines: ["Расчёт ясен. Атакую.", "Эта карта пополнит статистику."],
            beatLines: ["Всё сходится.", "Я так и знала."],
            takeLines: ["Возьму. Иногда выгоднее отступить.", "Придётся немного поправить расклад."],
            winLines: ["Математика не врёт. В отличие от тебя.", "Монокль не солгал — ты в дураках."],
            loseLines: ["Погрешность в расчётах. Бывает и у ведьм.", "Забирай победу. Но монокль я не отдам."],
            loseStreakLines: ["Твоя серия интереснее моих расчётов. Продолжай, я записываю.", "Хм. Ещё одна победа — и я потребую реванш по всем правилам."]
        ),
        FoolCharacter(
            id: "kuzya", name: "Бродяга Кузя", title: "Пьяный странник",
            bio: "Весёлый пропойца играет как получится: то удача, то полная неразбериха.",
            rewardKind: .followers, baseReward: 6,
            style: FoolAIStyle(title: "Беспечный", addCards: 0.75, trumpUse: 0.65, transfer: 0.25),
            portrait: [
                ".........",
                "..aaaaa..",
                ".aasssaa.",
                ".asssssa.",
                ".sseessa.",
                ".sssssss.",
                "..sssss..",
                ".caccacc.",
                "cc.cc.ccc",
            ],
            greetings: ["Хе-хе! Садись, у меня и колода есть... кажется.", "Ты меня обыграешь? А я тебя перепью... то есть переиграю!"],
            hotStreakGreetings: ["Серия? Ух ты! Наливай, за победителя!", "Слышал, ты всех подряд бьёшь. Кузя тоже хочет попробовать."],
            attackLines: ["Вот тебе! Или не вот тебе...", "Эх, была не была!"],
            beatLines: ["Попал! Или мимо? Попал!", "А я и не смотрел даже!"],
            takeLines: ["Давай сюда всё! Мне ещё и на добавку хватит.", "Ох, тяжело... зато весело!"],
            winLines: ["Ха! Кузя обыграл! Вот это праздник!", "Да ты не грусти, пойдём лучше выпьем."],
            loseLines: ["Эх, продулся! Ну и ладно, зато карты хорошие были.", "Ты выиграл? А я и не заметил! Давай ещё!"],
            loseStreakLines: ["Ух ты, серия! Кузя уже гордится, что играл с тобой.", "Ещё победа — и я тебя на руках понесу!"]
        ),
    ]
}

// MARK: - Состояние партии

struct FoolMatch: Codable, Equatable {
    var id: UUID = UUID()
    var opponentID: String
    var deck: [FoolCard]
    var playerHand: [FoolCard]
    var aiHand: [FoolCard]
    var table: [FoolTableSlot]
    var trump: FoolSuit
    var attackerIsPlayer: Bool
    var turnIsPlayer: Bool
    var playerBeats: Int = 0
    var turnDeadline: Date?
    var aiActionAt: Date?
    var finished: Bool = false
    var playerWon: Bool?
    var opponentLine: String = ""
    var lastEvent: String = ""
    var lastEventAt: Date?
    var lastEventSeq: Int = 0
    var lastEventCardID: String?
    var lastRewardText: String?
    // Особые правила ежедневного вызова (необязательные — старые сохранения читаются без них).
    var noTrump: Bool?
    var handLimit: Int?
    var isDailyChallenge: Bool?
    var dailyDateKey: String?
    var dailyRule: String?

    var effectiveTrump: FoolSuit? { noTrump == true ? nil : trump }
    var effectiveHandLimit: Int { max(1, min(6, handLimit ?? 6)) }
}

enum FoolDailyRule: String, Codable, CaseIterable {
    case noTrumps, smallHand, opponentFirst

    var title: String {
        switch self {
        case .noTrumps: return "БЕЗ КОЗЫРЕЙ"
        case .smallHand: return "РУКА ИЗ 4 КАРТ"
        case .opponentFirst: return "СОПЕРНИК ХОДИТ ПЕРВЫМ"
        }
    }

    var desc: String {
        switch self {
        case .noTrumps: return "Козырей нет: карта бьётся только старшей той же масти."
        case .smallHand: return "На руке и при доборе — по четыре карты вместо шести."
        case .opponentFirst: return "Первым атакует соперник."
        }
    }

    var symbol: String {
        switch self {
        case .noTrumps: return "nosign"
        case .smallHand: return "rectangle.stack.fill"
        case .opponentFirst: return "arrow.left.circle.fill"
        }
    }
}

struct FoolDailyChallenge: Codable, Equatable {
    var dateKey: String
    var opponentID: String
    var rule: String
    var completed: Bool = false
    var result: String?
    var resolvedAt: Date?

    var ruleDef: FoolDailyRule { FoolDailyRule(rawValue: rule) ?? .noTrumps }
    var ruleTitle: String { ruleDef.title }
    var ruleDesc: String { ruleDef.desc }
}

func foolCountdownText(_ seconds: TimeInterval) -> String {
    let total = max(0, Int(seconds.rounded(.up)))
    return String(format: "%02d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
}

struct FoolProfile: Codable, Equatable {
    var selectedOpponentID: String = "widow"
    var wins: Int = 0
    var losses: Int = 0
    var streak: Int = 0
    var bestStreak: Int = 0
    var winsByOpponent: [String: Int] = [:]
    var opponentSkins: [String: String]?
}

// MARK: - Движок игры «Дурак»

extension GameState {
    static let foolTurnSeconds: Double = 30
    static let foolAIDelay: Double = 0.8

    var foolOpponent: FoolCharacter {
        let id = foolMatch?.opponentID ?? foolProfile.selectedOpponentID
        return FoolCharacter.def(id) ?? FoolCharacter.all[0]
    }

    func foolSetOpponent(_ id: String) {
        guard FoolCharacter.def(id) != nil else { return }
        foolProfile.selectedOpponentID = id
        needsSave = true
    }

    func foolRewardPreview(character: FoolCharacter, streak: Int? = nil) -> FoolReward {
        let streak = streak ?? foolProfile.streak
        switch character.rewardKind {
        case .influence:
            let mult = 1.0 + Double(min(5, max(0, streak))) * 0.2
            return FoolReward(kind: .influence, amount: Int((Double(character.baseReward) * mult).rounded()))
        case .followers:
            let mult = 1.0 + Double(min(5, max(0, streak))) * 0.2
            return FoolReward(kind: .followers, amount: max(1, Int((Double(character.baseReward) * mult).rounded())))
        case .usdt:
            return FoolReward(kind: .usdt, amount: character.baseReward + min(4, max(0, streak)))
        }
    }

    func foolRewardPreview(opponentID: String) -> FoolReward {
        guard let character = FoolCharacter.def(opponentID) else { return FoolReward(kind: .influence, amount: 0) }
        return foolRewardPreview(character: character)
    }

    func foolDailyRewardPreview(_ daily: FoolDailyChallenge) -> FoolReward {
        let character = FoolCharacter.def(daily.opponentID) ?? FoolCharacter.all[0]
        let base = foolRewardPreview(character: character)
        return FoolReward(kind: base.kind, amount: base.amount * 2)
    }

    func foolMatchRewardPreview(_ match: FoolMatch) -> FoolReward {
        let character = FoolCharacter.def(match.opponentID) ?? FoolCharacter.all[0]
        let base = foolRewardPreview(character: character)
        if match.isDailyChallenge == true {
            return FoolReward(kind: base.kind, amount: base.amount * 2)
        }
        return base
    }

    static func foolDateKey(_ date: Date = Date()) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", comps.year ?? 0, comps.month ?? 0, comps.day ?? 0)
    }

    func foolDailySecondsRemaining(now: Date = Date()) -> TimeInterval {
        FestivalCalendar.secondsUntilNextDay(now: now)
    }

    @discardableResult
    func foolEnsureDaily(now: Date = Date()) -> FoolDailyChallenge {
        let key = Self.foolDateKey(now)
        if var existing = foolDaily, existing.dateKey == key,
           FoolCharacter.def(existing.opponentID) != nil,
           FoolDailyRule(rawValue: existing.rule) != nil {
            if existing.result != "win" && existing.result != "lose" { existing.result = nil }
            return existing
        }
        let opponent = FoolCharacter.all.randomElement() ?? FoolCharacter.all[0]
        let rule = FoolDailyRule.allCases.randomElement() ?? .noTrumps
        let daily = FoolDailyChallenge(dateKey: key, opponentID: opponent.id, rule: rule.rawValue)
        foolDaily = daily
        needsSave = true
        save()
        return daily
    }

    @discardableResult
    func foolStartDailyChallenge(now: Date = Date()) -> Bool {
        let daily = foolEnsureDaily(now: now)
        guard !daily.completed,
              let rule = FoolDailyRule(rawValue: daily.rule),
              FoolCharacter.def(daily.opponentID) != nil
        else { return false }
        foolBeginMatch(opponentID: daily.opponentID, rule: rule, dailyKey: daily.dateKey,
                       now: now, updateSelection: false)
        return true
    }

    func foolStartMatch(opponentID: String, now: Date = Date()) {
        foolBeginMatch(opponentID: opponentID, rule: nil, dailyKey: nil, now: now, updateSelection: true)
    }

    private func foolBeginMatch(opponentID: String, rule: FoolDailyRule?, dailyKey: String?,
                                now: Date, updateSelection: Bool) {
        guard let character = FoolCharacter.def(opponentID) else { return }
        let handLimit = rule == .smallHand ? 4 : 6
        let noTrump = rule == .noTrumps
        var deck = FoolMatchEngine.makeDeck().shuffled()
        var playerHand: [FoolCard] = []
        var aiHand: [FoolCard] = []
        for _ in 0..<handLimit where !deck.isEmpty { playerHand.append(deck.removeFirst()) }
        for _ in 0..<handLimit where !deck.isEmpty { aiHand.append(deck.removeFirst()) }
        guard let bottom = deck.last else { return }
        let playerStarts: Bool
        if rule == .opponentFirst {
            playerStarts = false
        } else {
            playerStarts = Bool.random()
        }
        let effectiveTrump: FoolSuit? = noTrump ? nil : bottom.suit
        var match = FoolMatch(
            opponentID: opponentID,
            deck: deck,
            playerHand: FoolMatchEngine.sorted(playerHand, trump: effectiveTrump),
            aiHand: FoolMatchEngine.sorted(aiHand, trump: effectiveTrump),
            table: [],
            trump: bottom.suit,
            attackerIsPlayer: playerStarts,
            turnIsPlayer: playerStarts
        )
        match.noTrump = noTrump
        match.handLimit = handLimit
        match.isDailyChallenge = dailyKey != nil
        match.dailyDateKey = dailyKey
        match.dailyRule = rule?.rawValue
        match.opponentLine = (foolProfile.streak >= 2 ? character.hotStreakGreetings : character.greetings).randomElement() ?? ""
        match.lastEvent = "deal"
        match.lastEventAt = now
        match.lastEventSeq = 1
        if playerStarts {
            match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
        } else {
            match.aiActionAt = now.addingTimeInterval(Self.foolAIDelay)
            match.turnDeadline = nil
        }
        if updateSelection { foolProfile.selectedOpponentID = opponentID }
        foolMatch = match
        needsSave = true
        save()
    }

    func foolClearFinishedMatch() {
        guard let match = foolMatch, match.finished else { return }
        foolMatch = nil
        needsSave = true
        save()
    }

    func foolResume(now: Date = Date()) {
        guard var match = foolMatch, !match.finished else { return }
        if match.turnIsPlayer {
            match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
            match.aiActionAt = nil
        } else {
            match.aiActionAt = now.addingTimeInterval(0.6)
            match.turnDeadline = nil
        }
        foolMatch = match
    }

    var foolCanTake: Bool {
        guard let match = foolMatch, !match.finished, match.turnIsPlayer, !match.attackerIsPlayer else { return false }
        return !match.table.isEmpty
    }

    var foolCanPass: Bool {
        guard let match = foolMatch, !match.finished, match.turnIsPlayer, match.attackerIsPlayer else { return false }
        return !match.table.isEmpty && match.table.allSatisfy { $0.defense != nil }
    }

    func foolValidCardIDs() -> Set<String> {
        guard let match = foolMatch, !match.finished, match.turnIsPlayer else { return [] }
        var ids = Set<String>()
        if match.attackerIsPlayer {
            for card in match.playerHand where foolCanAdd(card.id) { ids.insert(card.id) }
        } else {
            for card in match.playerHand where foolCanBeat(card.id) || foolCanTransfer(card.id) { ids.insert(card.id) }
        }
        return ids
    }

    func foolCanBeat(_ cardID: String?) -> Bool {
        guard let cardID, let match = foolMatch, !match.finished, match.turnIsPlayer, !match.attackerIsPlayer,
              let card = match.playerHand.first(where: { $0.id == cardID }),
              let index = FoolMatchEngine.pendingIndex(match), match.table.indices.contains(index)
        else { return false }
        return card.canBeat(match.table[index].attack, trump: match.effectiveTrump)
    }

    func foolCanAdd(_ cardID: String?) -> Bool {
        guard let cardID, let match = foolMatch, !match.finished, match.turnIsPlayer, match.attackerIsPlayer,
              let card = match.playerHand.first(where: { $0.id == cardID })
        else { return false }
        if match.table.isEmpty { return true }
        guard match.table.allSatisfy({ $0.defense != nil }),
              match.table.count < FoolMatchEngine.maxAttackCards(for: match) else { return false }
        let ranks = FoolMatchEngine.tableRanks(match.table)
        return ranks.contains(card.rank)
    }

    func foolCanTransfer(_ cardID: String?) -> Bool {
        guard let cardID, let match = foolMatch, !match.finished, match.turnIsPlayer, !match.attackerIsPlayer,
              !match.table.isEmpty, match.table.count < 6,
              match.table.allSatisfy({ $0.defense == nil }),
              let card = match.playerHand.first(where: { $0.id == cardID })
        else { return false }
        return match.table.contains(where: { $0.attack.rank == card.rank })
    }

    func foolPlayerBeat(_ cardID: String?, now: Date = Date()) -> Bool {
        guard let cardID, var match = foolMatch, !match.finished else { return false }
        guard foolPerformBeat(&match, cardID: cardID, now: now) else { return false }
        commitFoolMatch(&match, now: now, saveNow: true)
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    func foolPlayerAdd(_ cardID: String?, now: Date = Date()) -> Bool {
        guard let cardID, var match = foolMatch, !match.finished else { return false }
        guard foolPerformAdd(&match, cardID: cardID, now: now) else { return false }
        commitFoolMatch(&match, now: now, saveNow: true)
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    func foolPlayerTransfer(_ cardID: String?, now: Date = Date()) -> Bool {
        guard let cardID, var match = foolMatch, !match.finished else { return false }
        guard foolPerformTransfer(&match, cardID: cardID, now: now) else { return false }
        commitFoolMatch(&match, now: now, saveNow: true)
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    func foolPlayerTake(now: Date = Date()) -> Bool {
        guard var match = foolMatch, !match.finished else { return false }
        guard foolPerformTake(&match, now: now) else { return false }
        commitFoolMatch(&match, now: now, saveNow: true)
        if hapticsOn { Haptics.warning() }
        return true
    }

    func foolPlayerPass(now: Date = Date()) -> Bool {
        guard var match = foolMatch, !match.finished else { return false }
        guard foolPerformPass(&match, now: now) else { return false }
        commitFoolMatch(&match, now: now, saveNow: true)
        if hapticsOn { Haptics.tapBeat() }
        return true
    }

    /// Короткая строка о последнем событии за столом для ленты статуса.
    func foolLastEventText(_ match: FoolMatch) -> String? {
        let cardTitle: String? = {
            guard let cardID = match.lastEventCardID else { return nil }
            if let card = match.table.flatMap({ [$0.attack, $0.defense].compactMap { $0 } }).first(where: { $0.id == cardID }) {
                return "\(card.rankLabel)\(card.suit.glyph)"
            }
            if let card = match.playerHand.first(where: { $0.id == cardID }) {
                return "\(card.rankLabel)\(card.suit.glyph)"
            }
            return nil
        }()
        switch match.lastEvent {
        case "deal": return "Карты розданы"
        case "attack": return cardTitle.map { "Ты выложил \($0)" } ?? "Ты атакуешь"
        case "beat": return cardTitle.map { "Ты побил \($0)" } ?? "Ты отбился"
        case "aiAttack": return cardTitle.map { "Соперник подкинул \($0)" } ?? "Соперник атакует"
        case "aiBeat": return cardTitle.map { "Соперник побил \($0)" } ?? "Соперник отбился"
        case "transfer": return cardTitle.map { "Перевод: \($0)" } ?? "Перевод атаки"
        case "take": return "Ты забрал карты"
        case "aiTake": return "Соперник забрал карты"
        case "pass": return "Ты сказал «пас»"
        case "aiPass": return "Соперник сказал «пас»"
        default: return nil
        }
    }

    /// Кто сейчас атакует и кто защищается — для наглядной плашки за столом.
    func foolRoleText(_ match: FoolMatch) -> String {
        if match.finished { return match.playerWon == true ? "ПОБЕДА" : "ПОРАЖЕНИЕ" }
        if match.turnIsPlayer {
            return match.attackerIsPlayer ? "ВЫ АТАКУЕТЕ" : "ВЫ ЗАЩИЩАЕТЕСЬ"
        }
        return match.attackerIsPlayer ? "СОПЕРНИК ЗАЩИЩАЕТСЯ" : "СОПЕРНИК АТАКУЕТ"
    }

    func foolRemainingSeconds(now: Date = Date()) -> Int? {
        guard let match = foolMatch, !match.finished, match.turnIsPlayer, let deadline = match.turnDeadline else { return nil }
        return max(0, Int(ceil(deadline.timeIntervalSince(now))))
    }

    func foolTick(now: Date = Date()) {
        guard var match = foolMatch, !match.finished else { return }
        var changed = false
        if !match.turnIsPlayer, let at = match.aiActionAt, now >= at {
            changed = foolAIStep(&match, now: now)
        } else if match.turnIsPlayer, let deadline = match.turnDeadline, now >= deadline {
            changed = foolAutoPlayerStep(&match, now: now)
        }
        if changed {
            match.lastEventSeq += 1
            match.lastEventAt = now
            foolMatch = match
            needsSave = true
            save()
        }
    }

    // MARK: Внутренние операции

    private func commitFoolMatch(_ match: inout FoolMatch, now: Date, saveNow: Bool) {
        match.lastEventSeq += 1
        match.lastEventAt = now
        foolMatch = match
        needsSave = true
        if saveNow { save() }
    }

    private func foolPerformBeat(_ match: inout FoolMatch, cardID: String, now: Date) -> Bool {
        guard match.turnIsPlayer, !match.attackerIsPlayer,
              let index = FoolMatchEngine.pendingIndex(match),
              let handIndex = match.playerHand.firstIndex(where: { $0.id == cardID })
        else { return false }
        let card = match.playerHand[handIndex]
        guard card.canBeat(match.table[index].attack, trump: match.effectiveTrump) else { return false }
        match.playerHand.remove(at: handIndex)
        match.table[index].defense = card
        match.playerBeats += 1
        bumpAchievementCounter("foolCardsBeaten")
        match.lastEvent = "beat"
        match.lastEventCardID = card.id
        if match.deck.isEmpty && match.playerHand.isEmpty, FoolMatchEngine.pendingIndex(match) == nil {
            match.opponentLine = "Ты вышел из-за стола без карт. Чистая победа."
            match.lastEvent = "win"
            foolFinishMatch(&match, playerWon: true, now: now)
            return true
        }
        if FoolMatchEngine.pendingIndex(match) != nil {
            match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
        } else {
            match.turnIsPlayer = false
            match.turnDeadline = nil
            match.aiActionAt = now.addingTimeInterval(Self.foolAIDelay)
        }
        return true
    }

    private func foolPerformAdd(_ match: inout FoolMatch, cardID: String, now: Date) -> Bool {
        guard match.turnIsPlayer, match.attackerIsPlayer,
              let handIndex = match.playerHand.firstIndex(where: { $0.id == cardID })
        else { return false }
        let card = match.playerHand[handIndex]
        if !match.table.isEmpty {
            guard match.table.allSatisfy({ $0.defense != nil }),
                  match.table.count < FoolMatchEngine.maxAttackCards(for: match) else { return false }
            guard FoolMatchEngine.tableRanks(match.table).contains(card.rank) else { return false }
        }
        match.playerHand.remove(at: handIndex)
        match.table.append(FoolTableSlot(attack: card, defense: nil))
        match.lastEvent = "attack"
        match.lastEventCardID = card.id
        match.turnIsPlayer = false
        match.turnDeadline = nil
        match.aiActionAt = now.addingTimeInterval(Self.foolAIDelay)
        return true
    }

    private func foolPerformTransfer(_ match: inout FoolMatch, cardID: String, now: Date) -> Bool {
        guard match.turnIsPlayer, !match.attackerIsPlayer,
              !match.table.isEmpty, match.table.count < 6,
              match.table.allSatisfy({ $0.defense == nil }),
              let handIndex = match.playerHand.firstIndex(where: { $0.id == cardID })
        else { return false }
        let card = match.playerHand[handIndex]
        guard match.table.contains(where: { $0.attack.rank == card.rank }) else { return false }
        match.playerHand.remove(at: handIndex)
        match.table.append(FoolTableSlot(attack: card, defense: nil))
        match.attackerIsPlayer.toggle()
        match.lastEvent = "transfer"
        match.lastEventCardID = card.id
        match.turnIsPlayer = false
        match.turnDeadline = nil
        match.aiActionAt = now.addingTimeInterval(Self.foolAIDelay)
        let character = FoolCharacter.def(match.opponentID) ?? FoolCharacter.all[0]
        match.opponentLine = character.beatLines.randomElement() ?? ""
        return true
    }

    private func foolPerformTake(_ match: inout FoolMatch, now: Date) -> Bool {
        guard match.turnIsPlayer, !match.attackerIsPlayer, !match.table.isEmpty else { return false }
        let taken = match.table.flatMap { slot -> [FoolCard] in
            var cards = [slot.attack]
            if let defense = slot.defense { cards.append(defense) }
            return cards
        }
        match.playerHand.append(contentsOf: taken)
        match.playerHand = FoolMatchEngine.sorted(match.playerHand, trump: match.effectiveTrump)
        match.table.removeAll()
        match.lastEvent = "take"
        match.lastEventCardID = nil
        completeFoolBout(&match, defenderTook: true, now: now)
        return true
    }

    private func foolPerformPass(_ match: inout FoolMatch, now: Date) -> Bool {
        guard match.turnIsPlayer, match.attackerIsPlayer, !match.table.isEmpty,
              match.table.allSatisfy({ $0.defense != nil })
        else { return false }
        match.table.removeAll()
        match.lastEvent = "pass"
        match.lastEventCardID = nil
        completeFoolBout(&match, defenderTook: false, now: now)
        return true
    }

    private func completeFoolBout(_ match: inout FoolMatch, defenderTook: Bool, now: Date) {
        let attackerWasPlayer = match.attackerIsPlayer
        let opponentID = match.opponentID
        let character = FoolCharacter.def(opponentID) ?? FoolCharacter.all[0]
        FoolMatchEngine.drawToSix(&match, attackerWasPlayer: attackerWasPlayer)
        if !defenderTook {
            match.attackerIsPlayer.toggle()
        }
        if match.attackerIsPlayer {
            match.turnIsPlayer = true
            match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
            match.aiActionAt = nil
        } else {
            match.turnIsPlayer = false
            match.turnDeadline = nil
            match.aiActionAt = now.addingTimeInterval(Self.foolAIDelay)
        }
        if defenderTook && !attackerWasPlayer {
            match.opponentLine = character.takeLines.randomElement() ?? ""
        }
        if checkFoolGameOver(&match, now: now) { return }
        match.opponentLine = character.attackLines.randomElement() ?? match.opponentLine
    }

    private func checkFoolGameOver(_ match: inout FoolMatch, now: Date) -> Bool {
        guard match.deck.isEmpty else { return false }
        if match.playerHand.isEmpty && match.aiHand.isEmpty {
            // Оба вышли из рук одновременно: после успешной защиты attackerIsPlayer
            // уже указывает на защищавшегося — он и покинул стол первым.
            foolFinishMatch(&match, playerWon: match.attackerIsPlayer, now: now)
            return true
        }
        if match.playerHand.isEmpty {
            foolFinishMatch(&match, playerWon: true, now: now)
            return true
        }
        if match.aiHand.isEmpty {
            foolFinishMatch(&match, playerWon: false, now: now)
            return true
        }
        return false
    }

    private func foolFinishMatch(_ match: inout FoolMatch, playerWon: Bool, now: Date) {
        let character = FoolCharacter.def(match.opponentID) ?? FoolCharacter.all[0]
        match.finished = true
        match.playerWon = playerWon
        match.turnIsPlayer = false
        match.turnDeadline = nil
        match.aiActionAt = nil
        if playerWon {
            let streakBefore = foolProfile.streak
            let reward = foolMatchRewardPreview(match)
            foolProfile.wins += 1
            foolProfile.streak = streakBefore + 1
            foolProfile.bestStreak = max(foolProfile.bestStreak, foolProfile.streak)
            foolProfile.winsByOpponent[character.id, default: 0] += 1
            match.lastRewardText = reward.text
            grantFoolReward(reward)
            bumpAchievementCounter("foolWins")
            let currentStreakCounter = achievementCounter("foolStreak")
            if foolProfile.streak > currentStreakCounter {
                bumpAchievementCounter("foolStreak", by: foolProfile.streak - currentStreakCounter)
            }
            addChronicle("Дурак: победа над «\(character.name)» — \(reward.text), серия \(foolProfile.streak)", icon: "suit.spade.fill")
            match.opponentLine = (foolProfile.streak >= 2 ? character.loseStreakLines : character.loseLines).randomElement() ?? ""
            match.lastEvent = "win"
            if effectsOn { SoundManager.shared.playBell() }
            if hapticsOn { Haptics.success() }
        } else {
            foolProfile.losses += 1
            foolProfile.streak = 0
            match.lastRewardText = nil
            match.opponentLine = character.winLines.randomElement() ?? ""
            match.lastEvent = "lose"
            if hapticsOn { Haptics.warning() }
        }
        if match.isDailyChallenge == true, var daily = foolDaily, daily.dateKey == match.dailyDateKey {
            if playerWon {
                daily.completed = true
                daily.result = "win"
            } else {
                daily.result = "lose"
            }
            daily.resolvedAt = now
            foolDaily = daily
        }
        bumpAchievementCounter("foolGames")
        match.lastEventAt = now
        needsSave = true
    }

    private func foolAIStep(_ match: inout FoolMatch, now: Date) -> Bool {
        let character = FoolCharacter.def(match.opponentID) ?? FoolCharacter.all[0]
        if match.attackerIsPlayer {
            guard let index = FoolMatchEngine.pendingIndex(match), match.table.indices.contains(index) else {
                match.turnIsPlayer = true
                match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
                match.aiActionAt = nil
                return true
            }
            if !match.table.isEmpty, match.table.allSatisfy({ $0.defense == nil }),
               let transferCard = FoolMatchEngine.aiTransferCard(match, character: character) {
                match.aiHand.removeAll { $0.id == transferCard.id }
                match.table.append(FoolTableSlot(attack: transferCard, defense: nil))
                match.attackerIsPlayer = false
                match.lastEvent = "transfer"
                match.lastEventCardID = transferCard.id
                match.opponentLine = character.beatLines.randomElement() ?? ""
                match.turnIsPlayer = true
                match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
                match.aiActionAt = nil
                return true
            }
            let attack = match.table[index].attack
            if let beat = FoolMatchEngine.aiChooseBeat(attack: attack, hand: match.aiHand, trump: match.effectiveTrump, style: character.style) {
                match.aiHand.removeAll { $0.id == beat.id }
                match.table[index].defense = beat
                match.lastEvent = "aiBeat"
                match.lastEventCardID = beat.id
                match.opponentLine = character.beatLines.randomElement() ?? ""
                if match.deck.isEmpty && match.aiHand.isEmpty, FoolMatchEngine.pendingIndex(match) == nil {
                    foolFinishMatch(&match, playerWon: false, now: now)
                    return true
                }
                if FoolMatchEngine.pendingIndex(match) != nil {
                    match.aiActionAt = now.addingTimeInterval(0.65)
                } else {
                    match.turnIsPlayer = true
                    match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
                    match.aiActionAt = nil
                }
                return true
            }
            let taken = match.table.flatMap { slot -> [FoolCard] in
                var cards = [slot.attack]
                if let d = slot.defense { cards.append(d) }
                return cards
            }
            match.aiHand.append(contentsOf: taken)
            match.aiHand = FoolMatchEngine.sorted(match.aiHand, trump: match.effectiveTrump)
            match.table.removeAll()
            match.lastEvent = "aiTake"
            match.lastEventCardID = nil
            completeFoolBout(&match, defenderTook: true, now: now)
            if !match.finished { match.opponentLine = character.takeLines.randomElement() ?? "" }
            return true
        } else {
            if let index = FoolMatchEngine.pendingIndex(match), match.table.indices.contains(index) {
                let attack = match.table[index].attack
                if let beat = FoolMatchEngine.aiChooseBeat(attack: attack, hand: match.aiHand, trump: match.effectiveTrump, style: character.style) {
                    match.aiHand.removeAll { $0.id == beat.id }
                    match.table[index].defense = beat
                    match.lastEvent = "aiBeat"
                    match.lastEventCardID = beat.id
                    match.opponentLine = character.beatLines.randomElement() ?? ""
                    if FoolMatchEngine.pendingIndex(match) != nil {
                        match.aiActionAt = now.addingTimeInterval(0.65)
                    } else {
                        match.turnIsPlayer = true
                        match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
                        match.aiActionAt = nil
                    }
                    return true
                }
                let taken = match.table.flatMap { slot -> [FoolCard] in
                    var cards = [slot.attack]
                    if let d = slot.defense { cards.append(d) }
                    return cards
                }
                match.aiHand.append(contentsOf: taken)
                match.aiHand = FoolMatchEngine.sorted(match.aiHand, trump: match.effectiveTrump)
                match.table.removeAll()
                match.lastEvent = "aiTake"
                match.lastEventCardID = nil
                completeFoolBout(&match, defenderTook: true, now: now)
                if !match.finished { match.opponentLine = character.takeLines.randomElement() ?? "" }
                return true
            }
            if match.table.isEmpty {
                guard !match.aiHand.isEmpty else {
                    foolFinishMatch(&match, playerWon: true, now: now)
                    return true
                }
                let card = FoolMatchEngine.aiChooseLead(match.aiHand, trump: match.effectiveTrump, style: character.style)
                match.aiHand.removeAll { $0.id == card.id }
                match.table.append(FoolTableSlot(attack: card, defense: nil))
                match.lastEvent = "aiAttack"
                match.lastEventCardID = card.id
                match.opponentLine = character.attackLines.randomElement() ?? ""
                match.turnIsPlayer = true
                match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
                match.aiActionAt = nil
                return true
            }
            let defenderCards = match.playerHand.count
            if match.table.allSatisfy({ $0.defense != nil }),
               let add = FoolMatchEngine.aiChooseAdd(hand: match.aiHand, table: match.table, trump: match.effectiveTrump,
                                                     defenderCards: defenderCards,
                                                     maxAttackCards: FoolMatchEngine.maxAttackCards(for: match),
                                                     style: character.style) {
                match.aiHand.removeAll { $0.id == add.id }
                match.table.append(FoolTableSlot(attack: add, defense: nil))
                match.lastEvent = "aiAttack"
                match.lastEventCardID = add.id
                match.opponentLine = character.attackLines.randomElement() ?? ""
                match.turnIsPlayer = true
                match.turnDeadline = now.addingTimeInterval(Self.foolTurnSeconds)
                match.aiActionAt = nil
                return true
            }
            match.table.removeAll()
            match.lastEvent = "aiPass"
            match.lastEventCardID = nil
            completeFoolBout(&match, defenderTook: false, now: now)
            return true
        }
    }

    private func foolAutoPlayerStep(_ match: inout FoolMatch, now: Date) -> Bool {
        if match.attackerIsPlayer {
            if match.table.isEmpty {
                guard let card = FoolMatchEngine.cheapestCard(in: match.playerHand, trump: match.effectiveTrump) else {
                    foolFinishMatch(&match, playerWon: true, now: now)
                    return true
                }
                return foolPerformAdd(&match, cardID: card.id, now: now)
            }
            if match.table.allSatisfy({ $0.defense != nil }) {
                return foolPerformPass(&match, now: now)
            }
            return false
        }
        guard let index = FoolMatchEngine.pendingIndex(match), match.table.indices.contains(index) else { return false }
        let attack = match.table[index].attack
        if let card = match.playerHand
            .filter({ $0.canBeat(attack, trump: match.effectiveTrump) })
            .min(by: { $0.strength(trump: match.effectiveTrump) < $1.strength(trump: match.effectiveTrump) }) {
            return foolPerformBeat(&match, cardID: card.id, now: now)
        }
        return foolPerformTake(&match, now: now)
    }
}

// MARK: - Чистые правила и ИИ

private enum FoolMatchEngine {
    static func makeDeck() -> [FoolCard] {
        var cards: [FoolCard] = []
        for suit in FoolSuit.allCases {
            for rank in 6...14 {
                cards.append(FoolCard(suit: suit, rank: rank))
            }
        }
        return cards
    }

    static func isTrump(_ card: FoolCard, _ trump: FoolSuit?) -> Bool {
        guard let trump else { return false }
        return card.suit == trump
    }

    static func sorted(_ cards: [FoolCard], trump: FoolSuit?) -> [FoolCard] {
        cards.sorted { lhs, rhs in
            let lTrump = isTrump(lhs, trump)
            let rTrump = isTrump(rhs, trump)
            if lTrump != rTrump { return !lTrump }
            if lhs.suit != rhs.suit {
                let li = FoolSuit.allCases.firstIndex(of: lhs.suit) ?? 0
                let ri = FoolSuit.allCases.firstIndex(of: rhs.suit) ?? 0
                return li < ri
            }
            return lhs.rank < rhs.rank
        }
    }

    static func pendingIndex(_ match: FoolMatch) -> Int? {
        match.table.firstIndex(where: { $0.defense == nil })
    }

    static func tableRanks(_ table: [FoolTableSlot]) -> Set<Int> {
        var ranks = Set<Int>()
        for slot in table {
            ranks.insert(slot.attack.rank)
            if let defense = slot.defense { ranks.insert(defense.rank) }
        }
        return ranks
    }

    static func defendedCount(_ table: [FoolTableSlot]) -> Int {
        table.reduce(0) { $0 + ($1.defense != nil ? 1 : 0) }
    }

    /// Сколько карт всего можно выложить на стол в этом отбое: не больше шести
    /// и не больше, чем карт у защищающегося с учётом уже побитых им карт.
    static func maxAttackCards(for match: FoolMatch) -> Int {
        let defenderCards = match.attackerIsPlayer ? match.aiHand.count : match.playerHand.count
        return min(6, defenderCards + defendedCount(match.table))
    }

    static func drawToSix(_ match: inout FoolMatch, attackerWasPlayer: Bool) {
        let limit = match.effectiveHandLimit
        func fillPlayer() {
            while match.playerHand.count < limit && !match.deck.isEmpty {
                match.playerHand.append(match.deck.removeFirst())
            }
            match.playerHand = sorted(match.playerHand, trump: match.effectiveTrump)
        }
        func fillAI() {
            while match.aiHand.count < limit && !match.deck.isEmpty {
                match.aiHand.append(match.deck.removeFirst())
            }
            match.aiHand = sorted(match.aiHand, trump: match.effectiveTrump)
        }
        if attackerWasPlayer {
            fillPlayer()
            fillAI()
        } else {
            fillAI()
            fillPlayer()
        }
    }

    static func cheapestCard(in hand: [FoolCard], trump: FoolSuit?) -> FoolCard? {
        hand.min(by: { $0.strength(trump: trump) < $1.strength(trump: trump) })
    }

    static func aiChooseLead(_ hand: [FoolCard], trump: FoolSuit?, style: FoolAIStyle) -> FoolCard {
        let nonTrumps = hand.filter { !isTrump($0, trump) }.sorted { $0.rank < $1.rank }
        for card in nonTrumps {
            let copies = hand.filter { $0.rank == card.rank }.count
            if copies >= 2 && card.rank <= 10 { return card }
        }
        if let lowNonTrump = nonTrumps.first { return lowNonTrump }
        let trumps = hand.filter { isTrump($0, trump) }.sorted { $0.rank < $1.rank }
        if let lowTrump = trumps.first {
            if style.trumpUse < 0.3, let other = hand.sorted(by: { $0.rank < $1.rank }).first {
                return other
            }
            return lowTrump
        }
        return hand[0]
    }

    static func aiChooseAdd(hand: [FoolCard], table: [FoolTableSlot], trump: FoolSuit?,
                            defenderCards: Int, maxAttackCards: Int, style: FoolAIStyle) -> FoolCard? {
        guard !table.isEmpty, table.count < maxAttackCards else { return nil }
        let ranks = tableRanks(table)
        let candidates = hand.filter { ranks.contains($0.rank) }
            .sorted { $0.strength(trump: trump) < $1.strength(trump: trump) }
        guard !candidates.isEmpty else { return nil }
        if let nonTrump = candidates.first(where: { !isTrump($0, trump) }) {
            if style.addCards >= 0.30 { return nonTrump }
            return nil
        }
        guard style.addCards >= 0.65 || defenderCards <= 1 else { return nil }
        return candidates.first
    }

    static func aiChooseBeat(attack: FoolCard, hand: [FoolCard], trump: FoolSuit?,
                             style: FoolAIStyle) -> FoolCard? {
        let beaters = hand.filter { $0.canBeat(attack, trump: trump) }
            .sorted { $0.strength(trump: trump) < $1.strength(trump: trump) }
        guard let best = beaters.first else { return nil }
        let needsTrump = isTrump(best, trump) && !isTrump(attack, trump)
        let trumpCount = hand.filter { isTrump($0, trump) }.count
        let nonTrumpCount = hand.count - trumpCount
        if needsTrump && trumpCount == 1 && attack.rank <= 9 && (hand.count >= 4 || style.trumpUse < 0.4) {
            return nil
        }
        if needsTrump && style.trumpUse < 0.25 && attack.rank <= 7 && nonTrumpCount >= 4 {
            return nil
        }
        return best
    }

    static func aiTransferCard(_ match: FoolMatch, character: FoolCharacter) -> FoolCard? {
        guard !match.table.isEmpty, match.table.count < 6,
              match.table.allSatisfy({ $0.defense == nil }) else { return nil }
        let ranks = Set(match.table.map { $0.attack.rank })
        guard let sameRank = match.aiHand
            .filter({ ranks.contains($0.rank) })
            .sorted(by: { $0.strength(trump: match.effectiveTrump) < $1.strength(trump: match.effectiveTrump) })
            .first else { return nil }
        let canBeat = match.table.contains { slot in
            match.aiHand.contains { $0.canBeat(slot.attack, trump: match.effectiveTrump) }
        }
        if !canBeat { return sameRank }
        if character.style.transfer >= 0.70 { return sameRank }
        if match.playerHand.count <= 2 && character.style.transfer >= 0.30 { return sameRank }
        if character.style.transfer >= 0.50 && sameRank.rank <= 9 { return sameRank }
        return nil
    }
}
