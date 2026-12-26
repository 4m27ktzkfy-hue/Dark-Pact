import SwiftUI

// MARK: - Операции рейдов

enum RaidOpID: String, CaseIterable, Identifiable {
    case raid, arson, purge, archives, indoctrinate, blackPR, bribe, espionage, relicTheft, exposure, crusade

    var id: String { rawValue }
}

struct RaidOperationDef: Identifiable {
    let id: RaidOpID
    let name: String
    let desc: String
    let symbol: String
    let costFactor: Double
    let difficulty: Double
    let cooldown: TimeInterval
    let requiresMedia: Double
    let requiresStar: Int
    let effectText: String
    let powerDamage: Double
    let followersDamage: Double
    let archiveDamage: Int
    let moraleDamage: Double
    let reputationDamage: Double
    let lootFactor: Double
    let defaultTrophy: Int
    let defaultEssence: Int

    static let all: [RaidOperationDef] = [
        RaidOperationDef(id: .raid, name: "Налёт на убежище",
                         desc: "Боевые группы врываются в молельни и ломают всё, что горит.",
                         symbol: "figure.run", costFactor: 0.08, difficulty: 1.0, cooldown: 20,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Сила секты −8%, часть влияния уходит тебе",
                         powerDamage: 0.08, followersDamage: 0, archiveDamage: 0, moraleDamage: 0,
                         reputationDamage: 0, lootFactor: 0.010, defaultTrophy: 0, defaultEssence: 0),
        RaidOperationDef(id: .arson, name: "Поджог убежища",
                         desc: "Ночь, керосин и ни одного свидетеля.",
                         symbol: "flame.fill", costFactor: 0.05, difficulty: 0.85, cooldown: 30,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Сила −5%, вера паствы −12",
                         powerDamage: 0.05, followersDamage: 0, archiveDamage: 0, moraleDamage: 12,
                         reputationDamage: 0, lootFactor: 0.007, defaultTrophy: 0, defaultEssence: 0),
        RaidOperationDef(id: .purge, name: "Истребление",
                         desc: "Не оставлять никого, кто мог бы рассказать.",
                         symbol: "skull.fill", costFactor: 0.18, difficulty: 1.35, cooldown: 60,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Паства −20%, сила −4%",
                         powerDamage: 0.04, followersDamage: 0.20, archiveDamage: 0, moraleDamage: 0,
                         reputationDamage: 0, lootFactor: 0.006, defaultTrophy: 0, defaultEssence: 0),
        RaidOperationDef(id: .archives, name: "Сжигание архивов",
                         desc: "Их книги, родословные и тайны превращаются в пепел.",
                         symbol: "archivebox.fill", costFactor: 0.10, difficulty: 1.0, cooldown: 45,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Архив −1, сила −2%, их восстановление замедляется",
                         powerDamage: 0.02, followersDamage: 0, archiveDamage: 1, moraleDamage: 0,
                         reputationDamage: 0, lootFactor: 0.005, defaultTrophy: 0, defaultEssence: 1),
        RaidOperationDef(id: .indoctrinate, name: "Пропаганда вглубь секты",
                         desc: "Свои же жрецы начинают шептать, что Пакт сильнее.",
                         symbol: "person.2.fill", costFactor: 0.12, difficulty: 1.1, cooldown: 50,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Часть паствы переходит к тебе, вера −8%",
                         powerDamage: 0, followersDamage: 0.05, archiveDamage: 0, moraleDamage: 8,
                         reputationDamage: 0, lootFactor: 0.005, defaultTrophy: 0, defaultEssence: 0),
        RaidOperationDef(id: .blackPR, name: "Пропаганда о вреде в СМИ",
                         desc: "Завтра все газеты напишут, что эта секта — ядовитая.",
                         symbol: "megaphone.fill", costFactor: 0.07, difficulty: 0.9, cooldown: 40,
                         requiresMedia: 10, requiresStar: 0,
                         effectText: "Репутация −20, сила −3% (усиливается медиа-охватом)",
                         powerDamage: 0.03, followersDamage: 0, archiveDamage: 0, moraleDamage: 0,
                         reputationDamage: 20, lootFactor: 0.008, defaultTrophy: 0, defaultEssence: 0),
        RaidOperationDef(id: .bribe, name: "Подкуп жрецов",
                         desc: "Золото открывает двери, которые не открывает вера.",
                         symbol: "banknote.fill", costFactor: 0.06, difficulty: 0.7, cooldown: 35,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Сила −4%, вера −6%",
                         powerDamage: 0.04, followersDamage: 0, archiveDamage: 0, moraleDamage: 6,
                         reputationDamage: 0, lootFactor: 0.008, defaultTrophy: 0, defaultEssence: 0),
        RaidOperationDef(id: .espionage, name: "Шпионаж",
                         desc: "Наши люди уже внутри. Они слушают и запоминают.",
                         symbol: "eye.fill", costFactor: 0.03, difficulty: 0.5, cooldown: 25,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Кража влияния, сила −2%",
                         powerDamage: 0.02, followersDamage: 0, archiveDamage: 0, moraleDamage: 0,
                         reputationDamage: 0, lootFactor: 0.018, defaultTrophy: 0, defaultEssence: 0),
        RaidOperationDef(id: .relicTheft, name: "Похищение реликвии",
                         desc: "Из-под алтаря — в мешок, из мешка — в крипту Пакта.",
                         symbol: "diamond.fill", costFactor: 0.20, difficulty: 1.5, cooldown: 90,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Архив −1, военный трофей (+2% ко всему доходу)",
                         powerDamage: 0.02, followersDamage: 0, archiveDamage: 1, moraleDamage: 0,
                         reputationDamage: 0, lootFactor: 0.020, defaultTrophy: 1, defaultEssence: 0),
        RaidOperationDef(id: .exposure, name: "Публичное разоблачение",
                         desc: "Звезда выходит на сцену и называет их имена.",
                         symbol: "star.fill", costFactor: 0.15, difficulty: 1.25, cooldown: 120,
                         requiresMedia: 0, requiresStar: 1,
                         effectText: "Репутация −30, сила −7%, вера −10 (усиливается звёздами)",
                         powerDamage: 0.07, followersDamage: 0, archiveDamage: 0, moraleDamage: 10,
                         reputationDamage: 30, lootFactor: 0.008, defaultTrophy: 0, defaultEssence: 1),
        RaidOperationDef(id: .crusade, name: "Крестовый поход на секту",
                         desc: "Тысячи верных идут на чужой алтарь с факелами.",
                         symbol: "shield.fill", costFactor: 0.50, difficulty: 2.0, cooldown: 300,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Сила −25%, вера −15, крупная добыча",
                         powerDamage: 0.25, followersDamage: 0, archiveDamage: 0, moraleDamage: 15,
                         reputationDamage: 0, lootFactor: 0.030, defaultTrophy: 1, defaultEssence: 1),
    ]

