import SwiftUI

// MARK: - Пиксельные персонажи (кодом, без картинок)

enum CharacterSpriteKind {
    case cultist, priest, skullCultist, skeleton, bishop, goatBishop
    case vampire, zombie, demon, armoredDemon, snakeWoman, cthulhu
}

/// Фиксированная палитра спрайтов в духе листа персонажей: тёмные мантии,
/// багровые одеяния, кость, золото и красные демоны.
enum CharacterPalette {
    static let ink = Color(red: 0.035, green: 0.025, blue: 0.05)
    static let shadow = Color(red: 0.065, green: 0.045, blue: 0.085)
    static let robeDark = Color(red: 0.105, green: 0.09, blue: 0.14)
    static let robeMid = Color(red: 0.17, green: 0.15, blue: 0.22)
    static let robeLight = Color(red: 0.25, green: 0.22, blue: 0.32)
    static let crimsonDark = Color(red: 0.34, green: 0.07, blue: 0.11)
    static let crimson = Color(red: 0.63, green: 0.11, blue: 0.15)
    static let crimsonHi = Color(red: 0.85, green: 0.23, blue: 0.20)
    static let bone = Color(red: 0.905, green: 0.86, blue: 0.76)
    static let boneShade = Color(red: 0.67, green: 0.62, blue: 0.54)
    static let skin = Color(red: 0.84, green: 0.65, blue: 0.51)
    static let skinShade = Color(red: 0.62, green: 0.45, blue: 0.36)
    static let pale = Color(red: 0.88, green: 0.82, blue: 0.77)
    static let paleShade = Color(red: 0.66, green: 0.58, blue: 0.58)
    static let gold = Color(red: 0.82, green: 0.61, blue: 0.24)
    static let goldHi = Color(red: 0.96, green: 0.82, blue: 0.45)
    static let steel = Color(red: 0.55, green: 0.54, blue: 0.60)
    static let steelDark = Color(red: 0.30, green: 0.28, blue: 0.36)
    static let purple = Color(red: 0.36, green: 0.22, blue: 0.52)
    static let flame = Color(red: 0.93, green: 0.55, blue: 0.18)
    static let flameHi = Color(red: 1.0, green: 0.84, blue: 0.38)
    static let brown = Color(red: 0.41, green: 0.29, blue: 0.22)
    static let brownHi = Color(red: 0.60, green: 0.45, blue: 0.32)
    static let zombie = Color(red: 0.53, green: 0.61, blue: 0.50)
    static let zombieShade = Color(red: 0.36, green: 0.43, blue: 0.36)
    static let zombieRobe = Color(red: 0.21, green: 0.22, blue: 0.20)
    static let abyss = Color(red: 0.33, green: 0.37, blue: 0.31)
    static let abyssShade = Color(red: 0.20, green: 0.23, blue: 0.20)
    static let goat = Color(red: 0.46, green: 0.41, blue: 0.35)
    static let goatShade = Color(red: 0.30, green: 0.27, blue: 0.23)
    static let hair = Color(red: 0.12, green: 0.10, blue: 0.15)
    static let wing = Color(red: 0.17, green: 0.12, blue: 0.20)
    static let demon = Color(red: 0.70, green: 0.18, blue: 0.15)
    static let demonDark = Color(red: 0.45, green: 0.09, blue: 0.10)
    static let demonHi = Color(red: 0.88, green: 0.31, blue: 0.24)
}

/// Спрайт персонажа 20×24 клетки, рисуется кодом. Скин меняет оттенок
/// и добавляет поверх спрайта праздничные или ритуальные детали.
struct CharacterSpriteArt: View {
    let kind: CharacterSpriteKind
    var accessory: PersonBonusKind? = nil
    var hueDegrees: Double = 0
    var overlay: Int = 0

    init(kind: CharacterSpriteKind, accessory: PersonBonusKind? = nil,
         hueDegrees: Double = 0, overlay: Int = 0) {
        self.kind = kind
        self.accessory = accessory
        self.hueDegrees = hueDegrees
        self.overlay = overlay
    }

    var body: some View {
        ZStack {
            Canvas { context, size in
                Self.draw(kind, accessory: accessory, in: &context, size: size)
            }
            .hueRotation(.degrees(hueDegrees))
            if overlay > 0 {
                Canvas { context, size in
                    Self.drawSkinOverlay(overlay, variant: hueDegrees > 90 ? 2 : 1,
                                         in: &context, size: size)
                }
            }
        }
    }

