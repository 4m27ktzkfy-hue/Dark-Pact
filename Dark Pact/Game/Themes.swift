import SwiftUI

// MARK: - Дизайнерские темы

/// Палитра темы. Все цвета интерфейса читаются из текущей темы.
struct ThemePalette {
    let background: Color
    let panel: Color
    let panelHi: Color
    let purple: Color
    let red: Color
    let redBright: Color
    let amber: Color
    let amberHi: Color
    let bone: Color
    let dim: Color
    /// Дополнительный цвет «свечения» для рамок и бликов.
    let glow: Color
}

enum GameTheme: String, CaseIterable, Identifiable {
    case crimsonPact, ashBone, venomSilk, frostObelisk, goldenHorde

    var id: String { rawValue }

    var name: String {
        switch self {
        case .crimsonPact: return "Багровый Пакт"
        case .ashBone: return "Пепел и Кость"
        case .venomSilk: return "Ядовитый Шёлк"
        case .frostObelisk: return "Ледяной Обелиск"
        case .goldenHorde: return "Золотая Орда"
        }
    }

    var tagline: String {
        switch self {
        case .crimsonPact: return "Тьма, кровь и свечи — как всё начиналось."
        case .ashBone: return "Пепел проповедей и кости старых богов."
        case .venomSilk: return "Шёлк и яд: секта вплетается в мир."
        case .frostObelisk: return "Холод севера и кристальная воля."
        case .goldenHorde: return "Вся земля под Пактом в золоте и крови."
        }
    }

    var symbol: String {
        switch self {
        case .crimsonPact: return "flame.fill"
        case .ashBone: return "smoke.fill"
        case .venomSilk: return "leaf.fill"
        case .frostObelisk: return "snowflake"
        case .goldenHorde: return "crown.fill"
        }
    }

    /// Условие открытия темы — этап игры.
    @MainActor
    func isUnlocked(_ game: GameState) -> Bool {
        if game.unlockedThemes.contains(rawValue) { return true }
        switch self {
        case .crimsonPact:
            return true
        case .ashBone:
            return game.totalInfluence >= 100_000 || game.rebirths >= 1
        case .venomSilk:
            return game.capturedCountryCount >= 1 || game.countryCount >= 3
        case .frostObelisk:
            return game.capturedCountryCount >= 3 || game.raidTrophies >= 5
        case .goldenHorde:
            return game.finaleUnlocked || game.capturedCountryCount >= 6
        }
    }

    var unlockText: String {
        switch self {
        case .crimsonPact: return "Доступна с начала"
        case .ashBone: return "Откроется при 100К влияния или первом перерождении"
        case .venomSilk: return "Откроется, когда под Пактом будет первая страна (или 3 страны начнут обращение)"
        case .frostObelisk: return "Откроется за 3 страны под Пактом или 5 военных трофеев"
        case .goldenHorde: return "Откроется за финал «Земля под Пактом» или 6 стран под Пактом"
        }
    }

