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

    static let all: [RaidOperationDef] = [
        RaidOperationDef(id: .raid, name: "Налёт на убежище",
                         desc: "Боевые группы врываются в молельни и ломают всё, что горит.",
                         symbol: "figure.run", costFactor: 0.08, difficulty: 1.0, cooldown: 20,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Сила секты −8%, часть влияния уходит тебе"),
        RaidOperationDef(id: .arson, name: "Поджог убежища",
                         desc: "Ночь, керосин и ни одного свидетеля.",
                         symbol: "flame.fill", costFactor: 0.05, difficulty: 0.85, cooldown: 30,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Сила −5%, вера паствы −12"),
        RaidOperationDef(id: .purge, name: "Истребление",
                         desc: "Не оставлять никого, кто мог бы рассказать.",
                         symbol: "skull.fill", costFactor: 0.18, difficulty: 1.35, cooldown: 60,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Паства −20%, сила −4%"),
        RaidOperationDef(id: .archives, name: "Сжигание архивов",
                         desc: "Их книги, родословные и тайны превращаются в пепел.",
                         symbol: "archivebox.fill", costFactor: 0.10, difficulty: 1.0, cooldown: 45,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Архив −1, сила −2%, их восстановление замедляется"),
        RaidOperationDef(id: .indoctrinate, name: "Пропаганда вглубь секты",
                         desc: "Свои же жрецы начинают шептать, что Пакт сильнее.",
                         symbol: "person.2.fill", costFactor: 0.12, difficulty: 1.1, cooldown: 50,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Часть паствы переходит к тебе, вера −8%"),
        RaidOperationDef(id: .blackPR, name: "Пропаганда о вреде в СМИ",
                         desc: "Завтра все газеты напишут, что эта секта — ядовитая.",
                         symbol: "megaphone.fill", costFactor: 0.07, difficulty: 0.9, cooldown: 40,
                         requiresMedia: 10, requiresStar: 0,
                         effectText: "Репутация −20, сила −3% (усиливается медиа-охватом)"),
        RaidOperationDef(id: .bribe, name: "Подкуп жрецов",
                         desc: "Золото открывает двери, которые не открывает вера.",
                         symbol: "banknote.fill", costFactor: 0.06, difficulty: 0.7, cooldown: 35,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Сила −4%, вера −6%"),
        RaidOperationDef(id: .espionage, name: "Шпионаж",
                         desc: "Наши люди уже внутри. Они слушают и запоминают.",
                         symbol: "eye.fill", costFactor: 0.03, difficulty: 0.5, cooldown: 25,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Кража влияния, сила −2%"),
        RaidOperationDef(id: .relicTheft, name: "Похищение реликвии",
                         desc: "Из-под алтаря — в мешок, из мешка — в крипту Пакта.",
                         symbol: "diamond.fill", costFactor: 0.20, difficulty: 1.5, cooldown: 90,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Архив −1, военный трофей (+2% ко всему доходу)"),
        RaidOperationDef(id: .exposure, name: "Публичное разоблачение",
                         desc: "Звезда выходит на сцену и называет их имена.",
                         symbol: "star.fill", costFactor: 0.15, difficulty: 1.25, cooldown: 120,
                         requiresMedia: 0, requiresStar: 1,
                         effectText: "Репутация −30, сила −7%, вера −10 (усиливается звёздами)"),
        RaidOperationDef(id: .crusade, name: "Крестовый поход на секту",
                         desc: "Тысячи верных идут на чужой алтарь с факелами.",
                         symbol: "shield.fill", costFactor: 0.50, difficulty: 2.0, cooldown: 300,
                         requiresMedia: 0, requiresStar: 0,
                         effectText: "Сила −25%, вера −15, крупная добыча"),
    ]

    static func def(_ id: RaidOpID) -> RaidOperationDef? {
        all.first(where: { $0.id == id })
    }
}

// MARK: - Секты-цели

struct RaidTargetDef: Identifiable {
    let id: String
    let name: String
    let flavor: String
    let symbol: String
    /// Этап развития (накопленное влияние), с которым связана сила цели.
    let stageInfluence: Double
    let baseArchives: Int

    /// Сила цели по единой кривой силы рейда: 120 секунд эталонного дохода этапа.
    var basePower: Double {
        RaidPowerCurve.basePower(forStageInfluence: stageInfluence)
    }

    static let mainRivalID = "mainRival"

    static let mainRival = RaidTargetDef(
        id: mainRivalID,
        name: "Главный соперник",
        flavor: "Твой главный враг в борьбе за души. Его силу, паству и архивы можно ослабить теми же операциями, что и чужие секты.",
        symbol: "flag.2.crossed.fill",
        stageInfluence: 0, baseArchives: 5)

    static let all: [RaidTargetDef] = [
        RaidTargetDef(id: "crimsonCross", name: "Орден Багрового Креста",
                      flavor: "Воинствующие фанатики, сжигающие всё, что не похоже на их крест.",
                      symbol: "cross.case.fill", stageInfluence: 50_000, baseArchives: 3),
        RaidTargetDef(id: "voidBrethren", name: "Братство Пустоты",
                      flavor: "Они верят, что мир — ошибка, которую нужно стереть.",
                      symbol: "circle.dashed", stageInfluence: 800_000, baseArchives: 4),
        RaidTargetDef(id: "glassEye", name: "Культ Стеклянного Глаза",
                      flavor: "Смотрят на тебя через каждого прохожего.",
                      symbol: "eye.fill", stageInfluence: 16_000_000, baseArchives: 5),
        RaidTargetDef(id: "lastDay", name: "Церковь Последнего Дня",
                      flavor: "Продаёт конец света в рассрочку.",
                      symbol: "sun.horizon.fill", stageInfluence: 450_000_000, baseArchives: 6),
        RaidTargetDef(id: "silenceLegion", name: "Легион Молчания",
                      flavor: "Никто не слышал, как они пришли. Никто не услышит, как уйдут.",
                      symbol: "speaker.slash.fill", stageInfluence: 11_000_000_000, baseArchives: 8),
        RaidTargetDef(id: "blackStar", name: "Дети Чёрной Звезды",
                      flavor: "Их пророк родился до звёзд и обещал вернуться после.",
                      symbol: "sparkle", stageInfluence: 270_000_000_000, baseArchives: 10),
    ]

    static func def(_ id: String) -> RaidTargetDef? {
        if id == mainRivalID { return mainRival }
        return all.first(where: { $0.id == id })
    }

    func maxPower(defeated: Int) -> Double {
        RaidPowerCurve.wavePower(base: basePower, level: defeated)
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

    static func initial(_ def: RaidTargetDef) -> RaidTargetState {
        RaidTargetState(power: def.basePower,
                        followers: def.basePower * 4,
                        archives: def.baseArchives,
                        morale: 100,
                        reputation: 100,
                        defeated: 0)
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
}