    static func kind(for person: SectPerson) -> CharacterSpriteKind {
        let hash = person.id.uuidString.unicodeScalars.reduce(7) { ($0 &* 31 &+ Int($1.value)) & 0x7fffffff }
        let traits = Set(person.cardTraits.map(\.id))
        if person.roleTier >= 5 {
            return traits.contains("fanatic") ? .demon : .armoredDemon
        }
        if person.roleTier == 4 {
            if traits.contains("visionary") { return .cthulhu }
            if traits.contains("charismatic") { return .goatBishop }
            return hash % 2 == 0 ? .armoredDemon : .demon
        }
        if person.cardStage >= 6 || person.roleTier >= 3 {
            if traits.contains("charismatic") || traits.contains("visionary") {
                return hash % 2 == 0 ? .goatBishop : .bishop
            }
            return .bishop
        }
        if person.cardStage >= 3 || person.roleTier == 2 {
            return traits.contains("fanatic") && hash % 2 == 0 ? .cultist : .priest
        }
        if person.cardStage >= 1 || person.faith < 24 {
            if person.faith < 24 && hash % 2 == 0 { return .zombie }
            return hash % 3 == 0 ? .skullCultist : .cultist
        }
        switch hash % 12 {
        case 0: return .vampire
        case 1: return .snakeWoman
        case 2: return .skeleton
        case 3, 4: return .skullCultist
        default: return .cultist
        }
    }

    static func draw(_ kind: CharacterSpriteKind, accessory: PersonBonusKind?,
                     in context: inout GraphicsContext, size: CGSize) {
        let cols: CGFloat = 20
        let rows: CGFloat = 24
        let cell = min(size.width / cols, size.height / rows)
        let ox = (size.width - cell * cols) / 2
        let oy = (size.height - cell * rows) / 2
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell,
                            width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        func both(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
            px(x, y, w, h, color)
            px(cols - x - w, y, w, h, color)
        }
        switch kind {
        case .cultist: drawCultist(px, both)
        case .priest: drawPriest(px, both)
        case .skullCultist: drawSkullCultist(px, both)
        case .skeleton: drawSkeleton(px, both)
        case .bishop: drawBishop(px, both)
        case .goatBishop: drawGoatBishop(px, both)
        case .vampire: drawVampire(px, both)
        case .zombie: drawZombie(px, both)
        case .demon: drawDemon(px, both, armored: false)
        case .armoredDemon: drawDemon(px, both, armored: true)
        case .snakeWoman: drawSnakeWoman(px, both)
        case .cthulhu: drawCthulhu(px, both)
        }
        if let accessory { drawAccessory(accessory, px) }
    }

    // MARK: Общие части

    private typealias PX = (CGFloat, CGFloat, CGFloat, CGFloat, Color) -> Void
    private typealias BOTH = (CGFloat, CGFloat, CGFloat, CGFloat, Color) -> Void

    private static func drawRobeBase(_ px: PX, both: BOTH, robe: Color, shade: Color, hi: Color) {
        let ink = CharacterPalette.ink
        px(5, 8, 10, 2, ink)
        px(4, 10, 12, 7, ink)
        px(3, 17, 14, 4, ink)
        px(6, 8, 8, 2, robe)
        px(5, 10, 10, 7, robe)
        px(4, 17, 12, 4, robe)
        px(5, 10, 1, 7, shade)
        px(14, 10, 1, 7, shade)
        px(4, 17, 1, 4, shade)
        px(15, 17, 1, 4, shade)
        px(9, 12, 1, 7, shade)
        px(7, 11, 1, 6, hi)
        px(12, 11, 1, 4, hi)
        px(4, 20, 12, 1, shade)
        px(6, 21, 3, 3, ink)
        px(11, 21, 3, 3, ink)
        px(7, 21, 1, 3, shade)
        px(12, 21, 1, 3, shade)
    }

    private static func drawSleeves(_ px: PX, robe: Color, shade: Color, hand: Color, handShade: Color) {
        let ink = CharacterPalette.ink
        px(1, 11, 3, 5, ink)
        px(16, 11, 3, 5, ink)
        px(2, 11, 1, 4, robe)
        px(17, 11, 1, 4, robe)
        px(2, 16, 2, 2, ink)
        px(16, 16, 2, 2, ink)
        px(2, 16, 1, 1, hand)
        px(17, 16, 1, 1, hand)
        px(2, 17, 1, 1, handShade)
        px(17, 17, 1, 1, handShade)
    }

    private static func drawHood(_ px: PX, robe: Color, shade: Color, hi: Color) {
        let ink = CharacterPalette.ink
        px(6, 1, 8, 1, ink)
        px(5, 2, 10, 1, ink)
        px(4, 3, 12, 2, ink)
        px(4, 5, 12, 3, ink)
        px(7, 2, 6, 1, robe)
        px(6, 3, 8, 1, robe)
        px(5, 4, 10, 4, robe)
        px(5, 4, 1, 4, shade)
        px(14, 4, 1, 4, shade)
        px(6, 2, 2, 1, hi)
        px(6, 4, 1, 2, hi)
        px(7, 5, 6, 3, CharacterPalette.shadow)
    }

