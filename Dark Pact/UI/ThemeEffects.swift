import SwiftUI

// MARK: - Глобальный слой частиц темы

/// Полупрозрачные частицы активной темы поверх фона и под интерфейсом.
/// Отключаются при включённом «Уменьшении движения».
struct ThemeParticleLayer: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var effectiveReduceMotion: Bool { reduceMotion || game.reduceMotionEnabled }

    var body: some View {
        let intensity = min(1, max(0, game.particleIntensity))
        let showEye = game.beyondDistortionActive && game.beyondDistortionKind == .eye
        ZStack {
            if intensity > 0.001 {
                if effectiveReduceMotion {
                    Canvas { context, size in
                        ThemeParticles.draw(theme: ThemeManager.currentTheme,
                                            context: &context, size: size, time: 0)
                        if showEye { drawBeyondEye(&context, size: size, time: 0) }
                    }
                    .opacity(intensity)
                } else {
                    TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                        Canvas(rendersAsynchronously: true) { context, size in
                            let t = timeline.date.timeIntervalSinceReferenceDate
                                .truncatingRemainder(dividingBy: 3600)
                            ThemeParticles.draw(theme: ThemeManager.currentTheme,
                                                context: &context, size: size, time: t)
                            if showEye { drawBeyondEye(&context, size: size, time: t) }
                        }
                        .opacity(intensity)
                    }
                }
            } else if showEye {
                Canvas { context, size in
                    let t = effectiveReduceMotion ? 0 : Date().timeIntervalSinceReferenceDate
                        .truncatingRemainder(dividingBy: 3600)
                    drawBeyondEye(&context, size: size, time: t)
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    /// Лишний глаз, проступающий среди частиц на время вмешательства.
    private func drawBeyondEye(_ context: inout GraphicsContext, size: CGSize, time: Double) {
        let w = max(size.width, 1)
        let h = max(size.height, 1)
        let cx = w * (0.72 + 0.06 * CGFloat(sin(time * 0.9)))
        let cy = h * (0.34 + 0.05 * CGFloat(cos(time * 0.7)))
        let pulse = 0.16 + 0.12 * CGFloat(0.5 + 0.5 * sin(time * 3.1))
        let eyeW: CGFloat = 86
        let eyeH: CGFloat = 44
        let outer = Path(ellipseIn: CGRect(x: cx - eyeW / 2, y: cy - eyeH / 2, width: eyeW, height: eyeH))
        context.fill(outer, with: .color(Color.inkBone.opacity(pulse)))
        let irisR: CGFloat = 16
        let iris = Path(ellipseIn: CGRect(x: cx - irisR, y: cy - irisR, width: irisR * 2, height: irisR * 2))
        context.fill(iris, with: .color(Color.inkAmberHi.opacity(min(0.6, pulse + 0.22))))
        let pupilR: CGFloat = 7
        let pupil = Path(ellipseIn: CGRect(x: cx - pupilR, y: cy - pupilR, width: pupilR * 2, height: pupilR * 2))
        context.fill(pupil, with: .color(Color.black.opacity(0.85)))
    }
}

enum ThemeParticles {
    private static func rand(_ i: Int, _ salt: Int) -> Double {
        let v = sin(Double(i) * 12.9898 + Double(salt) * 78.233) * 43758.5453
        return v - floor(v)
    }

    private static func wrap(_ value: CGFloat, _ total: CGFloat) -> CGFloat {
        guard total > 0 else { return 0 }
        let m = value.truncatingRemainder(dividingBy: total)
        return m < 0 ? m + total : m
    }

    static func draw(theme: GameTheme, context: inout GraphicsContext, size: CGSize, time: Double) {
        guard size.width > 0, size.height > 0 else { return }
        let w = size.width
        let h = size.height
        switch theme {
        case .crimsonPact:
            drawDrops(&context, w: w, h: h, t: time)
        case .ashBone:
            drawSnow(&context, w: w, h: h, t: time, white: Color.inkBone, count: 46)
        case .venomSilk:
            drawPollen(&context, w: w, h: h, t: time,
                       tint: Color.inkRedBright, glow: Color.inkAmber)
        case .frostObelisk:
            drawSnow(&context, w: w, h: h, t: time, white: Color.inkAmberHi, count: 42)
        case .goldenHorde:
            drawDust(&context, w: w, h: h, t: time,
                     tint: Color.inkAmberHi, glow: Color.inkAmber)
        case .bloodMoon:
            drawMotes(&context, w: w, h: h, t: time,
                      tint: Color.inkRedBright, alt: Color.inkBone)
        case .emberForge:
            drawEmbers(&context, w: w, h: h, t: time)
        case .abyssVoid:
            drawAbyss(&context, w: w, h: h, t: time)
        case .plagueGarden:
            drawGarden(&context, w: w, h: h, t: time)
        case .sunkenTemple:
            drawBubbles(&context, w: w, h: h, t: time)
        }
    }

    // MARK: Багровый Пакт — алые капли

    private static func drawDrops(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        let palette = ThemeManager.current
        for i in 0..<34 {
            let speed = 24.0 + rand(i, 1) * 34.0
            let phase = rand(i, 2)
            let span = h + 26
            let y = wrap(CGFloat(t * speed) + CGFloat(phase) * span, span) - 13
            let sway = sin(t * (0.6 + rand(i, 4) * 0.8) + Double(i)) * 5
            let x = CGFloat(rand(i, 3) * Double(w)) + CGFloat(sway)
            let len = CGFloat(3.5 + rand(i, 5) * 3.5)
            let width: CGFloat = rand(i, 6) > 0.75 ? 2.2 : 1.5
            let alpha = 0.20 + rand(i, 7) * 0.22
            let color = i % 4 == 0 ? palette.red : palette.redBright
            let rect = CGRect(x: x - width / 2, y: y - len / 2, width: width, height: len)
            ctx.fill(Path(roundedRect: rect, cornerRadius: width / 2), with: .color(color.opacity(alpha)))
        }
    }

    // MARK: Пепел и Кость / Ледяной Обелиск — плавный белый снег

    private static func drawSnow(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat,
                                 t: Double, white: Color, count: Int) {
        let palette = ThemeManager.current
        for i in 0..<count {
            let speed = 8.0 + rand(i, 11) * 13.0
            let drift = (rand(i, 12) - 0.5) * 12.0
            let phase = rand(i, 13)
            let span = h + 24
            let y = wrap(CGFloat(t * speed) + CGFloat(phase) * span, span) - 12
            let xBase = rand(i, 14) * Double(w + 40) - 20
            let sway = sin(t * (0.35 + rand(i, 15) * 0.45) + Double(i) * 1.7) * (8 + rand(i, 16) * 10)
            let x = wrap(CGFloat(xBase + drift * t + sway), w + 24) - 12
            let radius = CGFloat(1.1 + rand(i, 17) * 1.8)
            let alpha = 0.18 + rand(i, 18) * 0.26
            let color = i % 5 == 0 ? palette.amberHi : white
            ctx.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .color(color.opacity(alpha))
            )
            if i % 9 == 0 {
                var glint = Path()
                glint.move(to: CGPoint(x: x - radius * 1.8, y: y))
                glint.addLine(to: CGPoint(x: x + radius * 1.8, y: y))
                glint.move(to: CGPoint(x: x, y: y - radius * 1.8))
                glint.addLine(to: CGPoint(x: x, y: y + radius * 1.8))
                ctx.stroke(glint, with: .color(color.opacity(alpha * 0.8)), lineWidth: 0.8)
            }
        }
    }

    // MARK: Ядовитый Шёлк — светящаяся пыльца

    private static func drawPollen(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat,
                                   t: Double, tint: Color, glow: Color) {
        for i in 0..<40 {
            let baseX = rand(i, 21) * Double(w)
            let baseY = rand(i, 22) * Double(h)
            let speed = 4.0 + rand(i, 23) * 7.0
            let x = CGFloat(baseX) + CGFloat(sin(t * (0.25 + rand(i, 24) * 0.3) + Double(i)) * 26)
            let y = wrap(CGFloat(baseY) - CGFloat(t * speed), h + 16) - 8
            let pulse = 0.5 + 0.5 * sin(t * (0.8 + rand(i, 25) * 0.9) + Double(i) * 2.1)
            let radius = CGFloat(1.2 + rand(i, 26) * 1.5)
            let color = i % 3 == 0 ? glow : tint
            let alpha = 0.14 + 0.26 * pulse
            let halo = radius + 2.4
            ctx.fill(
                Path(ellipseIn: CGRect(x: x - halo, y: y - halo, width: halo * 2, height: halo * 2)),
                with: .color(color.opacity(alpha * 0.3))
            )
            ctx.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .color(color.opacity(alpha))
            )
        }
    }

    // MARK: Золотая Орда — золотая пыль

    private static func drawDust(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat,
                                 t: Double, tint: Color, glow: Color) {
        for i in 0..<44 {
            let speed = 3.0 + rand(i, 71) * 7.0
            let phase = rand(i, 72)
            let span = h + 20
            let y = wrap(CGFloat(t * speed) + CGFloat(phase) * span, span) - 10
            let xBase = rand(i, 73) * Double(w + 30) - 15
            let x = CGFloat(xBase) + CGFloat(sin(t * (0.3 + rand(i, 74) * 0.4) + Double(i)) * 14)
            let pulse = 0.5 + 0.5 * sin(t * (0.7 + rand(i, 75) * 0.9) + Double(i) * 1.9)
            let size = CGFloat(1.0 + rand(i, 76) * 1.8)
            let color = i % 4 == 0 ? tint : glow
            let alpha = 0.12 + 0.28 * pulse
            if i % 7 == 0 {
                var d = Path()
                d.move(to: CGPoint(x: x, y: y - size * 1.6))
                d.addLine(to: CGPoint(x: x + size * 1.1, y: y))
                d.addLine(to: CGPoint(x: x, y: y + size * 1.6))
                d.addLine(to: CGPoint(x: x - size * 1.1, y: y))
                d.closeSubpath()
                ctx.fill(d, with: .color(color.opacity(alpha)))
            } else {
                ctx.fill(
                    Path(ellipseIn: CGRect(x: x - size, y: y - size, width: size * 2, height: size * 2)),
                    with: .color(color.opacity(alpha))
                )
            }
        }
    }

    // MARK: Кровавая Луна — багровые и серебряные искры

    private static func drawMotes(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat,
                                  t: Double, tint: Color, alt: Color) {
        for i in 0..<34 {
            let speed = 5.0 + rand(i, 81) * 8.0
            let phase = rand(i, 82)
            let rising = i % 2 == 0
            let span = h + 22
            let raw = CGFloat(t * speed) + CGFloat(phase) * span
            let y = rising ? (h + 11 - wrap(raw, span)) : (wrap(raw, span) - 11)
            let xBase = rand(i, 83) * Double(w + 24) - 12
            let x = CGFloat(xBase) + CGFloat(sin(t * (0.4 + rand(i, 84) * 0.5) + Double(i)) * 12)
            let pulse = 0.5 + 0.5 * sin(t * (0.8 + rand(i, 85) * 1.1) + Double(i) * 2.3)
            let size = CGFloat(1.2 + rand(i, 86) * 1.8)
            let color = i % 3 == 0 ? alt : tint
            let alpha = 0.12 + 0.3 * pulse
            ctx.fill(
                Path(ellipseIn: CGRect(x: x - size, y: y - size, width: size * 2, height: size * 2)),
                with: .color(color.opacity(alpha))
            )
            if i % 8 == 0 {
                var star = Path()
                star.move(to: CGPoint(x: x - size * 2, y: y))
                star.addLine(to: CGPoint(x: x + size * 2, y: y))
                star.move(to: CGPoint(x: x, y: y - size * 2))
                star.addLine(to: CGPoint(x: x, y: y + size * 2))
                ctx.stroke(star, with: .color(color.opacity(alpha * 0.8)), lineWidth: 0.8)
            }
        }
    }

    // MARK: Пламенная Кузня — искры и угли

    private static func drawEmbers(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        let palette = ThemeManager.current
        let span = h + 34
        for i in 0..<54 {
            let speed = 24.0 + rand(i, 31) * 44.0
            let phase = rand(i, 32)
            let rise = wrap(CGFloat(t * speed) + CGFloat(phase) * span, span)
            let y = h + 12 - rise
            let xBase = rand(i, 33) * Double(w)
            let drift = sin(t * (0.7 + rand(i, 34) * 0.8) + Double(i)) * 11
            let x = CGFloat(xBase) + CGFloat(drift)
            let flicker = 0.55 + 0.45 * sin(t * (3 + rand(i, 35) * 4) + Double(i) * 2.3)
            let size = CGFloat(1.1 + rand(i, 36) * 2.0)
            let color: Color
            switch i % 3 {
            case 0: color = palette.amberHi
            case 1: color = palette.amber
            default: color = palette.redBright
            }
            let life = 1 - Double(rise / span)
            let alpha = (0.16 + 0.38 * flicker) * (0.3 + 0.7 * life)
            ctx.fill(
                Path(CGRect(x: x - size / 2, y: y - size / 2, width: size, height: size)),
                with: .color(color.opacity(alpha))
            )
            if i % 4 == 0 {
                ctx.fill(
                    Path(CGRect(x: x - size * 0.28, y: y + size * 0.5, width: size * 0.56, height: size * 1.7)),
                    with: .color(color.opacity(alpha * 0.4))
                )
            }
        }
    }

    // MARK: Бездна — тёмные частицы

    private static func drawAbyss(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        let palette = ThemeManager.current
        let span = h + 26
        for i in 0..<38 {
            let speed = 4.0 + rand(i, 41) * 9.0
            let phase = rand(i, 42)
            let y = wrap(CGFloat(t * speed) + CGFloat(phase) * span, span) - 13
            let xBase = rand(i, 43) * Double(w + 30) - 15
            let x = CGFloat(xBase) + CGFloat(sin(t * (0.2 + rand(i, 44) * 0.3) + Double(i)) * 18)
            let radius = CGFloat(2.0 + rand(i, 45) * 4.2)
            let alpha = 0.16 + rand(i, 46) * 0.16
            let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
            ctx.fill(Path(ellipseIn: rect), with: .color(Color.black.opacity(alpha)))
            ctx.stroke(Path(ellipseIn: rect.insetBy(dx: 0.6, dy: 0.6)),
                       with: .color(palette.purple.opacity(alpha * 1.1)), lineWidth: 1)
        }
    }

    // MARK: Чумной Сад — споры и лепестки

    private static func drawGarden(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        let palette = ThemeManager.current
        for i in 0..<30 {
            let baseX = rand(i, 51) * Double(w)
            let baseY = rand(i, 52) * Double(h)
            let speed = 4.0 + rand(i, 53) * 7.0
            let x = CGFloat(baseX) + CGFloat(sin(t * (0.3 + rand(i, 54) * 0.3) + Double(i)) * 20)
            let y = wrap(CGFloat(baseY) - CGFloat(t * speed), h + 14) - 7
            let pulse = 0.5 + 0.5 * sin(t * (0.7 + rand(i, 55) * 0.8) + Double(i) * 1.6)
            let radius = CGFloat(1.1 + rand(i, 56) * 1.4)
            let color = i % 3 == 0 ? palette.amberHi : palette.redBright
            let alpha = 0.12 + 0.25 * pulse
            ctx.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .color(color.opacity(alpha))
            )
        }
        let petalSpan = h + 28
        for i in 0..<16 {
            var c = ctx
            let speed = 11.0 + rand(i, 61) * 14.0
            let phase = rand(i, 62)
            let y = wrap(CGFloat(t * speed) + CGFloat(phase) * petalSpan, petalSpan) - 14
            let xBase = rand(i, 63) * Double(w + 36) - 18
            let sway = sin(t * (0.45 + rand(i, 64) * 0.5) + Double(i)) * 24
            let x = CGFloat(xBase) + CGFloat(sway)
            let angle = t * (0.4 + rand(i, 65) * 0.8) + Double(i)
            let size = CGFloat(3.0 + rand(i, 66) * 2.4)
            c.translateBy(x: x, y: y)
            c.rotate(by: Angle(radians: angle))
            var petal = Path()
            petal.move(to: CGPoint(x: 0, y: -size))
            petal.addQuadCurve(to: CGPoint(x: 0, y: size), control: CGPoint(x: size * 0.85, y: 0))
            petal.addQuadCurve(to: CGPoint(x: 0, y: -size), control: CGPoint(x: -size * 0.85, y: 0))
            let color = i % 2 == 0 ? palette.amberHi : palette.redBright
            c.fill(petal, with: .color(color.opacity(0.18 + rand(i, 67) * 0.16)))
        }
    }

    // MARK: Затонувший Храм — пузырьки

    private static func drawBubbles(_ ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        let palette = ThemeManager.current
        let span = h + 44
        for i in 0..<30 {
            let speed = 9.0 + rand(i, 81) * 18.0
            let phase = rand(i, 82)
            let rise = wrap(CGFloat(t * speed) + CGFloat(phase) * span, span)
            let y = h + 22 - rise
            let xBase = rand(i, 83) * Double(w)
            let x = CGFloat(xBase) + CGFloat(sin(t * (0.8 + rand(i, 84) * 0.8) + Double(i)) * 14)
            let radius = CGFloat(1.6 + rand(i, 85) * 4.2)
            let rel = Double(rise / span)
            let fade = rel > 0.85 ? max(0, 1 - (rel - 0.85) / 0.15) : 1
            let alpha = (0.16 + rand(i, 86) * 0.24) * fade
            let color = i % 3 == 0 ? palette.amberHi : palette.redBright
            let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
            let ring = Path(ellipseIn: rect)
            ctx.fill(ring, with: .color(color.opacity(alpha * 0.16)))
            ctx.stroke(ring, with: .color(color.opacity(alpha)), lineWidth: 1)
            let hr = radius * 0.42
            ctx.fill(
                Path(ellipseIn: CGRect(x: x - radius * 0.45, y: y - radius * 0.5, width: hr, height: hr)),
                with: .color(palette.bone.opacity(alpha * 0.85))
            )
        }
    }
}

