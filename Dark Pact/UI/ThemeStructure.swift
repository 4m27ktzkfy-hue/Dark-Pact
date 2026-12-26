import SwiftUI

// MARK: - Геометрическая структура тем

/// Форма панелей, кнопок и вкладок: у каждой темы своя геометрия.
enum ThemeCornerStyle {
    case gothic
    case bone
    case silk
    case crystal
    case banner
    case arch
    case plate
    case portal
    case organic
    case wave
}

/// Узор фонового полотна темы.
enum ThemePatternStyle {
    case ritual
    case ash
    case silk
    case frost
    case horde
    case moon
    case forge
    case abyss
    case garden
    case tide
}

/// Стиль разделителей между заголовками и секциями.
enum ThemeDividerStyle {
    case emberLine
    case ashDots
    case vine
    case icicle
    case zigzag
    case moonArc
    case gearBar
    case tentacle
    case twig
    case wave
}

extension GameTheme {
    var cornerStyle: ThemeCornerStyle {
        switch self {
        case .crimsonPact: return .gothic
        case .ashBone: return .bone
        case .venomSilk: return .silk
        case .frostObelisk: return .crystal
        case .goldenHorde: return .banner
        case .bloodMoon: return .arch
        case .emberForge: return .plate
        case .abyssVoid: return .portal
        case .plagueGarden: return .organic
        case .sunkenTemple: return .wave
        }
    }

    var patternStyle: ThemePatternStyle {
        switch self {
        case .crimsonPact: return .ritual
        case .ashBone: return .ash
        case .venomSilk: return .silk
        case .frostObelisk: return .frost
        case .goldenHorde: return .horde
        case .bloodMoon: return .moon
        case .emberForge: return .forge
        case .abyssVoid: return .abyss
        case .plagueGarden: return .garden
        case .sunkenTemple: return .tide
        }
    }

    var dividerStyle: ThemeDividerStyle {
        switch self {
        case .crimsonPact: return .emberLine
        case .ashBone: return .ashDots
        case .venomSilk: return .vine
        case .frostObelisk: return .icicle
        case .goldenHorde: return .zigzag
        case .bloodMoon: return .moonArc
        case .emberForge: return .gearBar
        case .abyssVoid: return .tentacle
        case .plagueGarden: return .twig
        case .sunkenTemple: return .wave
        }
    }

    /// Межбуквенный интервал заголовков темы.
    var headerTracking: CGFloat {
        switch self {
        case .crimsonPact: return 2.2
        case .ashBone: return 1.6
        case .venomSilk: return 2.9
        case .frostObelisk: return 2.0
        case .goldenHorde: return 2.5
        case .bloodMoon: return 2.7
        case .emberForge: return 1.3
        case .abyssVoid: return 2.6
        case .plagueGarden: return 1.8
        case .sunkenTemple: return 2.3
        }
    }

    /// Описание графической структуры темы для экрана выбора тем.
    var structureSummary: String {
        switch self {
        case .crimsonPact: return "Скошенные готические рамки, свечные метки по углам и ровные разделители."
        case .ashBone: return "Ступенчатые костяные рамки, пепельные штрихи и пунктирные линии."
        case .venomSilk: return "Листовидные панели, лозы по углам и волнистые шёлковые разделители."
        case .frostObelisk: return "Гранёные кристаллические панели, ледяная сетка и зубчатые разделители."
        case .goldenHorde: return "Резные знамёна с выемками, орнаментальные ленты и зигзаг-разделители."
        case .bloodMoon: return "Арочные панели, серпы в углах и дуги-разделители."
        case .emberForge: return "Клёпаные плиты, кирпичный узор и заклёпки по краям."
        case .abyssVoid: return "Вогнутые порталы, щупальца с глазами и живые разделители."
        case .plagueGarden: return "Округлые живые панели, побеги по углам и ветвистые линии."
        case .sunkenTemple: return "Панели с волнистым низом, кораллы, пузыри и волновые разделители."
        }
    }
}

// MARK: - Форма панели

struct ThemePanelShape: Shape {
    var style: ThemeCornerStyle = ThemeManager.currentTheme.cornerStyle
    var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        ThemeGeometry.panelPath(in: rect.insetBy(dx: inset, dy: inset), style: style)
    }
}

