import SwiftUI

// MARK: - Великие соборы мира

enum CathedralEffect {
    case income, raidPower, sphereEfficiency
}

struct CathedralDef: Identifiable {
    let countryID: String
    let name: String
    let flavor: String
    let effect: CathedralEffect
    let bonusPerStage: Double
    let stages: Int
    let baseCost: Double

    var id: String { countryID }

    func stageCost(_ stage: Int) -> Double {
        ceil(baseCost * pow(3.0, Double(stage)))
    }

    func effectText() -> String {
        switch effect {
        case .income:
            return "+\(Fmt.rate(bonusPerStage * 100))% ко всему доходу за стадию"
        case .raidPower:
            return "+\(Fmt.rate(bonusPerStage * 100))% к силе рейдов за стадию"
        case .sphereEfficiency:
            return "+\(Fmt.rate(bonusPerStage * 100))% к эффективности операций в странах за стадию"
        }
    }

    func effectLine(_ stage: Int) -> String {
        let value = bonusPerStage * Double(stage) * 100
        switch effect {
        case .income:
            return "+\(Fmt.rate(value))% ко всему доходу"
        case .raidPower:
            return "+\(Fmt.rate(value))% к силе рейдов"
        case .sphereEfficiency:
            return "+\(Fmt.rate(value))% к эффективности операций"
        }
    }

    var accent: Color {
        switch effect {
        case .income: return .inkAmberHi
        case .raidPower: return .inkRedBright
        case .sphereEfficiency: return .inkAmber
        }
    }

    static func def(_ countryID: String) -> CathedralDef? {
        all.first(where: { $0.countryID == countryID })
    }

    private static func make(_ countryID: String, _ name: String, _ flavor: String,
                             _ effect: CathedralEffect, _ bonus: Double) -> CathedralDef {
        let countryCost = CountryDef.def(countryID)?.cost ?? 0
        let base = max(1_000_000, countryCost * 3)
        return CathedralDef(countryID: countryID, name: name, flavor: flavor, effect: effect,
                            bonusPerStage: bonus, stages: 5, baseCost: ceil(base))
    }

    static let all: [CathedralDef] = [
        make("russia", "Собор Пепла",
             "Первый собор Пакта, сложенный из пепла старых церквей.",
             .income, 0.20),
        make("germany", "Собор Железа",
             "Его шпили собраны из бронированных балок — и молчат о том, что видели.",
             .raidPower, 0.20),
        make("france", "Хрустальный алтарь",
             "Сквозь его витражи сферы влияния видны насквозь.",
             .sphereEfficiency, 0.10),
        make("uk", "Собор Тумана",
             "Его колокола слышны только тем, кто уже в секте.",
             .income, 0.20),
        make("italy", "Мраморный алтарь",
             "Мрамор здесь старше веры, но уже служит Пакту.",
             .sphereEfficiency, 0.10),
        make("usa", "Звёздный собор",
             "Небоскрёб веры, освещённый собственными прожекторами.",
             .raidPower, 0.20),
        make("brazil", "Собор Пламени",
             "Его факелы не гаснут даже во время карнавала.",
             .income, 0.20),
        make("turkey", "Собор Двух Лун",
             "На двух куполах — две луны, и обе смотрят на запад.",
             .raidPower, 0.20),
        make("egypt", "Пирамида Пакта",
             "Древняя форма, новая вера. Камни помнят больше, чем жрецы.",
             .sphereEfficiency, 0.10),
        make("india", "Собор Тысячи Рук",
             "Каждая рука держит свечу, и ни одна не дрогнет.",
             .income, 0.20),
        make("china", "Нефритовый собор",
             "Зелёный камень, в котором отражается чужая армия.",
             .raidPower, 0.20),
        make("japan", "Храм Восходящего Пепла",
             "Восходит не солнце — восходит пепел проповедей.",
             .sphereEfficiency, 0.10),
        make("australia", "Собор Последнего Берега",
             "Венец Пакта на краю земли, где ещё слышны чужие боги.",
             .income, 0.20),
    ]
}