// MARK: - Мягкое появление карточек

struct ThemeAppearModifier: ViewModifier {
    var active: Bool = true
    @EnvironmentObject private var game: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    private var effectiveReduceMotion: Bool { reduceMotion || game.reduceMotionEnabled }

    func body(content: Content) -> some View {
        content
            .opacity(active ? (effectiveReduceMotion || appeared ? 1 : 0) : 1)
            .offset(y: active && !effectiveReduceMotion && !appeared ? 8 : 0)
            .onAppear {
                guard active else { return }
                let duration = 0.45 * (1 - min(1, max(0, game.cardAppearSpeed)))
                if effectiveReduceMotion || duration <= 0.01 {
                    appeared = true
                } else if !appeared {
                    withAnimation(.easeOut(duration: duration)) { appeared = true }
                }
            }
    }
}

extension View {
    func themeAppear(active: Bool = true) -> some View {
        modifier(ThemeAppearModifier(active: active))
    }
}

// MARK: - Мягкое свечение кнопок

struct ThemeButtonGlow: View {
    var color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        let shape = ThemePanelShape(style: ThemeManager.currentTheme.cornerStyle)
        if reduceMotion {
            shape
                .stroke(color.opacity(0.28), lineWidth: 1.6)
                .allowsHitTesting(false)
        } else {
            ZStack {
                shape.stroke(color.opacity(pulse ? 0.45 : 0.16), lineWidth: pulse ? 4.5 : 2.6)
                shape.stroke(color.opacity(pulse ? 0.85 : 0.35), lineWidth: pulse ? 1.8 : 1.0)
            }
            .opacity(pulse ? 1 : 0.55)
            .onAppear {
                guard !pulse else { return }
                withAnimation(.easeInOut(duration: 1.9).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
            .allowsHitTesting(false)
        }
    }
}
