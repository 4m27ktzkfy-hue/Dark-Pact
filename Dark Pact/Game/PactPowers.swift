import SwiftUI

// MARK: - Силы Пакта (божественные силы)

enum PactPowerID: String, CaseIterable, Identifiable {
    case lightning, plague, goldenRain, blessing, purification

    var id: String { rawValue }
}

struct PactPowerDef: Identifiable {
    let id: PactPowerID
    let name: String
    let desc: String
    let symbol: String
    let cooldown: TimeInterval
    let tint: Color

    static func def(_ id: PactPowerID) -> PactPowerDef? {
        all.first(where: { $0.id == id })
    }

    static let all: [PactPowerDef] = [
        PactPowerDef(id: .lightning, name: "Молния Пакта",
                     desc: "Удар с небес по чужому алтарю: главный соперник теряет 15% влияния.",
                     symbol: "bolt.fill", cooldown: 90, tint: .inkAmberHi),
        PactPowerDef(id: .plague, name: "Чума",
                     desc: "Мор на чужие секты: все чужие секты-цели теряют 12% силы и паствы, их вера падает.",
                     symbol: "skull.fill", cooldown: 180, tint: .inkRedBright),
        PactPowerDef(id: .goldenRain, name: "Золотой дождь",
                     desc: "С неба сыплется золото: в казну приходит минута текущего дохода.",
                     symbol: "sparkles", cooldown: 150, tint: .inkAmberHi),
        PactPowerDef(id: .blessing, name: "Благословение",
                     desc: "Доход всех обращённых стран ×1,5 на 8 минут.",
                     symbol: "sun.max.fill", cooldown: 240, tint: .inkAmber),
        PactPowerDef(id: .purification, name: "Огненный столп",
                     desc: "Небесное пламя выжигает ересь: все текущие дела инквизиции закрываются с наградой.",
                     symbol: "flame.fill", cooldown: 600, tint: .inkRedBright),
    ]
}

// MARK: - Эпохи мира

enum WorldEraID: Int, CaseIterable, Identifiable {
    case wonders, gold, ash

    var id: Int { rawValue }
}

struct WorldEraDef: Identifiable {
    let id: WorldEraID
    let name: String
    let desc: String
    let symbol: String
    let tint: Color

    static let all: [WorldEraDef] = [
        WorldEraDef(id: .wonders, name: "Эпоха Чудес",
                    desc: "Мир жаждет зрелищ. Награды событий +50%.",
                    symbol: "sparkles", tint: .inkAmber),
        WorldEraDef(id: .gold, name: "Эпоха Золота",
                    desc: "Золото течёт рекой. Доход стран +25%.",
                    symbol: "banknote.fill", tint: .inkAmberHi),
        WorldEraDef(id: .ash, name: "Эпоха Пепла",
                    desc: "Мир пахнет гарью. Сила проповедей +30%.",
                    symbol: "smoke.fill", tint: .inkRedBright),
    ]
}