    static func def(_ id: RaidOpID) -> RaidOperationDef? {
        all.first(where: { $0.id == id })
    }
}

// MARK: - Ослабление, этапы и операции конкретной секты

enum RaidOpUnlock: Equatable {
    case always
    /// Откроется после N успешных проведений операции.
    case afterSuccess(RaidOpID, Int)
    /// Откроется при достижении этапа ослабления (1 — трещины, 2 — надломлена, 3 — на грани краха).
    case stage(Int)
    /// Откроется после уничтожения N архивов.
    case archivesDestroyed(Int)
    /// Откроется, когда вера паствы опустится до доли (0...1).
    case faithBelow(Double)
    /// Откроется, когда паства сократится до доли от исходной (0...1).
    case followersBelow(Double)
    /// Откроется, когда сила цели опустится до доли от максимума (0...1).
    case powerBelow(Double)

    func requirementText() -> String {
        switch self {
        case .always:
            return ""
        case .afterSuccess(let op, let count):
            let name = RaidOperationDef.def(op)?.name ?? op.rawValue
            return "Нужно успешно провести «\(name)» ×\(count)"
        case .stage(let value):
            let stage = RaidWeakeningStage(rawValue: min(3, max(0, value))) ?? .onEdge
            return "Нужно ослабить секту до этапа «\(stage.title)»"
        case .archivesDestroyed(let count):
            return "Нужно уничтожить архивов: \(count)"
        case .faithBelow(let value):
            return "Нужно опустить веру паствы до \(Int((value * 100).rounded()))%"
        case .followersBelow(let value):
            return "Нужно сократить паству до \(Int((value * 100).rounded()))%"
        case .powerBelow(let value):
            return "Нужно ослабить силу секты до \(Int((value * 100).rounded()))%"
        }
    }
}

enum RaidWeakeningStage: Int, CaseIterable {
    case intact = 0
    case cracked = 1
    case breaking = 2
    case onEdge = 3

    var title: String {
        switch self {
        case .intact: return "Секта цела"
        case .cracked: return "Трещины в вере"
        case .breaking: return "Надломлена"
        case .onEdge: return "На грани краха"
        }
    }

    var shortTitle: String {
        switch self {
        case .intact: return "Цела"
        case .cracked: return "Трещины"
        case .breaking: return "Надломлена"
        case .onEdge: return "На грани"
        }
    }

    static func stage(for weakening: Double) -> RaidWeakeningStage {
        if weakening >= 0.70 { return .onEdge }
        if weakening >= 0.45 { return .breaking }
        if weakening >= 0.20 { return .cracked }
        return .intact
    }
}

struct RaidCountermeasure {
    let text: String
    let powerRestore: Double
    let followerRestore: Double
    let archiveRestore: Int
    let moraleRestore: Double
    let reputationRestore: Double

    init(text: String, power: Double = 0, followers: Double = 0,
         archives: Int = 0, morale: Double = 0, reputation: Double = 0) {
        self.text = text
        self.powerRestore = power
        self.followerRestore = followers
        self.archiveRestore = archives
        self.moraleRestore = morale
        self.reputationRestore = reputation
    }

    var effectSummary: String {
        var parts: [String] = []
        if powerRestore > 0 { parts.append("сила +\(Fmt.rate(powerRestore * 100))%") }
        if followerRestore > 0 { parts.append("паства +\(Fmt.rate(followerRestore * 100))%") }
        if archiveRestore > 0 { parts.append("архивы +\(archiveRestore)") }
        if moraleRestore > 0 { parts.append("вера +\(Fmt.rate(moraleRestore))") }
        if reputationRestore > 0 { parts.append("репутация +\(Fmt.rate(reputationRestore))") }
        return parts.joined(separator: " · ")
    }

    static let fallback = RaidCountermeasure(text: "Секта перегруппировывается", power: 0.01)
}

struct RaidTargetOperationDef: Identifiable {
    let op: RaidOpID
    let unlock: RaidOpUnlock
    let costFactor: Double
    let difficulty: Double
    let cooldown: TimeInterval
    let powerDamage: Double
    let followersDamage: Double
    let archiveDamage: Int
    let moraleDamage: Double
    let reputationDamage: Double
    let lootFactor: Double
    let trophyReward: Int
    let essenceReward: Int

    var id: String { op.rawValue }
    var baseDef: RaidOperationDef { RaidOperationDef.def(op) ?? RaidOperationDef.all[0] }
    var name: String { baseDef.name }
    var symbol: String { baseDef.symbol }
    var desc: String { baseDef.desc }

    var effectSummary: String {
        var parts: [String] = []
        if powerDamage > 0 { parts.append("сила −\(Fmt.rate(powerDamage * 100))%") }
        if followersDamage > 0 { parts.append("паства −\(Fmt.rate(followersDamage * 100))%") }
        if archiveDamage > 0 { parts.append("архив −\(archiveDamage)") }
        if moraleDamage > 0 { parts.append("вера −\(Fmt.rate(moraleDamage))") }
        if reputationDamage > 0 { parts.append("репутация −\(Fmt.rate(reputationDamage))") }
        if lootFactor > 0 { parts.append("добыча влиянием") }
        if trophyReward > 0 { parts.append("+\(trophyReward) трофей") }
        if essenceReward > 0 { parts.append("+\(essenceReward) эссенция") }
        return parts.joined(separator: " · ")
    }
}