    private static func drawHumanFace(_ px: PX) {
        let ink = CharacterPalette.ink
        let c = CharacterPalette.self
        px(7, 6, 6, 1, c.skin)
        px(8, 6, 1, 1, ink)
        px(11, 6, 1, 1, ink)
        px(7, 7, 6, 1, c.skinShade)
        px(9, 7, 2, 1, CharacterPalette.shadow)
    }

    private static func drawSkullFace(_ px: PX) {
        let c = CharacterPalette.self
        px(7, 5, 6, 1, c.bone)
        px(7, 6, 6, 1, c.bone)
        px(8, 6, 1, 1, c.ink)
        px(11, 6, 1, 1, c.ink)
        px(7, 7, 6, 1, c.boneShade)
        px(9, 7, 2, 1, c.ink)
        px(8, 7, 1, 1, c.bone)
        px(11, 7, 1, 1, c.bone)
    }

    private static func drawSigil(_ px: PX, color: Color, hi: Color, dark: Color) {
        px(8, 11, 4, 1, color)
        px(7, 12, 6, 2, color)
        px(8, 14, 4, 1, color)
        px(9, 12, 2, 2, dark)
        px(9, 12, 1, 1, hi)
        px(10, 13, 1, 1, hi)
    }

    private static func drawCross(_ px: PX, color: Color, hi: Color) {
        px(9, 10, 2, 6, color)
        px(7, 12, 6, 2, color)
        px(9, 10, 1, 5, hi)
        px(7, 12, 3, 1, hi)
    }

    // MARK: Персонажи

    private static func drawCultist(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        drawRobeBase(px, both: both, robe: c.robeMid, shade: c.robeDark, hi: c.robeLight)
        drawSleeves(px, robe: c.robeMid, shade: c.robeDark, hand: c.skin, handShade: c.skinShade)
        drawHood(px, robe: c.robeMid, shade: c.robeDark, hi: c.robeLight)
        drawHumanFace(px)
        drawSigil(px, color: c.crimson, hi: c.crimsonHi, dark: c.crimsonDark)
        px(4, 19, 12, 1, c.robeDark)
    }

    private static func drawPriest(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        drawRobeBase(px, both: both, robe: c.crimson, shade: c.crimsonDark, hi: c.crimsonHi)
        drawSleeves(px, robe: c.crimson, shade: c.crimsonDark, hand: c.skin, handShade: c.skinShade)
        drawHood(px, robe: c.crimson, shade: c.crimsonDark, hi: c.crimsonHi)
        drawHumanFace(px)
        drawCross(px, color: c.gold, hi: c.goldHi)
        px(4, 20, 12, 1, c.gold)
        px(9, 17, 2, 3, c.crimsonDark)
    }

    private static func drawSkullCultist(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        drawRobeBase(px, both: both, robe: c.robeMid, shade: c.robeDark, hi: c.robeLight)
        drawSleeves(px, robe: c.robeMid, shade: c.robeDark, hand: c.bone, handShade: c.boneShade)
        drawHood(px, robe: c.robeMid, shade: c.robeDark, hi: c.robeLight)
        drawSkullFace(px)
        drawCross(px, color: c.crimson, hi: c.crimsonHi)
    }

    private static func drawSkeleton(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        // Череп
        px(6, 1, 8, 1, c.ink)
        px(5, 2, 10, 1, c.ink)
        px(5, 3, 10, 6, c.ink)
        px(7, 2, 6, 1, c.bone)
        px(6, 3, 8, 5, c.bone)
        px(7, 4, 2, 2, c.ink)
        px(11, 4, 2, 2, c.ink)
        px(9, 6, 2, 1, c.boneShade)
        px(8, 7, 4, 1, c.ink)
        px(9, 7, 1, 1, c.bone)
        px(11, 7, 1, 1, c.bone)
        // Шея и плечи
        px(9, 9, 2, 1, c.boneShade)
        px(5, 10, 10, 1, c.ink)
        px(4, 11, 12, 2, c.ink)
        px(7, 10, 6, 1, c.bone)
        px(5, 11, 10, 1, c.bone)
        // Руки
        both(2, 11, 2, 7, c.ink)
        both(3, 12, 1, 5, c.bone)
        both(2, 18, 3, 2, c.ink)
        both(3, 18, 1, 1, c.bone)
        // Рёбра
        px(5, 13, 10, 6, c.ink)
        px(6, 13, 8, 6, c.shadow)
        px(9, 13, 2, 6, c.bone)
        px(6, 14, 3, 1, c.bone)
        px(11, 14, 3, 1, c.bone)
        px(7, 16, 2, 1, c.bone)
        px(11, 16, 2, 1, c.bone)
        px(6, 18, 3, 1, c.bone)
        px(11, 18, 3, 1, c.bone)
        // Таз и ноги
        px(6, 19, 8, 1, c.ink)
        px(7, 19, 6, 1, c.boneShade)
        px(6, 20, 3, 4, c.ink)
        px(11, 20, 3, 4, c.ink)
        px(7, 20, 1, 3, c.bone)
        px(12, 20, 1, 3, c.bone)
        px(5, 23, 4, 1, c.ink)
        px(11, 23, 4, 1, c.ink)
    }

