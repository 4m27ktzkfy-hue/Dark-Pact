import SwiftUI

// MARK: - Сцена вокруг алтаря: украшения, жители и реакция на тап

/// Координатная сетка сцены алтаря: 27×26 клеток AltarArt по центру,
/// по бокам остаются поля для декораций и жителей.
struct AltarMetrics {
    let cell: CGFloat
    let ox: CGFloat
    let oy: CGFloat

    init(_ size: CGSize) {
        let c = min(size.width / 27, size.height / 26)
        cell = c
        ox = size.width / 2 - 13.5 * c
        oy = size.height / 2 - 13 * c
    }

    func x(_ gx: CGFloat) -> CGFloat { ox + gx * cell }
    func y(_ gy: CGFloat) -> CGFloat { oy + gy * cell }
    func rect(_ gx: CGFloat, _ gy: CGFloat, _ gw: CGFloat, _ gh: CGFloat) -> CGRect {
        CGRect(x: ox + gx * cell, y: oy + gy * cell, width: gw * cell, height: gh * cell)
    }
}

/// Фоновые украшения вокруг алтаря (рисуются за алтарём).
struct AltarDecorationsLayer: View {
    let theme: GameTheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            canvas(time: 0)
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                canvas(time: timeline.date.timeIntervalSinceReferenceDate
                    .truncatingRemainder(dividingBy: 3600))
            }
        }
    }

    private func canvas(time: Double) -> some View {
        Canvas(rendersAsynchronously: true) { context, size in
            let metrics = AltarMetrics(size)
            AltarLifeArt.drawBackdrop(theme: theme, context: &context, metrics: metrics, t: time)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(false)
    }
}