private func makeRaidTargetOp(_ op: RaidOpID,
                              unlock: RaidOpUnlock = .always,
                              costFactor: Double? = nil,
                              difficulty: Double? = nil,
                              cooldown: TimeInterval? = nil,
                              power: Double? = nil,
                              followers: Double? = nil,
                              archives: Int? = nil,
                              morale: Double? = nil,
                              reputation: Double? = nil,
                              loot: Double? = nil,
                              trophy: Int? = nil,
                              essence: Int? = nil) -> RaidTargetOperationDef {
    let base = RaidOperationDef.def(op) ?? RaidOperationDef.all[0]
    return RaidTargetOperationDef(op: op,
                                  unlock: unlock,
                                  costFactor: costFactor ?? base.costFactor,
                                  difficulty: difficulty ?? base.difficulty,
                                  cooldown: cooldown ?? base.cooldown,
                                  powerDamage: power ?? base.powerDamage,
                                  followersDamage: followers ?? base.followersDamage,
                                  archiveDamage: archives ?? base.archiveDamage,
                                  moraleDamage: morale ?? base.moraleDamage,
                                  reputationDamage: reputation ?? base.reputationDamage,
                                  lootFactor: loot ?? base.lootFactor,
                                  trophyReward: trophy ?? base.defaultTrophy,
                                  essenceReward: essence ?? base.defaultEssence)
}

private func makeDefaultRaidOps() -> [RaidTargetOperationDef] {
    RaidOperationDef.all.map { makeRaidTargetOp($0.id) }
}

// MARK: - Характер, палитра и уникальные награды чужих сект

enum RaidTargetCharacter: String, CaseIterable {
    case fanatics, traders, occultists, aggressors

    var title: String {
        switch self {
        case .fanatics: return "Фанатики"
        case .traders: return "Торговцы"
        case .occultists: return "Оккультисты"
        case .aggressors: return "Агрессоры"
        }
    }

    var summary: String {
        switch self {
        case .fanatics: return "Идут на жертвы и огонь, но плохо переносят золото и молву."
        case .traders: return "Покупают всё и всех, но боятся прямого разгрома и огласки."
        case .occultists: return "Прячутся в тенях и слухах, но теряются перед прямым штурмом."
        case .aggressors: return "Сильны в лобовой атаке, но уязвимы для интриг и подкупа."
        }
    }

    var symbol: String {
        switch self {
        case .fanatics: return "flame.fill"
        case .traders: return "banknote.fill"
        case .occultists: return "eye.fill"
        case .aggressors: return "shield.fill"
        }
    }
}

enum RaidPalette {
    case ash, gold, violet, crimson, emerald, blood, abyss, frost, void

    var primary: Color {
        switch self {
        case .ash: return Color(red: 0.78, green: 0.75, blue: 0.70)
        case .gold: return Color(red: 0.96, green: 0.76, blue: 0.25)
        case .violet: return Color(red: 0.68, green: 0.48, blue: 0.95)
        case .crimson: return Color(red: 0.90, green: 0.20, blue: 0.20)
        case .emerald: return Color(red: 0.24, green: 0.78, blue: 0.52)
        case .blood: return Color(red: 0.76, green: 0.12, blue: 0.18)
        case .abyss: return Color(red: 0.25, green: 0.64, blue: 0.86)
        case .frost: return Color(red: 0.72, green: 0.90, blue: 0.98)
        case .void: return Color(red: 0.58, green: 0.38, blue: 0.80)
        }
    }

    var secondary: Color {
        switch self {
        case .ash: return Color(red: 0.45, green: 0.42, blue: 0.38)
        case .gold: return Color(red: 0.62, green: 0.42, blue: 0.08)
        case .violet: return Color(red: 0.38, green: 0.20, blue: 0.66)
        case .crimson: return Color(red: 0.45, green: 0.06, blue: 0.08)
        case .emerald: return Color(red: 0.06, green: 0.40, blue: 0.24)
        case .blood: return Color(red: 0.98, green: 0.40, blue: 0.36)
        case .abyss: return Color(red: 0.06, green: 0.22, blue: 0.40)
        case .frost: return Color(red: 0.28, green: 0.52, blue: 0.76)
        case .void: return Color(red: 0.12, green: 0.07, blue: 0.20)
        }
    }
}

enum RaidRewardKind {
    case tap(Double)
    case income(Double)
    case followers(Double)
    case raidPower(Double)
    case trophies(Int)
    case essence(Int)
}

struct RaidUniqueReward {
    let name: String
    let desc: String
    let symbol: String
    let kind: RaidRewardKind
}

// MARK: - Секты-цели

struct RaidTargetDef: Identifiable {
    let id: String
    let name: String
    let flavor: String
    let symbol: String
    /// Кто ведёт секту.
    let leader: String
    /// Короткое учение секты.
    let doctrine: String
    /// История секты.
    let story: String
    /// Реплики секты.
    let quotes: [String]
    let character: RaidTargetCharacter
    let palette: RaidPalette
    /// Пиксельный силуэт/эмблема противника.
    let glyph: [String]
    /// Любимые операции секты: она к ним готова (сопротивление).
    let favoriteOps: [RaidOpID]
    /// Слабые операции: секта уязвима перед ними.
    let weakOps: [RaidOpID]
    /// Уникальная награда за первое разгромление; у главного соперника её нет.
    let uniqueReward: RaidUniqueReward?
    /// Этап развития (накопленное влияние), с которым связана сила цели.
    let stageInfluence: Double
    let baseArchives: Int

    /// Сила цели по единой кривой силы рейда: 120 секунд эталонного дохода этапа.
    var basePower: Double {
        RaidPowerCurve.basePower(forStageInfluence: stageInfluence)
    }

    var favoriteOpNames: String {
        favoriteOps.compactMap { RaidOperationDef.def($0)?.name }.joined(separator: ", ")
    }

    var weakOpNames: String {
        weakOps.compactMap { RaidOperationDef.def($0)?.name }.joined(separator: ", ")
    }

    func quote(forDefeatedCount defeated: Int) -> String? {
        guard !quotes.isEmpty else { return nil }
        let index = abs(defeated) % quotes.count
        return quotes[index]
    }

    func operationAffinity(for op: RaidOpID) -> RaidOpAffinity? {
        if favoriteOps.contains(op) { return .favorite }
        if weakOps.contains(op) { return .weak }
        return nil
    }

    static let mainRivalID = "mainRival"