    private static func drawBishop(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        drawRobeBase(px, both: both, robe: c.crimson, shade: c.crimsonDark, hi: c.crimsonHi)
        drawSleeves(px, robe: c.crimson, shade: c.crimsonDark, hand: c.skin, handShade: c.skinShade)
        drawHood(px, robe: c.crimson, shade: c.crimsonDark, hi: c.crimsonHi)
        drawHumanFace(px)
        // Митра
        px(6, 0, 8, 1, c.ink)
        px(5, 1, 10, 4, c.ink)
        px(7, 1, 6, 1, c.gold)
        px(6, 2, 8, 3, c.gold)
        px(7, 2, 1, 2, c.goldHi)
        px(12, 2, 1, 2, c.crimsonDark)
        px(9, 1, 2, 3, c.crimson)
        px(8, 2, 4, 1, c.goldHi)
        px(9, 1, 2, 1, c.goldHi)
        px(9, 3, 2, 1, c.goldHi)
        // Золотая столa и крест
        px(7, 17, 2, 4, c.gold)
        px(11, 17, 2, 4, c.gold)
        px(7, 17, 1, 4, c.goldHi)
        px(11, 17, 1, 4, c.goldHi)
        px(4, 20, 12, 1, c.gold)
        drawCross(px, color: c.gold, hi: c.goldHi)
    }

    private static func drawGoatBishop(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        drawRobeBase(px, both: both, robe: c.robeDark, shade: c.shadow, hi: c.robeMid)
        drawSleeves(px, robe: c.robeDark, shade: c.shadow, hand: c.boneShade, handShade: c.bone)
        // Красная епитрахиль
        px(7, 9, 2, 11, c.crimson)
        px(11, 9, 2, 11, c.crimson)
        px(7, 9, 1, 11, c.crimsonHi)
        px(11, 9, 1, 11, c.crimsonHi)
        px(4, 20, 12, 1, c.crimsonDark)
        // Загнутые рога
        both(5, 0, 4, 1, c.ink)
        both(3, 1, 4, 1, c.ink)
        both(2, 2, 3, 2, c.ink)
        both(3, 4, 3, 1, c.ink)
        both(5, 5, 2, 1, c.ink)
        both(6, 1, 2, 1, c.brown)
        both(4, 2, 2, 1, c.brown)
        both(3, 3, 2, 2, c.brown)
        both(4, 4, 1, 1, c.brown)
        both(6, 5, 1, 1, c.brown)
        // Козлиная голова
        px(6, 2, 8, 1, c.ink)
        px(5, 3, 10, 5, c.ink)
        px(6, 8, 8, 2, c.ink)
        px(7, 3, 6, 1, c.goat)
        px(6, 4, 8, 3, c.goat)
        px(7, 7, 6, 1, c.goatShade)
        px(8, 8, 4, 2, c.goatShade)
        px(6, 5, 2, 1, c.crimsonHi)
        px(12, 5, 2, 1, c.crimsonHi)
        px(6, 5, 1, 1, c.ink)
        px(13, 5, 1, 1, c.ink)
        px(9, 8, 2, 1, c.ink)
        px(9, 9, 2, 1, c.shadow)
        // Пентаграмма на груди
        drawSigil(px, color: c.gold, hi: c.goldHi, dark: c.shadow)
    }

