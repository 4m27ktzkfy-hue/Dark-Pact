import SwiftUI

// MARK: - Пиксельные портреты людей секты

/// Процедурный пиксельный персонаж в духе спрайтов культа:
/// капюшон, мантия с символом, посох/свеча/кинжал, а у высших ступеней —
/// митра епископа и рогатый демонический облик. Цвета берутся из активной темы.
struct CultistPortrait: View {
    let person: SectPerson
    var width: CGFloat = 54

    private var height: CGFloat { width * 1.28 }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.isModern ? 14 : 8, style: .continuous)
                .fill(Color.inkPanelHi)
            RoundedRectangle(cornerRadius: UIStyle.isModern ? 14 : 8, style: .continuous)
                .stroke(Color.black.opacity(0.55), lineWidth: 2)
            RoundedRectangle(cornerRadius: UIStyle.isModern ? 12 : 6, style: .continuous)
                .stroke(Color.inkPurple.opacity(0.65), lineWidth: 1)
                .padding(2)
            Canvas { context, canvasSize in
                Self.draw(person, in: &context, size: canvasSize)
            }
            .padding(width * 0.05)
            ThemeMotifMark(tint: Color.inkAmber.opacity(0.85), opacity: 0.16)
                .frame(width: width * 0.28, height: width * 0.28)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(4)
        }
        .frame(width: width, height: height)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.isModern ? 14 : 8, style: .continuous)
                .stroke(person.faith < 30 ? Color.inkRedBright.opacity(0.75) : Color.clear, lineWidth: 1.5)
        )
    }

    // MARK: - Отрисовка

    private enum Archetype {
        case cultist, priest, bishop, demon, skullCultist
    }

    private static func seed(for person: SectPerson) -> Int {
        person.id.uuidString.unicodeScalars.reduce(7) { ($0 &* 31 &+ Int($1.value)) & 0x7fffffff }
    }

    private static func archetype(for person: SectPerson, hash: Int) -> Archetype {
        let traits = Set(person.cardTraits.map(\.id))
        if person.roleTier >= 4 { return .demon }
        if traits.contains("fanatic"), hash % 2 == 0 { return .demon }
        if person.cardStage >= 2 || person.roleTier >= 3 { return .bishop }
        if person.cardStage == 1 { return .priest }
        if hash % 4 == 0 { return .skullCultist }
        return .cultist
    }

    private static func draw(_ person: SectPerson, in context: inout GraphicsContext, size: CGSize) {
        let cols: CGFloat = 17
        let rows: CGFloat = 21
        let cell = min(size.width / cols, size.height / rows)
        let ox = (size.width - cell * cols) / 2
        let oy = (size.height - cell * rows) / 2
        let p = ThemeManager.current
        let robe = p.panelHi
        let robeDark = p.panel
        let deep = p.background.opacity(0.95)
        let trim = p.red
        let trimHi = p.redBright
        let gold = p.amber
        let goldHi = p.amberHi
        let bone = p.bone
        let skin = p.bone.opacity(0.88)
        let glowColor = p.glow

        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }

        let hash = seed(for: person)
        let arch = archetype(for: person, hash: hash)
        let traits = Set(person.cardTraits.map(\.id))
        let useGoldTrim = traits.contains("charismatic") || traits.contains("visionary") || person.cardStage >= 2
        let accent = useGoldTrim ? gold : trim
        let accentHi = useGoldTrim ? goldHi : trimHi

        // Мягкое пятно света под фигурой
        px(3.4, 19.4, 10.2, 0.8, glowColor.opacity(0.22))

        // Крылья у демона
        if arch == .demon {
            let wing = p.purple.opacity(0.75)
            px(1.6, 7.2, 2.6, 1.2, wing)
            px(0.8, 8.4, 3.0, 1.4, wing)
            px(0.4, 9.8, 3.4, 2.2, wing)
            px(0.8, 12.0, 2.4, 2.2, wing)
            px(1.8, 14.2, 1.4, 2.0, wing)
            px(12.8, 7.2, 2.6, 1.2, wing)
            px(13.2, 8.4, 3.0, 1.4, wing)
            px(13.2, 9.8, 3.4, 2.2, wing)
            px(13.8, 12.0, 2.4, 2.2, wing)
            px(13.8, 14.2, 1.4, 2.0, wing)
        }

        // Мантия и плечи
        px(4.2, 7.0, 8.6, 1.4, robe)
        px(3.4, 8.2, 10.2, 1.3, robeDark)
        px(4.4, 8.4, 8.2, 9.8, robe)
        px(3.7, 15.6, 9.6, 2.8, robe)
        px(4.8, 18.2, 2.6, 1.4, robeDark)
        px(9.6, 18.2, 2.6, 1.4, robeDark)
        // Складки
        px(6.0, 10.2, 0.45, 6.2, robeDark.opacity(0.75))
        px(10.4, 10.2, 0.45, 6.2, robeDark.opacity(0.75))
        px(8.2, 11.2, 0.35, 5.4, deep.opacity(0.55))
        // Рукава и руки
        px(2.2, 8.8, 2.2, 5.2, robe)
        px(12.6, 8.8, 2.2, 5.2, robe)
        px(2.5, 13.8, 1.2, 1.0, skin)
        px(13.4, 13.8, 1.2, 1.0, skin)
        // Кайма и узоры
        px(4.4, 10.0, 0.4, 6.8, accent.opacity(0.9))
        px(12.2, 10.0, 0.4, 6.8, accent.opacity(0.9))
        px(3.7, 17.8, 9.6, 0.5, accent)
        px(2.5, 13.2, 1.8, 0.4, accent.opacity(0.8))
        px(12.7, 13.2, 1.8, 0.4, accent.opacity(0.8))
        // Пояс
        px(4.6, 13.0, 7.8, 0.6, robeDark)
        px(8.1, 12.8, 0.8, 1.0, accentHi)

        // Голова / головной убор
        switch arch {
        case .bishop:
            // Митра с крестом
            px(7.1, 0.1, 2.8, 0.9, gold)
            px(6.7, 1.0, 3.6, 1.3, gold)
            px(6.3, 2.3, 4.4, 1.3, gold)
            px(7.6, 0.4, 0.5, 2.8, accentHi)
            px(8.2, 1.2, 1.4, 0.4, accentHi)
            px(6.1, 3.5, 4.8, 0.5, accent)
            // Лицо
            px(7.0, 4.0, 3.0, 2.6, skin)
            px(7.4, 5.6, 2.2, 1.0, bone.opacity(0.65))
            px(7.3, 4.7, 0.7, 0.5, deep)
            px(8.9, 4.7, 0.7, 0.5, deep)
            px(7.5, 4.8, 0.25, 0.25, glowColor.opacity(0.85))
            px(9.1, 4.8, 0.25, 0.25, glowColor.opacity(0.85))
        case .priest:
            // Капюшон с золотой лентой
            px(5.8, 1.6, 5.4, 1.1, robeDark)
            px(5.0, 2.7, 6.8, 1.3, robe)
            px(4.8, 3.9, 7.0, 2.8, robe)
            px(5.8, 6.5, 5.0, 1.0, robeDark)
            px(5.4, 2.9, 6.0, 0.45, accentHi)
            px(6.8, 3.6, 3.4, 2.7, deep)
            px(7.2, 4.1, 2.5, 2.0, skin)
            px(7.4, 4.7, 0.5, 0.4, deep)
            px(9.0, 4.7, 0.5, 0.4, deep)
            px(7.8, 5.4, 1.4, 0.35, trim.opacity(0.8))
            // Сто́ла-лента на груди
            px(7.9, 8.4, 1.2, 6.4, bone.opacity(0.72))
            px(8.15, 9.0, 0.8, 0.45, accent)
            px(8.15, 10.2, 0.8, 0.45, accent)
            px(8.15, 11.4, 0.8, 0.45, accent)
        case .demon:
            // Рога и багровая голова
            px(5.2, 1.2, 1.0, 2.2, robeDark)
            px(4.6, 0.8, 1.2, 1.0, robeDark)
            px(10.8, 1.2, 1.0, 2.2, robeDark)
            px(11.2, 0.8, 1.2, 1.0, robeDark)
            px(6.0, 2.8, 5.0, 1.0, rackColor(trim))
            px(5.6, 3.8, 5.8, 3.2, trim.opacity(0.9))
            px(6.4, 4.2, 1.2, 0.6, goldHi.opacity(0.95))
            px(9.4, 4.2, 1.2, 0.6, goldHi.opacity(0.95))
            px(7.6, 5.4, 1.8, 0.5, deep)
            px(7.8, 6.0, 0.4, 0.6, bone.opacity(0.8))
            px(9.0, 6.0, 0.4, 0.6, bone.opacity(0.8))
            if traits.contains("visionary") {
                px(8.2, 3.2, 0.7, 0.5, goldHi)
            }
        case .skullCultist:
            // Капюшон и череп-маска
            px(5.8, 1.6, 5.4, 1.1, robeDark)
            px(5.0, 2.7, 6.8, 1.3, robe)
            px(4.8, 3.9, 7.0, 2.8, robe)
            px(5.8, 6.5, 5.0, 1.0, robeDark)
            px(6.8, 3.6, 3.4, 3.0, bone.opacity(0.92))
            px(7.4, 4.5, 0.6, 0.6, deep)
            px(8.9, 4.5, 0.6, 0.6, deep)
            px(8.0, 5.2, 0.9, 0.4, deep.opacity(0.7))
            px(7.4, 5.8, 0.35, 0.6, deep.opacity(0.8))
            px(8.2, 5.8, 0.35, 0.6, deep.opacity(0.8))
            px(9.0, 5.8, 0.35, 0.6, deep.opacity(0.8))
        case .cultist:
            px(5.8, 1.6, 5.4, 1.1, robeDark)
            px(5.0, 2.7, 6.8, 1.3, robe)
            px(4.8, 3.9, 7.0, 2.8, robe)
            px(5.8, 6.5, 5.0, 1.0, robeDark)
            px(6.8, 3.6, 3.4, 2.7, deep)
            px(7.3, 4.1, 2.4, 1.9, skin)
            px(7.5, 4.6, 0.5, 0.4, deep)
            px(9.0, 4.6, 0.5, 0.4, deep)
            px(7.8, 5.3, 1.4, 0.32, trim.opacity(0.75))
            px(6.0, 3.0, 0.45, 2.4, accent.opacity(0.85))
            px(11.0, 3.0, 0.45, 2.4, accent.opacity(0.85))
        }

        // Нагрудный символ: крест или пентаграмма
        let emblemColor = arch == .bishop || arch == .priest ? accentHi : trimHi
        if arch == .bishop || arch == .priest || hash % 2 == 0 {
            px(8.25, 9.0, 0.5, 2.2, emblemColor)
            px(7.55, 9.7, 1.9, 0.5, emblemColor)
        } else {
            px(8.1, 9.0, 0.8, 0.8, emblemColor)
            px(7.6, 9.7, 0.6, 0.6, emblemColor)
            px(8.8, 9.7, 0.6, 0.6, emblemColor)
            px(8.1, 10.3, 0.8, 0.8, emblemColor)
        }

        // Предмет в правой руке
        drawItem(person.kind, px: px, accent: accent, accentHi: accentHi,
                 gold: gold, goldHi: goldHi, bone: bone, robe: robeDark, deep: deep, glow: glowColor)
    }

    private static func rackColor(_ c: Color) -> Color {
        c.opacity(0.95)
    }

    private static func drawItem(_ kind: PersonBonusKind,
                                 px: (CGFloat, CGFloat, CGFloat, CGFloat, Color) -> Void,
                                 accent: Color, accentHi: Color,
                                 gold: Color, goldHi: Color,
                                 bone: Color, robe: Color, deep: Color, glow: Color) {
        switch kind {
        case .income, .tap:
            // Свеча в руке
            px(13.9, 11.6, 1.0, 2.4, bone.opacity(0.9))
            px(13.9, 13.6, 1.0, 0.4, accent)
            px(14.0, 10.5, 0.45, 0.9, gold)
            px(13.85, 10.2, 0.7, 0.5, goldHi)
            px(14.2, 9.9, 0.3, 0.35, glow.opacity(0.9))
        case .raid:
            // Кинжал
            px(14.0, 10.0, 0.5, 3.4, bone.opacity(0.85))
            px(13.8, 13.4, 0.9, 0.5, gold)
            px(14.05, 13.9, 0.4, 1.0, accent)
            px(15.5, 14.0, 1.2, 0.4, robe.opacity(0.9))
        case .country:
            // Свиток с печатью
            px(13.8, 11.2, 2.4, 2.6, bone.opacity(0.82))
            px(14.5, 12.0, 1.0, 1.0, accentHi)
            px(13.6, 11.2, 2.8, 0.35, gold)
            px(13.6, 13.6, 2.8, 0.35, gold)
        case .events:
            // Малое знамя
            px(14.2, 8.8, 0.4, 5.4, bone.opacity(0.85))
            px(14.6, 9.0, 2.2, 1.8, accent)
            px(14.6, 9.0, 2.2, 0.35, accentHi)
            px(15.1, 9.7, 0.8, 0.5, goldHi)
        case .inquisition:
            // Книга с глазом
            px(13.8, 11.4, 2.4, 2.2, robe)
            px(13.8, 11.4, 2.4, 0.35, gold)
            px(14.6, 12.2, 0.8, 0.6, goldHi)
            px(14.85, 12.35, 0.3, 0.3, deep)
        case .missions:
            // Посох с крестом
            px(14.2, 8.6, 0.4, 5.6, gold.opacity(0.85))
            px(13.6, 8.4, 1.6, 0.35, goldHi)
            px(14.15, 7.8, 0.5, 1.5, goldHi)
            px(14.0, 9.6, 0.8, 0.4, accentHi)
        case .templeDefense:
            // Щит
            px(13.6, 11.0, 2.4, 1.0, accent)
            px(13.4, 12.0, 2.8, 1.4, robe)
            px(13.8, 13.4, 2.0, 0.9, accent)
            px(14.6, 14.2, 0.5, 0.6, accentHi)
            px(14.55, 11.8, 0.5, 1.7, goldHi)
        }
    }
}