    static let mainRival = RaidTargetDef(
        id: mainRivalID,
        name: "Главный соперник",
        flavor: "Твой главный враг в борьбе за души. Его силу, паству и архивы можно ослабить теми же операциями, что и чужие секты.",
        symbol: "flag.2.crossed.fill",
        leader: "Главный соперник",
        doctrine: "Соперничество за каждую душу.",
        story: "Он растёт вместе с тобой и не прощает невнимания.",
        quotes: ["Твой алтарь когда-нибудь опустеет."],
        character: .aggressors,
        palette: .crimson,
        glyph: [
            ".........",
            ".#######.",
            ".#.....#.",
            ".#.###.#.",
            ".#.#o#.#.",
            ".#.###.#.",
            ".#.....#.",
            ".#######.",
            ".........",
        ],
        favoriteOps: [],
        weakOps: [],
        uniqueReward: nil,
        stageInfluence: 0,
        baseArchives: 5)

    static let all: [RaidTargetDef] = [
        RaidTargetDef(
            id: "ashChoir", name: "Пепельный Хор",
            flavor: "Хор сгоревшей деревни, который поёт только пеплом.",
            symbol: "flame.fill",
            leader: "Старица Морена, настоятельница пепла",
            doctrine: "Молчание — молитва, пепел — причастие.",
            story: "Хор родился в сгоревшей деревне: уцелевшие пели не словами, а треском угля. Теперь они скупают гарь у пожаров и верят, что каждое сгоревшее слово становится ближе к Пакту.",
            quotes: [
                "Мы поём тише, когда пламя ближе.",
                "Сгоревшее — значит услышанное.",
                "Не мешай нам дышать пеплом.",
            ],
            character: .fanatics,
            palette: .ash,
            glyph: [
                "....#....",
                "...#o#...",
                "..#ooo#..",
                "..#o#o#..",
                ".#oo#oo#.",
                ".#o###o#.",
                "..#ooo#..",
                "..##o##..",
                "...###...",
            ],
            favoriteOps: [.arson, .indoctrinate],
            weakOps: [.bribe, .blackPR],
            uniqueReward: RaidUniqueReward(name: "Пепельная свеча",
                                           desc: "+10% к силе проповеди навсегда",
                                           symbol: "flame.fill",
                                           kind: .tap(0.10)),
            stageInfluence: 50_000, baseArchives: 3),

        RaidTargetDef(
            id: "goldenCandle", name: "Общество Золотой Свечи",
            flavor: "Свечная лавка, которая научилась торговать верой в рассрочку.",
            symbol: "banknote.fill",
            leader: "Банкир Ольдрин Счёт",
            doctrine: "Вера — это долговая расписка, и срок платежа всегда близко.",
            story: "Общество начиналось как касса взаимопомощи при свечной лавке. Сегодня его проповедники приходят с бархатными кошелями, а в молитвенниках у них — столбцы расходов.",
            quotes: [
                "Платят всё равно все. Вопрос только в сроке.",
                "Свеча горит лучше, когда её купили.",
                "Мы не продаём отпущение. Мы даём рассрочку.",
            ],
            character: .traders,
            palette: .gold,
            glyph: [
                "....o....",
                "...#o#...",
                "...###...",
                "...###...",
                "..#####..",
                "..#o#o#..",
                ".#oo#oo#.",
                "..#ooo#..",
                "...###...",
            ],
            favoriteOps: [.bribe, .blackPR],
            weakOps: [.purge, .arson],
            uniqueReward: RaidUniqueReward(name: "Золотая расписка",
                                           desc: "+10% ко всему доходу навсегда",
                                           symbol: "banknote.fill",
                                           kind: .income(0.10)),
            stageInfluence: 400_000, baseArchives: 4),

        RaidTargetDef(
            id: "hollowFaces", name: "Театр Пустых Лиц",
            flavor: "Труппа, которая играет чужими лицами и не помнит своего.",
            symbol: "theatermasks.fill",
            leader: "Режиссёр Без Имени",
            doctrine: "У каждого лица есть цена. Мы уже заплатили.",
            story: "Акты театра выходят к публике в чужих лицах и уходят, не оставив своих. Говорят, первый состав до сих пор играет где-то в подвалах — просто его больше некому узнать.",
            quotes: [
                "Не доверяй лицу, которое помнит тебя.",
                "Мы играли твою роль ещё до тебя.",
                "Пустота — лучший грим.",
            ],
            character: .occultists,
            palette: .violet,
            glyph: [
                "..#...#..",
                ".#.....#.",
                "#..#.#..#",
                "#.......#",
                "#.#...#.#",
                "#.......#",
                ".#.....#.",
                "..#...#..",
                "...###...",
            ],
            favoriteOps: [.espionage, .exposure],
            weakOps: [.archives, .crusade],
            uniqueReward: RaidUniqueReward(name: "Маска без лица",
                                           desc: "+15% к притоку учеников навсегда",
                                           symbol: "theatermasks.fill",
                                           kind: .followers(0.15)),
            stageInfluence: 2_000_000, baseArchives: 5),

        RaidTargetDef(
            id: "ironHeel", name: "Железная Пята",
            flavor: "Дружина, которая решает, кому молиться, и закапывает несогласных.",
            symbol: "shield.fill",
            leader: "Воевода Ратмир Кровавый",
            doctrine: "Чужая вера сгорает быстрее сырого дерева.",
            story: "Когда-то это была дружина, охранявшая паломников. Теперь она сама решает, кому молиться, а несогласных закапывает вместе с их иконами под храмом.",
            quotes: [
                "Стой ровно. Скоро всё равно упадёшь.",
                "Милосердие — для тех, кто слабее.",
                "Мы приходим как засуха.",
            ],
            character: .aggressors,
            palette: .crimson,
            glyph: [
                "..#####..",
                "..#...#..",
                "..#...#..",
                "..#...#..",
                "..#...###",
                "..#.....#",
                "..#.....#",
                ".########",
                ".#######.",
            ],
            favoriteOps: [.raid, .purge, .crusade],
            weakOps: [.espionage, .blackPR],
            uniqueReward: RaidUniqueReward(name: "Подкова Железной Пяты",
                                           desc: "+15% к силе рейдов навсегда",
                                           symbol: "shield.fill",
                                           kind: .raidPower(0.15)),
            stageInfluence: 12_000_000, baseArchives: 6),

        RaidTargetDef(
            id: "quietOffice", name: "Контора Тихих Дел",
            flavor: "Секта без храмов: только списки должников и очень терпеливые люди.",
            symbol: "doc.text.fill",
            leader: "Госпожа Вельда Счёт",
            doctrine: "Всё, что случилось, — сделка. Всё, что ещё нет, — уже в смете.",
            story: "У конторы нет храмов и проповедников — только списки должников и люди, которые умеют ждать. Её влияние покупается тихо, как счёт за воду, и однажды оказывается, что ты должен ей уже всё.",
            quotes: [
                "Подпишите здесь. И здесь.",
                "Мы не угрожаем. Мы напоминаем о долге.",
                "Тишина тоже стоит денег.",
            ],
            character: .traders,
            palette: .emerald,
            glyph: [
                "..#####..",
                "..#ooo#..",
                ".#o###o#.",
                ".#o###o#.",
                ".#o###o#.",
                ".#o###o#.",
                "..#ooo#..",
                "..#####..",
                "....#....",
            ],
            favoriteOps: [.bribe, .espionage, .blackPR],
            weakOps: [.purge, .exposure],
            uniqueReward: RaidUniqueReward(name: "Чёрная бухгалтерия",
                                           desc: "+2 военных трофея",
                                           symbol: "doc.text.fill",
                                           kind: .trophies(2)),
            stageInfluence: 80_000_000, baseArchives: 6),

        RaidTargetDef(
            id: "lastBreath", name: "Часовня Последнего Вздоха",
            flavor: "Часовня у лазарета, где последний вздох научились дарить чужим.",
            symbol: "hourglass",
            leader: "Проповедник Иона Тихий",
            doctrine: "Каждый вздох — последний. Поэтому мы не тратим их на сомнения.",
            story: "Часовню построили у старого лазарета, где никто не выживал дольше недели. Иона убедил умирающих, что последний вздох можно подарить Пакту — и с тех пор часовня не знает тишины.",
            quotes: [
                "Выдохни — и отдай.",
                "У тебя остался ещё один. Пока.",
                "Мы не торопим. Мы просто рядом.",
            ],
            character: .fanatics,
            palette: .blood,
            glyph: [
                "#########",
                ".#.....#.",
                "..#...#..",
                "...#.#...",
                "....#....",
                "...#.#...",
                "..#...#..",
                ".#.....#.",
                "#########",
            ],
            favoriteOps: [.exposure, .crusade, .indoctrinate],
            weakOps: [.relicTheft, .archives],
            uniqueReward: RaidUniqueReward(name: "Свеча последнего вздоха",
                                           desc: "+2 эссенции бездны",
                                           symbol: "hourglass",
                                           kind: .essence(2)),
            stageInfluence: 450_000_000, baseArchives: 7),

        RaidTargetDef(
            id: "wellOfEyes", name: "Колодец Тысячи Глаз",
            flavor: "В заброшенном колодце нашли не воду, а глаза.",
            symbol: "eye.fill",
            leader: "Слепая Пифия",
            doctrine: "Смотреть — значит уже касаться. Мы коснулись всех.",
            story: "В заброшенном колодце нашли не воду, а глаза. Их вынесли, разнесли по городам, и с тех пор секта видит всё, что отражается в чужих окнах. Сама Пифия не видит ничего — ей это больше не нужно.",
            quotes: [
                "Мы видели, как ты закроешь дверь.",
                "Не смотри в отражения. Поздно.",
                "У колодца нет дна. У нас — есть.",
            ],
            character: .occultists,
            palette: .abyss,
            glyph: [
                "...###...",
                "..#ooo#..",
                ".#oo#oo#.",
                "#oo###oo#",
                "#oo#o#oo#",
                ".#oo#oo#.",
                "..#ooo#..",
                "...###...",
                "....o....",
            ],
            favoriteOps: [.espionage, .blackPR, .exposure],
            weakOps: [.arson, .purge],
            uniqueReward: RaidUniqueReward(name: "Око колодца",
                                           desc: "+20% к силе проповеди навсегда",
                                           symbol: "eye.fill",
                                           kind: .tap(0.20)),
            stageInfluence: 2_500_000_000, baseArchives: 8),

        RaidTargetDef(
            id: "northHammer", name: "Северный Молот",
            flavor: "Дружины с северных скал, которые приходят вместе со стужей.",
            symbol: "snowflake",
            leader: "Конунг Хальдир Морозный",
            doctrine: "Тёплая вера — гнилая вера. Мы приходим, когда холод уже сделал работу.",
            story: "Дружины Хальдира спускаются с северных скал, когда реки встают. Они не грабят города — они забирают у людей страх и учат молиться тому, что сильнее стужи.",
            quotes: [
                "Замёрзнешь — вспомнишь нас.",
                "Мы не жжём. Мы охлаждаем.",
                "Твоя вера не выдержит первой ночи.",
            ],
            character: .aggressors,
            palette: .frost,
            glyph: [
                ".#######.",
                "#ooooooo#",
                "###.#.###",
                "..#.#.#..",
                "....#....",
                "....#....",
                "....#....",
                "....#....",
                "...###...",
            ],
            favoriteOps: [.raid, .crusade, .purge],
            weakOps: [.bribe, .indoctrinate],
            uniqueReward: RaidUniqueReward(name: "Морозный трофей",
                                           desc: "+25% к притоку учеников навсегда",
                                           symbol: "snowflake",
                                           kind: .followers(0.25)),
            stageInfluence: 11_000_000_000, baseArchives: 9),

        RaidTargetDef(
            id: "blackSun", name: "Чёрное Солнце",
            flavor: "Секта, которая считает дни до рассвета, которого никто не видел.",
            symbol: "sun.max.fill",
            leader: "Пророк Асмодей Ноль",
            doctrine: "Свет — это тень, которая забыла своё место.",
            story: "Пророк утверждает, что Чёрное Солнце уже взошло, просто его свет ещё не дошёл до земли. Секта считает дни до этого момента и собирает десятину чужими душами — заранее.",
            quotes: [
                "Солнце уже взошло. Просто ты ещё в тени.",
                "Тьма не приходит. Она возвращается.",
                "Мы — рассвет после конца.",
            ],
            character: .occultists,
            palette: .void,
            glyph: [
                "....#....",
                "..#####..",
                ".#ooooo#.",
                "#oo###oo#",
                "#o#...#o#",
                "#oo###oo#",
                ".#ooooo#.",
                "..#####..",
                "....#....",
            ],
            favoriteOps: [.archives, .exposure, .crusade],
            weakOps: [.relicTheft, .espionage],
            uniqueReward: RaidUniqueReward(name: "Корона Чёрного Солнца",
                                           desc: "+25% ко всему доходу навсегда",
                                           symbol: "sun.max.fill",
                                           kind: .income(0.25)),
            stageInfluence: 270_000_000_000, baseArchives: 10),
    ]