enum ThemeGeometry {
    static func panelPath(in r: CGRect, style: ThemeCornerStyle) -> Path {
        guard r.width > 2, r.height > 2 else { return Path() }
        let w = r.width
        let h = r.height
        let s = min(w, h)
        let ix = r.minX, iy = r.minY, ax = r.maxX, ay = r.maxY
        var p = Path()
        switch style {
        case .gothic:
            let c = min(8, s * 0.22)
            p.move(to: CGPoint(x: ix + c, y: iy))
            p.addLine(to: CGPoint(x: ax - c, y: iy))
            p.addLine(to: CGPoint(x: ax, y: iy + c))
            p.addLine(to: CGPoint(x: ax, y: ay - c))
            p.addLine(to: CGPoint(x: ax - c, y: ay))
            p.addLine(to: CGPoint(x: ix + c, y: ay))
            p.addLine(to: CGPoint(x: ix, y: ay - c))
            p.addLine(to: CGPoint(x: ix, y: iy + c))
            p.closeSubpath()
        case .bone:
            let n = min(12, w * 0.14, h * 0.3)
            let c = min(4.5, n * 0.45)
            p.move(to: CGPoint(x: ix + n, y: iy))
            p.addLine(to: CGPoint(x: ax - n, y: iy))
            p.addLine(to: CGPoint(x: ax - n, y: iy + c))
            p.addLine(to: CGPoint(x: ax - c, y: iy + c))
            p.addLine(to: CGPoint(x: ax - c, y: iy + n))
            p.addLine(to: CGPoint(x: ax, y: iy + n))
            p.addLine(to: CGPoint(x: ax, y: ay - n))
            p.addLine(to: CGPoint(x: ax - c, y: ay - n))
            p.addLine(to: CGPoint(x: ax - c, y: ay - c))
            p.addLine(to: CGPoint(x: ax - n, y: ay - c))
            p.addLine(to: CGPoint(x: ax - n, y: ay))
            p.addLine(to: CGPoint(x: ix + n, y: ay))
            p.addLine(to: CGPoint(x: ix + n, y: ay - c))
            p.addLine(to: CGPoint(x: ix + c, y: ay - c))
            p.addLine(to: CGPoint(x: ix + c, y: ay - n))
            p.addLine(to: CGPoint(x: ix, y: ay - n))
            p.addLine(to: CGPoint(x: ix, y: iy + n))
            p.addLine(to: CGPoint(x: ix + c, y: iy + n))
            p.addLine(to: CGPoint(x: ix + c, y: iy + c))
            p.addLine(to: CGPoint(x: ix + n, y: iy + c))
            p.closeSubpath()
        case .silk:
            let big = min(20, s * 0.42)
            let small = min(4, s * 0.14)
            p = roundedPath(in: r, tl: big, tr: small, br: big, bl: small)
        case .crystal:
            let a = min(15, s * 0.38)
            let b = min(4.5, s * 0.14)
            p.move(to: CGPoint(x: ix + a, y: iy))
            p.addLine(to: CGPoint(x: ax - b, y: iy))
            p.addLine(to: CGPoint(x: ax, y: iy + b))
            p.addLine(to: CGPoint(x: ax, y: ay - a))
            p.addLine(to: CGPoint(x: ax - a, y: ay))
            p.addLine(to: CGPoint(x: ix + b, y: ay))
            p.addLine(to: CGPoint(x: ix, y: ay - b))
            p.addLine(to: CGPoint(x: ix, y: iy + a))
            p.closeSubpath()
        case .banner:
            let c = min(7, s * 0.2)
            let n = min(7, min(w * 0.08, s * 0.2))
            let midY = r.midY
            p.move(to: CGPoint(x: ix + c, y: iy))
            p.addLine(to: CGPoint(x: ax - c, y: iy))
            p.addLine(to: CGPoint(x: ax, y: iy + c))
            p.addLine(to: CGPoint(x: ax, y: midY - n))
            p.addLine(to: CGPoint(x: ax - n, y: midY))
            p.addLine(to: CGPoint(x: ax, y: midY + n))
            p.addLine(to: CGPoint(x: ax, y: ay - c))
            p.addLine(to: CGPoint(x: ax - c, y: ay))
            p.addLine(to: CGPoint(x: ix + c, y: ay))
            p.addLine(to: CGPoint(x: ix, y: ay - c))
            p.addLine(to: CGPoint(x: ix, y: midY + n))
            p.addLine(to: CGPoint(x: ix + n, y: midY))
            p.addLine(to: CGPoint(x: ix, y: midY - n))
            p.addLine(to: CGPoint(x: ix, y: iy + c))
            p.closeSubpath()
        case .arch:
            let top = min(22, s * 0.46)
            let bottom = min(3, s * 0.08)
            p = roundedPath(in: r, tl: top, tr: top, br: bottom, bl: bottom)
        case .plate:
            let top = min(9, s * 0.28)
            let bottom = min(3, s * 0.1)
            p.move(to: CGPoint(x: ix + top, y: iy))
            p.addLine(to: CGPoint(x: ax - top, y: iy))
            p.addLine(to: CGPoint(x: ax, y: iy + top))
            p.addLine(to: CGPoint(x: ax, y: ay - bottom))
            p.addLine(to: CGPoint(x: ax - bottom, y: ay))
            p.addLine(to: CGPoint(x: ix + bottom, y: ay))
            p.addLine(to: CGPoint(x: ix, y: ay - bottom))
            p.addLine(to: CGPoint(x: ix, y: iy + top))
            p.closeSubpath()
        case .portal:
            let c = min(14, s * 0.34)
            let inner = c * 0.35
            p.move(to: CGPoint(x: ix + c, y: iy))
            p.addLine(to: CGPoint(x: ax - c, y: iy))
            p.addQuadCurve(to: CGPoint(x: ax, y: iy + c),
                           control: CGPoint(x: ax - inner, y: iy + inner))
            p.addLine(to: CGPoint(x: ax, y: ay - c))
            p.addQuadCurve(to: CGPoint(x: ax - c, y: ay),
                           control: CGPoint(x: ax - inner, y: ay - inner))
            p.addLine(to: CGPoint(x: ix + c, y: ay))
            p.addQuadCurve(to: CGPoint(x: ix, y: ay - c),
                           control: CGPoint(x: ix + inner, y: ay - inner))
            p.addLine(to: CGPoint(x: ix, y: iy + c))
            p.addQuadCurve(to: CGPoint(x: ix + c, y: iy),
                           control: CGPoint(x: ix + inner, y: iy + inner))
            p.closeSubpath()
        case .organic:
            let big = min(18, s * 0.44)
            p = roundedPath(in: r, tl: big, tr: big, br: big, bl: big)
        case .wave:
            let c = min(4, s * 0.12)
            p.move(to: CGPoint(x: ix + c, y: iy))
            p.addLine(to: CGPoint(x: ax - c, y: iy))
            p.addLine(to: CGPoint(x: ax, y: iy + c))
            p.addLine(to: CGPoint(x: ax, y: ay - 3))
            let steps = 32
            let amp = min(2.8, h * 0.07)
            let cycles = max(2.0, (w / 42).rounded(.down))
            for i in 1...steps {
                let t = CGFloat(i) / CGFloat(steps)
                let px = ax - w * t
                let py = (ay - 3) + sin(t * .pi * 2 * cycles) * amp
                p.addLine(to: CGPoint(x: px, y: py))
            }
            p.addLine(to: CGPoint(x: ix, y: iy + c))
            p.closeSubpath()
        }
        return p
    }