    private static func drawVampire(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        // Плащ
        drawRobeBase(px, both: both, robe: c.robeDark, shade: c.ink, hi: c.robeMid)
        drawSleeves(px, robe: c.robeDark, shade: c.ink, hand: c.pale, handShade: c.paleShade)
        both(5, 10, 1, 8, c.crimson)
        // Высокий воротник
        both(3, 5, 3, 5, c.ink)
        both(4, 6, 2, 4, c.crimsonDark)
        both(4, 6, 1, 4, c.crimson)
        // Волосы и бледное лицо
        px(5, 1, 10, 1, c.ink)
        px(4, 2, 12, 2, c.ink)
        px(6, 2, 8, 1, c.hair)
        px(5, 3, 10, 1, c.hair)
        px(5, 4, 2, 3, c.hair)
        px(13, 4, 2, 3, c.hair)
        px(7, 3, 6, 1, c.pale)
        px(9, 3, 2, 1, c.hair)
        px(7, 4, 6, 1, c.pale)
        px(8, 4, 1, 1, c.crimsonHi)
        px(11, 4, 1, 1, c.crimsonHi)
        px(7, 5, 6, 1, c.pale)
        px(8, 5, 1, 1, c.ink)
        px(11, 5, 1, 1, c.ink)
        px(7, 6, 6, 1, c.paleShade)
        px(9, 6, 2, 1, c.crimsonDark)
        px(8, 6, 1, 1, c.bone)
        px(11, 6, 1, 1, c.bone)
        px(7, 7, 6, 1, c.paleShade)
        drawSigil(px, color: c.crimson, hi: c.crimsonHi, dark: c.crimsonDark)
    }

    private static func drawZombie(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        drawRobeBase(px, both: both, robe: c.zombieRobe, shade: c.shadow, hi: c.zombieShade)
        drawSleeves(px, robe: c.zombieRobe, shade: c.shadow, hand: c.zombie, handShade: c.zombieShade)
        // Гнилая голова
        px(6, 2, 8, 1, c.ink)
        px(5, 3, 10, 5, c.ink)
        px(6, 8, 8, 1, c.ink)
        px(7, 3, 6, 1, c.zombie)
        px(6, 4, 8, 3, c.zombie)
        px(7, 7, 6, 1, c.zombieShade)
        px(7, 3, 3, 1, c.zombieShade)
        px(7, 5, 2, 1, c.ink)
        px(11, 5, 2, 1, c.ink)
        px(7, 5, 1, 1, c.flameHi)
        px(8, 7, 4, 1, c.ink)
        px(9, 7, 1, 1, c.bone)
        px(11, 7, 1, 1, c.bone)
        // Прорехи и пятна на мантии
        px(6, 11, 2, 1, c.shadow)
        px(12, 13, 2, 2, c.shadow)
        px(7, 18, 3, 1, c.zombieShade)
        px(12, 11, 1, 3, c.shadow)
        px(4, 19, 2, 1, c.shadow)
    }