    static func def(_ id: String) -> RaidTargetDef? {
        if id == mainRivalID { return mainRival }
        return all.first(where: { $0.id == id })
    }

    func maxPower(defeated: Int) -> Double {
        RaidPowerCurve.wavePower(base: basePower, level: defeated)
    }
}

// MARK: - Наборы операций и контрмеры каждой секты

extension RaidTargetDef {
    /// Операции, доступные против конкретной секты, в порядке показа игроку.
    var operations: [RaidTargetOperationDef] {
        Self.operationsByTarget[id] ?? Self.defaultOperations
    }

    /// Чем секта отвечает на провалившуюся операцию.
    var countermeasure: RaidCountermeasure {
        Self.countermeasures[id] ?? .fallback
    }

    static let defaultOperations: [RaidTargetOperationDef] = makeDefaultRaidOps()

    static let operationsByTarget: [String: [RaidTargetOperationDef]] = [
        "ashChoir": [
            makeRaidTargetOp(.raid, costFactor: 0.08, difficulty: 0.95, cooldown: 25, power: 0.09, loot: 0.010),
            makeRaidTargetOp(.arson, costFactor: 0.05, difficulty: 0.90, cooldown: 30, power: 0.05, morale: 8, loot: 0.007),
            makeRaidTargetOp(.indoctrinate, costFactor: 0.12, difficulty: 1.05, cooldown: 45, followers: 0.06, morale: 10),
            makeRaidTargetOp(.archives, unlock: .afterSuccess(.arson, 1), costFactor: 0.10, difficulty: 0.95, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.bribe, unlock: .stage(1), costFactor: 0.06, difficulty: 0.60, cooldown: 35, power: 0.04, morale: 7, loot: 0.009),
            makeRaidTargetOp(.blackPR, unlock: .faithBelow(0.80), costFactor: 0.07, difficulty: 0.80, cooldown: 40, power: 0.03, reputation: 22, loot: 0.008),
            makeRaidTargetOp(.crusade, unlock: .stage(2), costFactor: 0.46, difficulty: 1.90, cooldown: 260, power: 0.23, morale: 12, loot: 0.030, trophy: 1, essence: 1),
        ],
        "goldenCandle": [
            makeRaidTargetOp(.raid, costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010),
            makeRaidTargetOp(.bribe, costFactor: 0.05, difficulty: 0.55, cooldown: 35, power: 0.04, morale: 5, loot: 0.009),
            makeRaidTargetOp(.blackPR, costFactor: 0.065, difficulty: 0.80, cooldown: 40, power: 0.03, reputation: 18, loot: 0.008),
            makeRaidTargetOp(.purge, unlock: .afterSuccess(.bribe, 1), costFactor: 0.16, difficulty: 1.30, cooldown: 55, power: 0.03, followers: 0.22, loot: 0.006),
            makeRaidTargetOp(.arson, unlock: .stage(1), costFactor: 0.05, difficulty: 0.75, cooldown: 30, power: 0.06, morale: 12, loot: 0.008),
            makeRaidTargetOp(.archives, unlock: .stage(1), costFactor: 0.10, difficulty: 0.90, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.espionage, unlock: .afterSuccess(.blackPR, 1), costFactor: 0.03, difficulty: 0.40, cooldown: 25, power: 0.02, loot: 0.020),
            makeRaidTargetOp(.crusade, unlock: .stage(2), costFactor: 0.50, difficulty: 1.95, cooldown: 300, power: 0.24, morale: 15, loot: 0.030, trophy: 1, essence: 1),
        ],
        "hollowFaces": [
            makeRaidTargetOp(.espionage, costFactor: 0.03, difficulty: 0.45, cooldown: 25, power: 0.02, loot: 0.020),
            makeRaidTargetOp(.archives, costFactor: 0.10, difficulty: 0.95, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.raid, costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010),
            makeRaidTargetOp(.blackPR, unlock: .afterSuccess(.espionage, 1), costFactor: 0.07, difficulty: 0.85, cooldown: 40, power: 0.03, reputation: 20, loot: 0.008),
            makeRaidTargetOp(.exposure, unlock: .afterSuccess(.espionage, 2), costFactor: 0.15, difficulty: 1.15, cooldown: 110, power: 0.08, morale: 10, reputation: 30, loot: 0.008, essence: 1),
            makeRaidTargetOp(.indoctrinate, unlock: .stage(1), costFactor: 0.12, difficulty: 1.05, cooldown: 50, followers: 0.06, morale: 8),
            makeRaidTargetOp(.crusade, unlock: .stage(2), costFactor: 0.48, difficulty: 1.85, cooldown: 280, power: 0.24, morale: 14, loot: 0.030, trophy: 1, essence: 1),
        ],
        "ironHeel": [
            makeRaidTargetOp(.raid, costFactor: 0.07, difficulty: 0.95, cooldown: 22, power: 0.08, loot: 0.010),
            makeRaidTargetOp(.purge, costFactor: 0.17, difficulty: 1.30, cooldown: 55, power: 0.03, followers: 0.22, loot: 0.006),
            makeRaidTargetOp(.espionage, costFactor: 0.035, difficulty: 0.50, cooldown: 25, power: 0.02, loot: 0.022),
            makeRaidTargetOp(.blackPR, unlock: .afterSuccess(.espionage, 1), costFactor: 0.07, difficulty: 0.90, cooldown: 40, power: 0.035, reputation: 22, loot: 0.008),
            makeRaidTargetOp(.archives, unlock: .afterSuccess(.raid, 1), costFactor: 0.10, difficulty: 1.00, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.bribe, unlock: .stage(1), costFactor: 0.07, difficulty: 0.75, cooldown: 35, power: 0.035, morale: 8, loot: 0.009),
            makeRaidTargetOp(.crusade, unlock: .archivesDestroyed(2), costFactor: 0.50, difficulty: 2.05, cooldown: 300, power: 0.22, morale: 14, loot: 0.030, trophy: 1, essence: 1),
        ],
        "quietOffice": [
            makeRaidTargetOp(.raid, costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010),
            makeRaidTargetOp(.espionage, costFactor: 0.03, difficulty: 0.45, cooldown: 25, power: 0.02, loot: 0.020),
            makeRaidTargetOp(.bribe, costFactor: 0.05, difficulty: 0.60, cooldown: 35, power: 0.04, morale: 6, loot: 0.009),
            makeRaidTargetOp(.blackPR, unlock: .afterSuccess(.espionage, 1), costFactor: 0.065, difficulty: 0.80, cooldown: 40, power: 0.035, reputation: 20, loot: 0.008),
            makeRaidTargetOp(.purge, unlock: .stage(1), costFactor: 0.18, difficulty: 1.35, cooldown: 60, power: 0.03, followers: 0.24, loot: 0.006),
            makeRaidTargetOp(.exposure, unlock: .followersBelow(0.60), costFactor: 0.14, difficulty: 1.20, cooldown: 110, power: 0.08, morale: 10, reputation: 32, loot: 0.008, essence: 1),
            makeRaidTargetOp(.archives, unlock: .stage(1), costFactor: 0.10, difficulty: 1.00, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.crusade, unlock: .stage(2), costFactor: 0.50, difficulty: 2.00, cooldown: 300, power: 0.24, morale: 15, loot: 0.030, trophy: 1, essence: 1),
        ],
        "lastBreath": [
            makeRaidTargetOp(.indoctrinate, costFactor: 0.12, difficulty: 1.05, cooldown: 45, followers: 0.06, morale: 9),
            makeRaidTargetOp(.relicTheft, costFactor: 0.18, difficulty: 1.35, cooldown: 80, power: 0.02, archives: 1, loot: 0.021, trophy: 1),
            makeRaidTargetOp(.raid, costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010),
            makeRaidTargetOp(.exposure, unlock: .afterSuccess(.indoctrinate, 1), costFactor: 0.14, difficulty: 1.25, cooldown: 115, power: 0.07, morale: 12, reputation: 28, loot: 0.008, essence: 1),
            makeRaidTargetOp(.archives, unlock: .stage(1), costFactor: 0.10, difficulty: 0.95, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.blackPR, unlock: .faithBelow(0.65), costFactor: 0.07, difficulty: 0.90, cooldown: 40, power: 0.03, reputation: 20, loot: 0.008),
            makeRaidTargetOp(.crusade, unlock: .stage(2), costFactor: 0.52, difficulty: 2.10, cooldown: 320, power: 0.26, morale: 16, loot: 0.032, trophy: 1, essence: 1),
        ],
        "wellOfEyes": [
            makeRaidTargetOp(.espionage, costFactor: 0.03, difficulty: 0.45, cooldown: 25, power: 0.02, loot: 0.020),
            makeRaidTargetOp(.raid, costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010),
            makeRaidTargetOp(.arson, costFactor: 0.05, difficulty: 0.80, cooldown: 30, power: 0.06, morale: 12, loot: 0.008),
            makeRaidTargetOp(.purge, costFactor: 0.17, difficulty: 1.30, cooldown: 60, power: 0.03, followers: 0.22, loot: 0.006),
            makeRaidTargetOp(.blackPR, unlock: .afterSuccess(.espionage, 1), costFactor: 0.07, difficulty: 0.85, cooldown: 40, power: 0.03, reputation: 20, loot: 0.008),
            makeRaidTargetOp(.exposure, unlock: .afterSuccess(.blackPR, 1), costFactor: 0.15, difficulty: 1.25, cooldown: 120, power: 0.075, morale: 10, reputation: 30, loot: 0.008, essence: 1),
            makeRaidTargetOp(.archives, unlock: .stage(1), costFactor: 0.10, difficulty: 1.00, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.crusade, unlock: .powerBelow(0.45), costFactor: 0.50, difficulty: 2.00, cooldown: 300, power: 0.25, morale: 15, loot: 0.030, trophy: 1, essence: 1),
        ],
        "northHammer": [
            makeRaidTargetOp(.raid, costFactor: 0.07, difficulty: 0.95, cooldown: 22, power: 0.08, loot: 0.010),
            makeRaidTargetOp(.purge, costFactor: 0.17, difficulty: 1.30, cooldown: 55, power: 0.03, followers: 0.22, loot: 0.006),
            makeRaidTargetOp(.bribe, costFactor: 0.055, difficulty: 0.65, cooldown: 35, power: 0.04, morale: 6, loot: 0.009),
            makeRaidTargetOp(.indoctrinate, unlock: .afterSuccess(.bribe, 1), costFactor: 0.12, difficulty: 1.05, cooldown: 50, followers: 0.06, morale: 9),
            makeRaidTargetOp(.archives, unlock: .afterSuccess(.raid, 1), costFactor: 0.10, difficulty: 1.00, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.espionage, unlock: .stage(1), costFactor: 0.035, difficulty: 0.55, cooldown: 25, power: 0.02, loot: 0.022),
            makeRaidTargetOp(.crusade, unlock: .stage(2), costFactor: 0.50, difficulty: 2.05, cooldown: 300, power: 0.23, morale: 15, loot: 0.030, trophy: 1, essence: 1),
        ],
        "blackSun": [
            makeRaidTargetOp(.archives, costFactor: 0.10, difficulty: 0.95, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1),
            makeRaidTargetOp(.relicTheft, costFactor: 0.18, difficulty: 1.35, cooldown: 80, power: 0.02, archives: 1, loot: 0.021, trophy: 1),
            makeRaidTargetOp(.espionage, costFactor: 0.03, difficulty: 0.45, cooldown: 25, power: 0.02, loot: 0.020),
            makeRaidTargetOp(.raid, costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010),
            makeRaidTargetOp(.exposure, unlock: .archivesDestroyed(2), costFactor: 0.15, difficulty: 1.25, cooldown: 120, power: 0.075, morale: 10, reputation: 30, loot: 0.008, essence: 1),
            makeRaidTargetOp(.blackPR, unlock: .afterSuccess(.exposure, 1), costFactor: 0.07, difficulty: 0.90, cooldown: 40, power: 0.03, reputation: 20, loot: 0.008),
            makeRaidTargetOp(.indoctrinate, unlock: .stage(1), costFactor: 0.12, difficulty: 1.05, cooldown: 50, followers: 0.06, morale: 9),
            makeRaidTargetOp(.crusade, unlock: .stage(2), costFactor: 0.52, difficulty: 2.10, cooldown: 320, power: 0.26, morale: 15, loot: 0.032, trophy: 1, essence: 1),
        ],
    ]