    static func roundedPath(in r: CGRect, tl: CGFloat, tr: CGFloat, br: CGFloat, bl: CGFloat) -> Path {
        var p = Path()
        let maxR = min(r.width, r.height) / 2
        let a = min(tl, maxR), b = min(tr, maxR), c = min(br, maxR), d = min(bl, maxR)
        p.move(to: CGPoint(x: r.minX + a, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - b, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY + b), control: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - c))
        p.addQuadCurve(to: CGPoint(x: r.maxX - c, y: r.maxY), control: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + d, y: r.maxY))
        p.addQuadCurve(to: CGPoint(x: r.minX, y: r.maxY - d), control: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + a))
        p.addQuadCurve(to: CGPoint(x: r.minX + a, y: r.minY), control: CGPoint(x: r.minX, y: r.minY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Орнаменты рамок и углов

struct ThemePanelDecoration: View {
    var style: ThemeCornerStyle = ThemeManager.currentTheme.cornerStyle
    var border: Color
    var compact: Bool = false

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            guard w > 26, h > 18 else { return }
            let inset: CGFloat = compact ? 4 : 6
            let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                (inset, inset, 1, 1),
                (w - inset, inset, -1, 1),
                (w - inset, h - inset, -1, -1),
                (inset, h - inset, 1, -1),
            ]
            let alpha: Double = compact ? 0.38 : 0.58
            let accent = Color.inkAmber
            let bone = Color.inkBone
            let tint = border

            func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: Color) {
                context.fill(
                    Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                    with: .color(color)
                )
            }
            func line(_ a: CGPoint, _ b: CGPoint, _ color: Color, width: CGFloat = 1) {
                var p = Path()
                p.move(to: a)
                p.addLine(to: b)
                context.stroke(p, with: .color(color), lineWidth: width)
            }
            func diamond(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: Color) {
                var p = Path()
                p.move(to: CGPoint(x: x, y: y - r))
                p.addLine(to: CGPoint(x: x + r, y: y))
                p.addLine(to: CGPoint(x: x, y: y + r))
                p.addLine(to: CGPoint(x: x - r, y: y))
                p.closeSubpath()
                context.fill(p, with: .color(color))
            }
            func eye(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) {
                var p = Path()
                p.move(to: CGPoint(x: cx - r, y: cy))
                p.addQuadCurve(to: CGPoint(x: cx + r, y: cy), control: CGPoint(x: cx, y: cy - r * 0.8))
                p.addQuadCurve(to: CGPoint(x: cx - r, y: cy), control: CGPoint(x: cx, y: cy + r * 0.8))
                context.stroke(p, with: .color(tint.opacity(alpha)), lineWidth: 1)
                dot(cx, cy, r * 0.26, accent.opacity(alpha * 1.1))
            }

            switch style {
            case .gothic:
                for corner in corners {
                    diamond(corner.0, corner.1, compact ? 2 : 3, accent.opacity(alpha))
                    if !compact {
                        line(CGPoint(x: corner.0 + corner.2 * 7, y: corner.1 + corner.3 * 18),
                             CGPoint(x: corner.0 + corner.2 * 7, y: corner.1 + corner.3 * 8),
                             tint.opacity(alpha * 0.8))
                    }
                }
            case .bone:
                for corner in corners {
                    dot(corner.0, corner.1, compact ? 1.3 : 1.8, bone.opacity(alpha))
                    if !compact {
                        let x2 = corner.0 + corner.2 * 11
                        line(CGPoint(x: corner.0 + corner.2 * 3, y: corner.1), CGPoint(x: x2, y: corner.1), bone.opacity(alpha * 0.65))
                        dot(x2, corner.1, 1.5, bone.opacity(alpha))
                    }
                }
                if !compact {
                    var x: CGFloat = 22
                    while x < w - 22 {
                        line(CGPoint(x: x, y: 4), CGPoint(x: x + 5, y: 4), tint.opacity(alpha * 0.8))
                        line(CGPoint(x: x, y: h - 4), CGPoint(x: x + 5, y: h - 4), tint.opacity(alpha * 0.8))
                        x += 14
                    }
                }
            case .silk:
                if !compact {
                    for corner in corners {
                        var v = Path()
                        let x = corner.0, y = corner.1, dx = corner.2, dy = corner.3
                        v.move(to: CGPoint(x: x + dx * 15, y: y))
                        v.addQuadCurve(to: CGPoint(x: x + dx * 3, y: y + dy * 15),
                                       control: CGPoint(x: x + dx * 2, y: y + dy * 2))
                        context.stroke(v, with: .color(tint.opacity(alpha)), lineWidth: 1.1)
                        context.fill(
                            Path(ellipseIn: CGRect(x: x + dx * 8 - 2.2, y: y + dy * 7 - 1.2, width: 4.4, height: 2.4)),
                            with: .color(accent.opacity(alpha * 0.85))
                        )
                    }
                    var v = Path()
                    let steps = max(12, Int(w / 4))
                    for i in 0...steps {
                        let t = CGFloat(i) / CGFloat(steps)
                        let x = 18 + (w - 36) * t
                        let y = 5 + sin(t * .pi * 6) * 2
                        if i == 0 { v.move(to: CGPoint(x: x, y: y)) } else { v.addLine(to: CGPoint(x: x, y: y)) }
                    }
                    context.stroke(v, with: .color(tint.opacity(alpha * 0.55)), lineWidth: 1)
                } else {
                    diamond(inset + 2, inset + 2, 1.8, accent.opacity(alpha))
                    diamond(w - inset - 2, h - inset - 2, 1.8, accent.opacity(alpha))
                }
            case .crystal:
                for corner in corners {
                    let len: CGFloat = compact ? 6 : 11
                    line(CGPoint(x: corner.0, y: corner.1),
                         CGPoint(x: corner.0 + corner.2 * len, y: corner.1 + corner.3 * len),
                         tint.opacity(alpha), width: 1)
                    if !compact {
                        line(CGPoint(x: corner.0 + corner.2 * 4, y: corner.1 + corner.3 * 11),
                             CGPoint(x: corner.0 + corner.2 * 11, y: corner.1 + corner.3 * 4),
                             accent.opacity(alpha * 0.7))
                    }
                }
            case .banner:
                for corner in corners {
                    diamond(corner.0, corner.1, compact ? 2 : 2.8, accent.opacity(alpha))
                }
                if !compact {
                    for edgeY in [CGFloat(5), h - 5] {
                        var p = Path()
                        var x: CGFloat = 18
                        p.move(to: CGPoint(x: x, y: edgeY))
                        var up = true
                        while x < w - 18 {
                            x += 8
                            p.addLine(to: CGPoint(x: min(w - 18, x), y: edgeY + (up ? -2.4 : 2.4)))
                            up.toggle()
                        }
                        context.stroke(p, with: .color(tint.opacity(alpha * 0.8)), lineWidth: 1)
                    }
                }
            case .arch:
                let r: CGFloat = compact ? 5 : 8
                func crescent(_ cx: CGFloat, _ cy: CGFloat) {
                    var p = Path()
                    p.addArc(center: CGPoint(x: cx, y: cy), radius: r,
                             startAngle: .degrees(45), endAngle: .degrees(315), clockwise: false)
                    context.stroke(p, with: .color(accent.opacity(alpha)), lineWidth: 1.2)
                }
                crescent(inset + r, inset + r)
                crescent(w - inset - r, h - inset - r)
                if !compact {
                    dot(w - inset - 14, inset + 12, 1.3, bone.opacity(alpha))
                    dot(inset + 14, h - inset - 12, 1.3, bone.opacity(alpha))
                }
            case .plate:
                let step: CGFloat = compact ? 22 : 18
                var x: CGFloat = 12
                while x < w - 8 {
                    dot(x, 5, 1.3, bone.opacity(alpha))
                    dot(x, h - 5, 1.3, bone.opacity(alpha))
                    x += step
                }
                for corner in corners {
                    line(CGPoint(x: corner.0 + corner.2 * 2, y: corner.1 + corner.3 * 2),
                         CGPoint(x: corner.0 + corner.2 * 9, y: corner.1 + corner.3 * 2),
                         tint.opacity(alpha), width: 1.4)
                    line(CGPoint(x: corner.0 + corner.2 * 2, y: corner.1 + corner.3 * 2),
                         CGPoint(x: corner.0 + corner.2 * 2, y: corner.1 + corner.3 * 9),
                         tint.opacity(alpha), width: 1.4)
                }
            case .portal:
                func tendril(_ cx: CGFloat, _ cy: CGFloat, _ dx: CGFloat, _ dy: CGFloat) {
                    var p = Path()
                    p.move(to: CGPoint(x: cx, y: cy))
                    p.addQuadCurve(to: CGPoint(x: cx + dx * 11, y: cy + dy * 11),
                                   control: CGPoint(x: cx + dx * 13, y: cy + dy * 2))
                    p.addQuadCurve(to: CGPoint(x: cx + dx * 4, y: cy + dy * 19),
                                   control: CGPoint(x: cx + dx * 9, y: cy + dy * 15))
                    context.stroke(p, with: .color(tint.opacity(alpha)), lineWidth: 1.1)
                }
                tendril(6, 6, 1, 1)
                tendril(w - 6, h - 6, -1, -1)
                if !compact {
                    eye(w - 20, 15, 6)
                    eye(20, h - 15, 6)
                }
            case .organic:
                func sprig(_ cx: CGFloat, _ cy: CGFloat, _ dx: CGFloat, _ dy: CGFloat) {
                    var stem = Path()
                    stem.move(to: CGPoint(x: cx, y: cy))
                    stem.addQuadCurve(to: CGPoint(x: cx + dx * 13, y: cy + dy * 8),
                                      control: CGPoint(x: cx + dx * 6, y: cy + dy * 1))
                    context.stroke(stem, with: .color(tint.opacity(alpha)), lineWidth: 1)
                    context.fill(
                        Path(ellipseIn: CGRect(x: cx + dx * 8 - 2.4, y: cy + dy * 5 - 1.2, width: 4.8, height: 2.4)),
                        with: .color(accent.opacity(alpha * 0.85))
                    )
                    dot(cx + dx * 15, cy + dy * 10, 1.2, bone.opacity(alpha))
                }
                sprig(6, 8, 1, 1)
                sprig(w - 6, h - 8, -1, -1)
            case .wave:
                var x: CGFloat = 14
                while x < w - 12 {
                    let y = h - 6 + sin(x / 13) * 1.6
                    dot(x, y, 1.1, tint.opacity(alpha * 0.7))
                    x += 18
                }
                for corner in corners.prefix(2) {
                    let cx = corner.0 + corner.2 * 3
                    let cy = corner.1 + corner.3 * 3
                    var ring = Path()
                    ring.addEllipse(in: CGRect(x: cx - 4, y: cy - 4, width: 8, height: 8))
                    context.stroke(ring, with: .color(accent.opacity(alpha * 0.8)), lineWidth: 1)
                }
            }
        }
        .clipShape(ThemePanelShape(style: style))
        .allowsHitTesting(false)
    }
}