    private static func drawDemon(_ px: PX, _ both: BOTH, armored: Bool) {
        let c = CharacterPalette.self
        let ink = c.ink
        // Крылья или плащ
        if !armored {
            both(3, 4, 3, 1, ink)
            both(1, 6, 3, 1, ink)
            both(0, 8, 3, 3, ink)
            both(1, 11, 3, 3, ink)
            both(2, 14, 2, 3, ink)
            both(3, 5, 2, 1, c.wing)
            both(2, 7, 2, 1, c.wing)
            both(1, 8, 2, 3, c.wing)
            both(2, 11, 2, 2, c.wing)
            both(3, 14, 1, 2, c.wing)
            both(1, 8, 1, 2, c.robeLight)
            both(2, 11, 1, 1, c.robeLight)
        } else {
            both(3, 8, 3, 11, ink)
            both(4, 9, 2, 9, c.crimsonDark)
            both(4, 9, 1, 8, c.crimson)
        }
        let body = armored ? c.steelDark : c.demon
        let bodyDark = armored ? c.shadow : c.demonDark
        let bodyHi = armored ? c.steel : c.demonHi
        // Торс
        px(4, 8, 12, 9, ink)
        px(5, 9, 10, 7, body)
        px(5, 12, 4, 1, bodyDark)
        px(11, 12, 4, 1, bodyDark)
        px(9, 9, 2, 7, bodyDark)
        px(6, 10, 2, 2, bodyHi)
        px(12, 10, 2, 2, bodyHi)
        if armored {
            px(5, 10, 4, 3, c.steel)
            px(11, 10, 4, 3, c.steel)
            px(5, 14, 10, 2, c.steelDark)
            px(9, 10, 2, 6, ink)
            px(9, 13, 2, 2, c.crimsonHi)
        }
        // Пояс и ноги
        px(5, 16, 10, 1, c.gold)
        px(9, 16, 2, 1, ink)
        px(6, 17, 3, 6, ink)
        px(11, 17, 3, 6, ink)
        px(7, 17, 1, 5, bodyDark)
        px(12, 17, 1, 5, bodyDark)
        px(5, 22, 4, 2, ink)
        px(11, 22, 4, 2, ink)
        px(6, 22, 2, 1, bodyDark)
        px(12, 22, 2, 1, bodyDark)
        if armored {
            px(7, 17, 6, 2, c.steelDark)
            px(9, 17, 2, 2, c.crimson)
            px(6, 10, 2, 2, c.gold)
            px(12, 10, 2, 2, c.gold)
        } else {
            px(7, 17, 6, 3, ink)
            px(8, 17, 4, 2, c.crimsonDark)
            px(8, 18, 4, 1, c.crimson)
        }
        // Руки
        both(1, 9, 4, 8, ink)
        both(2, 10, 2, 5, body)
        both(2, 10, 1, 3, bodyHi)
        both(1, 17, 3, 3, ink)
        both(2, 17, 1, 1, bodyHi)
        both(1, 19, 1, 1, c.bone)
        both(3, 19, 1, 1, c.bone)
        // Рога
        if armored {
            both(4, 0, 3, 1, ink)
            both(2, 1, 3, 1, ink)
            both(1, 2, 2, 2, ink)
            both(2, 4, 2, 1, ink)
            both(5, 1, 1, 1, c.boneShade)
            both(3, 2, 2, 1, c.boneShade)
            both(2, 3, 1, 1, c.bone)
        } else {
            both(5, 0, 2, 1, ink)
            both(3, 1, 3, 1, ink)
            both(2, 2, 2, 2, ink)
            both(3, 4, 2, 1, ink)
            both(6, 1, 1, 1, c.boneShade)
            both(4, 2, 2, 1, c.boneShade)
            both(3, 3, 1, 1, c.bone)
        }
        // Голова
        px(5, 2, 10, 1, ink)
        px(4, 3, 12, 5, ink)
        px(6, 3, 8, 1, body)
        px(5, 4, 10, 3, body)
        px(6, 4, 2, 1, bodyHi)
        px(12, 4, 2, 1, bodyHi)
        px(6, 5, 2, 1, ink)
        px(12, 5, 2, 1, ink)
        px(6, 5, 1, 1, armored ? c.crimsonHi : c.flameHi)
        px(13, 5, 1, 1, armored ? c.crimsonHi : c.flameHi)
        px(7, 7, 6, 1, bodyDark)
        px(6, 8, 8, 1, ink)
        px(8, 8, 1, 1, c.bone)
        px(10, 8, 1, 1, c.bone)
        px(12, 8, 1, 1, c.bone)
    }

    private static func drawSnakeWoman(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        // Волосы
        px(4, 1, 12, 1, c.ink)
        px(3, 2, 14, 5, c.ink)
        px(5, 2, 10, 1, c.hair)
        px(4, 3, 2, 8, c.hair)
        px(14, 3, 2, 8, c.hair)
        // Торс
        px(6, 7, 8, 8, c.ink)
        px(7, 8, 6, 6, c.pale)
        px(7, 8, 1, 5, c.paleShade)
        px(12, 8, 1, 5, c.paleShade)
        // Руки
        both(2, 8, 3, 7, c.ink)
        both(3, 9, 1, 5, c.pale)
        both(3, 14, 1, 1, c.paleShade)
        // Красный корсет и ожерелье
        px(6, 12, 8, 2, c.crimsonDark)
        px(7, 12, 6, 1, c.crimson)
        px(7, 8, 6, 1, c.gold)
        px(9, 9, 2, 1, c.goldHi)
        // Голова
        px(5, 2, 10, 1, c.ink)
        px(4, 3, 12, 4, c.ink)
        px(5, 3, 10, 1, c.hair)
        px(5, 4, 2, 4, c.hair)
        px(13, 4, 2, 4, c.hair)
        px(7, 4, 6, 3, c.pale)
        px(8, 5, 1, 1, c.crimsonHi)
        px(11, 5, 1, 1, c.crimsonHi)
        px(9, 6, 2, 1, c.crimsonDark)
        // Рожки
        both(6, 0, 2, 1, c.ink)
        both(5, 1, 2, 1, c.boneShade)
        // Змеиный хвост
        px(5, 15, 10, 2, c.ink)
        px(4, 17, 12, 2, c.ink)
        px(3, 19, 7, 2, c.ink)
        px(8, 20, 9, 4, c.ink)
        px(6, 15, 8, 1, c.crimsonDark)
        px(5, 17, 10, 2, c.crimsonDark)
        px(6, 18, 8, 1, c.crimson)
        px(4, 19, 5, 2, c.crimson)
        px(5, 20, 3, 1, c.crimsonHi)
        px(9, 20, 7, 3, c.crimsonDark)
        px(10, 21, 5, 1, c.crimson)
        px(11, 22, 3, 1, c.crimsonHi)
        px(4, 21, 2, 1, c.crimsonDark)
    }

