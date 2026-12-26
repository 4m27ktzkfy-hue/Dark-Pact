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
    case bloodMoon, emberForge, abyssVoid, plagueGarden, sunkenTemple

    var id: String { rawValue }

    var name: String {
        switch self {
        case .crimsonPact: return "Багровый Пакт"
        case .ashBone: return "Пепел и Кость"
        case .venomSilk: return "Ядовитый Шёлк"
        case .frostObelisk: return "Ледяной Обелиск"
        case .goldenHorde: return "Золотая Орда"
        case .bloodMoon: return "Кровавая Луна"
        case .emberForge: return "Пламенная Кузня"
        case .abyssVoid: return "Бездна"
        case .plagueGarden: return "Чумной Сад"
        case .sunkenTemple: return "Затонувший Храм"
        }
    }

    var tagline: String {
        switch self {
        case .crimsonPact: return "Тьма, кровь и свечи — как всё начиналось."
        case .ashBone: return "Пепел проповедей и кости старых богов."
        case .venomSilk: return "Шёлк и яд: секта вплетается в мир."
        case .frostObelisk: return "Холод севера и кристальная воля."
        case .goldenHorde: return "Вся земля под Пактом в золоте и крови."
        case .bloodMoon: return "Багровый диск над алтарём и серебро ночных обетов."
        case .emberForge: return "Уголь, железо и жар, в котором куют волю Пакта."
        case .abyssVoid: return "Тысяча глаз в пустоте смотрит сквозь твоих верных."
        case .plagueGarden: return "Корни, мох и бледные свечи там, где жизнь гниёт во славу Пакта."
        case .sunkenTemple: return "Жемчуг, кораллы и тишина затонувших алтарей."
        }
    }

    var symbol: String {
        switch self {
        case .crimsonPact: return "flame.fill"
        case .ashBone: return "smoke.fill"
        case .venomSilk: return "leaf.fill"
        case .frostObelisk: return "snowflake"
        case .goldenHorde: return "crown.fill"
        case .bloodMoon: return "moon.fill"
        case .emberForge: return "hammer.fill"
        case .abyssVoid: return "eye.fill"
        case .plagueGarden: return "leaf.circle.fill"
        case .sunkenTemple: return "water.waves"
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
        case .bloodMoon:
            return game.countryCount >= 5 || game.totalInfluence >= 5_000_000
        case .emberForge:
            return game.cathedralBuiltCount >= 1 || game.raidTrophies >= 8
        case .abyssVoid:
            return game.abyssEssence >= 5 || game.abyssTrialFloor >= 3 || game.abyssTrialCycle >= 1
        case .plagueGarden:
            return game.sectPeople.count >= 15 || game.sectRankIndex >= 4
        case .sunkenTemple:
            return game.pilgrimageUnlocked || game.countryCount >= 8
        }
    }

    var unlockText: String {
        switch self {
        case .crimsonPact: return "Доступна с начала"
        case .ashBone: return "Откроется при 100К влияния или первом перерождении"
        case .venomSilk: return "Откроется, когда под Пактом будет первая страна (или 3 страны начнут обращение)"
        case .frostObelisk: return "Откроется за 3 страны под Пактом или 5 военных трофеев"
        case .goldenHorde: return "Откроется за финал «Земля под Пактом» или 6 стран под Пактом"
        case .bloodMoon: return "Откроется при 5 странах под началом или 5М всего влияния"
        case .emberForge: return "Откроется после постройки первого собора или 8 трофеев"
        case .abyssVoid: return "Откроется за 5 эссенции бездны, 3 этажа испытаний или пройденный цикл"
        case .plagueGarden: return "Откроется при 15 людях в секте или ранге «Тёмная секта»"
        case .sunkenTemple: return "Откроется с паломничеством или 8 странами под началом"
        }
    }

    var palette: ThemePalette {
        switch self {
        case .crimsonPact:
            return ThemePalette(
                background: Color(red: 0.030, green: 0.019, blue: 0.050),
                panel: Color(red: 0.085, green: 0.048, blue: 0.130),
                panelHi: Color(red: 0.140, green: 0.082, blue: 0.205),
                purple: Color(red: 0.34, green: 0.14, blue: 0.48),
                red: Color(red: 0.78, green: 0.085, blue: 0.160),
                redBright: Color(red: 0.98, green: 0.270, blue: 0.220),
                amber: Color(red: 0.98, green: 0.680, blue: 0.180),
                amberHi: Color(red: 1.0, green: 0.860, blue: 0.480),
                bone: Color(red: 0.95, green: 0.900, blue: 0.820),
                dim: Color(red: 0.61, green: 0.545, blue: 0.670),
                glow: Color(red: 0.95, green: 0.240, blue: 0.200)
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
        case .bloodMoon:
            return ThemePalette(
                background: Color(red: 0.032, green: 0.024, blue: 0.078),
                panel: Color(red: 0.085, green: 0.065, blue: 0.16),
                panelHi: Color(red: 0.14, green: 0.105, blue: 0.255),
                purple: Color(red: 0.40, green: 0.22, blue: 0.58),
                red: Color(red: 0.72, green: 0.08, blue: 0.22),
                redBright: Color(red: 1.0, green: 0.25, blue: 0.38),
                amber: Color(red: 0.82, green: 0.68, blue: 0.80),
                amberHi: Color(red: 1.0, green: 0.90, blue: 0.96),
                bone: Color(red: 0.95, green: 0.91, blue: 0.96),
                dim: Color(red: 0.58, green: 0.52, blue: 0.74),
                glow: Color(red: 1.0, green: 0.25, blue: 0.40)
            )
        case .emberForge:
            return ThemePalette(
                background: Color(red: 0.055, green: 0.038, blue: 0.030),
                panel: Color(red: 0.12, green: 0.085, blue: 0.062),
                panelHi: Color(red: 0.195, green: 0.132, blue: 0.092),
                purple: Color(red: 0.38, green: 0.21, blue: 0.12),
                red: Color(red: 0.86, green: 0.28, blue: 0.08),
                redBright: Color(red: 1.0, green: 0.48, blue: 0.12),
                amber: Color(red: 1.0, green: 0.68, blue: 0.18),
                amberHi: Color(red: 1.0, green: 0.89, blue: 0.54),
                bone: Color(red: 0.96, green: 0.89, blue: 0.79),
                dim: Color(red: 0.64, green: 0.53, blue: 0.45),
                glow: Color(red: 1.0, green: 0.44, blue: 0.10)
            )
        case .abyssVoid:
            return ThemePalette(
                background: Color(red: 0.023, green: 0.018, blue: 0.052),
                panel: Color(red: 0.072, green: 0.052, blue: 0.145),
                panelHi: Color(red: 0.125, green: 0.092, blue: 0.252),
                purple: Color(red: 0.42, green: 0.18, blue: 0.68),
                red: Color(red: 0.52, green: 0.10, blue: 0.58),
                redBright: Color(red: 0.86, green: 0.28, blue: 0.95),
                amber: Color(red: 0.42, green: 0.64, blue: 0.96),
                amberHi: Color(red: 0.72, green: 0.90, blue: 1.0),
                bone: Color(red: 0.90, green: 0.88, blue: 1.0),
                dim: Color(red: 0.55, green: 0.52, blue: 0.74),
                glow: Color(red: 0.72, green: 0.36, blue: 1.0)
            )
        case .plagueGarden:
            return ThemePalette(
                background: Color(red: 0.032, green: 0.042, blue: 0.028),
                panel: Color(red: 0.078, green: 0.098, blue: 0.062),
                panelHi: Color(red: 0.13, green: 0.16, blue: 0.10),
                purple: Color(red: 0.32, green: 0.32, blue: 0.16),
                red: Color(red: 0.60, green: 0.30, blue: 0.18),
                redBright: Color(red: 0.78, green: 0.86, blue: 0.25),
                amber: Color(red: 0.88, green: 0.82, blue: 0.42),
                amberHi: Color(red: 0.98, green: 0.96, blue: 0.62),
                bone: Color(red: 0.90, green: 0.90, blue: 0.78),
                dim: Color(red: 0.57, green: 0.62, blue: 0.46),
                glow: Color(red: 0.76, green: 0.88, blue: 0.26)
            )
        case .sunkenTemple:
            return ThemePalette(
                background: Color(red: 0.015, green: 0.038, blue: 0.062),
                panel: Color(red: 0.035, green: 0.088, blue: 0.128),
                panelHi: Color(red: 0.06, green: 0.148, blue: 0.20),
                purple: Color(red: 0.10, green: 0.34, blue: 0.45),
                red: Color(red: 0.12, green: 0.48, blue: 0.52),
                redBright: Color(red: 0.30, green: 0.80, blue: 0.84),
                amber: Color(red: 0.82, green: 0.78, blue: 0.58),
                amberHi: Color(red: 0.96, green: 0.94, blue: 0.78),
                bone: Color(red: 0.88, green: 0.95, blue: 0.92),
                dim: Color(red: 0.46, green: 0.62, blue: 0.66),
                glow: Color(red: 0.30, green: 0.80, blue: 0.84)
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
    static var currentTheme: GameTheme = .crimsonPact
    static var style: AppDesignStyle = .pixel
    /// Настройки анимаций и фона (синхронизируются с GameState).
    static var backgroundAnimationIntensity: Double = 0
    static var particleIntensity: Double = 0
    static var cardAppearSpeed: Double = 0.5
    static var buttonGlowEnabled: Bool = false
    static var borderGlowEnabled: Bool = false
    static var crtEffectEnabled: Bool = false
    static var reduceMotionEnabled: Bool = false
    /// Масштаб интерфейса (0,85...1,30) и компактный режим.
    static var interfaceScale: Double = 1.0
    static var compactInterface: Bool = false
}