    static let countermeasures: [String: RaidCountermeasure] = [
        "ashChoir": RaidCountermeasure(text: "Хор поёт громче: пепел сплачивает паству", power: 0.02, morale: 8),
        "goldenCandle": RaidCountermeasure(text: "Общество списывает убытки и докупает веру", power: 0.025, reputation: 12),
        "hollowFaces": RaidCountermeasure(text: "Труппа меняет личины, заметая следы", power: 0.02, reputation: 10),
        "ironHeel": RaidCountermeasure(text: "Дружина смыкает щиты и отбрасывает налётчиков", power: 0.03, followers: 0.03),
        "quietOffice": RaidCountermeasure(text: "Контора переписывает счета и прячет концы", morale: 6, reputation: 12),
        "lastBreath": RaidCountermeasure(text: "Часовня собирает последние вздохи, вера крепнет", followers: 0.02, morale: 10),
        "wellOfEyes": RaidCountermeasure(text: "Колодец закрывает глаза, соглядатаев не нашли", power: 0.025, reputation: 8),
        "northHammer": RaidCountermeasure(text: "Дружины уходят в стужу, заметая следы", power: 0.03, morale: 6),
        "blackSun": RaidCountermeasure(text: "Пророк объявляет затмение, секта сплачивается", power: 0.02, morale: 10),
    ]
}