    var palette: ThemePalette {
        switch self {
        case .crimsonPact:
            return ThemePalette(
                background: Color(red: 0.043, green: 0.027, blue: 0.075),
                panel: Color(red: 0.11, green: 0.06, blue: 0.17),
                panelHi: Color(red: 0.16, green: 0.09, blue: 0.24),
                purple: Color(red: 0.29, green: 0.10, blue: 0.40),
                red: Color(red: 0.70, green: 0.07, blue: 0.12),
                redBright: Color(red: 0.90, green: 0.21, blue: 0.17),
                amber: Color(red: 0.96, green: 0.65, blue: 0.14),
                amberHi: Color(red: 1.0, green: 0.82, blue: 0.40),
                bone: Color(red: 0.91, green: 0.86, blue: 0.78),
                dim: Color(red: 0.55, green: 0.48, blue: 0.60),
                glow: Color(red: 0.90, green: 0.21, blue: 0.17)
            )
        case .ashBone:
            return ThemePalette(
                background: Color(red: 0.045, green: 0.042, blue: 0.05),
                panel: Color(red: 0.105, green: 0.098, blue: 0.115),
                panelHi: Color(red: 0.165, green: 0.155, blue: 0.175),
                purple: Color(red: 0.30, green: 0.28, blue: 0.33),
                red: Color(red: 0.55, green: 0.24, blue: 0.14),
                redBright: Color(red: 0.87, green: 0.47, blue: 0.22),
                amber: Color(red: 0.88, green: 0.76, blue: 0.52),
                amberHi: Color(red: 1.0, green: 0.93, blue: 0.78),
                bone: Color(red: 0.93, green: 0.90, blue: 0.83),
                dim: Color(red: 0.60, green: 0.57, blue: 0.53),
                glow: Color(red: 0.87, green: 0.47, blue: 0.22)
            )
        case .venomSilk:
            return ThemePalette(
                background: Color(red: 0.02, green: 0.05, blue: 0.035),
                panel: Color(red: 0.05, green: 0.105, blue: 0.07),
                panelHi: Color(red: 0.08, green: 0.16, blue: 0.11),
                purple: Color(red: 0.13, green: 0.34, blue: 0.23),
                red: Color(red: 0.16, green: 0.50, blue: 0.24),
                redBright: Color(red: 0.42, green: 0.86, blue: 0.36),
                amber: Color(red: 0.84, green: 0.78, blue: 0.26),
                amberHi: Color(red: 0.98, green: 0.93, blue: 0.52),
                bone: Color(red: 0.87, green: 0.93, blue: 0.83),
                dim: Color(red: 0.50, green: 0.62, blue: 0.51),
                glow: Color(red: 0.42, green: 0.86, blue: 0.36)
            )
        case .frostObelisk:
            return ThemePalette(
                background: Color(red: 0.018, green: 0.032, blue: 0.06),
                panel: Color(red: 0.05, green: 0.08, blue: 0.135),
                panelHi: Color(red: 0.08, green: 0.125, blue: 0.20),
                purple: Color(red: 0.17, green: 0.30, blue: 0.50),
                red: Color(red: 0.22, green: 0.44, blue: 0.68),
                redBright: Color(red: 0.50, green: 0.82, blue: 1.0),
                amber: Color(red: 0.80, green: 0.92, blue: 1.0),
                amberHi: Color(red: 0.95, green: 0.98, blue: 1.0),
                bone: Color(red: 0.88, green: 0.93, blue: 0.98),
                dim: Color(red: 0.50, green: 0.60, blue: 0.72),
                glow: Color(red: 0.50, green: 0.82, blue: 1.0)
            )
        case .goldenHorde:
            return ThemePalette(
                background: Color(red: 0.05, green: 0.035, blue: 0.012),
                panel: Color(red: 0.115, green: 0.08, blue: 0.03),
                panelHi: Color(red: 0.185, green: 0.13, blue: 0.05),
                purple: Color(red: 0.38, green: 0.25, blue: 0.08),
                red: Color(red: 0.60, green: 0.12, blue: 0.08),
                redBright: Color(red: 0.95, green: 0.32, blue: 0.15),
                amber: Color(red: 0.95, green: 0.72, blue: 0.20),
                amberHi: Color(red: 1.0, green: 0.88, blue: 0.50),
                bone: Color(red: 0.96, green: 0.90, blue: 0.75),
                dim: Color(red: 0.66, green: 0.56, blue: 0.40),
                glow: Color(red: 0.95, green: 0.72, blue: 0.20)
            )
        }
    }
}

extension ThemePalette {
    /// Стеклянная версия палитры: панели становятся полупрозрачными,
    /// чтобы сквозь них просвечивал живой фон.
    var glass: ThemePalette {
        ThemePalette(
            background: background,
            panel: panel.opacity(0.62),
            panelHi: panelHi.opacity(0.5),
            purple: purple,
            red: red,
            redBright: redBright,
            amber: amber,
            amberHi: amberHi,
            bone: bone,
            dim: dim,
            glow: glow
        )
    }
}

/// Текущая палитра, которую читают статические цвета `Color.ink*`.
/// Меняется вместе с выбранной темой в `GameState`.
enum ThemeManager {
    static var current: ThemePalette = GameTheme.crimsonPact.palette
    static var style: AppDesignStyle = .pixel
}
