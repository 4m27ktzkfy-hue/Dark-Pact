import SwiftUI
import Foundation

/// Пиксельные алтари: у каждой темы свой детализированный алтарь.
/// Всё рисуется кодом на сетке 27×26, без ассетов.
struct AltarArt: View {
    var theme: GameTheme = .crimsonPact

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas(rendersAsynchronously: true) { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                switch theme {
                case .crimsonPact:
                    Self.drawCrimson(&context, size: size, t: t)
                case .ashBone:
                    Self.drawAshBone(&context, size: size, t: t)
                case .venomSilk:
                    Self.drawVenomSilk(&context, size: size, t: t)
                case .frostObelisk:
                    Self.drawFrostObelisk(&context, size: size, t: t)
                case .goldenHorde:
                    Self.drawGoldenHorde(&context, size: size, t: t)
                case .bloodMoon:
                    Self.drawBloodMoon(&context, size: size, t: t)
                case .emberForge:
                    Self.drawEmberForge(&context, size: size, t: t)
                case .abyssVoid:
                    Self.drawAbyssVoid(&context, size: size, t: t)
                case .plagueGarden:
                    Self.drawPlagueGarden(&context, size: size, t: t)
                case .sunkenTemple:
                    Self.drawSunkenTemple(&context, size: size, t: t)
                }
            }
        }
        .aspectRatio(27 / 26, contentMode: .fit)
    }

    private static func layout(_ size: CGSize) -> (ox: CGFloat, oy: CGFloat, cell: CGFloat) {
        let cols: CGFloat = 27
        let rows: CGFloat = 26
        let cell = min(size.width / cols, size.height / rows)
        let ox = (size.width - cell * cols) / 2
        let oy = (size.height - cell * rows) / 2
        return (ox, oy, cell)
    }

    // MARK: - Багровый Пакт: классический алтарь с пентаграммой

    private static func drawCrimson(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let stone = Color.inkPanelHi
        let stoneDark = Color.inkPanel
        let stoneLite = Color.inkPurple
        let wax = Color.inkBone.opacity(0.9)
        let bone = Color.inkBone
        let pulse = 0.5 + 0.5 * sin(t * 1.6)

        func flame(_ cx: CGFloat, _ base: CGFloat, _ phase: Double, _ big: Bool) {
            let flick = sin(t * 9 + phase) * 0.6 + sin(t * 21 + phase * 3) * 0.4
            let hInt = max(1, Int(((big ? 3.2 : 2.2) + flick * 0.8).rounded()))
            px(cx - 2, base - CGFloat(hInt) - 1, 5, CGFloat(hInt) + 1, .inkAmber.opacity(0.10))
            for i in 0..<hInt {
                let w = max(1.0, (big ? 3.0 : 2.0) - CGFloat(i) * 0.8)
                px(cx - w / 2, base - CGFloat(i) - 1, w, 1, .inkAmber)
            }
            px(cx - 0.5, base - 1, 1, 1, .inkAmberHi)
            if hInt >= 2 { px(cx - 0.5, base - 2, 1, 1, .inkAmberHi) }
        }
        func candle(_ x: CGFloat, _ baseY: CGFloat, _ phase: Double, _ tall: Bool) {
            let h: CGFloat = tall ? 5 : 3
            px(x, baseY - h, 3, h, wax)
            px(x, baseY - h, 3, 1, .inkAmber)
            px(x, baseY - h + 1, 1, 1, .inkBone)
            if tall {
                px(x, baseY - h + 1, 1, 3, wax)
            } else {
                px(x + 2, baseY - h + 1, 1, 2, wax)
            }
            flame(x + 1.5, baseY - h, phase, tall)
        }
        func skull(_ x: CGFloat, _ y: CGFloat) {
            px(x, y, 3, 2, bone)
            px(x + 0.4, y + 0.4, 0.8, 0.8, .black)
            px(x + 1.8, y + 0.4, 0.8, 0.8, .black)
            px(x + 1.1, y + 1.2, 0.6, 0.6, .black)
        }

        // Стена из камня с трещинами
        for y in 11..<18 {
            for x in 7..<20 {
                let shade = (x * 7 + y * 13) % 9
                let c = shade == 0 ? stoneDark : (shade == 5 ? stoneLite : stone)
                px(CGFloat(x), CGFloat(y), 1, 1, c)
            }
        }
        px(8, 11, 1, 4, stoneDark)
        px(18, 14, 1, 3, stoneDark)

        // Зарево и пентаграмма
        px(7, 11, 13, 7, .inkRedBright.opacity(0.05 + 0.04 * pulse))
        px(9, 12, 9, 5, .inkRedBright.opacity(0.06 + 0.05 * pulse))
        let cx = 13.0, cy = 14.0, r = 3.0
        var pts: [(Double, Double)] = []
        for i in 0..<5 {
            let ang = -Double.pi / 2 + Double(i) * 2.0 * Double.pi / 5.0
            pts.append((cx + r * cos(ang), cy + r * sin(ang)))
        }
        for y in 11..<18 {
            for x in 7..<20 {
                let pxd = Double(x) + 0.5
                let pyd = Double(y) + 0.5
                let dist = hypot(pxd - cx, pyd - cy)
                var on = abs(dist - r) < 0.8
                var i = 0
                while i < 5 && !on {
                    let a = pts[i]
                    let b = pts[(i + 2) % 5]
                    on = segmentDistance(pxd, pyd, a.0, a.1, b.0, b.1) < 0.7
                    i += 1
                }
                if on { px(CGFloat(x), CGFloat(y), 1, 1, .inkRedBright.opacity(0.20 + 0.12 * pulse)) }
                var core = abs(dist - r) < 0.34
                i = 0
                while i < 5 && !core {
                    let a = pts[i]
                    let b = pts[(i + 2) % 5]
                    core = segmentDistance(pxd, pyd, a.0, a.1, b.0, b.1) < 0.30
                    i += 1
                }
                if core { px(CGFloat(x), CGFloat(y), 1, 1, .inkRedBright) }
            }
        }
        // Сигилы на вершинах звезды
        for p in pts {
            let sx = CGFloat(((p.0 - 0.5).rounded()))
            let sy = CGFloat(((p.1 - 0.5).rounded()))
            px(sx, sy, 1, 1, .inkAmberHi.opacity(0.55 + 0.4 * pulse))
        }

        // Архитрав с черепами
        px(3, 9, 21, 2, stone)
        px(3, 9, 21, 1, stoneLite)
        px(3, 10, 21, 1, stoneDark)
        skull(6, 9)
        skull(18, 9)
        px(12, 9, 2, 1, .inkRedBright.opacity(0.7 + 0.3 * pulse))

        // Цепи с крюками по краям
        for y in 0..<9 {
            let cxp: CGFloat = y % 2 == 0 ? 5.8 : 6.1
            px(cxp, CGFloat(y), 1, 1, stoneLite)
        }
        px(5.4, 8.6, 2, 1, bone.opacity(0.8))
        for y in 0..<9 {
            let cxp: CGFloat = y % 2 == 0 ? 20.4 : 20.1
            px(cxp, CGFloat(y), 1, 1, stoneLite)
        }
        px(19.8, 8.6, 2, 1, bone.opacity(0.8))

        // Колонны
        for y in 11..<18 {
            px(4, CGFloat(y), 2, 1, y % 3 == 0 ? stoneLite : stone)
            px(21, CGFloat(y), 2, 1, y % 3 == 0 ? stoneLite : stone)
        }
        px(3.6, 10.6, 2.8, 1, stoneLite)
        px(20.6, 10.6, 2.8, 1, stoneLite)
        px(4, 17, 2, 1, stoneDark)
        px(21, 17, 2, 1, stoneDark)

        // Стол алтаря и резьба
        px(2, 18, 23, 2, stone)
        px(2, 18, 23, 1, stoneLite)
        px(2, 19, 23, 1, stoneDark)
        px(3, 20, 21, 3, stoneDark)
        for x in stride(from: 4, to: 24, by: 5) {
            px(CGFloat(x), 21, 1, 1, stone)
        }
        for x in [7.0, 9.0, 11.0, 15.0, 17.0, 19.0] {
            px(CGFloat(x), 21, 1, 1, stoneLite)
        }

        // Кровь на столе и рисунок спереди
        px(13, 18, 1, 2, .inkRed.opacity(0.85))
        px(13, 20, 1, 2, .inkRed.opacity(0.5))
        px(12, 18, 1, 1, .inkRed.opacity(0.55))
        px(14, 18, 1, 1, .inkRed.opacity(0.55))
        px(11, 21, 7, 0.6, .inkRed.opacity(0.35 + 0.2 * pulse))

        // Ступени с трещинами
        px(1, 23, 25, 1, stone)
        px(0, 24, 27, 2, stoneDark)
        px(6, 24, 1, 1, .black.opacity(0.5))
        px(16, 25, 1, 1, .black.opacity(0.5))

        // Свечи
        candle(11.5, 9, 0, true)
        candle(2.5, 18, 2.1, false)
        candle(21.5, 18, 4.2, false)
        candle(7, 18, 1.2, false)
        candle(17, 18, 3.4, false)

        // Искры
        for i in 0..<9 {
            let phase = (t * 0.35 + Double(i) * 0.37).truncatingRemainder(dividingBy: 1.0)
            let sx = CGFloat(12.9 + sin(t * 0.9 + Double(i) * 2.1) * 2.4)
            let sy = CGFloat(17.5 - phase * 13.0)
            let alpha = (1 - phase) * 0.7
            px(sx, sy, 0.6, 0.6, (i % 2 == 0 ? Color.inkAmberHi : Color.inkRedBright).opacity(alpha))
        }
    }

    // MARK: - Пепел и Кость: алтарь из костей и пепла

    private static func drawAshBone(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let stone = Color.inkPanelHi
        let stoneDark = Color.inkPanel
        let bone = Color.inkBone
        let dimBone = Color.inkBone.opacity(0.55)
        let pulse = 0.5 + 0.5 * sin(t * 1.4)

        // Стена из пепла и обожжённых кирпичей
        for y in 4..<18 {
            for x in 6..<21 {
                let shade = (x * 3 + y * 11) % 7
                px(CGFloat(x), CGFloat(y), 1, 1, shade == 0 ? stoneDark : stone.opacity(0.85))
            }
        }
        px(8, 6, 1, 3, stoneDark)
        px(18, 11, 2, 1, stoneDark)
        px(10, 15, 1, 2, stoneDark)

        // Рёбра-арки по бокам
        for i in 0..<6 {
            let y0 = CGFloat(6 + i * 2)
            px(5.5, y0, 1.2, 1, dimBone)
            px(4.6, y0 + 0.4, 1, 1, dimBone)
            px(20.3, y0, 1.2, 1, dimBone)
            px(21.2, y0 + 0.4, 1, 1, dimBone)
        }

        // Костяные колонны
        for y in 7..<18 {
            let offset: CGFloat = y % 2 == 0 ? 0 : 0.3
            px(4.5 + offset, CGFloat(y), 1.6, 0.9, bone.opacity(0.85))
            px(20.9 - offset, CGFloat(y), 1.6, 0.9, bone.opacity(0.85))
        }
        px(4.2, 17.2, 2.4, 1, bone.opacity(0.75))
        px(20.4, 17.2, 2.4, 1, bone.opacity(0.75))

        // Перекрещенные кости над аркой
        for i in 0..<8 {
            let xi = CGFloat(i)
            px(9.5 + xi, 1.5 + xi * 0.78, 1, 1, dimBone)
            px(17.5 - xi, 1.5 + xi * 0.78, 1, 1, dimBone)
        }
        px(8.6, 1.0, 1.6, 1.4, bone)
        px(17.2, 1.0, 1.6, 1.4, bone)
        px(16.4, 7.6, 1.6, 1.4, bone)
        px(9.0, 7.6, 1.6, 1.4, bone)

        // Большой череп в центре
        px(11, 2, 5, 4, bone)
        px(11.8, 5.4, 3.4, 1.4, bone.opacity(0.9))
        px(12, 3, 1.2, 1.4, .black)
        px(14, 3, 1.2, 1.4, .black)
        px(13, 4.2, 1, 0.8, .black)
        px(12.4, 3.3, 0.5, 0.6, .inkAmberHi.opacity(0.5 + 0.5 * pulse))
        px(14.4, 3.3, 0.5, 0.6, .inkAmberHi.opacity(0.5 + 0.5 * pulse))
        // Венец из костяных шипов
        px(11.4, 1, 0.6, 1, bone)
        px(13.2, 0.2, 0.8, 1, bone)
        px(15.2, 1, 0.6, 1, bone)

        // Алтарный стол из камня с пеплом
        px(2, 18, 23, 2, stone)
        px(2, 18, 23, 1, bone.opacity(0.35))
        px(2, 19, 23, 1, stoneDark)
        px(3, 20, 21, 3, stoneDark)
        // Трещины на столе
        px(6, 18, 2, 1, stoneDark)
        px(19, 19, 2, 1, .black.opacity(0.45))

        // Пепельный холм и угли
        for i in 0..<5 {
            let w = CGFloat(7 - i)
            px(13 - w / 2, 17.4 - CGFloat(i) * 0.35, w, 0.4, Color.inkDim.opacity(0.55))
        }
        px(11.5, 16.2, 3, 0.8, stoneDark)
        px(12.4, 15.8, 1.2, 0.6, .inkAmber.opacity(0.55 + 0.4 * pulse))
        px(13.6, 16.0, 1, 0.6, .inkRedBright.opacity(0.5 + 0.4 * pulse))

        // Малые черепа на столе
        for cx in [4.0, 7.5, 18.5, 21.0] as [CGFloat] {
            px(cx, 17.2, 2.2, 1.4, bone.opacity(0.85))
            px(cx + 0.4, 17.5, 0.5, 0.5, .black)
            px(cx + 1.3, 17.5, 0.5, 0.5, .black)
        }

        // Ступени с костями
        px(1, 23, 25, 1, stone)
        px(0, 24, 27, 2, stoneDark)
        px(4, 23.4, 2, 0.5, dimBone)
        px(21, 24.4, 2.4, 0.6, dimBone)

        // Свечи из воска на костях
        for (x, base, phase) in [(2.6, 18.0, 0.8), (22.0, 18.0, 2.6)] as [(CGFloat, CGFloat, Double)] {
            px(CGFloat(x), CGFloat(base) - 3, 2.4, 3, Color.inkBone.opacity(0.85))
            px(CGFloat(x), CGFloat(base) - 3, 2.4, 0.7, Color.inkAmber)
            let flick = sin(t * 8 + phase) * 0.5 + 0.5
            px(CGFloat(x) + 0.7, CGFloat(base) - 4.2 - CGFloat(flick) * 0.6, 1, 1.4 + CGFloat(flick) * 0.6, .inkAmber)
            px(CGFloat(x) + 1.0, CGFloat(base) - 4.6 - CGFloat(flick) * 0.6, 0.4, 0.6, .inkAmberHi)
        }

        // Падающий пепел
        for i in 0..<12 {
            let phase = (t * 0.12 + Double(i) * 0.29).truncatingRemainder(dividingBy: 1.0)
            let ax = CGFloat(2.0 + sin(t * 0.4 + Double(i) * 1.9) * 1.5 + Double((i * 7) % 22))
            let ay = CGFloat(phase * 22.0)
            px(ax, ay, 0.55, 0.55, (i % 3 == 0 ? Color.inkAmberHi : Color.inkBone).opacity(0.35 * (1 - phase) + 0.12))
        }
    }

    // MARK: - Ядовитый Шёлк: змеиный алтарь в шёлковых занавесях

    private static func drawVenomSilk(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let dark = Color.inkPanel
        let panel = Color.inkPanelHi
        let silk = Color.inkPurple
        let poison = Color.inkRedBright
        let glow = Color.inkAmberHi
        let pulse = 0.5 + 0.5 * sin(t * 1.8)

        // Чешуйчатая стена
        for y in 3..<19 {
            for x in 5..<22 {
                let pattern = (x + y) % 4
                let color: Color = pattern == 0 ? panel : (pattern == 2 ? dark : panel.opacity(0.85))
                px(CGFloat(x), CGFloat(y), 1, 1, color)
            }
        }
        px(7, 4, 15, 0.8, silk.opacity(0.4))

        // Шёлковые занавеси по краям
        for side in 0..<2 {
            let baseX: CGFloat = side == 0 ? 1.0 : 22.0
            for y in 0..<17 {
                let sway = CGFloat(sin(Double(y) * 0.55 + t * 0.6 + Double(side) * 1.7)) * 0.6
                let x = baseX + sway + (side == 0 ? CGFloat(y) * 0.06 : -CGFloat(y) * 0.06)
                px(x, CGFloat(y), 3.4, 1, silk.opacity(0.85))
                px(x + 0.4, CGFloat(y), 0.6, 1, glow.opacity(0.35))
                px(x + 2.4, CGFloat(y), 0.6, 1, dark.opacity(0.6))
            }
            // Пояс занавеси
            px(baseX - 0.2, 11.5, 3.8, 0.9, glow.opacity(0.75))
            px(baseX + 0.6, 11.8, 2.2, 0.6, dark.opacity(0.7))
        }

        // Паутина в верхних углах
        for i in 0..<5 {
            let d = CGFloat(i) * 1.4 + 0.6
            px(3.4 + d, 0.4, 0.5, 0.5, Color.inkBone.opacity(0.35))
            px(3.4, 0.4 + d, 0.5, 0.5, Color.inkBone.opacity(0.35))
            px(23.0 - d, 0.4, 0.5, 0.5, Color.inkBone.opacity(0.35))
            px(23.0, 0.4 + d, 0.5, 0.5, Color.inkBone.opacity(0.35))
        }

        // Каменная колонна-постамент в центре
        px(11.4, 3, 4.2, 16, panel)
        px(11.4, 3, 0.7, 16, silk.opacity(0.7))
        px(15.0, 3, 0.6, 16, dark)
        px(10.6, 2.4, 5.8, 1.2, silk)
        px(11.0, 2.7, 5, 0.5, glow.opacity(0.4))

        // Змей, обвивающий колонну
        for i in 0..<26 {
            let fi = CGFloat(i)
            let y = 18.4 - fi * 0.52
            let swing = CGFloat(sin(Double(i) * 0.65 + t * 1.1)) * 2.1
            let x = 13.5 + swing
            px(x, y, 1.7, 1.0, poison)
            px(x + 0.3, y, 0.7, 0.5, glow.opacity(0.55 + 0.25 * pulse))
            if i % 4 == 0 {
                px(x + 0.4, y + 0.2, 0.9, 0.4, dark.opacity(0.65))
            }
        }
        // Голова змея наверху колонны
        let headBob = CGFloat(sin(t * 1.8)) * 0.3
        px(12.4, 3.6 + headBob, 3.0, 1.5, poison)
        px(12.0, 4.0 + headBob, 1.2, 0.8, poison)
        px(13.0, 3.9 + headBob, 0.8, 0.8, glow)
        px(13.2, 4.1 + headBob, 0.35, 0.35, .black)
        // Раздвоенный язык
        let tongue = CGFloat(0.8 + 0.6 * sin(t * 4.2))
        px(12.0 - tongue, 4.2 + headBob, tongue, 0.3, Color.inkBone.opacity(0.85))
        px(11.4 - tongue, 4.0 + headBob, 0.5, 0.25, Color.inkBone.opacity(0.7))
        px(11.4 - tongue, 4.45 + headBob, 0.5, 0.25, Color.inkBone.opacity(0.7))

        // Стол алтаря
        px(2, 18, 23, 2, panel)
        px(2, 18, 23, 0.8, silk.opacity(0.9))
        px(2, 19.4, 23, 0.6, dark)
        px(3, 20, 21, 3, dark)
        for x in stride(from: 4, to: 24, by: 4) {
            px(CGFloat(x), 21, 1.4, 0.8, poison.opacity(0.55))
        }

        // Чаша с ядом
        px(11.8, 15.8, 3.2, 0.7, glow)
        px(12.2, 16.5, 2.4, 1.2, glow.opacity(0.75))
        px(12.6, 17.7, 1.6, 0.6, glow.opacity(0.6))
        px(13.0, 15.4, 0.8, 0.6, glow.opacity(0.9))
        // Пузыри яда
        for i in 0..<4 {
            let phase = (t * 0.7 + Double(i) * 0.27).truncatingRemainder(dividingBy: 1.0)
            let bx = CGFloat(12.3 + Double(i) * 0.55)
            let by = CGFloat(17.7 - phase * 2.0)
            px(bx, by, 0.45, 0.45, poison.opacity(0.9 * (1 - phase)))
        }

        // Склянки с зельями
        for (x, color) in [(5.0, poison), (7.4, glow), (19.0, glow), (21.2, poison)] as [(CGFloat, Color)] {
            px(x, 16.6, 1.4, 1.6, color.opacity(0.8))
            px(x + 0.4, 16.0, 0.6, 0.6, Color.inkBone.opacity(0.8))
            px(x + 0.2, 17.0, 0.5, 0.5, Color.inkBone.opacity(0.5))
        }

        // Свечи в шёлковых подсвечниках
        for (x, phase) in [(3.8, 0.4), (22.2, 2.2)] as [(CGFloat, Double)] {
            px(x, 15.4, 2.2, 2.6, panel)
            px(x, 15.4, 2.2, 0.6, silk)
            let flick = sin(t * 8 + phase) * 0.5 + 0.5
            px(x + 0.6, 13.4 - CGFloat(flick) * 0.8, 1.0, 2.0 + CGFloat(flick) * 0.8, poison)
            px(x + 0.9, 13.0 - CGFloat(flick) * 0.8, 0.4, 0.9, glow)
        }

        // Ступени
        px(1, 23, 25, 1, panel)
        px(0, 24, 27, 2, dark)
        px(9, 23.2, 9, 0.6, silk.opacity(0.35))

        // Парящие искры яда
        for i in 0..<8 {
            let phase = (t * 0.3 + Double(i) * 0.31).truncatingRemainder(dividingBy: 1.0)
            let sx = CGFloat(6.0 + Double((i * 5) % 16)) + CGFloat(sin(t + Double(i)) * 0.7)
            let sy = CGFloat(17.0 - phase * 12.0)
            px(sx, sy, 0.5, 0.5, poison.opacity(0.6 * (1 - phase)))
        }
    }

    // MARK: - Ледяной Обелиск: кристальный обелиск среди льда

    private static func drawFrostObelisk(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let dark = Color.inkPanel
        let iceDark = Color.inkPurple.opacity(0.55)
        let iceLit = Color.inkAmberHi
        let bone = Color.inkBone
        let pulse = 0.5 + 0.5 * sin(t * 1.5)

        // Морозная стена с диагональными гранями
        for y in 2..<20 {
            for x in 3..<24 {
                let diag = (x + y) % 6
                let color: Color = diag == 0 ? iceDark : (diag == 3 ? dark.opacity(0.9) : dark.opacity(0.75))
                px(CGFloat(x), CGFloat(y), 1, 1, color)
            }
        }
        // Блики инея на стене
        for i in 0..<14 {
            let ix = CGFloat(4 + (i * 7) % 18)
            let iy = CGFloat(3 + (i * 5) % 15)
            let tw = 0.4 + 0.6 * (0.5 + 0.5 * sin(t * 1.2 + Double(i)))
            px(ix, iy, 0.5, 0.5, bone.opacity(0.35 * tw))
        }

        // Сосульки сверху
        for (x, len) in [(4.0, 4.0), (8.0, 2.6), (18.0, 3.4), (22.0, 5.0)] as [(CGFloat, CGFloat)] {
            px(x, 0, 1.4, len, iceLit.opacity(0.75))
            px(x + 0.3, 0, 0.5, len * 0.6, bone.opacity(0.8))
            px(x, len, 1.4, 0.5, iceDark)
        }

        // Обелиск: ступенчатая сужающаяся глыба
        let obeliskRows: [(y: Int, x: CGFloat, w: CGFloat)] = [
            (2, 12.5, 2.0), (3, 12.2, 2.6), (4, 11.8, 3.4), (5, 11.4, 4.2),
            (6, 11.0, 5.0), (7, 10.8, 5.4), (8, 10.6, 5.8), (9, 10.4, 6.2),
            (10, 10.2, 6.6), (11, 10.2, 6.6), (12, 10.2, 6.6), (13, 10.2, 6.6),
            (14, 10.0, 7.0), (15, 10.0, 7.0), (16, 9.8, 7.4), (17, 9.8, 7.4),
            (18, 9.6, 7.8), (19, 9.4, 8.2),
        ]
        for row in obeliskRows {
            let x = row.x
            let w = row.w
            px(x, CGFloat(row.y), w, 1, iceDark)
            px(x, CGFloat(row.y), 0.6, 1, iceLit.opacity(0.85))
            px(x + w - 0.6, CGFloat(row.y), 0.6, 1, Color.inkBackground.opacity(0.45))
            px(x + w * 0.45, CGFloat(row.y), 0.5, 1, bone.opacity(0.25))
        }
        // Вершина-кристалл
        px(12.8, 1.2, 1.4, 0.8, iceLit.opacity(0.9))
        px(13.2, 0.4, 0.6, 0.8, bone.opacity(0.9))

        // Светящиеся руны на обелиске
        let runeRows: [Int] = [7, 11, 15]
        for (idx, ry) in runeRows.enumerated() {
            let alpha = 0.45 + 0.45 * (0.5 + 0.5 * sin(t * 1.6 + Double(idx) * 1.3))
            let cx: CGFloat = 13.5
            px(cx - 1.2, CGFloat(ry), 2.4, 0.5, iceLit.opacity(alpha))
            px(cx - 0.25, CGFloat(ry) - 0.8, 0.5, 2.0, iceLit.opacity(alpha))
            if idx == 1 {
                px(cx - 1.6, CGFloat(ry) + 0.4, 0.7, 0.5, bone.opacity(alpha))
                px(cx + 0.9, CGFloat(ry) + 0.4, 0.7, 0.5, bone.opacity(alpha))
            }
        }

        // Ледяные шпили у подножия
        let shards: [(x: CGFloat, h: CGFloat)] = [
            (1.6, 5.0), (3.6, 3.2), (5.6, 2.2), (20.8, 2.8), (22.4, 4.4), (24.0, 2.6),
        ]
        for shard in shards {
            let x = shard.x
            let h = shard.h
            let baseY: CGFloat = 20.0
            px(x + 0.6, baseY - h, 0.8, h, iceDark)
            px(x + 0.6, baseY - h, 0.3, h, iceLit.opacity(0.8))
            px(x + 0.9, baseY - h * 0.6, 0.5, h * 0.6, iceDark.opacity(0.8))
        }

        // Ледяной стол-постамент
        px(4, 19, 19, 2, iceDark)
        px(4, 19, 19, 0.7, bone.opacity(0.65))
        px(4, 20.4, 19, 0.6, dark)
        px(6, 18.4, 15, 0.6, bone.opacity(0.45))
        px(5, 21, 17, 2, dark)
        px(3, 23, 21, 1, iceDark.opacity(0.85))
        px(2, 24, 23, 2, dark)
        // Снежные шапки на ступенях
        px(5, 22.7, 3, 0.4, bone.opacity(0.55))
        px(17, 22.7, 4, 0.4, bone.opacity(0.55))

        // Снегопад
        for i in 0..<16 {
            let fx = CGFloat((i * 37) % 100) / 100.0
            let phase = (t * (0.10 + Double(i % 3) * 0.03) + Double(i) * 0.17).truncatingRemainder(dividingBy: 1.0)
            let sx = fx * 25.0 + CGFloat(sin(t * 0.7 + Double(i) * 1.3)) * 1.2
            let sy = CGFloat(phase * 24.0)
            let size: CGFloat = i % 4 == 0 ? 0.7 : 0.45
            px(sx, sy, size, size, bone.opacity(0.55 * (1 - phase * 0.5)))
        }
    }

    // MARK: - Золотая Орда: золотой идол, знамёна и сокровища

    private static func drawGoldenHorde(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let dark = Color.inkPanel
        let panel = Color.inkPanelHi
        let gold = Color.inkAmber
        let goldHi = Color.inkAmberHi
        let red = Color.inkRedBright
        let bone = Color.inkBone
        let pulse = 0.5 + 0.5 * sin(t * 1.7)

        // Стена с золотыми поясами
        for y in 0..<19 {
            for x in 2..<25 {
                px(CGFloat(x), CGFloat(y), 0.5, 1, panel.opacity(0.9))
            }
        }
        px(2, 1.2, 23, 0.8, gold.opacity(0.75))
        px(2, 9.6, 23, 0.7, gold.opacity(0.6))
        for x in stride(from: 3, to: 24, by: 2) {
            px(CGFloat(x), 1.4, 0.8, 0.5, dark.opacity(0.8))
            px(CGFloat(x), 9.8, 0.8, 0.4, dark.opacity(0.8))
        }

        // Лучи-солнце за идолом
        for i in 0..<12 {
            let ang = Double(i) / 12.0 * Double.pi * 2.0 + t * 0.12
            let len: CGFloat = 8.4 + CGFloat(sin(t * 1.1 + Double(i) * 0.6)) * 0.7
            let steps = 14
            for s in 0..<steps {
                let rr = 3.0 + (len - 3.0) * CGFloat(s) / CGFloat(steps - 1)
                let x = 13.5 + CGFloat(cos(ang)) * rr
                let y = 9.0 + CGFloat(sin(ang)) * rr * 0.85
                if x > 3.0 && x < 24.0 && y > 2.0 && y < 17.5 {
                    px(x, y, 0.45, 0.45, gold.opacity(0.14 + 0.10 * pulse))
                }
            }
        }

        // Знамёна на колоннах
        for side in 0..<2 {
            let bx: CGFloat = side == 0 ? 2.6 : 21.6
            px(bx, 0, 0.8, 15, panel)
            px(bx + (side == 0 ? 0.8 : -2.4), 0.8, 2.4, 8.6, red.opacity(0.85))
            px(bx + (side == 0 ? 0.8 : -2.4), 8.6, 2.4, 0.6, gold)
            px(bx + (side == 0 ? 0.8 : -2.4), 0.8, 0.5, 8.6, goldHi.opacity(0.55))
            // Череп на знамени
            let sx = bx + (side == 0 ? 1.4 : -1.8)
            px(sx, 3.6, 1.4, 1.2, bone.opacity(0.9))
            px(sx + 0.3, 3.9, 0.35, 0.35, .black)
            px(sx + 0.85, 3.9, 0.35, 0.35, .black)
        }

        // Золотой идол-тотем в центре
        // Корона
        for i in 0..<5 {
            let cx = 11.4 + CGFloat(i) * 1.1
            let tall: CGFloat = i % 2 == 0 ? 1.5 : 1.0
            px(cx, 3.4 - tall + 1.0, 0.9, tall + 0.6, goldHi)
        }
        px(11.0, 4.2, 5.6, 0.9, gold)
        px(11.4, 4.4, 4.8, 0.4, goldHi.opacity(0.8))
        // Голова и лик
        px(11.4, 5.2, 4.8, 3.6, gold)
        px(11.8, 5.6, 0.7, 2.6, goldHi.opacity(0.7))
        px(15.0, 5.6, 0.7, 2.6, dark.opacity(0.5))
        px(12.2, 6.2, 1.0, 1.0, red.opacity(0.55 + 0.45 * pulse))
        px(14.4, 6.2, 1.0, 1.0, red.opacity(0.55 + 0.45 * pulse))
        px(12.4, 6.4, 0.4, 0.4, goldHi)
        px(14.6, 6.4, 0.4, 0.4, goldHi)
        px(13.0, 7.6, 1.2, 0.5, dark.opacity(0.75))
        // Тело-доспех
        px(11.0, 8.8, 5.6, 4.6, gold)
        px(11.0, 8.8, 0.7, 4.6, goldHi.opacity(0.75))
        px(15.9, 8.8, 0.7, 4.6, dark.opacity(0.45))
        // Чеканка на доспехе
        for ry in [9.6, 10.8, 12.0] as [CGFloat] {
            px(11.8, ry, 4.0, 0.4, dark.opacity(0.5))
            px(13.4, ry - 0.2, 0.8, 0.8, goldHi.opacity(0.75))
        }
        // Руки с чашей
        px(9.6, 10.2, 1.6, 1.0, gold)
        px(16.4, 10.2, 1.6, 1.0, gold)
        px(12.4, 12.8, 2.8, 1.0, goldHi.opacity(0.85))
        px(12.9, 12.3, 1.8, 0.6, gold)
        // Пьедестал-ступени
        px(9.8, 13.6, 7.4, 1.6, gold)
        px(9.8, 13.6, 7.4, 0.5, goldHi.opacity(0.75))
        px(8.6, 15.2, 9.8, 1.6, panel)
        px(8.6, 15.2, 9.8, 0.5, gold.opacity(0.8))
        px(8.0, 16.8, 11.0, 1.4, dark)
        px(8.0, 16.8, 11.0, 0.4, gold.opacity(0.55))

        // Алтарный стол из золота
        px(2, 18.6, 23, 2, panel)
        px(2, 18.6, 23, 0.7, gold)
        px(2, 20.4, 23, 0.5, dark)
        px(3, 21, 21, 2.4, dark)
        for x in stride(from: 4, to: 24, by: 3) {
            px(CGFloat(x), 21.4, 0.8, 0.8, gold.opacity(0.8))
        }
        px(11, 18.8, 5, 0.5, goldHi.opacity(0.65 + 0.25 * pulse))

        // Горы золота по бокам
        for side in 0..<2 {
            let bx: CGFloat = side == 0 ? 3.2 : 19.4
            for row in 0..<4 {
                let w = CGFloat(4.4 - Double(row) * 0.9)
                let x = bx + (side == 0 ? CGFloat(row) * 0.4 : (4.4 - w) - CGFloat(row) * 0.4)
                px(x, 17.3 - CGFloat(row) * 0.8, w, 0.8, row % 2 == 0 ? gold : goldHi.opacity(0.85))
            }
            // Монеты
            for i in 0..<5 {
                let mx = bx + CGFloat((i * 3) % 4)
                let my = 16.4 + CGFloat((i * 2) % 2) * 0.7
                let tw = 0.5 + 0.5 * sin(t * 2.0 + Double(i) + Double(side))
                px(mx, my, 0.7, 0.5, goldHi.opacity(0.5 + 0.5 * tw))
            }
        }

        // Чаши-бразиры на колоннах
        for (x, phase) in [(3.6, 0.3), (21.8, 2.4)] as [(CGFloat, Double)] {
            px(x, 15.2, 2.4, 1.2, dark)
            px(x, 15.2, 2.4, 0.5, gold)
            let flick = sin(t * 9 + phase) * 0.5 + 0.5
            px(x + 0.7, 13.6 - CGFloat(flick) * 0.8, 1.0, 1.6 + CGFloat(flick) * 0.8, gold)
            px(x + 1.0, 13.2 - CGFloat(flick) * 0.8, 0.4, 0.8, goldHi)
            px(x + 0.5, 14.1, 1.4, 0.4, red.opacity(0.55))
        }

        // Ступени
        px(1, 23.4, 25, 0.9, panel)
        px(0, 24.3, 27, 1.8, dark)
        px(10, 23.6, 7, 0.5, gold.opacity(0.5))

        // Золотые искры
        for i in 0..<9 {
            let phase = (t * 0.4 + Double(i) * 0.3).truncatingRemainder(dividingBy: 1.0)
            let sx = CGFloat(5.0 + Double((i * 5) % 17)) + CGFloat(sin(t + Double(i)) * 0.6)
            let sy = CGFloat(18.0 - phase * 11.0)
            px(sx, sy, 0.5, 0.5, goldHi.opacity(0.7 * (1 - phase)))
        }
    }

    // MARK: - Кровавая Луна: алтарь под багровым затмением

    private static func drawBloodMoon(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let dark = Color.inkPanel
        let panel = Color.inkPanelHi
        let stone = Color.inkPurple
        let bone = Color.inkBone
        let red = Color.inkRed
        let redHi = Color.inkRedBright
        let silver = Color.inkAmber
        let silverHi = Color.inkAmberHi
        let pulse = 0.5 + 0.5 * sin(t * 1.4)

        // Ночное небо
        for y in 0..<18 {
            for x in 0..<27 {
                px(CGFloat(x), CGFloat(y), 1, 1,
                   (x * 7 + y * 13) % 11 == 0 ? panel.opacity(0.35) : dark.opacity(0.88))
            }
        }
        for i in 0..<18 {
            let sx = CGFloat((i * 7 + 3) % 26)
            let sy = CGFloat((i * 5 + 1) % 12)
            let tw = 0.4 + 0.6 * (0.5 + 0.5 * sin(t * 1.7 + Double(i)))
            px(sx, sy, 0.4, 0.4, bone.opacity(0.35 * tw))
        }

        // Кровавая луна с затмением
        let cx = 13.5, cy = 6.0, r = 4.6
        for gy in 1..<12 {
            for gx in 8..<20 {
                let dx = Double(gx) + 0.5 - cx
                let dy = Double(gy) + 0.5 - cy
                let dist = hypot(dx, dy)
                if dist < r {
                    px(CGFloat(gx), CGFloat(gy), 1, 1,
                       dist < r - 1.0 ? red.opacity(0.65 + 0.2 * pulse) : redHi.opacity(0.85))
                } else if dist < r + 1.2 && (gx + gy) % 2 == 0 {
                    px(CGFloat(gx), CGFloat(gy), 1, 1, red.opacity(0.22 + 0.14 * pulse))
                }
            }
        }
        for gy in 2..<10 {
            for gx in 9..<18 {
                let dx = Double(gx) + 0.5 - (cx - 1.5)
                let dy = Double(gy) + 0.5 - (cy - 0.7)
                if hypot(dx, dy) < 3.2 {
                    px(CGFloat(gx), CGFloat(gy), 1, 1, dark.opacity(0.84))
                }
            }
        }

        // Колонны со знамёнами
        for side in 0..<2 {
            let bx: CGFloat = side == 0 ? 1.4 : 23.6
            for y in 7..<18 {
                px(bx, CGFloat(y), 2, 1, y % 4 == 0 ? stone : panel)
            }
            px(bx - 0.6, 6.4, 3.2, 0.8, silver.opacity(0.8))
            px(bx - 0.4, 17.6, 2.8, 0.7, dark)
            let fx = side == 0 ? bx + 2.1 : bx - 1.6
            px(fx, 7.6, 1.5, 7, red.opacity(0.8))
            px(fx + 0.35, 7.6, 0.4, 7, redHi.opacity(0.45))
            px(fx, 14.4, 1.5, 0.4, silver)
            px(fx + 0.55, 8.9, 0.7, 0.7, silverHi)
            px(fx + 0.75, 8.5, 0.35, 2.0, silverHi)
            px(fx + 0.25, 9.5, 0.5, 0.7, silverHi)
        }

        // Алтарь
        px(4, 17, 19, 2, panel)
        px(4, 17, 19, 0.6, silver.opacity(0.75))
        px(4, 18.6, 19, 0.7, dark)
        px(5, 19.6, 17, 2.6, dark)
        for i in 0..<5 {
            let fx = CGFloat(7.0 + Double(i) * 3.1)
            px(fx, 20.5, 1.3, 1.3, i < 3 ? silver.opacity(0.55) : stone)
            if i == 2 { px(fx, 20.5, 0.5, 1.3, dark) }
        }

        // Чаша и череп
        px(12.6, 16.3, 2.0, 0.8, silverHi)
        px(13.0, 17.1, 1.0, 0.6, silver)
        px(12.2, 17.6, 2.6, 0.5, silver.opacity(0.8))
        px(12.75, 16.0, 0.35, 0.4, redHi.opacity(0.7 + 0.3 * pulse))
        px(6.2, 16.2, 2.2, 1.5, bone.opacity(0.9))
        px(6.6, 16.5, 0.4, 0.4, dark)
        px(7.6, 16.5, 0.4, 0.4, dark)
        px(7.0, 17.0, 0.6, 0.3, dark.opacity(0.7))

        // Свечи
        for (cx, base, phase) in [(4.0, 17.0, 0.4), (9.0, 17.0, 1.6),
                                  (18.2, 17.0, 2.8), (22.6, 17.0, 4.0)] as [(CGFloat, CGFloat, Double)] {
            let flick = sin(t * 8 + phase) * 0.5 + 0.5
            px(cx, base - 2.4, 1.8, 2.4, bone.opacity(0.85))
            px(cx, base - 2.4, 1.8, 0.4, silver.opacity(0.6))
            px(cx + 0.5, base - 3.4 - CGFloat(flick) * 0.7, 0.8, 1.2 + CGFloat(flick) * 0.7, redHi)
            px(cx + 0.7, base - 3.7 - CGFloat(flick) * 0.7, 0.4, 0.6, silverHi)
        }

        // Кровавые потёки и ступени
        px(11.0, 19.0, 0.5, 2.2, red.opacity(0.6))
        px(15.6, 19.0, 0.4, 1.6, red.opacity(0.5))
        px(2, 22.2, 23, 1, panel)
        px(0.5, 23.2, 26, 2, dark)
        px(9.5, 22.3, 8, 0.5, red.opacity(0.35))

        // Парящие лепестки и искры
        for i in 0..<8 {
            let phase = (t * 0.22 + Double(i) * 0.31).truncatingRemainder(dividingBy: 1.0)
            let sx = CGFloat(6.0 + Double((i * 5) % 15)) + CGFloat(sin(t + Double(i)) * 0.7)
            let sy = CGFloat(16.5 - phase * 9.0)
            px(sx, sy, 0.45, 0.45, (i % 2 == 0 ? redHi : silverHi).opacity(0.55 * (1 - phase)))
        }
    }

    // MARK: - Пламенная Кузня: алтарь-горн с наковальней

    private static func drawEmberForge(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let dark = Color.inkPanel
        let panel = Color.inkPanelHi
        let brick = Color.inkPurple
        let ember = Color.inkRed
        let hot = Color.inkRedBright
        let gold = Color.inkAmber
        let goldHi = Color.inkAmberHi
        let bone = Color.inkBone
        let pulse = 0.5 + 0.5 * sin(t * 1.8)

        // Кирпичная стена кузни
        for y in 3..<18 {
            for x in 2..<25 {
                let mortar = y % 3 == 0 || (x + (y % 2) * 2) % 5 == 0
                px(CGFloat(x), CGFloat(y), 1, 1, mortar ? dark : panel)
            }
        }

        // Топка-арка с углями
        for y in 7..<18 {
            for x in 8..<19 {
                let dx = abs(Double(x) + 0.5 - 13.5)
                let inside = y >= 11 || (y >= 9 && dx <= 3.2) || (y == 8 && dx <= 2.0)
                if inside {
                    let d = dx / 5.5 + abs(Double(y) - 15.5) / 9.0
                    let color: Color = d < 0.36 ? goldHi.opacity(0.85 + 0.15 * pulse)
                        : d < 0.62 ? gold : d < 0.84 ? hot : ember
                    px(CGFloat(x), CGFloat(y), 1, 1, color.opacity(d < 0.5 ? 0.9 : 0.72))
                }
            }
        }
        // Языки пламени в горне
        for i in 0..<6 {
            let fx = 9.6 + Double(i) * 1.5
            let flick = sin(t * 7.5 + Double(i) * 1.3) * 0.5 + 0.5
            let fh = CGFloat(1.6 + flick * 2.4)
            px(CGFloat(fx), 16.4 - fh, 0.8, fh, goldHi.opacity(0.75))
            px(CGFloat(fx) + 0.2, 16.6 - fh * 0.6, 0.4, fh * 0.6, bone.opacity(0.65))
        }
        // Рогатая железная личина над горном
        px(11.4, 5.4, 4.2, 2.0, brick)
        px(10.2, 5.0, 1.4, 1.6, brick)
        px(15.4, 5.0, 1.4, 1.6, brick)
        px(9.0, 4.2, 1.6, 1.2, brick)
        px(16.4, 4.2, 1.6, 1.2, brick)
        px(12.0, 6.0, 0.9, 0.7, hot.opacity(0.65 + 0.35 * pulse))
        px(14.1, 6.0, 0.9, 0.7, hot.opacity(0.65 + 0.35 * pulse))
        px(13.1, 7.0, 0.9, 0.4, gold)

        // Цепи по бокам горна
        for side in 0..<2 {
            let cx: CGFloat = side == 0 ? 6.3 : 20.2
            for y in 4..<17 {
                let off: CGFloat = y % 2 == 0 ? 0 : 0.4
                px(side == 0 ? cx + off : cx - off, CGFloat(y), 0.7, 0.7, Color.inkDim.opacity(0.8))
            }
        }

        // Наковальня и раскалённая заготовка
        px(10.6, 16.9, 5.6, 0.7, bone.opacity(0.7))
        px(10.2, 17.6, 6.2, 1.1, Color.inkBone.opacity(0.55))
        px(11.2, 18.7, 4.2, 1.6, brick)
        px(12.0, 20.3, 2.6, 0.8, dark)
        px(11.0, 16.1, 4.6, 0.7, gold.opacity(0.85 + 0.15 * pulse))
        px(12.0, 15.8, 2.6, 0.4, goldHi.opacity(0.9))
        // Молот у наковальни
        px(18.8, 13.8, 0.7, 5.4, Color.inkDim.opacity(0.9))
        px(17.6, 13.2, 3.0, 1.4, bone.opacity(0.75))
        px(17.6, 13.2, 3.0, 0.4, bone.opacity(0.9))

        // Стол-подставка и угли
        px(2.4, 18.2, 3.6, 2.4, panel)
        px(2.4, 18.2, 3.6, 0.5, brick)
        for i in 0..<5 {
            px(2.8 + Double(i) * 0.6, 17.4 - Double(i % 2) * 0.4, 0.7, 0.6, i % 2 == 0 ? ember : hot.opacity(0.85))
        }
        px(20.4, 18.2, 3.6, 2.4, panel)
        px(20.4, 18.4, 3.6, 0.5, hot.opacity(0.65))

        // Бразиры-свечи по краям
        for (x, phase) in [(3.0, 0.7), (22.8, 2.5)] as [(CGFloat, Double)] {
            let flick = sin(t * 9 + phase) * 0.5 + 0.5
            px(x, 14.8, 1.6, 2.2, dark)
            px(x, 14.8, 1.6, 0.4, gold)
            px(x + 0.4, 13.2 - CGFloat(flick) * 0.8, 0.8, 1.6 + CGFloat(flick) * 0.8, hot)
            px(x + 0.6, 12.8 - CGFloat(flick) * 0.8, 0.35, 0.8, goldHi)
        }

        // Ступени и расплавленный металл
        px(1.4, 22.4, 24.2, 0.9, panel)
        px(0.4, 23.4, 26.2, 1.8, dark)
        for x in 3..<24 where (x * 5 + 3) % 7 == 0 {
            px(CGFloat(x), 23.7, 1.6, 0.35, hot.opacity(0.55 + 0.25 * pulse))
        }

        // Искры
        for i in 0..<12 {
            let phase = (t * 0.35 + Double(i) * 0.23).truncatingRemainder(dividingBy: 1.0)
            let sx = CGFloat(8.0 + Double((i * 7) % 12)) + CGFloat(sin(t * 1.2 + Double(i)) * 0.8)
            let sy = CGFloat(16.8 - phase * 13.0)
            px(sx, sy, 0.4, 0.4, (i % 3 == 0 ? goldHi : hot).opacity(0.7 * (1 - phase)))
        }
    }

    // MARK: - Бездна: алтарь с порталом-глазом

    private static func drawAbyssVoid(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let dark = Color.inkPanel
        let panel = Color.inkPanelHi
        let void = Color.inkPurple
        let magenta = Color.inkRed
        let violet = Color.inkRedBright
        let cyan = Color.inkAmber
        let cyanHi = Color.inkAmberHi
        let bone = Color.inkBone
        let pulse = 0.5 + 0.5 * sin(t * 1.3)

        // Космическая пустота
        for y in 0..<18 {
            for x in 0..<27 {
                let band = (x + y) % 9
                px(CGFloat(x), CGFloat(y), 1, 1,
                   band == 0 ? void.opacity(0.30) : dark.opacity(0.92))
            }
        }
        for i in 0..<20 {
            let sx = CGFloat((i * 11 + 3) % 26)
            let sy = CGFloat((i * 7 + 2) % 17)
            let tw = 0.35 + 0.65 * (0.5 + 0.5 * sin(t * 1.5 + Double(i)))
            px(sx, sy, 0.35, 0.35, bone.opacity(0.35 * tw))
        }

        // Огромный глаз-портал
        let cx = 13.5, cy = 8.0
        for gy in 2..<15 {
            for gx in 7..<20 {
                let dx = (Double(gx) + 0.5 - cx) / 6.2
                let dy = (Double(gy) + 0.5 - cy) / 4.0
                let d = sqrt(dx * dx + dy * dy)
                if d < 1.0 {
                    if d > 0.86 {
                        px(CGFloat(gx), CGFloat(gy), 1, 1, violet.opacity(0.85))
                    } else if d > 0.66 {
                        px(CGFloat(gx), CGFloat(gy), 1, 1, void.opacity(0.85))
                    } else if d > 0.46 {
                        px(CGFloat(gx), CGFloat(gy), 1, 1, magenta.opacity(0.55 + 0.15 * pulse))
                    } else {
                        px(CGFloat(gx), CGFloat(gy), 1, 1, bone.opacity(0.85))
                    }
                } else if d < 1.16 && (gx + gy) % 2 == 0 {
                    px(CGFloat(gx), CGFloat(gy), 1, 1, violet.opacity(0.22 + 0.16 * pulse))
                }
            }
        }
        // Зрачок-щель и блик
        for y in 5..<11 {
            let w = 0.9 - abs(Double(y) - 8.0) * 0.14
            px(cx - CGFloat(w) / 2, CGFloat(y), CGFloat(max(0.15, w)), 1, dark.opacity(0.95))
        }
        px(11.6, 6.2, 1.0, 0.8, cyanHi.opacity(0.85))

        // Щупальца из углов
        for side in 0..<2 {
            for i in 0..<22 {
                let fi = CGFloat(i)
                let sway = CGFloat(sin(t * 0.8 + Double(i) * 0.35 + Double(side) * 2.0)) * 1.2
                let baseX: CGFloat = side == 0 ? 0.5 : 25.5
                let x = baseX + (side == 0 ? fi * 0.33 : -fi * 0.33) + sway
                let y = 23.0 - fi * 0.72 - CGFloat(sin(Double(i) * 0.4)) * 0.5
                px(x, y, 1.1, 0.85, i % 3 == 0 ? magenta : void)
                if i % 5 == 0 {
                    px(x + 0.3, y + 0.2, 0.45, 0.45, violet.opacity(0.8))
                }
            }
        }

        // Парящие обелиски
        for (bx, by) in [(3.4, 6.0), (21.4, 5.4)] as [(CGFloat, CGFloat)] {
            let bob = CGFloat(sin(t * 1.1 + Double(bx))) * 0.3
            px(bx, by + bob, 2.2, 5.4, panel)
            px(bx + 0.4, by + bob + 0.3, 0.5, 4.8, void.opacity(0.85))
            px(bx + 0.8, by + bob + 1.6, 0.5, 0.5, cyan.opacity(0.8 + 0.2 * pulse))
            px(bx, by + bob + 2.6, 2.2, 0.35, violet.opacity(0.6))
        }

        // Алтарный стол с глазом-сферой
        px(4, 17.2, 19, 2.0, panel)
        px(4, 17.2, 19, 0.55, violet.opacity(0.75))
        px(4, 18.8, 19, 0.65, dark)
        px(5.2, 19.8, 16.6, 2.4, dark)
        for i in 0..<5 {
            px(6.2 + Double(i) * 3.2, 20.5, 1.4, 0.55, cyan.opacity(0.45 + 0.25 * pulse))
        }
        // Сфера-глаз на алтаре
        px(11.6, 15.2, 3.8, 2.0, void)
        px(12.0, 15.0, 3.0, 0.5, violet)
        px(12.4, 15.6, 2.2, 1.2, bone.opacity(0.9))
        px(13.2, 15.6, 0.8, 1.2, dark)
        px(12.6, 15.7, 0.4, 0.4, cyanHi)
        // Свечи с фиолетовым пламенем
        for (cx, base, phase) in [(4.0, 17.0, 0.3), (8.4, 17.0, 1.9),
                                  (18.6, 17.0, 3.1), (22.6, 17.0, 4.5)] as [(CGFloat, CGFloat, Double)] {
            let flick = sin(t * 8 + phase) * 0.5 + 0.5
            px(cx, base - 2.2, 1.7, 2.2, bone.opacity(0.8))
            px(cx + 0.45, base - 3.3 - CGFloat(flick) * 0.7, 0.8, 1.2 + CGFloat(flick) * 0.7, violet)
            px(cx + 0.65, base - 3.6 - CGFloat(flick) * 0.7, 0.35, 0.6, cyanHi)
        }

        // Ступени с рябью пустоты
        px(2, 22.2, 23, 0.9, panel)
        px(0.5, 23.2, 26, 2, dark)
        for r in 0..<3 {
            let w = CGFloat(4 + r * 3) + CGFloat(sin(t * 1.6 + Double(r)) * 0.6)
            px(13.5 - w / 2, 23.9 + CGFloat(r) * 0.4, w, 0.28, void.opacity(0.55 - Double(r) * 0.12))
        }

        // Парящие осколки
        for i in 0..<9 {
            let phase = (t * 0.2 + Double(i) * 0.29).truncatingRemainder(dividingBy: 1.0)
            let sx = CGFloat(4.0 + Double((i * 7) % 19)) + CGFloat(sin(t + Double(i)) * 1.0)
            let sy = CGFloat(17.0 - phase * 10.0)
            px(sx, sy, 0.35, 0.8, (i % 2 == 0 ? violet : cyan).opacity(0.5 * (1 - phase)))
        }
    }

    // MARK: - Чумной Сад: заросший алтарь с маской-клювом

    private static func drawPlagueGarden(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let dark = Color.inkPanel
        let panel = Color.inkPanelHi
        let moss = Color.inkPurple
        let bile = Color.inkRedBright
        let yellow = Color.inkAmber
        let pale = Color.inkAmberHi
        let bone = Color.inkBone
        let pulse = 0.5 + 0.5 * sin(t * 1.3)

        // Каменная стена руин
        for y in 2..<18 {
            for x in 1..<26 {
                let crack = (x * 7 + y * 13) % 17 == 0
                let mossy = (x * 3 + y * 5) % 13 == 0
                let color: Color = crack ? dark : mossy ? moss.opacity(0.55) : panel
                px(CGFloat(x), CGFloat(y), 1, 1, color)
            }
        }

        // Готическая арка с окном
        for y in 6..<18 {
            let half = max(0, 5.0 - abs(Double(y) - 11.0) * 0.45)
            for x in 8..<19 {
                let dx = abs(Double(x) + 0.5 - 13.5)
                if dx > half && dx < half + 1.4 {
                    px(CGFloat(x), CGFloat(y), 1, 1, dx > half + 0.8 ? dark : moss.opacity(0.7))
                } else if dx <= half {
                    px(CGFloat(x), CGFloat(y), 1, 1, dark.opacity(0.75))
                }
            }
        }
        // Тусклое окно за алтарём
        px(11.2, 8.6, 4.6, 5.0, bile.opacity(0.12 + 0.06 * pulse))
        px(12.9, 9.2, 1.2, 4.0, pale.opacity(0.35 + 0.15 * pulse))
        px(11.8, 10.2, 3.4, 1.0, pale.opacity(0.25))

        // Свисающие корни и лианы
        for i in 0..<10 {
            let vx = CGFloat(2.0 + Double(i) * 2.5)
            let sway = CGFloat(sin(t * 0.7 + Double(i) * 0.8)) * 0.35
            let len = CGFloat(2.0 + Double((i * 3) % 4) * 0.8)
            for j in 0..<Int(len * 2) {
                px(vx + sway * CGFloat(j) / 8.0, CGFloat(j) * 0.5, 0.45, 0.5,
                   (i % 3 == 0 ? bile : moss).opacity(0.7))
            }
        }

        // Каменный алтарь, поросший мхом
        px(4, 17, 19, 2, panel)
        px(4, 17, 19, 0.6, moss.opacity(0.75))
        px(4, 18.6, 19, 0.7, dark)
        px(5, 19.5, 17, 2.6, dark)
        for i in 0..<9 {
            px(CGFloat(5.0 + Double(i) * 1.9), 18.8, 1.2, 0.35, bile.opacity(0.55))
        }

        // Маска чумного доктора с клювом
        px(11.8, 14.4, 3.6, 2.4, pale.opacity(0.85))
        px(12.2, 14.0, 2.8, 0.6, pale.opacity(0.9))
        px(14.4, 15.2, 1.8, 0.9, pale.opacity(0.8))
        px(15.6, 15.6, 0.9, 0.6, pale.opacity(0.7))
        px(12.6, 15.0, 0.8, 0.8, dark)
        px(13.0, 15.2, 0.35, 0.35, bile.opacity(0.75 + 0.25 * pulse))
        px(11.4, 14.0, 2.2, 0.5, dark.opacity(0.7))
        px(15.2, 15.4, 1.1, 0.25, dark.opacity(0.6))

        // Свечи с чахлым пламенем
        for (cx, base, phase) in [(4.2, 17.0, 0.6), (8.4, 17.0, 2.0),
                                  (18.3, 17.0, 3.4), (22.4, 17.0, 4.7)] as [(CGFloat, CGFloat, Double)] {
            let flick = sin(t * 7 + phase) * 0.5 + 0.5
            px(cx, base - 2.0, 1.6, 2.0, bone.opacity(0.75))
            px(cx + 0.2, base - 1.8, 0.4, 1.2, yellow.opacity(0.5))
            px(cx + 0.4, base - 2.9 - CGFloat(flick) * 0.5, 0.8, 1.0 + CGFloat(flick) * 0.5, bile)
            px(cx + 0.6, base - 3.1 - CGFloat(flick) * 0.5, 0.35, 0.5, pale)
        }

        // Грибы и споры у подножия
        for (mx, my) in [(6.0, 17.2), (8.7, 17.4), (19.0, 17.3), (21.0, 17.2)] as [(CGFloat, CGFloat)] {
            px(mx, my - 0.9, 0.45, 0.9, bone.opacity(0.65))
            px(mx - 0.35, my - 1.25, 1.15, 0.45, bile.opacity(0.75))
            px(mx - 0.05, my - 1.45, 0.55, 0.25, pale.opacity(0.6))
        }

        // Подвесная клетка-кадило справа
        px(21.8, 8.2, 0.35, 2.8, Color.inkDim.opacity(0.8))
        px(20.9, 10.8, 2.3, 2.0, dark)
        for x in 0..<3 {
            px(21.0 + CGFloat(x) * 0.8, 10.9, 0.25, 1.8, bone.opacity(0.45))
        }
        px(21.4, 12.4, 1.2, 0.5, bile.opacity(0.55 + 0.3 * pulse))

        // Пол и ступени, заросшие мхом
        px(1.8, 22.2, 23.4, 0.9, panel)
        px(0.5, 23.2, 26, 2, dark)
        for x in stride(from: 2.0, to: 25.0, by: 2.6) {
            px(CGFloat(x), 22.7, 1.2, 0.3, bile.opacity(0.4))
        }

        // Споры в воздухе
        for i in 0..<12 {
            let phase = (t * 0.18 + Double(i) * 0.27).truncatingRemainder(dividingBy: 1.0)
            let sx = CGFloat(3.0 + Double((i * 7) % 21)) + CGFloat(sin(t * 0.8 + Double(i)) * 1.1)
            let sy = CGFloat(18.0 - phase * 13.0)
            px(sx, sy, 0.35, 0.35, (i % 2 == 0 ? bile : pale).opacity(0.5 * (1 - phase)))
        }
    }

    // MARK: - Затонувший Храм: подводный алтарь с жемчужиной

    private static func drawSunkenTemple(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let g = layout(size)
        let ox = g.ox, oy = g.oy, cell = g.cell
        func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
            context.fill(
                Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                with: .color(color)
            )
        }
        let dark = Color.inkPanel
        let panel = Color.inkPanelHi
        let sea = Color.inkPurple
        let aqua = Color.inkRed
        let cyan = Color.inkRedBright
        let pearl = Color.inkAmber
        let pearlHi = Color.inkAmberHi
        let bone = Color.inkBone
        let pulse = 0.5 + 0.5 * sin(t * 1.2)

        // Глубина и лучи света сверху
        for y in 0..<26 {
            for x in 0..<27 {
                let depth = Double(y) / 26.0
                px(CGFloat(x), CGFloat(y), 1, 1,
                   depth < 0.45 ? sea.opacity(0.35 + (0.45 - depth) * 0.3) : dark.opacity(0.92))
            }
        }
        for i in 0..<5 {
            let bx = 4.0 + Double(i) * 4.8
            for y in 0..<14 {
                let w = 1.2 + Double(y) * 0.14
                px(CGFloat(bx) + CGFloat(sin(Double(y) * 0.2 + t * 0.25 + Double(i)) * 0.5),
                   CGFloat(y), CGFloat(w), 0.45, cyan.opacity(0.055 + 0.03 * pulse))
            }
        }

        // Руины колонн и арки
        for side in 0..<2 {
            let bx: CGFloat = side == 0 ? 2.0 : 22.4
            for y in 6..<19 {
                let broken = side == 0 ? y > 8 : y > 6
                if broken {
                    px(bx, CGFloat(y), 2.4, 1, y % 3 == 0 ? sea : panel)
                    px(bx + 0.4, CGFloat(y), 0.5, 1, aqua.opacity(0.55))
                }
            }
            px(bx - 0.5, 5.4, 3.4, 0.8, panel)
            // Кораллы на колоннах
            px(bx + 0.7, 7.0, 0.8, 1.6, cyan.opacity(0.75))
            px(bx + 1.5, 6.4, 0.6, 1.2, aqua.opacity(0.8))
        }
        // Затонувшая арка над алтарём
        px(8.4, 6.8, 10.2, 1.0, panel)
        px(9.0, 7.4, 1.0, 9.6, sea.opacity(0.85))
        px(17.0, 7.4, 1.0, 9.6, sea.opacity(0.85))
        px(10.6, 8.0, 6.0, 0.5, aqua.opacity(0.55))

        // Алтарь из затонувшего камня
        px(4.4, 17.2, 18.2, 2.0, panel)
        px(4.4, 17.2, 18.2, 0.6, cyan.opacity(0.6))
        px(4.4, 18.8, 18.2, 0.65, dark)
        px(5.4, 19.8, 16.2, 2.4, dark)
        for i in 0..<5 {
            px(6.4 + Double(i) * 3.1, 20.4, 1.4, 0.55, cyan.opacity(0.45 + 0.3 * pulse))
        }

        // Раковина с жемчужиной
        px(10.4, 16.0, 6.2, 0.7, panel)
        px(10.8, 15.2, 1.6, 1.0, panel)
        px(14.6, 15.2, 1.6, 1.0, panel)
        px(11.6, 14.8, 3.8, 1.6, sea)
        px(12.2, 15.6, 2.6, 0.9, bone.opacity(0.9))
        px(13.0, 15.4, 1.1, 1.2, pearlHi.opacity(0.9 + 0.1 * pulse))
        px(12.8, 15.1, 0.4, 0.4, Color.white.opacity(0.8))
        px(10.6, 15.3, 1.5, 0.35, cyan.opacity(0.7))
        px(15.1, 15.3, 1.5, 0.35, cyan.opacity(0.7))

        // Трезубец и водоросли
        px(19.0, 9.4, 0.55, 8.0, pearl.opacity(0.8))
        px(18.0, 9.2, 2.6, 0.45, pearl)
        px(17.9, 8.4, 0.45, 1.3, pearl)
        px(19.2, 8.0, 0.45, 1.6, pearlHi)
        px(20.5, 8.4, 0.45, 1.3, pearl)
        for i in 0..<3 {
            let kx = 6.0 + Double(i) * 1.2
            for j in 0..<10 {
                let sway = CGFloat(sin(t * 0.9 + Double(j) * 0.4 + Double(i)) * 0.5)
                px(CGFloat(kx) + sway, 21.0 - CGFloat(j) * 0.75, 0.55, 0.8,
                   aqua.opacity(0.65))
            }
        }

        // Затонувший череп и жемчуг
        px(20.2, 16.4, 2.0, 1.4, bone.opacity(0.8))
        px(20.5, 16.7, 0.4, 0.4, dark)
        px(21.4, 16.7, 0.4, 0.4, dark)
        px(7.0, 16.6, 1.0, 1.0, pearlHi.opacity(0.65))
        px(8.2, 16.9, 0.6, 0.6, pearl.opacity(0.55))

        // Пол с рябью и ступени
        px(2.0, 22.2, 23.0, 0.9, panel)
        px(0.5, 23.2, 26.0, 2.0, dark)
        for r in 0..<3 {
            let w = CGFloat(5 + r * 4) + CGFloat(sin(t * 1.4 + Double(r)) * 0.7)
            px(13.5 - w / 2, 23.8 + CGFloat(r) * 0.4, w, 0.28, cyan.opacity(0.45 - Double(r) * 0.1))
        }

        // Пузырьки
        for i in 0..<14 {
            let phase = (t * 0.16 + Double(i) * 0.19).truncatingRemainder(dividingBy: 1.0)
            let bx = CGFloat(3.0 + Double((i * 5) % 21)) + CGFloat(sin(t + Double(i)) * 0.6)
            let by = CGFloat(23.0 - phase * 20.0)
            let sz: CGFloat = i % 4 == 0 ? 0.55 : 0.35
            px(bx, by, sz, sz, cyan.opacity(0.42 * (1 - phase * 0.5)))
        }

        // Тени рыб
        for i in 0..<4 {
            let fxp = (t * (0.5 + Double(i) * 0.12) + Double(i) * 3.0).truncatingRemainder(dividingBy: 30.0) - 3.0
            let fy = CGFloat(4.0 + Double(i) * 2.4 + sin(t + Double(i)) * 0.4)
            px(CGFloat(fxp), fy, 1.4, 0.5, sea.opacity(0.55))
            px(CGFloat(fxp) - 0.5, fy - 0.25, 0.5, 0.45, sea.opacity(0.55))
            px(CGFloat(fxp) - 0.5, fy + 0.25, 0.5, 0.45, sea.opacity(0.55))
        }
    }
}

private func segmentDistance(
    _ pxd: Double, _ pyd: Double,
    _ ax: Double, _ ay: Double,
    _ bx: Double, _ by: Double
) -> Double {
    let abx = bx - ax
    let aby = by - ay
    let len2 = abx * abx + aby * aby
    var t = len2 > 0 ? ((pxd - ax) * abx + (pyd - ay) * aby) / len2 : 0
    t = max(0, min(1, t))
    let dx = pxd - (ax + t * abx)
    let dy = pyd - (ay + t * aby)
    return (dx * dx + dy * dy).squareRoot()
}