enum RaidOpAffinity {
    case favorite
    case weak

    var chanceDelta: Double {
        switch self {
        case .favorite: return -0.08
        case .weak: return 0.08
        }
    }

    var effectMultiplier: Double {
        switch self {
        case .favorite: return 0.90
        case .weak: return 1.25
        }
    }
}

/// Состояние секты-цели, которое сохраняется между сессиями.
struct RaidTargetState: Codable, Equatable {
    var power: Double
    var followers: Double
    var archives: Int
    var morale: Double
    var reputation: Double
    var defeated: Int
    /// Счётчик успешных операций по id операции — открывает новые операции.
    var opSuccesses: [String: Int]? = nil

    static func initial(_ def: RaidTargetDef) -> RaidTargetState {
        RaidTargetState(power: def.basePower,
                        followers: def.basePower * 4,
                        archives: def.baseArchives,
                        morale: 100,
                        reputation: 100,
                        defeated: 0)
    }

    /// Единая шкала ослабления секты: сила 55%, паства 20%, архивы 15%, вера 10%.
    func weakening(def: RaidTargetDef, maxPower: Double) -> Double {
        let safeMax = max(maxPower, 1)
        let maxFollowers = max(safeMax * 4, 1)
        let maxArchives = max(def.baseArchives + defeated, 1)
        let powerLoss = 1 - min(1, max(0, power / safeMax))
        let followerLoss = 1 - min(1, max(0, followers / maxFollowers))
        let archiveLoss = 1 - min(1, max(0, Double(archives) / Double(maxArchives)))
        let moraleLoss = 1 - min(1, max(0, morale / 100))
        let value = 0.55 * powerLoss + 0.20 * followerLoss + 0.15 * archiveLoss + 0.10 * moraleLoss
        return min(1, max(0, value))
    }