/// Жители, питомцы, местные частицы и вспышка с разлётом частиц на тап.
struct AltarInhabitantsLayer: View {
    let theme: GameTheme
    let tapTime: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            canvas(time: 0, tapAge: nil)
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let now = timeline.date
                let age = tapTime.map { now.timeIntervalSince($0) }
                canvas(time: now.timeIntervalSinceReferenceDate
                    .truncatingRemainder(dividingBy: 3600), tapAge: age)
            }
        }
    }

    private func canvas(time: Double, tapAge: Double?) -> some View {
        Canvas(rendersAsynchronously: true) { context, size in
            let metrics = AltarMetrics(size)
            AltarLifeArt.drawInhabitants(theme: theme, context: &context,
                                         metrics: metrics, t: time, tapAge: tapAge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(false)
    }
}

private enum ThemeBannerMotif {
    case pentagram, bone, leaf, snowflake, crown, diamond, crescent, hammer, eye, spore, wave
}

private struct ResidentMotion {
    let x: CGFloat
    let y: CGFloat
    let facing: CGFloat
    let walking: Bool
    let praying: Bool
}

enum AltarLifeArt {
    // MARK: Примитивы пиксельной отрисовки

    private static func fill(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                             _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat,
                             _ color: Color) {
        ctx.fill(Path(m.rect(x, y, w, h)), with: .color(color))
    }

    private static func rnd(_ i: Int, _ salt: Int) -> CGFloat {
        let v = sin(Double(i) * 12.9898 + Double(salt) * 78.233) * 43758.5453
        return CGFloat(v - floor(v))
    }

    private static func pixelLine(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                  from a: (CGFloat, CGFloat), to b: (CGFloat, CGFloat),
                                  thickness: CGFloat, color: Color) {
        let dx = b.0 - a.0
        let dy = b.1 - a.1
        let steps = max(1, Int(max(abs(dx), abs(dy)) / max(0.25, thickness * 0.7)))
        for i in 0...steps {
            let f = CGFloat(i) / CGFloat(steps)
            fill(&ctx, m, a.0 + dx * f - thickness / 2, a.1 + dy * f - thickness / 2,
                 thickness, thickness, color)
        }
    }

    private static func pixelArc(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                 cx: CGFloat, cy: CGFloat, radius: CGFloat,
                                 from: Double, to: Double, thickness: CGFloat,
                                 color: Color, steps: Int = 26) {
        guard steps > 0 else { return }
        for i in 0...steps {
            let a = from + (to - from) * Double(i) / Double(steps)
            let x = cx + CGFloat(cos(a)) * radius
            let y = cy + CGFloat(sin(a)) * radius
            fill(&ctx, m, x - thickness / 2, y - thickness / 2, thickness, thickness, color)
        }
    }

    // MARK: Общие элементы декора

    private static func drawCandle(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                   x: CGFloat, baseY: CGFloat, height: CGFloat = 2.2,
                                   phase: Double, t: Double, wax: Color,
                                   flame: Color, flameHi: Color, glow: Color) {
        let flicker = sin(t * 9 + phase) * 0.5 + sin(t * 21 + phase * 3) * 0.5
        let halo = height * 0.75 + CGFloat(flicker) * 0.18
        ctx.fill(Path(ellipseIn: m.rect(x + 0.45 - halo, baseY - height - halo,
                                        halo * 2, halo * 2)),
                 with: .color(glow.opacity(0.18)))
        fill(&ctx, m, x, baseY - height, 0.95, height, wax)
        fill(&ctx, m, x + 0.62, baseY - height, 0.33, height, Color.black.opacity(0.18))
        fill(&ctx, m, x - 0.12, baseY - 0.28, 1.2, 0.3, wax.opacity(0.85))
        fill(&ctx, m, x + 0.42, baseY - height - 0.26, 0.12, 0.3, Color.black.opacity(0.7))
        let fh = 0.82 + CGFloat(flicker) * 0.24
        ctx.fill(Path(ellipseIn: m.rect(x + 0.48 - 0.32, baseY - height - 0.3 - fh, 0.64, fh)),
                 with: .color(flame))
        ctx.fill(Path(ellipseIn: m.rect(x + 0.48 - 0.16, baseY - height - 0.18 - fh * 0.58,
                                        0.32, fh * 0.52)),
                 with: .color(flameHi))
    }

    private static func drawBanner(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                   x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat,
                                   phase: Double, t: Double, cloth: Color, trim: Color,
                                   rod: Color, motif: ThemeBannerMotif) {
        let sway = CGFloat(sin(t * 1.05 + phase)) * 0.32
        fill(&ctx, m, x - 0.45, y, width + 0.9, 0.32, rod)
        fill(&ctx, m, x - 0.45, y, 0.32, 0.7, rod)
        fill(&ctx, m, x + width + 0.13, y, 0.32, 0.7, rod)
        var path = Path()
        let left = m.x(x), right = m.x(x + width)
        let top = m.y(y + 0.32)
        let mid = m.y(y + height * 0.84)
        let bottom = m.y(y + height)
        let s = sway * m.cell
        path.move(to: CGPoint(x: left, y: top))
        path.addLine(to: CGPoint(x: right, y: top))
        path.addLine(to: CGPoint(x: right + s * 0.4, y: mid))
        path.addLine(to: CGPoint(x: right + s, y: bottom))
        path.addLine(to: CGPoint(x: m.x(x + width * 0.5) + s, y: bottom - m.cell * 0.9))
        path.addLine(to: CGPoint(x: left + s, y: bottom))
        path.addLine(to: CGPoint(x: left + s * 0.4, y: mid))
        path.closeSubpath()
        ctx.fill(path, with: .color(cloth))
        fill(&ctx, m, x + 0.12, y + 0.55, width - 0.24, 0.3, trim)
        fill(&ctx, m, x + 0.12, y + height - 1.5, width - 0.24, 0.16, trim.opacity(0.8))
        drawMotif(&ctx, m, cx: x + width * 0.5, cy: y + height * 0.44,
                  size: min(width * 0.42, height * 0.18), motif: motif, color: trim)
    }

    private static func drawMotif(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                  cx: CGFloat, cy: CGFloat, size: CGFloat,
                                  motif: ThemeBannerMotif, color: Color) {
        let s = max(0.12, size)
        switch motif {
        case .pentagram:
            pixelArc(&ctx, m, cx: cx, cy: cy, radius: s, from: 0, to: .pi * 2,
                     thickness: 0.14, color: color, steps: 18)
            for i in 0..<5 {
                let a1 = Double(i) * 4 * .pi / 5 - .pi / 2
                let a2 = Double((i + 1) % 5) * 4 * .pi / 5 - .pi / 2
                pixelLine(&ctx, m,
                          from: (cx + CGFloat(cos(a1)) * s, cy + CGFloat(sin(a1)) * s),
                          to: (cx + CGFloat(cos(a2)) * s, cy + CGFloat(sin(a2)) * s),
                          thickness: 0.14, color: color)
            }
        case .bone:
            fill(&ctx, m, cx - s, cy - 0.1, s * 2, 0.2, color)
            for dx in [-s, s] {
                fill(&ctx, m, cx + dx - 0.16, cy - 0.26, 0.3, 0.32, color)
                fill(&ctx, m, cx + dx - 0.16, cy + 0.02, 0.3, 0.32, color)
            }
        case .leaf:
            pixelArc(&ctx, m, cx: cx, cy: cy, radius: s * 0.9, from: -0.9, to: 0.9,
                     thickness: 0.16, color: color, steps: 10)
            pixelArc(&ctx, m, cx: cx, cy: cy, radius: s * 0.9, from: .pi - 0.9, to: .pi + 0.9,
                     thickness: 0.16, color: color, steps: 10)
            fill(&ctx, m, cx - 0.08, cy - s * 0.7, 0.16, s * 1.4, color.opacity(0.8))
        case .snowflake:
            for i in 0..<3 {
                let a = Double(i) * .pi / 3 + .pi / 6
                pixelLine(&ctx, m,
                          from: (cx - CGFloat(cos(a)) * s, cy - CGFloat(sin(a)) * s),
                          to: (cx + CGFloat(cos(a)) * s, cy + CGFloat(sin(a)) * s),
                          thickness: 0.14, color: color)
            }
        case .crown:
            fill(&ctx, m, cx - s, cy + s * 0.45, s * 2, 0.24, color)
            for dx in [-s * 0.8, 0, s * 0.8] {
                fill(&ctx, m, cx + dx - 0.13, cy - s * 0.35, 0.26, s * 0.8, color)
            }
        case .diamond:
            fill(&ctx, m, cx - s * 0.35, cy - s * 0.65, s * 0.7, s * 0.35, color)
            fill(&ctx, m, cx - s * 0.6, cy - s * 0.3, s * 1.2, s * 0.5, color)
            fill(&ctx, m, cx - s * 0.35, cy + s * 0.2, s * 0.7, s * 0.35, color)
        case .crescent:
            pixelArc(&ctx, m, cx: cx, cy: cy, radius: s * 0.85, from: .pi * 0.25, to: .pi * 1.75,
                     thickness: 0.32, color: color, steps: 16)
        case .hammer:
            fill(&ctx, m, cx - 0.1, cy - s * 0.2, 0.2, s * 1.1, color)
            fill(&ctx, m, cx - s * 0.6, cy - s * 0.65, s * 1.2, s * 0.42, color)
        case .eye:
            pixelArc(&ctx, m, cx: cx, cy: cy, radius: s * 0.85, from: .pi * 0.15, to: .pi * 0.85,
                     thickness: 0.15, color: color, steps: 10)
            pixelArc(&ctx, m, cx: cx, cy: cy, radius: s * 0.85, from: .pi * 1.15, to: .pi * 1.85,
                     thickness: 0.15, color: color, steps: 10)
            fill(&ctx, m, cx - 0.16, cy - 0.16, 0.32, 0.32, color)
        case .spore:
            fill(&ctx, m, cx - s * 0.65, cy - s * 0.55, s * 1.3, s * 0.4, color)
            fill(&ctx, m, cx - s * 0.35, cy - s * 0.75, s * 0.7, s * 0.2, color)
            fill(&ctx, m, cx - 0.14, cy - s * 0.15, 0.28, s * 0.8, color.opacity(0.85))
        case .wave:
            for i in 0..<2 {
                let oy = CGFloat(i) * 0.45 - 0.2
                for k in 0...8 {
                    let f = CGFloat(k) / 8
                    fill(&ctx, m, cx - s + f * s * 2, cy + oy + sin(f * .pi * 2) * 0.18,
                         0.18, 0.18, color)
                }
            }
        }
    }

    private static func pedestal(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                 x: CGFloat, baseY: CGFloat, width: CGFloat,
                                 height: CGFloat = 1.0, color: Color, shade: Color) {
        fill(&ctx, m, x, baseY - height, width, height, color)
        fill(&ctx, m, x + 0.18, baseY - height - 0.38, width - 0.36, 0.38, color.opacity(0.88))
        fill(&ctx, m, x, baseY - height, width, 0.16, shade)
        fill(&ctx, m, x + 0.12, baseY - height + 0.2, 0.18, height - 0.36, shade.opacity(0.7))
    }

    private static func drawCrystal(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                    x: CGFloat, baseY: CGFloat, width: CGFloat,
                                    height: CGFloat, color: Color, light: Color,
                                    glow: Color, t: Double, phase: Double) {
        let shimmer = 0.55 + 0.25 * sin(t * 1.4 + phase)
        // halo
        ctx.fill(Path(ellipseIn: m.rect(x + width * 0.5 - width * 0.75,
                                        baseY - height * 0.6 - width * 0.75,
                                        width * 1.5, width * 1.5)),
                 with: .color(glow.opacity(0.10 + 0.08 * shimmer)))
        // faceted spire
        var path = Path()
        path.move(to: CGPoint(x: m.x(x), y: m.y(baseY)))
        path.addLine(to: CGPoint(x: m.x(x + width * 0.12), y: m.y(baseY - height * 0.62)))
        path.addLine(to: CGPoint(x: m.x(x + width * 0.5), y: m.y(baseY - height)))
        path.addLine(to: CGPoint(x: m.x(x + width * 0.86), y: m.y(baseY - height * 0.55)))
        path.addLine(to: CGPoint(x: m.x(x + width), y: m.y(baseY)))
        path.closeSubpath()
        ctx.fill(path, with: .color(color))
        // light facet
        var facet = Path()
        facet.move(to: CGPoint(x: m.x(x + width * 0.5), y: m.y(baseY - height)))
        facet.addLine(to: CGPoint(x: m.x(x + width * 0.5), y: m.y(baseY)))
        facet.addLine(to: CGPoint(x: m.x(x + width * 0.12), y: m.y(baseY - height * 0.62)))
        facet.closeSubpath()
        ctx.fill(facet, with: .color(light.opacity(0.55 + 0.2 * shimmer)))
        // highlight pixel
        fill(&ctx, m, x + width * 0.42, baseY - height * 0.78, width * 0.12, height * 0.18,
             light.opacity(0.75))
    }

    // MARK: Фон вокруг алтаря

    static func drawBackdrop(theme: GameTheme, context ctx: inout GraphicsContext,
                             metrics m: AltarMetrics, t: Double) {
        let p = theme.palette
        switch theme {
        case .crimsonPact: backdropCrimson(&ctx, m, p: p, t: t)
        case .ashBone: backdropAshBone(&ctx, m, p: p, t: t)
        case .venomSilk: backdropVenomSilk(&ctx, m, p: p, t: t)
        case .frostObelisk: backdropFrost(&ctx, m, p: p, t: t)
        case .goldenHorde: backdropGoldenHorde(&ctx, m, p: p, t: t)
        case .bloodMoon: backdropBloodMoon(&ctx, m, p: p, t: t)
        case .emberForge: backdropEmberForge(&ctx, m, p: p, t: t)
        case .abyssVoid: backdropAbyss(&ctx, m, p: p, t: t)
        case .plagueGarden: backdropPlagueGarden(&ctx, m, p: p, t: t)
        case .sunkenTemple: backdropSunkenTemple(&ctx, m, p: p, t: t)
        }
    }

    private static func backdropCrimson(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                        p: ThemePalette, t: Double) {
        drawBanner(&ctx, m, x: -5.5, y: 0.2, width: 2.4, height: 6.4, phase: 0.4, t: t,
                   cloth: p.red, trim: p.amber, rod: p.panelHi, motif: .pentagram)
        drawBanner(&ctx, m, x: 30.1, y: 0.2, width: 2.4, height: 6.4, phase: 2.1, t: t,
                   cloth: p.red, trim: p.amber, rod: p.panelHi, motif: .pentagram)
        // Гримуар на подставке слева
        pedestal(&ctx, m, x: -5.1, baseY: 18.6, width: 3.4, height: 1.2,
                 color: p.panelHi, shade: p.panel)
        fill(&ctx, m, -4.9, 16.8, 3.0, 0.65, p.purple)
        fill(&ctx, m, -4.75, 16.45, 1.35, 0.5, p.bone.opacity(0.92))
        fill(&ctx, m, -3.45, 16.45, 1.35, 0.5, p.bone.opacity(0.78))
        fill(&ctx, m, -3.6, 16.45, 0.16, 0.5, p.panel)
        for i in 0..<3 {
            let glow = 0.45 + 0.35 * sin(t * 2.2 + Double(i))
            fill(&ctx, m, -4.4 + CGFloat(i) * 0.6, 16.25, 0.24, 0.14, p.amberHi.opacity(glow))
        }
        for i in 0..<3 {
            let ph = (t * 0.35 + Double(i) * 0.31).truncatingRemainder(dividingBy: 1)
            fill(&ctx, m, -4.0 + CGFloat(i) * 0.85 + CGFloat(sin(t + Double(i))) * 0.2,
                 16.1 - CGFloat(ph) * 2.2, 0.24, 0.24, p.amberHi.opacity((1 - ph) * 0.7))
        }
        // Статуя в капюшоне справа
        pedestal(&ctx, m, x: 29.8, baseY: 20.6, width: 3.1, height: 1.2,
                 color: p.panelHi, shade: p.panel)
        fill(&ctx, m, 30.75, 15.4, 1.35, 4.0, p.panel)
        fill(&ctx, m, 30.45, 17.6, 1.95, 1.8, p.panel)
        fill(&ctx, m, 30.9, 14.25, 1.05, 1.2, p.panel)
        fill(&ctx, m, 31.1, 14.62, 0.62, 0.5, p.background)
        let eyeGlow = 0.55 + 0.45 * sin(t * 2.6)
        fill(&ctx, m, 31.22, 14.8, 0.14, 0.14, p.amberHi.opacity(eyeGlow))
        fill(&ctx, m, 31.42, 14.8, 0.14, 0.14, p.amberHi.opacity(eyeGlow))
        // Свечи
        drawCandle(&ctx, m, x: -5.6, baseY: 24.7, height: 2.6, phase: 0.3, t: t,
                   wax: p.bone, flame: p.redBright, flameHi: p.amberHi, glow: p.amber)
        drawCandle(&ctx, m, x: -1.05, baseY: 24.7, height: 2.1, phase: 1.4, t: t,
                   wax: p.bone, flame: p.redBright, flameHi: p.amberHi, glow: p.amber)
        drawCandle(&ctx, m, x: 27.55, baseY: 24.7, height: 2.2, phase: 2.2, t: t,
                   wax: p.bone, flame: p.redBright, flameHi: p.amberHi, glow: p.amber)
        drawCandle(&ctx, m, x: 32.4, baseY: 24.7, height: 2.8, phase: 0.9, t: t,
                   wax: p.bone, flame: p.redBright, flameHi: p.amberHi, glow: p.amber)
        // Дым благовоний
        for i in 0..<7 {
            let ph = (t * 0.18 + Double(i) * 0.15).truncatingRemainder(dividingBy: 1)
            let sx: CGFloat = -1.05 + CGFloat(sin(t * 0.7 + Double(i))) * 0.5
            fill(&ctx, m, sx, 22.0 - CGFloat(ph) * 4.6, 0.18, 0.18, p.bone.opacity((1 - ph) * 0.22))
        }
    }

    private static func backdropAshBone(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                        p: ThemePalette, t: Double) {
        drawBanner(&ctx, m, x: -5.4, y: 0.2, width: 2.3, height: 5.6, phase: 0.8, t: t,
                   cloth: p.panelHi, trim: p.bone, rod: p.dim, motif: .bone)
        drawBanner(&ctx, m, x: 30.2, y: 0.2, width: 2.3, height: 5.6, phase: 2.4, t: t,
                   cloth: p.panelHi, trim: p.bone, rod: p.dim, motif: .bone)
        // Наклонная стела с рунами слева
        fill(&ctx, m, -5.3, 22.2, 3.1, 1.0, p.panelHi)
        fill(&ctx, m, -5.1, 10.8, 2.7, 11.4, p.panelHi)
        fill(&ctx, m, -4.55, 9.6, 1.6, 1.2, p.panelHi)
        fill(&ctx, m, -4.2, 10.8, 0.24, 9.4, p.panel.opacity(0.8))
        pixelLine(&ctx, m, from: (-5.1, 15.6), to: (-3.4, 17.4), thickness: 0.16,
                  color: p.panel.opacity(0.9))
        for i in 0..<4 {
            let glow = 0.35 + 0.35 * sin(t * 1.8 + Double(i) * 0.9)
            let ry = 12.4 + CGFloat(i) * 1.6
            fill(&ctx, m, -4.35 + CGFloat(i % 2) * 0.55, ry, 0.22, 0.6, p.amberHi.opacity(glow))
        }
        // Костяная пирамида слева внизу
        drawSkull(&ctx, m, x: -5.8, baseY: 24.6, bone: p.bone, dark: p.background)
        drawSkull(&ctx, m, x: -4.4, baseY: 24.6, bone: p.bone.opacity(0.9), dark: p.background)
        drawSkull(&ctx, m, x: -5.1, baseY: 23.6, bone: p.bone, dark: p.background)
        pixelLine(&ctx, m, from: (-6.2, 24.3), to: (-3.2, 22.7), thickness: 0.26, color: p.dim)
        // Рёберный столб справа
        fill(&ctx, m, 31.1, 12.8, 0.55, 11.8, p.bone.opacity(0.88))
        for i in 0..<6 {
            let ry = 14.0 + CGFloat(i) * 1.65
            let sway = CGFloat(sin(t * 0.8 + Double(i) * 0.5)) * 0.12
            pixelLine(&ctx, m, from: (31.1, ry), to: (29.9 + sway, ry + 0.6),
                      thickness: 0.28, color: p.bone.opacity(0.82))
            pixelLine(&ctx, m, from: (31.65, ry), to: (32.8 - sway, ry + 0.6),
                      thickness: 0.28, color: p.bone.opacity(0.82))
        }
        fill(&ctx, m, 30.7, 24.0, 1.5, 0.7, p.panelHi)
        // Подвешенные костяные колокольчики справа сверху
        for i in 0..<3 {
            let sway = CGFloat(sin(t * 1.2 + Double(i) * 0.8)) * 0.25
            let x = 29.4 + CGFloat(i) * 1.2
            fill(&ctx, m, x, 6.6, 0.12, 2.4 + CGFloat(i) * 0.4, p.dim.opacity(0.7))
            fill(&ctx, m, x - 0.2 + sway, 9.2 + CGFloat(i) * 0.4, 0.5, 0.28, p.bone.opacity(0.85))
        }
        // Чаша с пеплом
        fill(&ctx, m, -1.5, 23.6, 1.4, 0.5, p.panelHi)
        fill(&ctx, m, -1.35, 23.35, 1.1, 0.28, p.dim)
        for i in 0..<6 {
            let ph = (t * 0.22 + Double(i) * 0.17).truncatingRemainder(dividingBy: 1)
            fill(&ctx, m, -1.2 + CGFloat(i) * 0.18 + CGFloat(sin(t + Double(i))) * 0.16,
                 23.2 - CGFloat(ph) * 3.4, 0.18, 0.18, p.bone.opacity((1 - ph) * 0.45))
        }
        drawCandle(&ctx, m, x: 27.7, baseY: 24.6, height: 2.0, phase: 1.1, t: t,
                   wax: p.bone.opacity(0.85), flame: p.amber, flameHi: p.amberHi, glow: p.amber)
        drawCandle(&ctx, m, x: 32.6, baseY: 24.6, height: 2.5, phase: 0.5, t: t,
                   wax: p.bone.opacity(0.85), flame: p.amber, flameHi: p.amberHi, glow: p.amber)
    }

    private static func drawSkull(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                  x: CGFloat, baseY: CGFloat, bone: Color, dark: Color) {
        fill(&ctx, m, x + 0.15, baseY - 0.95, 1.1, 0.95, bone)
        fill(&ctx, m, x + 0.32, baseY - 1.18, 0.76, 0.3, bone)
        fill(&ctx, m, x + 0.35, baseY - 0.72, 0.24, 0.26, dark)
        fill(&ctx, m, x + 0.82, baseY - 0.72, 0.24, 0.26, dark)
        fill(&ctx, m, x + 0.6, baseY - 0.42, 0.15, 0.2, dark)
        fill(&ctx, m, x + 0.4, baseY - 0.18, 0.12, 0.18, bone)
        fill(&ctx, m, x + 0.62, baseY - 0.18, 0.12, 0.18, bone)
        fill(&ctx, m, x + 0.84, baseY - 0.18, 0.12, 0.18, bone)
    }

    private static func drawVine(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                 x: CGFloat, topY: CGFloat, bottomY: CGFloat,
                                 amp: CGFloat, phase: Double, t: Double,
                                 stem: Color, leaf: Color, accent: Color) {
        let steps = 26
        var prev: (CGFloat, CGFloat)?
        for i in 0...steps {
            let f = CGFloat(i) / CGFloat(steps)
            let y = bottomY - (bottomY - topY) * f
            let xx = x + sin(f * .pi * 4 + CGFloat(t * 0.45) + CGFloat(phase)) * amp * (0.45 + f * 0.55)
            if let prev {
                pixelLine(&ctx, m, from: prev, to: (xx, y), thickness: 0.2, color: stem)
            }
            prev = (xx, y)
            if i % 5 == 2 {
                fill(&ctx, m, xx + (i % 2 == 0 ? 0.28 : -0.78), y - 0.25, 0.55, 0.3, leaf)
            }
            if i % 9 == 4 {
                let glow = 0.5 + 0.5 * sin(t * 2 + Double(i) * 0.4)
                fill(&ctx, m, xx - 0.22, y - 0.22, 0.44, 0.44, accent.opacity(0.45 + 0.5 * glow))
            }
        }
    }

    private static func backdropVenomSilk(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                          p: ThemePalette, t: Double) {
        drawBanner(&ctx, m, x: -5.4, y: 0.2, width: 2.3, height: 6.0, phase: 0.6, t: t,
                   cloth: p.red.opacity(0.86), trim: p.amberHi, rod: p.purple, motif: .leaf)
        drawBanner(&ctx, m, x: 30.2, y: 0.2, width: 2.3, height: 6.0, phase: 2.0, t: t,
                   cloth: p.red.opacity(0.86), trim: p.amberHi, rod: p.purple, motif: .leaf)
        // Лозы по обеим сторонам
        drawVine(&ctx, m, x: -4.9, topY: 0.6, bottomY: 24.6, amp: 1.1, phase: 0.2, t: t,
                 stem: p.red, leaf: p.redBright, accent: p.amberHi)
        drawVine(&ctx, m, x: -2.6, topY: 7.0, bottomY: 24.8, amp: 0.8, phase: 1.4, t: t,
                 stem: p.red.opacity(0.85), leaf: p.redBright.opacity(0.9), accent: p.amberHi)
        drawVine(&ctx, m, x: 29.9, topY: 0.8, bottomY: 24.6, amp: 1.0, phase: 2.6, t: t,
                 stem: p.red, leaf: p.redBright, accent: p.amberHi)
        drawVine(&ctx, m, x: 32.3, topY: 6.0, bottomY: 24.8, amp: 0.75, phase: 3.3, t: t,
                 stem: p.red.opacity(0.85), leaf: p.redBright.opacity(0.9), accent: p.amberHi)
        // Светящийся цветок слева внизу
        fill(&ctx, m, -4.5, 20.2, 0.22, 4.2, p.red)
        let bloom = 0.5 + 0.5 * sin(t * 1.6)
        ctx.fill(Path(ellipseIn: m.rect(-5.6, 18.7, 2.4, 2.4)),
                 with: .color(p.amberHi.opacity(0.12 + 0.14 * bloom)))
        fill(&ctx, m, -4.9, 19.2, 1.5, 1.3, p.amber.opacity(0.9))
        fill(&ctx, m, -4.55, 18.8, 0.8, 2.0, p.redBright)
        fill(&ctx, m, -4.35, 19.1, 0.4, 0.5, p.amberHi.opacity(0.6 + 0.4 * bloom))
        // Коконы на шёлковых нитях справа
        for i in 0..<3 {
            let x = 29.2 + CGFloat(i) * 1.4
            let y = 8.8 + CGFloat(i) * 2.4
            let sway = CGFloat(sin(t * 1.1 + Double(i) * 0.9)) * 0.22
            fill(&ctx, m, x, 0.6, 0.1, y + 0.2, p.dim.opacity(0.55))
            let pulse = 0.5 + 0.5 * sin(t * 1.8 + Double(i))
            fill(&ctx, m, x - 0.3 + sway, y, 0.72, 1.15, p.amber.opacity(0.55 + 0.25 * pulse))
            fill(&ctx, m, x - 0.12 + sway, y + 0.2, 0.34, 0.7, p.amberHi.opacity(0.75))
        }
    }

    private static func backdropFrost(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                      p: ThemePalette, t: Double) {
        drawBanner(&ctx, m, x: -5.3, y: 0.2, width: 2.2, height: 5.8, phase: 0.5, t: t,
                   cloth: p.purple.opacity(0.85), trim: p.amberHi, rod: p.redBright, motif: .snowflake)
        drawBanner(&ctx, m, x: 30.3, y: 0.2, width: 2.2, height: 5.8, phase: 2.2, t: t,
                   cloth: p.purple.opacity(0.85), trim: p.amberHi, rod: p.redBright, motif: .snowflake)
        // Сосульки сверху
        for i in 0..<5 {
            let x = -6.2 + CGFloat(i) * 1.25
            let len = 1.2 + rnd(i, 3) * 2.6
            fill(&ctx, m, x, 0, 0.55, len, p.amberHi.opacity(0.5))
            fill(&ctx, m, x + 0.14, 0, 0.27, len * 0.7, p.bone.opacity(0.75))
            let xr = 27.9 + CGFloat(i) * 1.15
            let lr = 1.0 + rnd(i, 9) * 2.4
            fill(&ctx, m, xr, 0, 0.5, lr, p.amberHi.opacity(0.5))
            fill(&ctx, m, xr + 0.12, 0, 0.24, lr * 0.65, p.bone.opacity(0.75))
        }
        // Кристаллические шпили слева и справа
        drawCrystal(&ctx, m, x: -5.8, baseY: 24.7, width: 1.7, height: 7.4,
                    color: p.red.opacity(0.85), light: p.amberHi, glow: p.glow, t: t, phase: 0.2)
        drawCrystal(&ctx, m, x: -4.1, baseY: 24.7, width: 1.3, height: 4.6,
                    color: p.purple, light: p.amberHi, glow: p.glow, t: t, phase: 1.4)
        drawCrystal(&ctx, m, x: -2.9, baseY: 24.4, width: 1.0, height: 2.8,
                    color: p.purple.opacity(0.85), light: p.bone, glow: p.glow, t: t, phase: 2.6)
        drawCrystal(&ctx, m, x: 30.9, baseY: 24.7, width: 1.8, height: 8.0,
                    color: p.red.opacity(0.85), light: p.amberHi, glow: p.glow, t: t, phase: 0.8)
        drawCrystal(&ctx, m, x: 32.4, baseY: 24.4, width: 1.2, height: 4.2,
                    color: p.purple, light: p.bone, glow: p.glow, t: t, phase: 1.9)
        // Ледяной обелиск-страж справа
        fill(&ctx, m, 29.6, 12.4, 2.2, 12.0, p.purple.opacity(0.7))
        fill(&ctx, m, 29.9, 12.4, 0.5, 12.0, p.amberHi.opacity(0.35))
        fill(&ctx, m, 29.35, 12.0, 3.1, 0.9, p.redBright.opacity(0.5))
        fill(&ctx, m, 30.25, 11.0, 1.1, 1.1, p.amberHi.opacity(0.8))
        let runeGlow = 0.4 + 0.4 * sin(t * 1.7)
        for i in 0..<3 {
            fill(&ctx, m, 30.45, 14.5 + CGFloat(i) * 2.6, 0.5, 0.35,
                 p.amberHi.opacity(runeGlow))
        }
        // Снежные сугробы внизу
        for i in 0..<4 {
            let w = 1.4 + rnd(i, 21) * 1.4
            let x = -6.4 + CGFloat(i) * 1.6
            fill(&ctx, m, x, 24.9, w, 0.55, p.bone.opacity(0.75))
            fill(&ctx, m, x + 0.2, 24.7, w * 0.6, 0.3, p.amberHi.opacity(0.85))
            let xr = 28.4 + CGFloat(i) * 1.5
            fill(&ctx, m, xr, 24.9, w, 0.55, p.bone.opacity(0.75))
            fill(&ctx, m, xr + 0.2, 24.7, w * 0.6, 0.3, p.amberHi.opacity(0.85))
        }
    }

    private static func backdropGoldenHorde(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                            p: ThemePalette, t: Double) {
        // Знамёна на древках
        for (x, phase) in [(CGFloat(-5.2), 0.3), (CGFloat(30.0), 1.8)] {
            fill(&ctx, m, x + 0.9, 2.2, 0.3, 22.4, p.panelHi)
            fill(&ctx, m, x + 0.7, 1.7, 0.7, 0.5, p.amber)
            let sway = CGFloat(sin(t * 1.1 + phase)) * 0.25
            fill(&ctx, m, x, 2.6, 2.1, 5.4, p.red)
            fill(&ctx, m, x, 2.6, 2.1, 0.45, p.amber)
            fill(&ctx, m, x + 0.15, 7.7 + sway * 0.3, 1.8, 0.4, p.amberHi.opacity(0.85))
            drawMotif(&ctx, m, cx: x + 1.05, cy: 5.0, size: 0.48, motif: .crown, color: p.amberHi)
        }
        // Сундук с золотом слева внизу
        fill(&ctx, m, -5.8, 22.3, 3.2, 1.8, p.red.opacity(0.85))
        fill(&ctx, m, -5.8, 21.9, 3.2, 0.55, p.panelHi)
        fill(&ctx, m, -5.5, 22.7, 0.3, 1.4, p.amber)
        fill(&ctx, m, -3.2, 22.7, 0.3, 1.4, p.amber)
        fill(&ctx, m, -4.55, 22.5, 0.5, 0.5, p.amberHi)
        for i in 0..<9 {
            let cx = -5.9 + CGFloat(i % 3) * 0.85 + rnd(i, 4) * 0.3
            let cy = 21.4 - CGFloat(i / 3) * 0.32
            fill(&ctx, m, cx, cy, 0.5, 0.22, i % 2 == 0 ? p.amberHi : p.amber)
        }
        // Золотой идол справа
        pedestal(&ctx, m, x: 29.9, baseY: 24.4, width: 3.0, height: 1.2,
                 color: p.panelHi, shade: p.panel)
        fill(&ctx, m, 30.7, 16.4, 1.4, 6.8, p.amber.opacity(0.9))
        fill(&ctx, m, 30.35, 18.8, 2.1, 2.2, p.amberHi.opacity(0.85))
        fill(&ctx, m, 30.85, 15.0, 1.1, 1.4, p.amber)
        drawMotif(&ctx, m, cx: 31.4, cy: 15.5, size: 0.5, motif: .crown, color: p.red)
        let eyeGlow = 0.55 + 0.45 * sin(t * 2.4)
        fill(&ctx, m, 31.02, 15.55, 0.16, 0.16, p.red.opacity(eyeGlow))
        fill(&ctx, m, 31.3, 15.55, 0.16, 0.16, p.red.opacity(eyeGlow))
        // Чаши с огнём
        drawCandle(&ctx, m, x: -1.4, baseY: 24.6, height: 2.0, phase: 0.7, t: t,
                   wax: p.panelHi, flame: p.redBright, flameHi: p.amberHi, glow: p.amber)
        drawCandle(&ctx, m, x: 27.7, baseY: 24.6, height: 2.0, phase: 1.9, t: t,
                   wax: p.panelHi, flame: p.redBright, flameHi: p.amberHi, glow: p.amber)
        // Золотые блики
        for i in 0..<5 {
            let ph = 0.5 + 0.5 * sin(t * 2.1 + Double(i) * 1.3)
            let sx = i < 3 ? -5.0 + CGFloat(i) * 1.2 : 30.0 + CGFloat(i - 3) * 1.3
            let sy = 20.2 + CGFloat(i % 2) * 1.8
            fill(&ctx, m, sx, sy, 0.22 + CGFloat(ph) * 0.16, 0.22 + CGFloat(ph) * 0.16,
                 p.amberHi.opacity(0.35 + 0.45 * ph))
        }
    }

    private static func backdropBloodMoon(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                          p: ThemePalette, t: Double) {
        drawBanner(&ctx, m, x: -5.4, y: 0.2, width: 2.3, height: 5.8, phase: 0.7, t: t,
                   cloth: p.purple.opacity(0.9), trim: p.redBright, rod: p.bone.opacity(0.7),
                   motif: .crescent)
        drawBanner(&ctx, m, x: 30.2, y: 0.2, width: 2.3, height: 5.8, phase: 2.3, t: t,
                   cloth: p.purple.opacity(0.9), trim: p.redBright, rod: p.bone.opacity(0.7),
                   motif: .crescent)
        // Висящие серпы на цепях
        for (x, phase, r) in [(CGFloat(-4.1), 0.4, CGFloat(1.35)), (CGFloat(31.5), 1.9, CGFloat(1.15))] {
            let sway = CGFloat(sin(t * 1.3 + phase)) * 0.18
            fill(&ctx, m, x, 0.8, 0.12, 5.8, p.bone.opacity(0.45))
            let cy: CGFloat = 7.3
            let glow = 0.55 + 0.25 * sin(t * 1.8 + phase)
            pixelArc(&ctx, m, cx: x + sway, cy: cy, radius: r, from: .pi * 0.25, to: .pi * 1.75,
                     thickness: 0.5, color: p.amberHi.opacity(0.85))
            pixelArc(&ctx, m, cx: x + sway, cy: cy, radius: r * 0.72, from: .pi * 0.3, to: .pi * 1.7,
                     thickness: 0.3, color: p.redBright.opacity(glow))
        }
        // Серебряная чаша слева
        pedestal(&ctx, m, x: -5.1, baseY: 21.6, width: 2.5, height: 1.0,
                 color: p.panelHi, shade: p.panel)
        fill(&ctx, m, -4.8, 19.2, 1.9, 1.6, p.bone.opacity(0.75))
        fill(&ctx, m, -4.6, 18.9, 1.5, 0.5, p.panel)
        fill(&ctx, m, -4.35, 19.0, 1.0, 0.28, p.redBright.opacity(0.9))
        // Раскрытая книга с багровыми рунами справа внизу
        pedestal(&ctx, m, x: 29.7, baseY: 24.6, width: 2.9, height: 1.1,
                 color: p.panelHi, shade: p.panel)
        fill(&ctx, m, 29.6, 22.9, 2.9, 0.6, p.panelHi)
        fill(&ctx, m, 29.75, 22.55, 1.25, 0.5, p.bone.opacity(0.85))
        fill(&ctx, m, 31.05, 22.55, 1.25, 0.5, p.bone.opacity(0.7))
        fill(&ctx, m, 30.9, 22.55, 0.16, 0.5, p.panel)
        for i in 0..<3 {
            let glow = 0.45 + 0.35 * sin(t * 2.0 + Double(i))
            fill(&ctx, m, 30.0 + CGFloat(i) * 0.4, 22.66, 0.2, 0.16, p.redBright.opacity(glow))
            fill(&ctx, m, 31.2 + CGFloat(i) * 0.28, 22.66, 0.2, 0.16, p.redBright.opacity(glow * 0.8))
        }
        // Красные свечи
        drawCandle(&ctx, m, x: -5.7, baseY: 24.7, height: 2.4, phase: 0.5, t: t,
                   wax: p.red, flame: p.redBright, flameHi: p.amberHi, glow: p.red)
        drawCandle(&ctx, m, x: -1.2, baseY: 24.7, height: 1.9, phase: 1.7, t: t,
                   wax: p.red, flame: p.redBright, flameHi: p.amberHi, glow: p.red)
        drawCandle(&ctx, m, x: 27.6, baseY: 24.7, height: 2.0, phase: 2.8, t: t,
                   wax: p.red, flame: p.redBright, flameHi: p.amberHi, glow: p.red)
        drawCandle(&ctx, m, x: 32.5, baseY: 24.7, height: 2.5, phase: 0.2, t: t,
                   wax: p.red, flame: p.redBright, flameHi: p.amberHi, glow: p.red)
        // Звёздная пыль
        for i in 0..<6 {
            let ph = 0.5 + 0.5 * sin(t * 1.7 + Double(i) * 1.1)
            let sx = i < 3 ? -5.2 + CGFloat(i) * 0.8 : 30.6 + CGFloat(i - 3) * 0.9
            let sy = 12.5 + CGFloat(i % 3) * 2.3
            fill(&ctx, m, sx, sy, 0.2, 0.2, p.amberHi.opacity(0.25 + 0.45 * ph))
        }
    }

    private static func backdropEmberForge(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                           p: ThemePalette, t: Double) {
        // Железные знамёна с заклёпками
        drawBanner(&ctx, m, x: -5.4, y: 0.2, width: 2.3, height: 5.4, phase: 0.9, t: t,
                   cloth: p.panelHi, trim: p.redBright, rod: p.panel, motif: .hammer)
        drawBanner(&ctx, m, x: 30.2, y: 0.2, width: 2.3, height: 5.4, phase: 2.5, t: t,
                   cloth: p.panelHi, trim: p.redBright, rod: p.panel, motif: .hammer)
        // Горн слева
        fill(&ctx, m, -6.1, 20.8, 3.6, 3.6, p.panelHi)
        fill(&ctx, m, -5.8, 20.2, 3.0, 0.8, p.panel)
        fill(&ctx, m, -5.5, 21.3, 2.4, 1.2, p.background)
        let fireGlow = 0.6 + 0.4 * sin(t * 3.2) * 0.5 + 0.2
        ctx.fill(Path(ellipseIn: m.rect(-5.4, 20.4, 2.2, 2.2)),
                 with: .color(p.redBright.opacity(0.25 + 0.25 * fireGlow)))
        for i in 0..<7 {
            let fx = -5.45 + CGFloat(i) * 0.28
            let flick = 0.5 + 0.5 * sin(t * 6 + Double(i) * 1.3)
            fill(&ctx, m, fx, 21.7 - CGFloat(flick) * 0.6, 0.24, 0.7 + CGFloat(flick) * 0.5,
                 i % 2 == 0 ? p.amber : p.redBright)
        }
        for i in 0..<4 {
            fill(&ctx, m, -5.4 + CGFloat(i) * 0.5, 21.9, 0.34, 0.22, p.amberHi.opacity(0.9))
        }
        // Наковальня справа
        pedestal(&ctx, m, x: 29.9, baseY: 24.6, width: 3.2, height: 1.4,
                 color: p.panelHi, shade: p.panel)
        fill(&ctx, m, 30.2, 22.2, 2.5, 0.7, p.panel)
        fill(&ctx, m, 29.8, 22.0, 3.2, 0.42, p.dim)
        fill(&ctx, m, 31.05, 22.75, 0.8, 0.9, p.panel)
        pixelLine(&ctx, m, from: (32.3, 21.8), to: (32.8, 23.1), thickness: 0.2, color: p.dim)
        fill(&ctx, m, 32.45, 21.2, 0.75, 0.42, p.panelHi)
        // Цепи сверху
        for i in 0..<2 {
            let x = i == 0 ? -2.6 : 32.0
            let sway = CGFloat(sin(t * 1.4 + Double(i))) * 0.12
            for k in 0..<7 {
                fill(&ctx, m, x + sway * CGFloat(k) * 0.12, 0.6 + CGFloat(k) * 0.55,
                     0.28, 0.36, k % 2 == 0 ? p.dim.opacity(0.8) : p.panelHi)
            }
        }
        // Тлеющие угли у краёв
        for i in 0..<5 {
            let glow = 0.4 + 0.5 * sin(t * 2.4 + Double(i) * 1.2)
            let x = i < 3 ? -4.2 + CGFloat(i) * 0.7 : 29.0 + CGFloat(i - 3) * 0.9
            fill(&ctx, m, x, 24.6, 0.28, 0.2, p.redBright.opacity(0.35 + 0.5 * glow))
        }
    }

    private static func backdropAbyss(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                      p: ThemePalette, t: Double) {
        // Щупальца из-за краёв
        let tentacles: [(CGFloat, CGFloat, CGFloat, Double, CGFloat)] = [
            (-6.9, 11.5, 3.6, 0.3, 1),
            (-6.9, 20.5, 4.0, 1.7, 1),
            (33.9, 9.5, 3.8, 0.9, -1),
            (33.9, 19.5, 3.4, 2.6, -1),
        ]
        for (idx, item) in tentacles.enumerated() {
            let (startX, startY, length, phase, dir) = item
            let steps = 18
            var prev: (CGFloat, CGFloat)?
            for i in 0...steps {
                let f = CGFloat(i) / CGFloat(steps)
                let wave = CGFloat(sin(t * 0.9 + phase + Double(f) * 4.2)) * 0.85 * f
                let x = startX + dir * length * f
                let y = startY + wave + CGFloat(sin(Double(f) * .pi)) * 1.2 * dir
                if let prev {
                    let thick = 0.78 - f * 0.5
                    pixelLine(&ctx, m, from: prev, to: (x, y), thickness: thick,
                              color: idx % 2 == 0 ? p.purple : p.redBright.opacity(0.75))
                }
                if i % 4 == 2 {
                    fill(&ctx, m, x - 0.12, y - 0.12, 0.26, 0.26, p.amberHi.opacity(0.35))
                }
                prev = (x, y)
            }
        }
        // Глаза в полях
        let eyes: [(CGFloat, CGFloat, CGFloat, Double)] = [
            (-3.9, 6.2, 1.0, 0.2), (31.1, 13.2, 1.15, 1.4), (-4.6, 16.2, 0.75, 2.3),
            (29.6, 23.0, 0.72, 3.1),
        ]
        for (cx, cy, size, phase) in eyes {
            let blinkCycle = (t * 0.35 + phase).truncatingRemainder(dividingBy: 4.0)
            let blink = blinkCycle > 3.72 ? 0.14 : 1.0
            drawEye(&ctx, m, cx: cx, cy: cy, size: size, open: CGFloat(blink),
                    white: p.bone, iris: p.redBright, pupil: p.background, glow: p.glow, t: t, phase: phase)
        }
        // Тёмные разломы и подвешенные сферы
        for i in 0..<3 {
            let x = i < 2 ? -4.2 + CGFloat(i) * 1.3 : 31.0
            let y = 2.4 + CGFloat(i) * 1.6
            let pulse = 0.5 + 0.5 * sin(t * 1.4 + Double(i))
            ctx.fill(Path(ellipseIn: m.rect(x - 0.6, y - 0.6, 1.2, 1.2)),
                     with: .color(p.background.opacity(0.8)))
            pixelArc(&ctx, m, cx: x, cy: y, radius: 0.62, from: 0, to: .pi * 2,
                     thickness: 0.18, color: p.purple.opacity(0.65 + 0.25 * pulse))
        }
    }

    private static func drawEye(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                cx: CGFloat, cy: CGFloat, size: CGFloat, open: CGFloat,
                                white: Color, iris: Color, pupil: Color, glow: Color,
                                t: Double, phase: Double) {
        let glowPulse = 0.5 + 0.5 * sin(t * 1.6 + phase)
        ctx.fill(Path(ellipseIn: m.rect(cx - size * 1.5, cy - size * 1.5,
                                        size * 3, size * 3)),
                 with: .color(glow.opacity(0.12 + 0.12 * glowPulse)))
        let h = size * 0.72 * open
        let w = size * 1.05
        // Веко-миндаль из пиксельных полос
        for i in 0..<7 {
            let f = abs(CGFloat(i) - 3) / 3
            let half = w * (1 - f * 0.8)
            let yy = cy - h * 0.72 + CGFloat(i) * (h * 1.44 / 6)
            fill(&ctx, m, cx - half, yy, half * 2, max(0.14, h / 4.2),
                 white.opacity(0.88))
        }
        fill(&ctx, m, cx - h * 0.46, cy - h * 0.52, h * 0.92, h * 1.04, iris.opacity(0.92))
        fill(&ctx, m, cx - h * 0.18, cy - h * 0.22, h * 0.36, h * 0.44, pupil)
        if open > 0.5 {
            fill(&ctx, m, cx - h * 0.34, cy - h * 0.38, h * 0.2, h * 0.2, white.opacity(0.9))
        }
    }

    private static func backdropPlagueGarden(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                             p: ThemePalette, t: Double) {
        drawBanner(&ctx, m, x: -5.4, y: 0.2, width: 2.2, height: 5.4, phase: 0.8, t: t,
                   cloth: p.panelHi, trim: p.redBright, rod: p.purple, motif: .leaf)
        drawBanner(&ctx, m, x: 30.3, y: 0.2, width: 2.2, height: 5.4, phase: 2.4, t: t,
                   cloth: p.panelHi, trim: p.redBright, rod: p.purple, motif: .spore)
        // Гигантские грибы слева
        drawMushroom(&ctx, m, x: -5.4, baseY: 24.8, height: 8.2, capWidth: 2.7,
                     phase: 0.2, t: t, stem: p.dim.opacity(0.85), cap: p.redBright, spot: p.amberHi)
        drawMushroom(&ctx, m, x: -3.2, baseY: 24.8, height: 5.0, capWidth: 1.9,
                     phase: 1.1, t: t, stem: p.dim.opacity(0.8), cap: p.amber, spot: p.bone)
        drawMushroom(&ctx, m, x: -6.1, baseY: 24.4, height: 3.4, capWidth: 1.4,
                     phase: 2.0, t: t, stem: p.dim.opacity(0.8), cap: p.red.opacity(0.85), spot: p.amberHi)
        // Лозы и корни справа
        fill(&ctx, m, 30.1, 13.4, 0.36, 11.4, p.purple.opacity(0.8))
        for i in 0..<5 {
            let y = 14.8 + CGFloat(i) * 2.0
            pixelLine(&ctx, m, from: (30.1, y), to: (31.4, y + 0.8), thickness: 0.26,
                      color: p.purple.opacity(0.75))
            pixelLine(&ctx, m, from: (30.45, y), to: (29.4, y + 1.1), thickness: 0.22,
                      color: p.purple.opacity(0.7))
        }
        for i in 0..<3 {
            let x = 30.0 - CGFloat(i) * 0.5
            let wob = CGFloat(sin(t * 0.9 + Double(i))) * 0.2
            fill(&ctx, m, x + wob, 11.4 - CGFloat(i) * 0.6, 0.5, 2.2, p.redBright.opacity(0.5))
        }
        drawMushroom(&ctx, m, x: 31.7, baseY: 24.8, height: 6.2, capWidth: 2.3,
                     phase: 0.6, t: t, stem: p.dim.opacity(0.85), cap: p.red.opacity(0.85), spot: p.amberHi)
        drawMushroom(&ctx, m, x: 28.9, baseY: 24.8, height: 3.6, capWidth: 1.5,
                     phase: 1.7, t: t, stem: p.dim.opacity(0.8), cap: p.redBright.opacity(0.85), spot: p.bone)
        // Свисающие сверху побеги
        for i in 0..<4 {
            let x = 28.6 + CGFloat(i) * 1.25
            let sway = CGFloat(sin(t * 0.8 + Double(i) * 0.7)) * 0.18
            fill(&ctx, m, x + sway, 0.4, 0.16, 2.2 + CGFloat(i % 2) * 1.1, p.redBright.opacity(0.6))
            fill(&ctx, m, x + sway - 0.2, 2.6 + CGFloat(i % 2) * 1.1, 0.5, 0.3, p.redBright.opacity(0.75))
        }
        // Светящиеся споры у земли
        for i in 0..<5 {
            let ph = 0.5 + 0.5 * sin(t * 1.6 + Double(i) * 1.3)
            let x = i < 3 ? -5.6 + CGFloat(i) * 1.2 : 29.2 + CGFloat(i - 3) * 1.4
            fill(&ctx, m, x, 22.4 + CGFloat(i % 2) * 1.2, 0.3, 0.3, p.amberHi.opacity(0.25 + 0.4 * ph))
        }
    }

    private static func drawMushroom(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                     x: CGFloat, baseY: CGFloat, height: CGFloat,
                                     capWidth: CGFloat, phase: Double, t: Double,
                                     stem: Color, cap: Color, spot: Color) {
        let sway = CGFloat(sin(t * 0.7 + phase)) * 0.12
        let stemW = max(0.4, capWidth * 0.28)
        let capH = max(0.8, capWidth * 0.42)
        fill(&ctx, m, x, baseY - height, stemW, height, stem)
        fill(&ctx, m, x + stemW * 0.62, baseY - height, stemW * 0.32, height, Color.black.opacity(0.18))
        let capX = x - (capWidth - stemW) / 2 + sway
        let capY = baseY - height - capH * 0.6
        fill(&ctx, m, capX, capY + capH * 0.4, capWidth, capH * 0.6, cap)
        fill(&ctx, m, capX + capWidth * 0.14, capY + capH * 0.18, capWidth * 0.72, capH * 0.3, cap)
        fill(&ctx, m, capX + capWidth * 0.3, capY, capWidth * 0.4, capH * 0.24, cap.opacity(0.92))
        fill(&ctx, m, capX + capWidth * 0.2, capY + capH * 0.48, capWidth * 0.16, 0.2, spot.opacity(0.85))
        fill(&ctx, m, capX + capWidth * 0.58, capY + capH * 0.36, capWidth * 0.13, 0.18, spot.opacity(0.8))
        fill(&ctx, m, capX + capWidth * 0.4, capY + capH * 0.7, capWidth * 0.1, 0.16, spot.opacity(0.65))
    }

    private static func backdropSunkenTemple(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                             p: ThemePalette, t: Double) {
        drawBanner(&ctx, m, x: -5.3, y: 0.2, width: 2.2, height: 5.6, phase: 0.6, t: t,
                   cloth: p.purple.opacity(0.85), trim: p.amberHi, rod: p.redBright, motif: .wave)
        drawBanner(&ctx, m, x: 30.3, y: 0.2, width: 2.2, height: 5.6, phase: 2.1, t: t,
                   cloth: p.purple.opacity(0.85), trim: p.amberHi, rod: p.redBright, motif: .wave)
        // Кораллы слева и справа
        drawCoral(&ctx, m, x: -5.4, baseY: 24.8, height: 7.8, phase: 0.3, t: t,
                  color: p.redBright, tip: p.amberHi, dir: 1)
        drawCoral(&ctx, m, x: -2.9, baseY: 24.8, height: 4.2, phase: 1.5, t: t,
                  color: p.red.opacity(0.9), tip: p.amberHi, dir: -1)
        drawCoral(&ctx, m, x: 31.2, baseY: 24.8, height: 8.4, phase: 0.9, t: t,
                  color: p.redBright, tip: p.amberHi, dir: -1)
        drawCoral(&ctx, m, x: 33.0, baseY: 24.4, height: 4.6, phase: 2.2, t: t,
                  color: p.red.opacity(0.9), tip: p.amberHi, dir: 1)
        // Водоросли
        for i in 0..<4 {
            let x = i < 2 ? -5.9 + CGFloat(i) * 1.2 : 28.2 + CGFloat(i - 2) * 1.5
            let baseY: CGFloat = 24.8
            var prev: (CGFloat, CGFloat)?
            for k in 0...8 {
                let f = CGFloat(k) / 8
                let y = baseY - f * (5.0 + CGFloat(i) * 0.7)
                let xx = x + CGFloat(sin(t * 1.2 + Double(k) * 0.5 + Double(i))) * 0.35 * f
                if let prev {
                    pixelLine(&ctx, m, from: prev, to: (xx, y), thickness: 0.25,
                              color: p.red.opacity(0.55))
                }
                prev = (xx, y)
            }
        }
        // Раковина с жемчужиной слева
        let pearlPulse = 0.55 + 0.35 * sin(t * 1.7)
        ctx.fill(Path(ellipseIn: m.rect(-4.9, 22.0, 2.0, 2.0)),
                 with: .color(p.amberHi.opacity(0.12 + 0.14 * pearlPulse)))
        fill(&ctx, m, -4.25, 23.0, 0.8, 0.8, p.bone.opacity(0.9))
        fill(&ctx, m, -4.05, 23.15, 0.36, 0.32, p.amberHi.opacity(0.85))
        fill(&ctx, m, -4.75, 23.8, 1.9, 0.95, p.bone.opacity(0.7))
        fill(&ctx, m, -4.45, 24.45, 1.3, 0.45, p.panel)
        // Затонувшая колонна справа
        fill(&ctx, m, 29.7, 14.4, 1.5, 9.8, p.panelHi)
        fill(&ctx, m, 29.7, 14.4, 0.4, 9.8, p.dim.opacity(0.6))
        fill(&ctx, m, 29.3, 13.7, 2.3, 0.8, p.panelHi)
        fill(&ctx, m, 29.5, 23.8, 2.0, 0.9, p.panelHi)
        for i in 0..<3 {
            fill(&ctx, m, 30.05, 16.0 + CGFloat(i) * 2.2, 0.6, 0.35, p.amberHi.opacity(0.4 + 0.15 * sin(t + Double(i))))
        }
        // Рябь и пузырьки у основания
        for i in 0..<2 {
            let ph = (t * 0.3 + Double(i) * 0.5).truncatingRemainder(dividingBy: 1)
            let rx = i == 0 ? -3.2 : 30.4
            pixelArc(&ctx, m, cx: rx, cy: 24.3, radius: 1.0 + CGFloat(ph) * 1.4,
                     from: 0, to: .pi, thickness: 0.16, color: p.amberHi.opacity((1 - ph) * 0.35), steps: 14)
        }
    }

    private static func drawCoral(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                  x: CGFloat, baseY: CGFloat, height: CGFloat,
                                  phase: Double, t: Double, color: Color, tip: Color,
                                  dir: CGFloat) {
        let sway = CGFloat(sin(t * 0.9 + phase)) * 0.16
        // Основной ствол
        var prev: (CGFloat, CGFloat)?
        for k in 0...8 {
            let f = CGFloat(k) / 8
            let xx = x + 0.24 + sway * f
            let yy = baseY - height * f
            if let prev {
                pixelLine(&ctx, m, from: prev, to: (xx, yy), thickness: 0.44 - f * 0.16, color: color)
            }
            prev = (xx, yy)
        }
        // Ответвления
        let branches: [(CGFloat, CGFloat, CGFloat)] = [
            (0.30, 0.24, 0.9), (0.48, 0.28, -0.85), (0.64, 0.32, 0.75),
        ]
        for (i, br) in branches.enumerated() {
            let startF = br.0
            let len = height * (br.1 + CGFloat(i) * 0.02)
            let side = br.2
            let basePt = (x + 0.24 + sway * startF, baseY - height * startF)
            var branchPrev: (CGFloat, CGFloat)?
            for k in 0...5 {
                let f = CGFloat(k) / 5
                let xx = basePt.0 + side * dir * len * 0.62 * f + sway * f * 0.5
                let yy = basePt.1 - len * 0.75 * f
                if let branchPrev {
                    pixelLine(&ctx, m, from: branchPrev, to: (xx, yy),
                              thickness: 0.32 - f * 0.1, color: color)
                }
                branchPrev = (xx, yy)
            }
            if let endPt = branchPrev {
                fill(&ctx, m, endPt.0 - 0.18, endPt.1 - 0.18, 0.36, 0.36, tip.opacity(0.9))
            }
        }
        fill(&ctx, m, x + 0.06, baseY - height - 0.22, 0.36, 0.4, tip.opacity(0.85))
    }

    // MARK: Жители, питомцы и эффекты тапа

    static func drawInhabitants(theme: GameTheme, context ctx: inout GraphicsContext,
                                metrics m: AltarMetrics, t: Double, tapAge: Double?) {
        let p = theme.palette
        let excited = tapAge.map { $0 >= 0 && $0 < 1.15 } ?? false
        // Жители слева, справа и прохожий внизу перед алтарём
        let left = sidePatrol(t: t, seed: 1, minX: -5.1, maxX: 0.1, baseY: 25.0, excited: excited)
        drawResident(&ctx, m, motion: left, t: t, index: 1, theme: theme, excited: excited)
        let right = sidePatrol(t: t, seed: 4, minX: 26.9, maxX: 32.0, baseY: 25.0, excited: excited)
        drawResident(&ctx, m, motion: right, t: t, index: 2, theme: theme, excited: excited)
        let walker = walkerPatrol(t: t, excited: excited)
        drawResident(&ctx, m, motion: walker, t: t, index: 3, theme: theme, excited: excited, smaller: true)
        drawPet(&ctx, m, theme: theme, p: p, t: t, excited: excited)
        drawLocalAmbient(&ctx, m, theme: theme, p: p, t: t)
        drawTapEffects(&ctx, m, p: p, theme: theme, tapAge: tapAge, t: t)
    }

    private static func sidePatrol(t: Double, seed: Int, minX: CGFloat, maxX: CGFloat,
                                   baseY: CGFloat, excited: Bool) -> ResidentMotion {
        let cycle = 15.0 + Double(seed % 4) * 1.7
        let phase = ((t + Double(seed) * 4.3).truncatingRemainder(dividingBy: cycle)) / cycle
        let span = maxX - minX
        var x: CGFloat = minX
        var facing: CGFloat = 1
        var walking = true
        var praying = false
        if phase < 0.34 {
            x = minX + span * CGFloat(phase / 0.34)
            facing = 1
        } else if phase < 0.50 {
            x = maxX
            walking = false
            praying = true
        } else if phase < 0.84 {
            x = maxX - span * CGFloat((phase - 0.50) / 0.34)
            facing = -1
        } else {
            x = minX
            walking = false
            praying = true
        }
        if excited {
            walking = false
            praying = false
            x += x < 13.5 ? 0.45 : -0.45
        }
        return ResidentMotion(x: x, y: baseY, facing: facing, walking: walking, praying: praying)
    }

    private static func walkerPatrol(t: Double, excited: Bool) -> ResidentMotion {
        let cycle = 24.0
        let phase = ((t + 5.0).truncatingRemainder(dividingBy: cycle)) / cycle
        let minX: CGFloat = -4.6
        let maxX: CGFloat = 31.6
        if phase < 0.36 {
            return ResidentMotion(x: minX + (maxX - minX) * CGFloat(phase / 0.36),
                                  y: 25.45, facing: 1, walking: true, praying: false)
        } else if phase < 0.45 {
            return ResidentMotion(x: 13.5, y: 25.45, facing: 1, walking: false, praying: true)
        } else if phase < 0.86 {
            return ResidentMotion(x: maxX - (maxX - minX) * CGFloat((phase - 0.45) / 0.41),
                                  y: 25.45, facing: -1, walking: true, praying: false)
        } else {
            return ResidentMotion(x: 13.2, y: 25.45, facing: -1, walking: false, praying: true)
        }
    }

    private static func residentColors(_ theme: GameTheme) -> (robe: Color, dark: Color, trim: Color, skin: Color) {
        let p = theme.palette
        switch theme {
        case .crimsonPact: return (p.red.opacity(0.88), p.panel, p.amber, p.bone)
        case .ashBone: return (p.dim.opacity(0.8), p.panelHi, p.bone, p.bone)
        case .venomSilk: return (p.red.opacity(0.8), p.purple, p.amberHi, p.bone)
        case .frostObelisk: return (p.redBright.opacity(0.62), p.purple, p.bone, p.amberHi)
        case .goldenHorde: return (p.red.opacity(0.82), p.panelHi, p.amberHi, p.bone)
        case .bloodMoon: return (p.purple, p.panel, p.redBright, p.bone)
        case .emberForge: return (p.panelHi, p.background, p.redBright, p.bone)
        case .abyssVoid: return (p.purple.opacity(0.9), p.panel, p.redBright, p.bone)
        case .plagueGarden: return (p.panelHi, p.panel, p.amberHi, p.bone)
        case .sunkenTemple: return (p.red.opacity(0.85), p.panel, p.amberHi, p.bone)
        }
    }

    private static func drawResident(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                     motion: ResidentMotion, t: Double, index: Int,
                                     theme: GameTheme, excited: Bool, smaller: Bool = false) {
        let p = theme.palette
        let c = residentColors(theme)
        let scale: CGFloat = smaller ? 0.86 : 1.0
        let x = motion.x
        let baseY = motion.y
        let hop: CGFloat = excited ? -abs(sin(t * 15 + Double(index) * 0.7)) * 0.9 : 0
        let bob: CGFloat = motion.walking ? -abs(sin(t * 8 + Double(index))) * 0.14 : 0
        let y = baseY + hop + bob
        // Тень
        ctx.fill(Path(ellipseIn: m.rect(x - 0.85 * scale, baseY - 0.24, 1.7 * scale, 0.36)),
                 with: .color(Color.black.opacity(0.34)))
        // Ноги или колени при молитве
        if motion.praying && !excited {
            fill(&ctx, m, x - 0.62 * scale, y - 0.42, 1.24 * scale, 0.42, c.dark)
        } else {
            let legPhase = motion.walking && !excited ? sin(t * 11 + Double(index) * 1.3) : 0
            let liftL = max(0, CGFloat(legPhase)) * 0.32
            let liftR = max(0, -CGFloat(legPhase)) * 0.32
            fill(&ctx, m, x - 0.52 * scale, y - 0.86 - liftL, 0.4 * scale, 0.86, c.dark)
            fill(&ctx, m, x + 0.12 * scale, y - 0.86 - liftR, 0.4 * scale, 0.86, c.dark)
        }
        // Одеяние
        let bodyH = 1.85 * scale
        let bodyBottom = y - (motion.praying && !excited ? 0.38 : 0.82)
        fill(&ctx, m, x - 0.82 * scale, bodyBottom - bodyH, 1.64 * scale, bodyH, c.robe)
        fill(&ctx, m, x - 0.64 * scale, bodyBottom - bodyH - 0.46 * scale,
             1.28 * scale, 0.5, c.robe)
        fill(&ctx, m, x - 0.82 * scale, bodyBottom - 0.54, 1.64 * scale, 0.2, c.trim)
        fill(&ctx, m, x - 0.86 * scale, bodyBottom - bodyH + 0.24 * scale,
             1.72 * scale, 0.14, c.trim.opacity(0.78))
        // Голова в капюшоне
        let headY = bodyBottom - bodyH - 0.34 * scale
        fill(&ctx, m, x - 0.52 * scale, headY - 0.72 * scale, 1.04 * scale, 0.94 * scale, c.robe)
        fill(&ctx, m, x - 0.32 * scale, headY - 0.4 * scale, 0.64 * scale, 0.5 * scale,
             c.skin.opacity(0.9))
        if !motion.praying || excited {
            fill(&ctx, m, x - 0.32 * scale, headY - 0.44 * scale, 0.64 * scale, 0.18, c.robe)
        }
        // Руки и позы
        if excited {
            let wave = sin(t * 18 + Double(index)) * 0.12
            fill(&ctx, m, x - 1.16 * scale, headY + 0.08 + wave, 0.33 * scale, 1.05 * scale, c.robe)
            fill(&ctx, m, x + 0.83 * scale, headY + 0.08 - wave, 0.33 * scale, 1.05 * scale, c.robe)
            fill(&ctx, m, x - 1.16 * scale, headY + 0.02 + wave, 0.33 * scale, 0.2, c.trim)
            fill(&ctx, m, x + 0.83 * scale, headY + 0.02 - wave, 0.33 * scale, 0.2, c.trim)
        } else if motion.praying {
            fill(&ctx, m, x - 0.34 * scale, bodyBottom - bodyH + 0.42, 0.28 * scale, 0.82 * scale, c.robe)
            fill(&ctx, m, x + 0.06 * scale, bodyBottom - bodyH + 0.42, 0.28 * scale, 0.82 * scale, c.robe)
            let glow = 0.5 + 0.5 * sin(t * 4 + Double(index))
            ctx.fill(Path(ellipseIn: m.rect(x - 0.38 * scale, bodyBottom - bodyH - 0.12,
                                            0.76 * scale, 0.76 * scale)),
                     with: .color(p.amberHi.opacity(0.18 + 0.22 * glow)))
            fill(&ctx, m, x - 0.11 * scale, bodyBottom - bodyH + 0.06,
                 0.22 * scale, 0.22 * scale, p.amberHi.opacity(0.85))
        } else {
            let swing = CGFloat(sin(t * 11 + Double(index) * 1.3)) * 0.26 * (motion.walking ? 1 : 0)
            let armY = bodyBottom - bodyH + 0.52 * scale
            fill(&ctx, m, x - 1.14 * scale, armY + swing, 0.32 * scale, 0.95 * scale, c.dark)
            fill(&ctx, m, x + 0.82 * scale, armY - swing, 0.32 * scale, 0.95 * scale, c.dark)
        }
    }

    private static func drawPet(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                theme: GameTheme, p: ThemePalette, t: Double, excited: Bool) {
        let leftSide = theme == .crimsonPact || theme == .emberForge || theme == .ashBone
        let baseX: CGFloat = leftSide ? -3.3 : 30.2
        let x = baseX + CGFloat(sin(t * 0.42 + (leftSide ? 0.0 : 1.4))) * 1.25
        let baseY: CGFloat = 24.8
        let hop: CGFloat = excited ? -abs(sin(t * 14)) * 0.85 : 0
        let y = baseY + hop
        ctx.fill(Path(ellipseIn: m.rect(x - 0.85, baseY - 0.22, 1.7, 0.32)),
                 with: .color(Color.black.opacity(0.32)))
        switch theme {
        case .crimsonPact:
            let fur = Color.black.opacity(0.92)
            fill(&ctx, m, x - 0.75, y - 1.0, 1.4, 0.68, fur)
            fill(&ctx, m, x + 0.5, y - 1.42, 0.62, 0.56, fur)
            fill(&ctx, m, x + 0.55, y - 1.68, 0.18, 0.3, fur)
            fill(&ctx, m, x + 0.92, y - 1.68, 0.18, 0.3, fur)
            let wag = CGFloat(sin(t * 3.4)) * 0.35
            fill(&ctx, m, x - 1.05, y - 1.05 + wag * 0.4, 0.34, 0.16, fur)
            fill(&ctx, m, x - 1.32, y - 1.32 + wag, 0.34, 0.16, fur)
            let blink = sin(t * 0.9) > 0.94 ? 0.04 : 0.13
            fill(&ctx, m, x + 0.66, y - 1.2, 0.12, blink, p.amberHi)
            fill(&ctx, m, x + 0.94, y - 1.2, 0.12, blink, p.amberHi)
        case .ashBone:
            let feather = p.background.opacity(0.92)
            fill(&ctx, m, x - 0.35, y - 1.05, 1.0, 0.66, feather)
            fill(&ctx, m, x + 0.5, y - 1.4, 0.5, 0.48, feather)
            fill(&ctx, m, x + 0.94, y - 1.24, 0.34, 0.16, p.amber)
            fill(&ctx, m, x + 0.64, y - 1.22, 0.1, 0.1, p.bone)
            let wing = sin(t * 6) * 0.12
            fill(&ctx, m, x - 0.5, y - 1.15 + wing, 0.55, 0.22, p.panelHi)
            fill(&ctx, m, x - 0.82, y - 0.9, 0.3, 0.14, feather)
        case .venomSilk:
            let s = 0.5 + 0.5 * sin(t * 2)
            fill(&ctx, m, x - 0.6, y - 0.42, 1.3, 0.34, p.red.opacity(0.9))
            fill(&ctx, m, x - 0.42, y - 0.72, 1.0, 0.32, p.redBright.opacity(0.9))
            let headX = x + 0.28 + CGFloat(sin(t * 1.8)) * 0.15
            fill(&ctx, m, headX, y - 1.22, 0.44, 0.52, p.redBright)
            fill(&ctx, m, headX + 0.1, y - 1.08, 0.1, 0.1, p.amberHi)
            if s > 0.65 {
                fill(&ctx, m, headX + 0.44, y - 0.98, 0.26, 0.08, p.amberHi)
            }
        case .frostObelisk:
            let fur = p.bone.opacity(0.9)
            fill(&ctx, m, x - 0.7, y - 1.0, 1.25, 0.62, fur)
            fill(&ctx, m, x + 0.45, y - 1.38, 0.56, 0.5, fur)
            fill(&ctx, m, x + 0.5, y - 1.66, 0.16, 0.3, fur)
            fill(&ctx, m, x + 0.82, y - 1.66, 0.16, 0.3, fur)
            let tail = CGFloat(sin(t * 2.6)) * 0.2
            fill(&ctx, m, x - 1.15, y - 1.15 + tail, 0.55, 0.34, p.amberHi.opacity(0.85))
            fill(&ctx, m, x + 0.64, y - 1.2, 0.1, 0.1, p.redBright)
        case .goldenHorde:
            let gold = p.amber.opacity(0.92)
            fill(&ctx, m, x - 0.7, y - 0.95, 1.3, 0.58, gold)
            fill(&ctx, m, x + 0.45, y - 1.32, 0.55, 0.46, p.amberHi)
            fill(&ctx, m, x + 0.48, y - 1.6, 0.16, 0.3, gold)
            fill(&ctx, m, x + 0.82, y - 1.6, 0.16, 0.3, gold)
            let tail = CGFloat(sin(t * 3)) * 0.3
            fill(&ctx, m, x - 1.05, y - 1.05 + tail * 0.4, 0.36, 0.16, gold)
            fill(&ctx, m, x - 0.6, y - 0.72, 0.26, 0.16, p.red)
            fill(&ctx, m, x + 0.66, y - 1.15, 0.12, 0.1, p.red)
        case .bloodMoon:
            let fur = p.panel.opacity(0.95)
            fill(&ctx, m, x - 0.75, y - 0.98, 1.35, 0.62, fur)
            fill(&ctx, m, x + 0.48, y - 1.36, 0.58, 0.48, fur)
            fill(&ctx, m, x + 0.52, y - 1.68, 0.18, 0.34, fur)
            fill(&ctx, m, x + 0.86, y - 1.68, 0.18, 0.34, fur)
            let tail = CGFloat(sin(t * 2.8)) * 0.25
            fill(&ctx, m, x - 1.12, y - 1.1 + tail, 0.44, 0.2, fur)
            let blink = sin(t * 0.8 + 1) > 0.93 ? 0.04 : 0.14
            fill(&ctx, m, x + 0.62, y - 1.18, 0.13, blink, p.redBright)
            fill(&ctx, m, x + 0.94, y - 1.18, 0.13, blink, p.redBright)
        case .emberForge:
            let glow = 0.6 + 0.4 * sin(t * 4)
            fill(&ctx, m, x - 0.55, y - 0.62, 1.2, 0.4, p.redBright.opacity(0.9))
            fill(&ctx, m, x + 0.45, y - 0.85, 0.48, 0.4, p.amber)
            fill(&ctx, m, x + 0.56, y - 0.72, 0.1, 0.1, p.background)
            let tail = CGFloat(sin(t * 7)) * 0.2
            fill(&ctx, m, x - 0.95, y - 0.72 + tail, 0.45, 0.28, p.amberHi.opacity(glow))
            fill(&ctx, m, x - 0.2, y - 0.25, 0.2, 0.25, p.redBright)
            fill(&ctx, m, x + 0.28, y - 0.25, 0.2, 0.25, p.redBright)
        case .abyssVoid:
            let bob = CGFloat(sin(t * 1.2)) * 0.2
            ctx.fill(Path(ellipseIn: m.rect(x - 0.7, y - 1.4 + bob, 1.4, 1.4)),
                     with: .color(p.background.opacity(0.85)))
            pixelArc(&ctx, m, cx: x, cy: y - 0.7 + bob, radius: 0.72, from: 0, to: .pi * 2,
                     thickness: 0.18, color: p.purple.opacity(0.85), steps: 18)
            let blinkCycle = (t * 0.5).truncatingRemainder(dividingBy: 3.0)
            let open: CGFloat = blinkCycle > 2.78 ? 0.16 : 1.0
            fill(&ctx, m, x - 0.38, y - 0.82 + bob, 0.76, 0.28 * open, p.bone.opacity(0.9))
            fill(&ctx, m, x - 0.14, y - 0.82 + bob, 0.28, 0.28 * open, p.redBright)
            for i in 0..<3 {
                let tx = x - 0.5 + CGFloat(i) * 0.42
                let wig = CGFloat(sin(t * 2.2 + Double(i))) * 0.16
                fill(&ctx, m, tx + wig, y - 0.15, 0.22, 0.38, p.purple.opacity(0.85))
            }
        case .plagueGarden:
            let shell = p.panelHi
            fill(&ctx, m, x - 0.6, y - 0.85, 1.15, 0.7, shell)
            fill(&ctx, m, x - 0.42, y - 1.02, 0.8, 0.24, p.redBright.opacity(0.8))
            fill(&ctx, m, x + 0.48, y - 0.7, 0.36, 0.36, p.redBright.opacity(0.85))
            fill(&ctx, m, x + 0.66, y - 0.82, 0.1, 0.1, p.background)
            let leg = sin(t * 6) * 0.08
            for i in 0..<3 {
                fill(&ctx, m, x - 0.5 + CGFloat(i) * 0.4, y - 0.2 + CGFloat(i % 2 == 0 ? leg : -leg),
                     0.16, 0.22, p.dim)
            }
            fill(&ctx, m, x - 0.36, y - 0.62, 0.2, 0.2, p.amberHi.opacity(0.7))
        case .sunkenTemple:
            let bob = CGFloat(sin(t * 1.6)) * 0.18
            ctx.fill(Path(ellipseIn: m.rect(x - 0.6, y - 1.25 + bob, 1.2, 1.05)),
                     with: .color(p.redBright.opacity(0.85)))
            fill(&ctx, m, x - 0.3, y - 0.95 + bob, 0.18, 0.2, p.panel)
            fill(&ctx, m, x + 0.12, y - 0.95 + bob, 0.18, 0.2, p.panel)
            for i in 0..<4 {
                let tx = x - 0.62 + CGFloat(i) * 0.36
                let wig = CGFloat(sin(t * 2.4 + Double(i) * 0.8)) * 0.18
                fill(&ctx, m, tx + wig, y - 0.32 + bob, 0.2, 0.5, p.redBright.opacity(0.78))
            }
        }
    }

    private static func drawLocalAmbient(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                         theme: GameTheme, p: ThemePalette, t: Double) {
        switch theme {
        case .ashBone, .frostObelisk:
            // Снег / пепел
            for i in 0..<16 {
                let speed = 1.4 + rnd(i, 1) * 1.6
                let x0 = -6.4 + rnd(i, 2) * 39.4
                let y = (CGFloat(t) * speed + rnd(i, 3) * 26).truncatingRemainder(dividingBy: 26)
                let x = x0 + CGFloat(sin(t * 0.6 + Double(i))) * 0.7
                let size = 0.2 + rnd(i, 4) * 0.22
                let col = theme == .frostObelisk ? (i % 3 == 0 ? p.amberHi : p.bone) : p.bone
                fill(&ctx, m, x, y, size, size, col.opacity(0.32 + rnd(i, 5) * 0.3))
            }
        case .emberForge, .crimsonPact:
            // Искры и угли
            for i in 0..<14 {
                let speed = 2.0 + rnd(i, 6) * 2.4
                let span: CGFloat = 26
                let rise = (CGFloat(t) * speed + rnd(i, 7) * span).truncatingRemainder(dividingBy: span)
                let y = 25.4 - rise
                let left = i % 2 == 0
                let x = (left ? -5.2 + rnd(i, 8) * 4.2 : 28.2 + rnd(i, 8) * 4.4)
                    + CGFloat(sin(t * 1.4 + Double(i))) * 0.5
                let flick = 0.5 + 0.5 * sin(t * (4 + rnd(i, 9) * 3) + Double(i))
                let size = 0.18 + rnd(i, 10) * 0.22
                let col = i % 3 == 0 ? p.amberHi : (theme == .crimsonPact ? p.redBright : p.amber)
                fill(&ctx, m, x, y, size, size, col.opacity((0.25 + 0.45 * flick) * (1 - rise / span * 0.5)))
            }
        case .sunkenTemple:
            // Пузырьки
            for i in 0..<12 {
                let speed = 1.2 + rnd(i, 11) * 1.8
                let span: CGFloat = 26
                let rise = (CGFloat(t) * speed + rnd(i, 12) * span).truncatingRemainder(dividingBy: span)
                let y = 25.2 - rise
                let left = i % 2 == 0
                let x = (left ? -5.8 + rnd(i, 13) * 5.0 : 28.0 + rnd(i, 13) * 5.2)
                    + CGFloat(sin(t * 1.5 + Double(i))) * 0.4
                let radius = 0.22 + rnd(i, 14) * 0.34
                let alpha = 0.35 * (1 - Double(rise / span)) + 0.12
                pixelArc(&ctx, m, cx: x, cy: y, radius: radius, from: 0, to: .pi * 2,
                         thickness: 0.14, color: p.amberHi.opacity(alpha), steps: 10)
                fill(&ctx, m, x - 0.1, y - 0.1, 0.12, 0.12, p.bone.opacity(alpha * 0.8))
            }
        case .plagueGarden:
            // Споры и лепестки
            for i in 0..<14 {
                let drift = 0.5 + rnd(i, 15) * 0.7
                let xBase = -6.4 + rnd(i, 16) * 39.4
                let x = xBase + CGFloat(sin(t * 0.6 + Double(i))) * 1.2
                let y = (CGFloat(t) * drift + rnd(i, 17) * 26).truncatingRemainder(dividingBy: 26)
                let pulse = 0.5 + 0.5 * sin(t * 1.8 + Double(i) * 1.4)
                if i % 3 == 0 {
                    fill(&ctx, m, x, y, 0.42, 0.2, p.redBright.opacity(0.3 + 0.2 * pulse))
                    fill(&ctx, m, x + 0.1, y + 0.18, 0.24, 0.16, p.amberHi.opacity(0.28))
                } else {
                    let sz = 0.2 + rnd(i, 18) * 0.16
                    fill(&ctx, m, x, y, sz, sz, p.amberHi.opacity(0.2 + 0.35 * pulse))
                }
            }
        case .venomSilk:
            // Светящаяся пыльца
            for i in 0..<12 {
                let xBase = -6.2 + rnd(i, 19) * 39.0
                let x = xBase + CGFloat(sin(t * 0.5 + Double(i) * 0.8)) * 1.0
                let y = 1.0 + rnd(i, 20) * 23.5 + CGFloat(sin(t * 0.7 + Double(i))) * 0.8
                let pulse = 0.5 + 0.5 * sin(t * 1.6 + Double(i) * 1.2)
                let sz = 0.18 + rnd(i, 21) * 0.2
                fill(&ctx, m, x, y, sz, sz, (i % 2 == 0 ? p.amberHi : p.redBright).opacity(0.2 + 0.4 * pulse))
            }
        case .goldenHorde, .bloodMoon:
            // Золотая пыль и багрово-серебряные искры
            for i in 0..<12 {
                let xBase = -6.0 + rnd(i, 22) * 38.8
                let x = xBase + CGFloat(sin(t * 0.35 + Double(i))) * 0.8
                let y = 1.2 + rnd(i, 23) * 23.2 + CGFloat(cos(t * 0.4 + Double(i))) * 0.6
                let pulse = 0.5 + 0.5 * sin(t * 1.5 + Double(i) * 1.7)
                let sz = 0.16 + rnd(i, 24) * 0.2
                let col: Color
                if theme == .goldenHorde {
                    col = i % 3 == 0 ? p.amberHi : p.amber
                } else {
                    col = i % 3 == 0 ? p.bone : p.redBright
                }
                fill(&ctx, m, x, y, sz, sz, col.opacity(0.2 + 0.4 * pulse))
            }
        case .abyssVoid:
            // Тёмные частицы с фиолетовым ободком
            for i in 0..<10 {
                let xBase = -6.0 + rnd(i, 25) * 39.0
                let x = xBase + CGFloat(sin(t * 0.3 + Double(i))) * 0.9
                let y = 1.4 + rnd(i, 26) * 23.0 + CGFloat(sin(t * 0.45 + Double(i) * 1.3)) * 0.7
                let sz = 0.35 + rnd(i, 27) * 0.35
                fill(&ctx, m, x, y, sz, sz, p.background.opacity(0.65))
                fill(&ctx, m, x, y, sz, 0.1, p.purple.opacity(0.35))
                fill(&ctx, m, x, y + sz - 0.1, sz, 0.1, p.purple.opacity(0.35))
            }
        }
    }

    private static func drawTapEffects(_ ctx: inout GraphicsContext, _ m: AltarMetrics,
                                       p: ThemePalette, theme: GameTheme,
                                       tapAge: Double?, t: Double) {
        guard let tapAge, tapAge >= 0, tapAge < 0.9 else { return }
        let center = CGPoint(x: m.x(13.5), y: m.y(12.5))
        // Вспышка алтаря
        let flashFade = max(0, 1 - tapAge / 0.48)
        if flashFade > 0 {
            let radius = m.cell * (4 + CGFloat(tapAge) * 12)
            let shading = GraphicsContext.Shading.radialGradient(
                Gradient(colors: [p.amberHi.opacity(0.48 * flashFade),
                                  p.amber.opacity(0.2 * flashFade),
                                  .clear]),
                center: center, startRadius: 0, endRadius: radius
            )
            ctx.fill(Path(CGRect(x: center.x - radius, y: center.y - radius,
                                 width: radius * 2, height: radius * 2)),
                     with: shading)
        }
        // Расходящееся кольцо
        if tapAge < 0.45 {
            let f = CGFloat(tapAge / 0.45)
            let rx = m.cell * (3 + f * 14)
            let ry = m.cell * (2.4 + f * 11.2)
            let rect = CGRect(x: center.x - rx, y: center.y - ry, width: rx * 2, height: ry * 2)
            ctx.stroke(Path(ellipseIn: rect),
                       with: .color(p.amberHi.opacity(0.42 * (1 - f))),
                       lineWidth: max(1, m.cell * 0.22))
        }
        // Разлетающиеся частицы
        let progress = CGFloat(min(1, tapAge / 0.85))
        let eased = 1 - pow(1 - progress, 2)
        let count = 20
        for i in 0..<count {
            let seed = Double(i)
            let angle = seed / Double(count) * .pi * 2 + 0.35
            let speed = 4.6 + (sin(seed * 12.9898) * 0.5 + 0.5) * 5.2
            let dist = (m.cell * 1.4) + eased * m.cell * CGFloat(speed)
            let drop = progress * progress * m.cell * 2.2
            let px = center.x + CGFloat(cos(angle)) * dist
            let py = center.y + CGFloat(sin(angle)) * dist + drop
            let size = m.cell * CGFloat(0.4 + (1 - progress) * 0.45)
            let col: Color
            switch i % 4 {
            case 0: col = p.amberHi
            case 1: col = p.redBright
            case 2: col = p.bone
            default: col = p.glow
            }
            ctx.fill(Path(CGRect(x: px - size / 2, y: py - size / 2, width: size, height: size)),
                     with: .color(col.opacity(max(0, 1 - progress) * 0.9)))
        }
        // Короткая вспышка-блик в центре
        if tapAge < 0.22 {
            let f = CGFloat(1 - tapAge / 0.22)
            let size = m.cell * (1.2 + f * 1.5)
            fill(&ctx, m, 13.5 - size / m.cell * 0.5, 12.5 - size / m.cell * 0.5,
                 size / m.cell, size / m.cell, p.bone.opacity(0.5 * f))
        }
    }
}