/// Полная рамка панели: форма темы, обводка и угловые орнаменты.
struct ThemePanelBorder: View {
    var border: Color
    var style: ThemeCornerStyle = ThemeManager.currentTheme.cornerStyle
    var modern: Bool

    var body: some View {
        ZStack {
            if modern {
                ThemePanelShape(style: style, inset: 1)
                    .stroke(
                        LinearGradient(colors: [Color.white.opacity(0.22),
                                                Color.white.opacity(0.04),
                                                border.opacity(0.35)],
                                       startPoint: .topLeading,
                                       endPoint: .bottomTrailing),
                        lineWidth: 1
                    )
            } else {
                ThemePanelShape(style: style, inset: 1.5)
                    .stroke(Color.black.opacity(0.8), lineWidth: 3)
                ThemePanelShape(style: style, inset: 2)
                    .stroke(border.opacity(0.85), lineWidth: 1.2)
                ThemePanelShape(style: style, inset: 3.2)
                    .stroke(Color.white.opacity(0.055), lineWidth: 1)
            }
            ThemePanelDecoration(style: style, border: border)
                .padding(compactPad)
        }
        .allowsHitTesting(false)
    }

    private var compactPad: CGFloat { modern ? 1 : 2 }
}

/// Рамка кнопки: форма темы, внутренняя обводка и компактный орнамент.
struct ThemeButtonBorder: View {
    var style: ThemeCornerStyle = ThemeManager.currentTheme.cornerStyle
    var modern: Bool