    func stage(def: RaidTargetDef, maxPower: Double) -> RaidWeakeningStage {
        RaidWeakeningStage.stage(for: weakening(def: def, maxPower: maxPower))
    }
}

/// Проклятие, которое падает на секту игрока после разгрома чужой секты.
enum SectCurseKind: String, CaseIterable, Codable {
    case fadedFlocks
    case emptyPews
    case shakingRanks

    var name: String {
        switch self {
        case .fadedFlocks: return "Угасшая паства"
        case .emptyPews: return "Пустые скамьи"
        case .shakingRanks: return "Дрожь в рядах"
        }
    }

    var symbol: String {
        switch self {
        case .fadedFlocks: return "flame.fill"
        case .emptyPews: return "person.fill.xmark"
        case .shakingRanks: return "shield.fill"
        }
    }

    /// Базовая доля штрафа: 0,25 = −25%.
    var basePenalty: Double {
        switch self {
        case .fadedFlocks: return 0.25
        case .emptyPews: return 0.30
        case .shakingRanks: return 0.20
        }
    }

    func effectText(percent: Int) -> String {
        switch self {
        case .fadedFlocks: return "Доход учеников −\(percent)%"
        case .emptyPews: return "Приток учеников −\(percent)%"
        case .shakingRanks: return "Сила рейдов −\(percent)%"
        }
    }

    var desc: String {
        effectText(percent: Int((basePenalty * 100).rounded()))
    }
}

/// Активное проклятие побеждённой секты. Хранится до истечения срока или снятия.
struct SectCurse: Codable, Equatable {
    var kind: SectCurseKind
    var targetID: String
    var targetName: String
    /// Сколько раз секта была разгромлена: каждый повтор усиливает проклятие на 20%.
    var tier: Int
    var endsAt: Date

    var penaltyScale: Double {
        1 + 0.2 * Double(max(0, tier - 1))
    }

    var penalty: Double {
        min(0.9, kind.basePenalty * penaltyScale)
    }

    var penaltyPercent: Int {
        Int((penalty * 100).rounded())
    }

    func isActive(now: Date = Date()) -> Bool {
        endsAt > now
    }

    func remaining(now: Date = Date()) -> TimeInterval {
        max(0, endsAt.timeIntervalSince(now))
    }
}

/// Итог одной операции — показывается игроку всплывающей карточкой.
struct RaidOutcome: Identifiable {
    let id = UUID()
    let success: Bool
    let operationName: String
    let targetName: String
    let text: String
    let influenceGain: Double
    let followersGain: Double
    let trophy: Bool
    let defeated: Bool
    var isMainRival: Bool = false
    var opID: RaidOpID = .raid
    var targetID: String = RaidTargetDef.mainRivalID
    var essenceGain: Int = 0
    var trophyGain: Int = 0
    var weakeningBefore: Double = 0
    var weakeningAfter: Double = 0
    var stageBefore: RaidWeakeningStage = .intact
    var stageAfter: RaidWeakeningStage = .intact
    var countermeasureText: String? = nil
    var countermeasureEffect: String? = nil
    var unlockedOperations: [String] = []
    var consequences: [String] = []
    var curseNote: String? = nil
}