    private static func drawCthulhu(_ px: PX, _ both: BOTH) {
        let c = CharacterPalette.self
        drawRobeBase(px, both: both, robe: c.robeDark, shade: c.shadow, hi: c.robeMid)
        drawSleeves(px, robe: c.robeDark, shade: c.shadow, hand: c.abyss, handShade: c.abyssShade)
        // Голова с щупальцами
        px(5, 1, 10, 1, c.ink)
        px(4, 2, 12, 6, c.ink)
        px(7, 2, 6, 1, c.abyss)
        px(6, 3, 8, 4, c.abyss)
        both(3, 3, 3, 4, c.ink)
        both(4, 3, 2, 3, c.abyssShade)
        px(7, 4, 2, 1, c.ink)
        px(11, 4, 2, 1, c.ink)
        px(7, 4, 1, 1, c.crimsonHi)
        px(12, 4, 1, 1, c.crimsonHi)
        // Щупальца
        px(5, 7, 1, 5, c.abyssShade)
        px(5, 11, 1, 2, c.abyss)
        px(7, 7, 1, 6, c.abyss)
        px(7, 12, 1, 2, c.abyssShade)
        px(9, 8, 2, 7, c.abyss)
        px(9, 14, 2, 1, c.abyssShade)
        px(12, 7, 1, 6, c.abyss)
        px(12, 12, 1, 2, c.abyssShade)
        px(14, 7, 1, 4, c.abyssShade)
        px(4, 20, 12, 1, c.abyssShade)
        px(9, 11, 2, 4, c.crimson)
        px(9, 11, 1, 2, c.crimsonHi)
    }

    // MARK: Предмет в руке

    private static func drawAccessory(_ kind: PersonBonusKind, _ px: PX) {
        let c = CharacterPalette.self
        switch kind {
        case .income, .tap:
            // Факел
            px(16, 10, 1, 7, c.ink)
            px(16, 10, 1, 6, c.brown)
            px(15, 6, 3, 1, c.ink)
            px(15, 7, 3, 3, c.flame)
            px(16, 8, 1, 2, c.flameHi)
            px(16, 5, 1, 2, c.flameHi)
            px(15, 9, 1, 1, c.ink)
            px(18, 9, 1, 1, c.ink)
        case .raid:
            // Кадило на цепи — знак пламенной проповеди
            px(17, 8, 1, 5, c.gold)
            px(16, 13, 3, 1, c.goldHi)
            px(16, 14, 3, 3, c.ink)
            px(16, 15, 3, 2, c.gold)
            px(17, 15, 1, 2, c.flameHi)
            px(16, 14, 1, 1, c.ink)
            px(18, 14, 1, 1, c.ink)
        case .country:
            // Знамя с печатью
            px(16, 6, 1, 13, c.ink)
            px(16, 6, 1, 12, c.brown)
            px(17, 6, 3, 5, c.ink)
            px(17, 7, 2, 3, c.crimson)
            px(17, 8, 1, 1, c.goldHi)
            px(18, 9, 1, 1, c.goldHi)
            px(17, 11, 3, 1, c.ink)
        case .events:
            // Грамота-свиток
            px(15, 11, 4, 5, c.ink)
            px(15, 12, 3, 3, c.bone)
            px(15, 13, 3, 1, c.boneShade)
            px(15, 11, 4, 1, c.gold)
            px(15, 15, 4, 1, c.gold)
        case .inquisition:
            // Книга
            px(14, 11, 5, 5, c.ink)
            px(15, 12, 3, 3, c.crimson)
            px(15, 12, 1, 3, c.boneShade)
            px(15, 11, 3, 1, c.gold)
            px(17, 13, 1, 1, c.goldHi)
        case .missions:
            // Посох с крестом
            px(16, 6, 1, 14, c.ink)
            px(16, 6, 1, 13, c.brown)
            px(15, 4, 3, 3, c.ink)
            px(16, 3, 1, 1, c.ink)
            px(16, 4, 1, 3, c.goldHi)
            px(15, 5, 3, 1, c.goldHi)
        case .templeDefense:
            // Щит
            px(14, 10, 5, 6, c.ink)
            px(15, 11, 3, 4, c.steelDark)
            px(16, 11, 1, 4, c.crimson)
            px(15, 12, 3, 1, c.gold)
            px(16, 15, 1, 1, c.ink)
        }
    }

    // MARK: Слои скинов