    var body: some View {
        ZStack {
            if modern {
                ThemePanelShape(style: style, inset: 1)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            } else {
                ThemePanelShape(style: style, inset: 1.5)
                    .stroke(Color.black.opacity(0.68), lineWidth: 2)
                ThemePanelShape(style: style, inset: 3)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            }
            ThemePanelDecoration(style: style, border: Color.white.opacity(0.55), compact: true)
                .padding(1)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Разделители

struct ThemeDividerLine: View {
    var style: ThemeDividerStyle = ThemeManager.currentTheme.dividerStyle
    var tint: Color = .inkAmber.opacity(0.45)

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            guard w > 4, h > 2 else { return }
            let mid = h / 2
            var p = Path()
            switch style {
            case .emberLine:
                p.move(to: CGPoint(x: 0, y: mid))
                p.addLine(to: CGPoint(x: w, y: mid))
                context.stroke(p, with: .color(tint), lineWidth: 1)
                p = Path()
                p.move(to: CGPoint(x: 6, y: mid + 2.5))
                p.addLine(to: CGPoint(x: max(6, w - 6), y: mid + 2.5))
                context.stroke(p, with: .color(tint.opacity(0.45)), lineWidth: 1)
            case .ashDots:
                var x: CGFloat = 0
                while x < w {
                    p.move(to: CGPoint(x: x, y: mid))
                    p.addLine(to: CGPoint(x: min(w, x + 3.5), y: mid))
                    x += 8
                }
                context.stroke(p, with: .color(tint), lineWidth: 1.2)
            case .vine:
                let steps = max(10, Int(w / 4))
                for i in 0...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    let y = mid + sin(t * .pi * 4) * (h * 0.28)
                    if i == 0 { p.move(to: CGPoint(x: 0, y: y)) } else { p.addLine(to: CGPoint(x: w * t, y: y)) }
                }
                context.stroke(p, with: .color(tint), lineWidth: 1.1)
            case .icicle:
                p.move(to: CGPoint(x: 0, y: mid))
                var x: CGFloat = 0
                var up = true
                while x < w {
                    x += 7
                    p.addLine(to: CGPoint(x: min(w, x), y: mid + (up ? -h * 0.22 : h * 0.22)))
                    up.toggle()
                }
                context.stroke(p, with: .color(tint), style: StrokeStyle(lineWidth: 1, lineJoin: .miter))
            case .zigzag:
                p.move(to: CGPoint(x: 0, y: mid))
                p.addLine(to: CGPoint(x: w, y: mid))
                context.stroke(p, with: .color(tint), lineWidth: 1)
                var x: CGFloat = 4
                while x < w - 2 {
                    var d = Path()
                    d.move(to: CGPoint(x: x, y: mid - 2.2))
                    d.addLine(to: CGPoint(x: x + 2.2, y: mid))
                    d.addLine(to: CGPoint(x: x, y: mid + 2.2))
                    d.addLine(to: CGPoint(x: x - 2.2, y: mid))
                    d.closeSubpath()
                    context.fill(d, with: .color(tint.opacity(0.75)))
                    x += 11
                }
            case .moonArc:
                var arc = Path()
                arc.move(to: CGPoint(x: 0, y: mid + 1))
                arc.addQuadCurve(to: CGPoint(x: w, y: mid + 1), control: CGPoint(x: w / 2, y: mid - 4))
                context.stroke(arc, with: .color(tint), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
            case .gearBar:
                var bar = Path()
                bar.addRect(CGRect(x: 0, y: mid - 1.5, width: w, height: 3))
                context.fill(bar, with: .color(tint.opacity(0.75)))
                var x: CGFloat = 6
                while x < w - 4 {
                    context.fill(Path(ellipseIn: CGRect(x: x - 1, y: mid - 1, width: 2, height: 2)),
                                 with: .color(Color.inkBackground.opacity(0.8)))
                    x += 12
                }
            case .tentacle:
                let steps = max(12, Int(w / 4))
                for i in 0...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    let y = mid + sin(t * .pi * 6) * (h * 0.3)
                    if i == 0 { p.move(to: CGPoint(x: 0, y: y)) } else { p.addLine(to: CGPoint(x: w * t, y: y)) }
                }
                context.stroke(p, with: .color(tint), lineWidth: 1.1)
                var x: CGFloat = 12
                while x < w - 6 {
                    context.fill(Path(ellipseIn: CGRect(x: x - 1.2, y: mid - 1.2, width: 2.4, height: 2.4)),
                                 with: .color(tint.opacity(0.7)))
                    x += 26
                }
            case .twig:
                var x: CGFloat = 0
                while x < w {
                    p.move(to: CGPoint(x: x, y: mid))
                    p.addLine(to: CGPoint(x: min(w, x + 5), y: mid))
                    x += 10
                }
                context.stroke(p, with: .color(tint), lineWidth: 1)
                x = 8
                while x < w - 4 {
                    var leaf = Path()
                    leaf.move(to: CGPoint(x: x, y: mid))
                    leaf.addQuadCurve(to: CGPoint(x: x + 4, y: mid - 3.2), control: CGPoint(x: x + 4, y: mid))
                    context.stroke(leaf, with: .color(tint.opacity(0.7)), lineWidth: 1)
                    x += 22
                }
            case .wave:
                let steps = max(14, Int(w / 4))
                for i in 0...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    let y = mid + sin(t * .pi * 5) * (h * 0.3)
                    if i == 0 { p.move(to: CGPoint(x: 0, y: y)) } else { p.addLine(to: CGPoint(x: w * t, y: y)) }
                }
                context.stroke(p, with: .color(tint), lineWidth: 1.1)
                var x: CGFloat = 10
                while x < w - 6 {
                    var ring = Path()
                    ring.addEllipse(in: CGRect(x: x - 1.4, y: mid - 3.4, width: 2.8, height: 2.8))
                    context.stroke(ring, with: .color(tint.opacity(0.6)), lineWidth: 0.8)
                    x += 24
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Узоры фонового полотна

struct ThemeBackgroundPattern: View, Equatable {
    var intensity: Double = 0.12

    static func == (lhs: ThemeBackgroundPattern, rhs: ThemeBackgroundPattern) -> Bool {
        lhs.intensity == rhs.intensity && lhs.theme == rhs.theme
    }

    private var theme: GameTheme { ThemeManager.currentTheme }

    var body: some View {
        Canvas { context, size in
            let theme = ThemeManager.currentTheme
            let tint = ThemeManager.current.glow
            let bone = ThemeManager.current.bone
            switch theme.patternStyle {
            case .ritual: Self.drawRitual(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .ash: Self.drawAsh(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .silk: Self.drawSilk(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .frost: Self.drawFrost(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .horde: Self.drawHorde(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .moon: Self.drawMoon(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .forge: Self.drawForge(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .abyss: Self.drawAbyss(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .garden: Self.drawGarden(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            case .tide: Self.drawTide(&context, size: size, tint: tint, bone: bone, alpha: intensity)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private static func drawRitual(_ ctx: inout GraphicsContext, size: CGSize,
                                   tint: Color, bone: Color, alpha: Double) {
        let cell: CGFloat = 86
        let rows = Int(size.height / cell) + 1
        let cols = Int(size.width / cell) + 1
        for r in 0...rows {
            for c in 0...cols {
                let cx = CGFloat(c) * cell + (r % 2 == 0 ? 0 : cell / 2)
                let cy = CGFloat(r) * cell
                var d = Path()
                d.move(to: CGPoint(x: cx, y: cy - 9))
                d.addLine(to: CGPoint(x: cx + 9, y: cy))
                d.addLine(to: CGPoint(x: cx, y: cy + 9))
                d.addLine(to: CGPoint(x: cx - 9, y: cy))
                d.closeSubpath()
                ctx.stroke(d, with: .color(tint.opacity(alpha)), lineWidth: 1)
                var q = Path()
                q.move(to: CGPoint(x: cx - 4, y: cy))
                q.addLine(to: CGPoint(x: cx + 4, y: cy))
                q.move(to: CGPoint(x: cx, y: cy - 4))
                q.addLine(to: CGPoint(x: cx, y: cy + 4))
                ctx.stroke(q, with: .color(bone.opacity(alpha * 0.65)), lineWidth: 1)
                var s = Path()
                s.move(to: CGPoint(x: cx + 26, y: cy + 24))
                s.addLine(to: CGPoint(x: cx + 33, y: cy + 17))
                ctx.stroke(s, with: .color(tint.opacity(alpha * 0.7)), lineWidth: 1)
            }
        }
    }

    private static func drawAsh(_ ctx: inout GraphicsContext, size: CGSize,
                                tint: Color, bone: Color, alpha: Double) {
        let cell: CGFloat = 72
        let rows = Int(size.height / cell) + 1
        let cols = Int(size.width / cell) + 1
        for r in 0...rows {
            for c in 0...cols {
                let cx = CGFloat(c) * cell + (r % 2 == 0 ? 0 : cell * 0.4)
                let cy = CGFloat(r) * cell
                let seed = (r * 7 + c * 13) % 9
                var slashes = Path()
                for i in 0..<3 {
                    slashes.move(to: CGPoint(x: cx + CGFloat(i) * 7, y: cy + 18 - CGFloat(i) * 5))
                    slashes.addLine(to: CGPoint(x: cx + CGFloat(i) * 7 + 9, y: cy + 8 - CGFloat(i) * 5))
                }
                ctx.stroke(slashes, with: .color(tint.opacity(alpha * 0.75)), lineWidth: 1)
                for i in 0..<3 {
                    let dx = CGFloat((seed + i * 11) % 26) - 13
                    let dy = CGFloat((seed * 3 + i * 7) % 24) - 12
                    let rect = CGRect(x: cx + dx, y: cy + 30 + dy, width: i == 0 ? 2.4 : 1.4, height: i == 0 ? 2.4 : 1.4)
                    ctx.fill(Path(ellipseIn: rect), with: .color(bone.opacity(alpha * 0.7)))
                }
                if seed % 4 == 0 {
                    var boneMark = Path()
                    boneMark.move(to: CGPoint(x: cx + 20, y: cy + 46))
                    boneMark.addLine(to: CGPoint(x: cx + 34, y: cy + 46))
                    ctx.stroke(boneMark, with: .color(bone.opacity(alpha)), lineWidth: 1.2)
                    ctx.fill(Path(ellipseIn: CGRect(x: cx + 17, y: cy + 43.5, width: 4, height: 4)),
                             with: .color(bone.opacity(alpha)))
                    ctx.fill(Path(ellipseIn: CGRect(x: cx + 33, y: cy + 43.5, width: 4, height: 4)),
                             with: .color(bone.opacity(alpha)))
                }
            }
        }
    }

    private static func drawSilk(_ ctx: inout GraphicsContext, size: CGSize,
                                 tint: Color, bone: Color, alpha: Double) {
        let rowH: CGFloat = 52
        let rows = Int(size.height / rowH) + 1
        for row in 0...rows {
            let y0 = CGFloat(row) * rowH
            var p = Path()
            let steps = 36
            for i in 0...steps {
                let t = CGFloat(i) / CGFloat(steps)
                let x = t * size.width
                let y = y0 + sin(t * .pi * 4 + CGFloat(row) * 0.9) * 7
                if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
            }
            ctx.stroke(p, with: .color(tint.opacity(alpha)), lineWidth: 1)
            for k in stride(from: 0, to: steps, by: 7) {
                let t = CGFloat(k) / CGFloat(steps)
                let x = t * size.width
                let y = y0 + sin(t * .pi * 4 + CGFloat(row) * 0.9) * 7
                var leaf = Path()
                leaf.move(to: CGPoint(x: x, y: y))
                leaf.addQuadCurve(to: CGPoint(x: x + 9, y: y - 6), control: CGPoint(x: x + 8, y: y))
                leaf.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: x + 2, y: y - 7))
                ctx.stroke(leaf, with: .color(bone.opacity(alpha * 0.7)), lineWidth: 1)
            }
        }
    }

    private static func drawFrost(_ ctx: inout GraphicsContext, size: CGSize,
                                  tint: Color, bone: Color, alpha: Double) {
        let cell: CGFloat = 92
        let rows = Int(size.height / cell) + 1
        let cols = Int(size.width / cell) + 1
        for r in 0...rows {
            for c in 0...cols {
                let cx = CGFloat(c) * cell + (r % 2 == 0 ? 0 : cell / 2)
                let cy = CGFloat(r) * cell
                var star = Path()
                for i in 0..<3 {
                    let angle = Double(i) * .pi / 3 + .pi / 6
                    let dx = CGFloat(cos(angle)) * 9
                    let dy = CGFloat(sin(angle)) * 9
                    star.move(to: CGPoint(x: cx - dx, y: cy - dy))
                    star.addLine(to: CGPoint(x: cx + dx, y: cy + dy))
                }
                ctx.stroke(star, with: .color(tint.opacity(alpha * 0.85)), lineWidth: 1)
                var hex = Path()
                let radius: CGFloat = 14
                for i in 0..<6 {
                    let angle = Double(i) * .pi / 3
                    let pt = CGPoint(x: cx + 32 + cos(angle) * Double(radius),
                                     y: cy + 22 + sin(angle) * Double(radius))
                    if i == 0 { hex.move(to: pt) } else { hex.addLine(to: pt) }
                }
                hex.closeSubpath()
                ctx.stroke(hex, with: .color(bone.opacity(alpha * 0.45)), lineWidth: 1)
            }
        }
    }

    private static func drawHorde(_ ctx: inout GraphicsContext, size: CGSize,
                                  tint: Color, bone: Color, alpha: Double) {
        let bandH: CGFloat = 58
        let rows = Int(size.height / bandH) + 1
        for row in 0...rows {
            let y = CGFloat(row) * bandH + 20
            var z = Path()
            var x: CGFloat = 0
            var up = true
            z.move(to: CGPoint(x: 0, y: y))
            while x < size.width {
                x += 14
                z.addLine(to: CGPoint(x: min(size.width, x), y: y + (up ? -5 : 5)))
                up.toggle()
            }
            ctx.stroke(z, with: .color(tint.opacity(alpha)), lineWidth: 1)
            var dx: CGFloat = (row % 2 == 0 ? 14 : 30)
            while dx < size.width - 8 {
                var d = Path()
                d.move(to: CGPoint(x: dx, y: y + 16 - 4))
                d.addLine(to: CGPoint(x: dx + 4, y: y + 16))
                d.addLine(to: CGPoint(x: dx, y: y + 16 + 4))
                d.addLine(to: CGPoint(x: dx - 4, y: y + 16))
                d.closeSubpath()
                ctx.stroke(d, with: .color(bone.opacity(alpha * 0.6)), lineWidth: 1)
                dx += 38
            }
        }
    }

    private static func drawMoon(_ ctx: inout GraphicsContext, size: CGSize,
                                 tint: Color, bone: Color, alpha: Double) {
        let cell: CGFloat = 128
        let rows = Int(size.height / cell) + 1
        let cols = Int(size.width / cell) + 1
        for r in 0...rows {
            for c in 0...cols {
                let cx = CGFloat(c) * cell + (r % 2 == 0 ? 0 : cell / 2)
                let cy = CGFloat(r) * cell
                var arc = Path()
                arc.addArc(center: CGPoint(x: cx, y: cy), radius: 30,
                           startAngle: .degrees(-60), endAngle: .degrees(120), clockwise: false)
                ctx.stroke(arc, with: .color(tint.opacity(alpha)), lineWidth: 1.2)
                var ring = Path()
                ring.addEllipse(in: CGRect(x: cx - 16, y: cy - 16, width: 32, height: 32))
                ctx.stroke(ring, with: .color(bone.opacity(alpha * 0.4)), lineWidth: 1)
                for i in 0..<3 {
                    let sx = cx + 44 + CGFloat(i) * 18
                    let sy = cy + 26 + CGFloat((i * 13) % 30)
                    var star = Path()
                    star.move(to: CGPoint(x: sx - 3, y: sy))
                    star.addLine(to: CGPoint(x: sx + 3, y: sy))
                    star.move(to: CGPoint(x: sx, y: sy - 3))
                    star.addLine(to: CGPoint(x: sx, y: sy + 3))
                    ctx.stroke(star, with: .color(bone.opacity(alpha * 0.8)), lineWidth: 1)
                }
            }
        }
    }

    private static func drawForge(_ ctx: inout GraphicsContext, size: CGSize,
                                  tint: Color, bone: Color, alpha: Double) {
        let brickW: CGFloat = 64
        let brickH: CGFloat = 28
        let rows = Int(size.height / brickH) + 1
        for row in 0...rows {
            let y = CGFloat(row) * brickH
            var line = Path()
            line.move(to: CGPoint(x: 0, y: y))
            line.addLine(to: CGPoint(x: size.width, y: y))
            ctx.stroke(line, with: .color(tint.opacity(alpha * 0.7)), lineWidth: 1)
            let offset: CGFloat = row % 2 == 0 ? 0 : brickW / 2
            var x: CGFloat = offset
            while x < size.width {
                var v = Path()
                v.move(to: CGPoint(x: x, y: y))
                v.addLine(to: CGPoint(x: x, y: min(size.height, y + brickH)))
                ctx.stroke(v, with: .color(tint.opacity(alpha * 0.55)), lineWidth: 1)
                if (row + Int(x / brickW)) % 3 == 0 {
                    ctx.fill(Path(ellipseIn: CGRect(x: x + 6, y: y + 6, width: 2.2, height: 2.2)),
                             with: .color(bone.opacity(alpha * 0.7)))
                }
                x += brickW
            }
        }
    }

    private static func drawAbyss(_ ctx: inout GraphicsContext, size: CGSize,
                                  tint: Color, bone: Color, alpha: Double) {
        let cell: CGFloat = 116
        let rows = Int(size.height / cell) + 1
        let cols = Int(size.width / cell) + 1
        for r in 0...rows {
            for c in 0...cols {
                let cx = CGFloat(c) * cell + (r % 2 == 0 ? 0 : cell / 2)
                let cy = CGFloat(r) * cell
                var ring = Path()
                ring.addEllipse(in: CGRect(x: cx - 26, y: cy - 26, width: 52, height: 52))
                ctx.stroke(ring, with: .color(tint.opacity(alpha * 0.45)), lineWidth: 1)
                if (r + c) % 2 == 0 {
                    var eye = Path()
                    eye.move(to: CGPoint(x: cx - 13, y: cy))
                    eye.addQuadCurve(to: CGPoint(x: cx + 13, y: cy), control: CGPoint(x: cx, y: cy - 10))
                    eye.addQuadCurve(to: CGPoint(x: cx - 13, y: cy), control: CGPoint(x: cx, y: cy + 10))
                    ctx.stroke(eye, with: .color(tint.opacity(alpha)), lineWidth: 1)
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - 2.6, y: cy - 2.6, width: 5.2, height: 5.2)),
                             with: .color(bone.opacity(alpha * 1.1)))
                }
            }
        }
        var p = Path()
        let steps = 40
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let x = t * size.width
            let y = size.height * 0.5 + sin(t * .pi * 8) * 18
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        ctx.stroke(p, with: .color(tint.opacity(alpha * 0.5)), lineWidth: 1)
    }

    private static func drawGarden(_ ctx: inout GraphicsContext, size: CGSize,
                                   tint: Color, bone: Color, alpha: Double) {
        let cell: CGFloat = 82
        let rows = Int(size.height / cell) + 1
        let cols = Int(size.width / cell) + 1
        for r in 0...rows {
            for c in 0...cols {
                let cx = CGFloat(c) * cell + (r % 2 == 0 ? 0 : cell * 0.45)
                let cy = CGFloat(r) * cell
                let seed = (r * 5 + c * 11) % 7
                var stem = Path()
                stem.move(to: CGPoint(x: cx, y: cy + 30))
                stem.addQuadCurve(to: CGPoint(x: cx + 12, y: cy + 6), control: CGPoint(x: cx + 2, y: cy + 16))
                ctx.stroke(stem, with: .color(tint.opacity(alpha * 0.7)), lineWidth: 1)
                for i in 0..<2 {
                    let lx = cx + 4 + CGFloat(i) * 6
                    let ly = cy + 16 - CGFloat(i) * 6
                    var leaf = Path()
                    leaf.move(to: CGPoint(x: lx, y: ly))
                    leaf.addQuadCurve(to: CGPoint(x: lx + 10, y: ly - 8), control: CGPoint(x: lx + 10, y: ly))
                    leaf.addQuadCurve(to: CGPoint(x: lx, y: ly), control: CGPoint(x: lx + 2, y: ly - 10))
                    ctx.fill(leaf, with: .color(tint.opacity(alpha * 0.55)))
                }
                for i in 0..<3 {
                    let dx = CGFloat((seed + i * 17) % 58) + cx - 20
                    let dy = CGFloat((seed * 3 + i * 23) % 50) + cy - 10
                    ctx.fill(Path(ellipseIn: CGRect(x: dx, y: dy, width: 2, height: 2)),
                             with: .color(bone.opacity(alpha * 0.65)))
                }
            }
        }
    }

    private static func drawTide(_ ctx: inout GraphicsContext, size: CGSize,
                                 tint: Color, bone: Color, alpha: Double) {
        let rowH: CGFloat = 44
        let rows = Int(size.height / rowH) + 1
        for row in 0...rows {
            let y0 = CGFloat(row) * rowH
            var p = Path()
            let steps = 40
            for i in 0...steps {
                let t = CGFloat(i) / CGFloat(steps)
                let x = t * size.width
                let y = y0 + sin(t * .pi * 6 + CGFloat(row)) * 4.5
                if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
            }
            ctx.stroke(p, with: .color(tint.opacity(alpha)), lineWidth: 1)
            for k in stride(from: 2, to: steps, by: 9) {
                let t = CGFloat(k) / CGFloat(steps)
                let bx = t * size.width
                let by = y0 - 12 + CGFloat((k * 7) % 8)
                var ring = Path()
                ring.addEllipse(in: CGRect(x: bx, y: by, width: 3, height: 3))
                ctx.stroke(ring, with: .color(bone.opacity(alpha * 0.6)), lineWidth: 0.8)
            }
        }
    }
}