    /// Дополнительный слой скина: праздничная золотая отделка или
    /// ритуальные знаки с холодным свечением. Рисуется поверх базового спрайта.
    static func drawSkinOverlay(_ overlay: Int, variant: Int,
                                in context: inout GraphicsContext, size: CGSize) {
        let cols: CGFloat = 20
        let rows: CGFloat = 24
        let cell = min(size.width / cols, size.height / rows)
        let ox = (size.width - cell * cols) / 2
        let oy = (size.height - cell * rows) / 2
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(Path(CGRect(x: ox + x * cell, y: oy + y * cell,
                                     width: w * cell, height: h * cell)),
                         with: .color(color))
        }
        func micro(_ x: CGFloat, _ y: CGFloat, _ color: Color) {
            let half = cell * 0.5
            context.fill(Path(CGRect(x: ox + x * cell, y: oy + y * cell,
                                     width: max(1, half), height: max(1, half))),
                         with: .color(color))
        }
        let c = CharacterPalette.self
        if variant == 1 {
            // Праздничный скин: золотая кайма, наплечники, тёплый нимб.
            let glow = c.goldHi
            px(4, 9, 12, 1, glow.opacity(0.8))
            px(5, 10, 1, 6, c.gold)
            px(14, 10, 1, 6, c.gold)
            px(4, 20, 12, 1, c.gold)
            px(3, 16, 2, 2, c.goldHi)
            px(15, 16, 2, 2, c.goldHi)
            // Тонкая золотая нить по подолу и вороту
            for x in stride(from: 5, to: 15, by: 2) {
                micro(CGFloat(x), 21.5, c.goldHi.opacity(0.9))
            }
            // Нимб за головой
            px(9, 0, 2, 1, glow.opacity(0.9))
            px(7, 1, 1, 1, glow.opacity(0.85))
            px(12, 1, 1, 1, glow.opacity(0.85))
            px(6, 2, 1, 1, c.gold.opacity(0.75))
            px(13, 2, 1, 1, c.gold.opacity(0.75))
            // Искры на плечах
            micro(3.5, 13.5, c.flameHi)
            micro(16, 13.5, c.flameHi)
            micro(9.5, 10.5, c.goldHi)
        } else {
            // Ритуальный скин: тёмные ленты, руны и холодное свечение.
            let glow = Color(red: 0.45, green: 0.95, blue: 0.88)
            let violet = Color(red: 0.72, green: 0.45, blue: 1.0)
            px(7, 10, 1, 9, c.ink)
            px(12, 10, 1, 9, c.ink)
            px(8, 12, 4, 1, violet)
            px(9, 14, 2, 1, glow)
            px(8, 16, 4, 1, violet)
            px(9, 18, 2, 1, glow)
            px(5, 15, 1, 1, c.crimsonHi)
            px(14, 15, 1, 1, c.crimsonHi)
            px(6, 22, 2, 1, c.ink)
            px(12, 22, 2, 1, c.ink)
            // Глаза светятся холодным огнём
            px(8, 6, 1, 1, glow.opacity(0.95))
            px(11, 6, 1, 1, glow.opacity(0.95))
            // Парящие знаки по бокам
            micro(1.5, 7.5, violet.opacity(0.85))
            micro(18, 7.5, violet.opacity(0.85))
            micro(2, 18.5, glow.opacity(0.75))
            micro(17.5, 18.5, glow.opacity(0.75))
            // Тёмный ореол
            micro(8.5, 0.5, violet.opacity(0.65))
            micro(11, 0.5, violet.opacity(0.65))
        }
    }
}

// MARK: - Портрет человека из секты

struct CultistPortrait: View {
    let person: SectPerson
    var width: CGFloat = 54

    private var height: CGFloat { width * 1.28 }

    private var skin: CharacterSkinDef {
        CharacterCatalog.sectSkin(person)
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.isModern ? 14 : 8, style: .continuous)
                .fill(Color(red: 0.07, green: 0.055, blue: 0.095))
            RoundedRectangle(cornerRadius: UIStyle.isModern ? 14 : 8, style: .continuous)
                .stroke(Color.black.opacity(0.7), lineWidth: 2)
            RoundedRectangle(cornerRadius: UIStyle.isModern ? 12 : 6, style: .continuous)
                .stroke(skin.variant == 1 ? Color.inkAmberHi.opacity(0.45) : Color.inkAmber.opacity(0.28), lineWidth: 1)
                .padding(2)
            CharacterSpriteArt(kind: CharacterSpriteArt.kind(for: person),
                               accessory: person.kind,
                               hueDegrees: skin.hueDegrees,
                               overlay: skin.overlay)
                .padding(width * 0.04)
        }
        .frame(width: width, height: height)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.isModern ? 14 : 8, style: .continuous)
                .stroke(person.faith < 30 ? Color.inkRedBright.opacity(0.8) : Color.clear, lineWidth: 1.5)
        )
    }
}
