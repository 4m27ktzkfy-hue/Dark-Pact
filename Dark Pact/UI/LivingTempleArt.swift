import SwiftUI

// MARK: - Метрики сцены

/// Пересчёт логической сетки 180×236 в точки экрана.
struct LivingTempleMetrics {
    let scale: CGFloat
    let ox: CGFloat
    let oy: CGFloat
    let size: CGSize

    init(_ size: CGSize) {
        self.size = size
        let s = min(size.width / LivingTempleLayout.width, size.height / LivingTempleLayout.height)
        scale = max(0.01, s)
        ox = (size.width - LivingTempleLayout.width * scale) / 2
        oy = (size.height - LivingTempleLayout.height * scale) / 2
    }

    func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
        CGRect(x: ox + x * scale, y: oy + y * scale, width: w * scale, height: h * scale)
    }

    func rect(_ r: CGRect) -> CGRect {
        CGRect(x: ox + r.minX * scale, y: oy + r.minY * scale,
               width: r.width * scale, height: r.height * scale)
    }

    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: ox + x * scale, y: oy + y * scale)
    }
}

// MARK: - Статичный фон (перерисовывается только при смене открытых комнат)

struct LivingTempleBackdropView: View, Equatable {
    let unlocked: Set<TempleRoom>
    let theme: GameTheme

    static func == (lhs: LivingTempleBackdropView, rhs: LivingTempleBackdropView) -> Bool {
        lhs.unlocked == rhs.unlocked && lhs.theme == rhs.theme
    }

    var body: some View {
        Canvas { context, size in
            LivingTempleArt.drawBackdrop(context: &context,
                                         metrics: LivingTempleMetrics(size),
                                         palette: theme.palette,
                                         unlocked: unlocked)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Пиксельная отрисовка храма

enum LivingTempleArt {
    private static let ink = Color.black

    /// Точки подсвечников в коридоре: (левая грань свечи, верх свечи).
    static let corridorSconces: [(x: CGFloat, y: CGFloat)] = [
        (84, 52), (94, 52), (84, 117), (94, 117), (84, 181), (94, 181),
    ]

    // MARK: Примитивы

    private static func fill(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                             _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
        ctx.fill(Path(m.rect(x, y, w, h)), with: .color(color))
    }

    private static func fill(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                             _ r: CGRect, _ color: Color) {
        ctx.fill(Path(m.rect(r)), with: .color(color))
    }

    private static func rnd(_ i: Int, _ salt: Int) -> CGFloat {
        let v = sin(Double(i) * 12.9898 + Double(salt) * 78.233) * 43758.5453
        return CGFloat(v - floor(v))
    }

    private static func glow(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                             x: CGFloat, y: CGFloat, radius: CGFloat, color: Color) {
        let center = m.point(x, y)
        let r = radius * m.scale
        ctx.fill(Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
                 with: .radialGradient(Gradient(colors: [color, .clear]),
                                       center: center, startRadius: 0, endRadius: r))
    }

    private static func label(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                              _ text: String, x: CGFloat, y: CGFloat,
                              size: CGFloat = 5.5, color: Color) {
        ctx.draw(Text(text).font(.pixel(size)).foregroundStyle(color),
                 at: m.point(x, y), anchor: .center)
    }

    private static func flame(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, palette p: ThemePalette,
                              x: CGFloat, y: CGFloat, phase: Double, time t: Double, size: CGFloat = 1) {
        let flick = CGFloat(sin(t * 9 + phase) * 0.5 + sin(t * 17.3 + phase * 2.1) * 0.5)
        let h = (2.4 + flick * 0.5) * size
        let w = 2.2 * size
        let glowR = h * 2.0
        ctx.fill(Path(m.rect(x - glowR, y - h - glowR * 0.8, glowR * 2, glowR * 2)),
                 with: .color(p.amber.opacity(0.13)))
        fill(&ctx, m, x - w * 0.5, y - h * 0.55, w, h * 0.55, p.redBright)
        fill(&ctx, m, x - w * 0.32, y - h * 0.82, w * 0.64, h * 0.5, p.amber)
        fill(&ctx, m, x - w * 0.16 + flick * 0.3, y - h, w * 0.32, h * 0.4, p.amberHi)
    }

    private static func bigFire(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, palette p: ThemePalette,
                                x: CGFloat, y: CGFloat, phase: Double, time t: Double) {
        let flick = CGFloat(sin(t * 7 + phase) * 0.5 + sin(t * 13.7 + phase * 1.7) * 0.5)
        let glowR: CGFloat = 9 + CGFloat(sin(t * 3 + phase)) * 1.2
        ctx.fill(Path(m.rect(x - glowR, y - glowR, glowR * 2, glowR * 2)),
                 with: .color(p.amber.opacity(0.13)))
        for i in 0..<3 {
            let fx = x - 4 + CGFloat(i) * 3.4
            let fh = 5.5 + CGFloat(sin(t * 8 + Double(i) * 1.9 + phase)) * 1.6
            fill(&ctx, m, fx - 1.1, y - fh * 0.55, 2.2, fh * 0.55, p.redBright)
            fill(&ctx, m, fx - 0.7, y - fh, 1.4, fh * 0.6, p.amber)
            fill(&ctx, m, fx - 0.35 + flick * 0.4, y - fh * 1.15, 0.7, fh * 0.4, p.amberHi)
        }
    }

    // MARK: Фон

    static func drawBackdrop(context ctx: inout GraphicsContext, metrics m: LivingTempleMetrics,
                             palette p: ThemePalette, unlocked: Set<TempleRoom>) {
        let L = LivingTempleLayout.self
        fill(&ctx, m, 0, 0, L.width, L.height, p.background)
        // Редкие угли в темноте за стенами
        for i in 0..<30 {
            let x = (1 + rnd(i, 11) * (L.width - 2)).rounded(.down)
            let y = (1 + rnd(i, 12) * (L.height - 2)).rounded(.down)
            let pt = CGPoint(x: x, y: y)
            if L.building.insetBy(dx: -1, dy: -1).contains(pt) || L.courtyard.contains(pt) { continue }
            fill(&ctx, m, x, y, 1, 1, (i % 3 == 0 ? p.amber : p.purple).opacity(0.22))
        }
        drawCourtyard(&ctx, m, p: p)
        drawShell(&ctx, m, p: p)
        drawCorridor(&ctx, m, p: p)
        for room in TempleRoom.chamberRooms {
            drawRoom(&ctx, m, p: p, room: room, unlocked: unlocked.contains(room))
        }
        drawLabels(&ctx, m, p: p, unlocked: unlocked)
    }

    private static func drawCourtyard(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette) {
        let c = LivingTempleLayout.courtyard
        // Земля двора
        fill(&ctx, m, c, p.panel.opacity(0.75))
        for row in 0..<7 {
            let y = c.minY + CGFloat(row) * 4
            var x = c.minX + (row % 2 == 0 ? 0 : 4)
            var k = 0
            while x < c.maxX - 2 {
                let w = min(8, c.maxX - x)
                let tone = rnd(row * 17 + k, 5)
                fill(&ctx, m, x + 0.5, y + 0.5, w - 1, 3, p.background.opacity(0.20 + 0.18 * tone))
                if tone > 0.72 {
                    fill(&ctx, m, x + 1.5, y + 1, w - 3, 1, p.purple.opacity(0.22))
                }
                x += 8
                k += 1
            }
        }
        // Дорожка от ворот к дверям храма
        fill(&ctx, m, 86, 4, 8, 27, p.panelHi.opacity(0.8))
        for row in 0..<9 {
            fill(&ctx, m, 86.5, 4.5 + CGFloat(row) * 3, 7, 1, p.background.opacity(0.35))
        }
        fill(&ctx, m, 86, 4, 1, 27, p.background.opacity(0.5))
        fill(&ctx, m, 93, 4, 1, 27, p.background.opacity(0.5))

        // Внешняя стена и ворота
        fill(&ctx, m, 78, 0, 24, 8, p.panelHi)
        fill(&ctx, m, 80, 1, 20, 7, p.background)
        for i in 0..<6 {
            fill(&ctx, m, 82 + CGFloat(i) * 3.2, 1, 1, 7, p.dim.opacity(0.65))
        }
        fill(&ctx, m, 80, 1, 20, 1, p.dim.opacity(0.5))
        fill(&ctx, m, 78, 0, 3, 8, p.dim.opacity(0.7))
        fill(&ctx, m, 99, 0, 3, 8, p.dim.opacity(0.7))
        fill(&ctx, m, 79, 3, 1, 2, p.amber.opacity(0.9))
        fill(&ctx, m, 100, 3, 1, 2, p.amber.opacity(0.9))
        fill(&ctx, m, c.minX, c.minY - 1, c.width, 3, p.panelHi)
        fill(&ctx, m, c.minX, c.minY - 1, c.width, 1, p.dim.opacity(0.45))
        fill(&ctx, m, c.minX, c.minY + 2, c.width, 1, ink.opacity(0.7))
        var bx = c.minX + 4
        while bx < c.maxX - 8 {
            if !(bx > 78 && bx < 98) {
                fill(&ctx, m, bx, c.minY - 3, 6, 2, p.panelHi)
                fill(&ctx, m, bx, c.minY - 3, 6, 1, p.dim.opacity(0.35))
            }
            bx += 12
        }

        // Сухое дерево слева
        fill(&ctx, m, 23, 8, 2, 18, p.panel)
        fill(&ctx, m, 21, 10, 2, 2, p.panel)
        fill(&ctx, m, 25, 12, 4, 2, p.panel)
        fill(&ctx, m, 28, 9, 2, 3, p.panel)
        fill(&ctx, m, 18, 13, 4, 1, p.panel)
        fill(&ctx, m, 17, 11, 2, 2, p.panel)
        fill(&ctx, m, 24, 15, 1, 5, p.background.opacity(0.45))
        fill(&ctx, m, 23, 8, 1, 18, p.dim.opacity(0.22))
        // Могильные камни
        fill(&ctx, m, 11, 22, 7, 8, p.panelHi)
        fill(&ctx, m, 12, 21, 5, 1, p.panelHi)
        fill(&ctx, m, 13, 24, 3, 1, p.background.opacity(0.6))
        fill(&ctx, m, 14, 26, 1, 2, p.background.opacity(0.6))
        fill(&ctx, m, 13, 30, 4, 1, p.background.opacity(0.4))
        fill(&ctx, m, 44, 26, 6, 5, p.panelHi)
        fill(&ctx, m, 46, 25, 2, 1, p.panelHi)
        fill(&ctx, m, 46, 27, 2, 2, p.background.opacity(0.55))
        // Телега с ящиками справа
        fill(&ctx, m, 150, 20, 16, 5, p.panel)
        fill(&ctx, m, 150, 20, 16, 1, p.panelHi)
        fill(&ctx, m, 152, 24, 3, 5, p.panel)
        fill(&ctx, m, 161, 24, 3, 5, p.panel)
        fill(&ctx, m, 153, 14, 7, 6, CharacterPalette.brown)
        fill(&ctx, m, 153, 14, 7, 1, p.amber.opacity(0.35))
        fill(&ctx, m, 157, 14, 1, 6, p.background.opacity(0.5))
        fill(&ctx, m, 161, 16, 6, 4, CharacterPalette.brown)
        fill(&ctx, m, 161, 16, 6, 1, p.amber.opacity(0.3))
        // Жаровня
        fill(&ctx, m, 132, 23, 6, 5, p.panelHi)
        fill(&ctx, m, 131, 22, 8, 1, p.dim.opacity(0.7))
        fill(&ctx, m, 133, 28, 1, 2, p.panel)
        fill(&ctx, m, 136, 28, 1, 2, p.panel)
        // Плесень и трава у стен
        for i in 0..<16 {
            let gx = (c.minX + 2 + rnd(i, 41) * (c.width - 4)).rounded(.down)
            let gy = (c.minY + 10 + rnd(i, 42) * 17).rounded(.down)
            if gx > 82 && gx < 98 { continue }
            fill(&ctx, m, gx, gy, 1, 1, p.purple.opacity(0.28))
        }
    }

    private static func drawShell(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette) {
        let b = LivingTempleLayout.building
        fill(&ctx, m, b, p.panelHi.opacity(0.94))
        fill(&ctx, m, b.minX - 1, b.minY - 1, b.width + 2, 1, ink)
        fill(&ctx, m, b.minX - 1, b.maxY, b.width + 2, 1, ink)
        fill(&ctx, m, b.minX - 1, b.minY, 1, b.height, ink)
        fill(&ctx, m, b.maxX, b.minY, 1, b.height, ink)
        fill(&ctx, m, b.minX, b.minY, b.width, 1, p.dim.opacity(0.5))
        fill(&ctx, m, b.minX, b.minY, 1, b.height, p.dim.opacity(0.22))
        // Кладка на толстых поясах стен
        let bands: [(CGFloat, CGFloat)] = [(34, 39), (97, 105), (161, 169), (225, 233)]
        for (bi, band) in bands.enumerated() {
            let y0 = band.0, y1 = band.1
            let mid = ((y0 + y1) / 2).rounded(.down)
            fill(&ctx, m, b.minX, mid, b.width, 1, p.background.opacity(0.5))
            var x = b.minX + 3 + CGFloat(bi % 2) * 6
            while x < b.maxX - 3 {
                fill(&ctx, m, x, y0 + 1, 1, max(1, mid - y0 - 1), p.background.opacity(0.35))
                fill(&ctx, m, x + 6, mid + 1, 1, max(1, y1 - mid - 2), p.background.opacity(0.35))
                x += 13
            }
        }
        // Простенки по бокам
        for i in 0..<14 {
            let y = 40 + CGFloat(i) * 13
            fill(&ctx, m, 5, y, 4, 1, p.background.opacity(0.35))
            fill(&ctx, m, 171, y + 6, 4, 1, p.background.opacity(0.35))
            fill(&ctx, m, 79, y + 2, 4, 1, p.background.opacity(0.45))
            fill(&ctx, m, 97, y + 8, 4, 1, p.background.opacity(0.45))
        }
        // Карниз между двором и храмом
        fill(&ctx, m, b.minX - 1, 31, b.width + 2, 3, p.panelHi)
        fill(&ctx, m, b.minX - 1, 34, b.width + 2, 1, ink)
        fill(&ctx, m, b.minX - 1, 31, b.width + 2, 1, p.dim.opacity(0.4))
        var mx = b.minX
        var on = true
        while mx < b.maxX - 4 {
            if on && !(mx > 78 && mx < 98) {
                fill(&ctx, m, mx, 29, 6, 2, p.panelHi)
                fill(&ctx, m, mx, 29, 6, 1, p.dim.opacity(0.35))
            }
            mx += 9
            on.toggle()
        }
    }

    private static func drawCorridor(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette) {
        let c = LivingTempleLayout.corridor
        fill(&ctx, m, c.minX, 39, c.width, c.height, p.panel.opacity(0.85))
        var y = c.minY + 3
        while y < c.maxY {
            fill(&ctx, m, c.minX, y, c.width, 1, p.background.opacity(0.32))
            y += 6
        }
        // Багровая дорожка
        fill(&ctx, m, 87, 39, 6, c.height, p.red.opacity(0.7))
        fill(&ctx, m, 87, 39, 1, c.height, p.amber.opacity(0.55))
        fill(&ctx, m, 92, 39, 1, c.height, p.amber.opacity(0.55))
        fill(&ctx, m, c.minX, 39, 1, c.height, p.background.opacity(0.65))
        fill(&ctx, m, c.maxX - 1, 39, 1, c.height, p.background.opacity(0.65))
        // Арочный вход из двора
        fill(&ctx, m, 85, 31, 10, 8, p.background.opacity(0.92))
        fill(&ctx, m, 84, 31, 1, 9, p.panelHi)
        fill(&ctx, m, 95, 31, 1, 9, p.panelHi)
        fill(&ctx, m, 84, 30, 12, 1, p.dim.opacity(0.55))
        fill(&ctx, m, 86, 37, 8, 1, p.dim.opacity(0.3))
        fill(&ctx, m, 86, 38, 8, 1, p.dim.opacity(0.2))
        // Гобелен в тупике коридора
        fill(&ctx, m, 86, 213, 8, 12, p.purple.opacity(0.9))
        fill(&ctx, m, 86, 213, 8, 1, p.amber.opacity(0.85))
        fill(&ctx, m, 86, 224, 8, 1, p.amber.opacity(0.6))
        fill(&ctx, m, 89, 217, 2, 5, p.amberHi.opacity(0.85))
        fill(&ctx, m, 87, 219, 6, 1, p.amber.opacity(0.75))
        // Подсвечники у дверей: держатели и свечи, огонь — в живом слое
        for s in corridorSconces {
            fill(&ctx, m, s.x - 1, s.y + 3, 4, 2, p.panelHi)
            fill(&ctx, m, s.x, s.y, 2, 3, p.bone.opacity(0.8))
        }
    }

    private static func drawLabels(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                   p: ThemePalette, unlocked: Set<TempleRoom>) {
        // Двор
        fill(&ctx, m, 11, 5, 50, 4, p.background.opacity(0.55))
        label(&ctx, m, "ВНУТРЕННИЙ ДВОР", x: 36, y: 7.2, size: 5, color: p.bone.opacity(0.75))
        let chambers = TempleRoom.chamberRooms
        for room in chambers {
            let cx = LivingTempleLayout.rect(room).midX
            let bandY: CGFloat
            switch room {
            case .chapel, .dorm: bandY = 36.4
            case .refectory, .library: bandY = 101
            default: bandY = 165
            }
            if unlocked.contains(room) {
                label(&ctx, m, room.title.uppercased(), x: cx, y: bandY, size: 5, color: p.bone.opacity(0.75))
            } else {
                label(&ctx, m, "ЗАКРЫТО", x: cx, y: bandY, size: 5, color: p.dim.opacity(0.6))
            }
        }
    }

    // MARK: Комнаты

    private static func drawRoom(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette,
                                 room: TempleRoom, unlocked: Bool) {
        let r = LivingTempleLayout.rect(room)
        let dy = LivingTempleLayout.doorY(room)
        let isLeft = room == .chapel || room == .refectory || room == .laboratory
        let doorX: CGFloat = isLeft ? 79 : 97
        // Проём в коридор
        fill(&ctx, m, doorX, dy - 6, 4, 12, unlocked ? p.panel.opacity(0.85) : p.background.opacity(0.75))
        if !unlocked {
            drawLockedRoom(&ctx, m, p: p, room: room)
            return
        }
        // Тёмный контур комнаты
        fill(&ctx, m, r.minX - 1, r.minY - 1, r.width + 2, 1, ink.opacity(0.85))
        fill(&ctx, m, r.minX - 1, r.maxY, r.width + 2, 1, ink.opacity(0.85))
        fill(&ctx, m, r.minX - 1, r.minY - 1, 1, r.height + 2, ink.opacity(0.85))
        fill(&ctx, m, r.maxX, r.minY - 1, 1, r.height + 2, ink.opacity(0.85))
        switch room {
        case .chapel: drawChapel(&ctx, m, p: p, r: r)
        case .dorm: drawDorm(&ctx, m, p: p, r: r)
        case .refectory: drawRefectory(&ctx, m, p: p, r: r)
        case .library: drawLibrary(&ctx, m, p: p, r: r)
        case .laboratory: drawLaboratory(&ctx, m, p: p, r: r)
        case .crypt: drawCrypt(&ctx, m, p: p, r: r)
        default: break
        }
        // Порог двери
        fill(&ctx, m, doorX, dy - 6, 4, 1, p.panelHi)
        fill(&ctx, m, doorX, dy + 5, 4, 1, p.panelHi)
    }

    private static func drawLockedRoom(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                       p: ThemePalette, room: TempleRoom) {
        let r = LivingTempleLayout.rect(room)
        let salt = (TempleRoom.allCases.firstIndex(of: room) ?? 0) * 7 + 3
        fill(&ctx, m, r, p.background.opacity(0.92))
        var y = r.minY + 8
        while y < r.maxY {
            fill(&ctx, m, r.minX, y, r.width, 1, p.panel.opacity(0.35))
            y += 8
        }
        var x = r.minX + 10
        while x < r.maxX {
            fill(&ctx, m, x, r.minY, 1, r.height, p.panel.opacity(0.22))
            x += 14
        }
        // Забитые досками двери и замок
        let dy = LivingTempleLayout.doorY(room)
        let isLeft = room == .chapel || room == .refectory || room == .laboratory
        let doorX: CGFloat = isLeft ? 79 : 97
        fill(&ctx, m, doorX - 2, dy - 7, 8, 2, p.panel.opacity(0.95))
        fill(&ctx, m, doorX - 2, dy + 5, 8, 2, p.panel.opacity(0.95))
        fill(&ctx, m, doorX - 2, dy - 7, 8, 1, p.dim.opacity(0.35))
        let lockX: CGFloat = isLeft ? 82 : 94
        fill(&ctx, m, lockX, dy - 2, 4, 4, p.amber.opacity(0.75))
        fill(&ctx, m, lockX + 1, dy - 4, 2, 2, p.amber.opacity(0.6))
        fill(&ctx, m, lockX + 1, dy - 1, 2, 2, p.background.opacity(0.8))
        // Паутина в углах
        for i in 0..<5 {
            fill(&ctx, m, r.minX + 1 + CGFloat(i) * 2, r.minY + 1, 1, 4 - CGFloat(i), p.dim.opacity(0.22))
            fill(&ctx, m, r.maxX - 2 - CGFloat(i) * 2, r.minY + 1, 1, 4 - CGFloat(i), p.dim.opacity(0.22))
        }
        // Сырые потёки
        for i in 0..<4 {
            let wx = r.minX + 6 + CGFloat(i) * 16 + rnd(i, salt) * 4
            fill(&ctx, m, wx, r.minY, 1, 6 + CGFloat(i % 3) * 4, p.panel.opacity(0.35))
        }
    }

    private static func flagstones(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, r: CGRect,
                                   base: Color, deep: Color, salt: Int) {
        fill(&ctx, m, r, base)
        var y = r.minY + 8
        while y < r.maxY {
            fill(&ctx, m, r.minX, y, r.width, 1, deep)
            y += 8
        }
        var row = 0
        var y0 = r.minY
        while y0 < r.maxY {
            var x = r.minX + (row % 2 == 0 ? 6 : 12)
            while x < r.maxX - 2 {
                fill(&ctx, m, x, y0, 1, min(8, r.maxY - y0), deep.opacity(0.8))
                x += 14
            }
            y0 += 8
            row += 1
        }
        for i in 0..<10 {
            let x = (r.minX + 2 + rnd(i, salt) * (r.width - 6)).rounded(.down)
            let y = (r.minY + 2 + rnd(i, salt + 1) * (r.height - 6)).rounded(.down)
            fill(&ctx, m, x, y, 2, 1, Color.white.opacity(0.03))
        }
    }

    private static func woodFloor(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, r: CGRect, p: ThemePalette) {
        fill(&ctx, m, r, p.panel.opacity(0.78))
        var y = r.minY + 4
        var row = 0
        while y < r.maxY {
            fill(&ctx, m, r.minX, y, r.width, 1, p.background.opacity(0.35))
            var x = r.minX + 5 + (row % 2 == 0 ? 0 : 8)
            while x < r.maxX - 2 {
                fill(&ctx, m, x, y - 3, 1, 3, p.background.opacity(0.22))
                x += 15
            }
            y += 5
            row += 1
        }
        for i in 0..<8 {
            let x = (r.minX + 3 + rnd(i, 61) * (r.width - 8)).rounded(.down)
            let y = (r.minY + 3 + rnd(i, 62) * (r.height - 8)).rounded(.down)
            fill(&ctx, m, x, y, 3, 1, p.amber.opacity(0.05))
        }
    }

    private static func drawChapel(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette, r: CGRect) {
        flagstones(&ctx, m, r: r, base: p.panel.opacity(0.55), deep: p.background.opacity(0.3), salt: 71)
        // Витираж на дальней стене
        fill(&ctx, m, 35, 40, 18, 19, p.background)
        for pane in 0..<2 {
            let px0: CGFloat = pane == 0 ? 37 : 45
            for row in 0..<5 {
                let col: Color
                switch (row + pane) % 4 {
                case 0: col = p.amber
                case 1: col = p.redBright
                case 2: col = p.purple
                default: col = p.red
                }
                fill(&ctx, m, px0, 43 + CGFloat(row) * 2.8, 6, 2.2, col.opacity(0.72))
                fill(&ctx, m, px0 + (row % 2 == 0 ? 1 : 3), 43 + CGFloat(row) * 2.8, 2, 2.2, p.background.opacity(0.5))
            }
        }
        fill(&ctx, m, 43, 42, 2, 15, p.background)
        fill(&ctx, m, 35, 50, 18, 1, p.background)
        fill(&ctx, m, 41, 39, 6, 2, p.panelHi)
        fill(&ctx, m, 39, 40, 10, 1, p.panelHi)
        // Алтарь
        fill(&ctx, m, 33, 57, 22, 3, p.panelHi)
        fill(&ctx, m, 33, 57, 22, 1, p.bone.opacity(0.35))
        fill(&ctx, m, 35, 60, 18, 6, p.panel)
        fill(&ctx, m, 41, 57, 6, 9, p.red)
        fill(&ctx, m, 41, 57, 6, 1, p.amber.opacity(0.9))
        fill(&ctx, m, 41, 65, 6, 1, p.amber.opacity(0.6))
        fill(&ctx, m, 43, 60, 2, 3, p.amberHi.opacity(0.85))
        // Свечи на алтаре
        fill(&ctx, m, 36, 54, 2, 3, p.bone)
        fill(&ctx, m, 51, 54, 2, 3, p.bone)
        // Подсвечники по бокам
        for sx: CGFloat in [26, 62] {
            fill(&ctx, m, sx, 62, 2, 11, p.panel)
            fill(&ctx, m, sx - 2, 73, 6, 2, p.panelHi)
            fill(&ctx, m, sx, 58, 2, 4, p.bone)
            fill(&ctx, m, sx - 1, 60, 4, 1, p.dim.opacity(0.8))
        }
        // Скамьи
        fill(&ctx, m, 16, 73, 56, 2, p.panelHi)
        fill(&ctx, m, 16, 75, 56, 1, p.panel)
        fill(&ctx, m, 20, 75, 1, 3, p.panel)
        fill(&ctx, m, 67, 75, 1, 3, p.panel)
        fill(&ctx, m, 16, 78, 56, 2, p.panelHi)
        fill(&ctx, m, 16, 80, 56, 1, p.panel)
        fill(&ctx, m, 20, 80, 1, 3, p.panel)
        fill(&ctx, m, 67, 80, 1, 3, p.panel)
    }

    private static func drawDorm(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette, r: CGRect) {
        woodFloor(&ctx, m, r: r, p: p)
        // Окно с решёткой между койками
        fill(&ctx, m, 131, 41, 12, 14, p.background)
        fill(&ctx, m, 133, 43, 8, 10, p.purple.opacity(0.45))
        fill(&ctx, m, 136, 43, 1, 10, p.dim.opacity(0.7))
        fill(&ctx, m, 133, 47, 8, 1, p.dim.opacity(0.7))
        fill(&ctx, m, 138, 44, 2, 2, p.amberHi.opacity(0.7))
        fill(&ctx, m, 131, 41, 12, 1, p.panelHi)
        // Койки
        drawBunk(&ctx, m, p: p, x: 104, y: 42, blanket: p.red)
        drawBunk(&ctx, m, p: p, x: 145, y: 42, blanket: p.red)
        // Сундук
        fill(&ctx, m, 102, 82, 8, 8, p.panel)
        fill(&ctx, m, 102, 82, 8, 2, p.panelHi)
        fill(&ctx, m, 105, 85, 2, 2, p.amber.opacity(0.85))
        fill(&ctx, m, 102, 89, 8, 1, p.background.opacity(0.5))
        // Коврик под окном
        fill(&ctx, m, 131, 78, 12, 4, p.purple.opacity(0.4))
        fill(&ctx, m, 133, 80, 8, 1, p.amber.opacity(0.35))
    }

    private static func drawBunk(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette,
                                 x: CGFloat, y: CGFloat, blanket: Color) {
        fill(&ctx, m, x, y, 2, 28, p.panel)
        fill(&ctx, m, x + 20, y, 2, 28, p.panel)
        fill(&ctx, m, x, y, 2, 1, p.panelHi)
        fill(&ctx, m, x + 20, y, 2, 1, p.panelHi)
        // Верхняя койка
        fill(&ctx, m, x + 2, y + 5, 18, 6, blanket.opacity(0.75))
        fill(&ctx, m, x + 3, y + 6, 4, 3, p.bone.opacity(0.65))
        fill(&ctx, m, x + 8, y + 6, 12, 5, blanket)
        fill(&ctx, m, x + 1, y + 11, 20, 1, p.panelHi)
        // Нижняя койка
        fill(&ctx, m, x + 2, y + 17, 18, 6, blanket.opacity(0.55))
        fill(&ctx, m, x + 3, y + 18, 4, 3, p.bone.opacity(0.55))
        fill(&ctx, m, x + 8, y + 18, 12, 5, blanket.opacity(0.85))
        fill(&ctx, m, x + 1, y + 23, 20, 1, p.panelHi)
        // Лесенка
        fill(&ctx, m, x + 17, y + 2, 1, 21, p.dim.opacity(0.7))
        for i in 0..<4 {
            fill(&ctx, m, x + 17, y + 6 + CGFloat(i) * 5, 3, 1, p.dim.opacity(0.6))
        }
    }

    private static func drawRefectory(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette, r: CGRect) {
        woodFloor(&ctx, m, r: r, p: p)
        // Очаг слева
        fill(&ctx, m, 9, 106, 17, 2, p.dim.opacity(0.6))
        fill(&ctx, m, 10, 108, 15, 17, p.panelHi)
        fill(&ctx, m, 12, 112, 11, 13, p.background)
        fill(&ctx, m, 13, 112, 9, 1, p.panelHi)
        fill(&ctx, m, 15, 121, 5, 2, p.panel)
        fill(&ctx, m, 16, 120, 3, 1, p.panel)
        // Полка со снедью
        fill(&ctx, m, 31, 112, 46, 2, p.panelHi)
        let jars: [Color] = [p.amber, p.redBright, p.bone.opacity(0.6), p.purple, p.red, p.amberHi]
        for i in 0..<6 {
            let jx = 33 + CGFloat(i) * 7 + (i > 3 ? 2 : 0)
            let jc = jars[i % jars.count]
            fill(&ctx, m, jx, 107, 4, 5, jc.opacity(0.8))
            fill(&ctx, m, jx + 1, 106, 2, 1, jc.opacity(0.9))
            fill(&ctx, m, jx, 108, 1, 3, p.bone.opacity(0.25))
        }
        fill(&ctx, m, 31, 119, 46, 2, p.panelHi)
        for i in 0..<5 {
            let jx = 34 + CGFloat(i) * 9
            fill(&ctx, m, jx, 116, 5, 3, p.bone.opacity(0.45))
            fill(&ctx, m, jx + 1, 115, 3, 1, p.bone.opacity(0.55))
        }
        // Длинный стол и лавки
        fill(&ctx, m, 22, 125, 42, 2, p.panel)
        fill(&ctx, m, 24, 130, 38, 3, p.panelHi)
        fill(&ctx, m, 24, 130, 38, 1, p.dim.opacity(0.5))
        fill(&ctx, m, 27, 133, 2, 9, p.panel)
        fill(&ctx, m, 57, 133, 2, 9, p.panel)
        fill(&ctx, m, 22, 139, 42, 2, p.panel)
        // Еда на столе
        fill(&ctx, m, 29, 128, 4, 2, p.bone.opacity(0.6))
        fill(&ctx, m, 38, 128, 5, 2, p.amber.opacity(0.75))
        fill(&ctx, m, 48, 128, 3, 2, p.redBright.opacity(0.7))
        fill(&ctx, m, 55, 128, 2, 2, p.bone.opacity(0.5))
    }

    private static func drawLibrary(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette, r: CGRect) {
        woodFloor(&ctx, m, r: r, p: p)
        drawBookshelf(&ctx, m, p: p, x: 104, y: 108, w: 38, h: 19, salt: 1)
        drawBookshelf(&ctx, m, p: p, x: 148, y: 108, w: 20, h: 19, salt: 2)
        // Стремянка
        for i in 0..<6 {
            fill(&ctx, m, 144 + CGFloat(i), 126 - CGFloat(i) * 2.6, 3, 1, p.dim.opacity(0.7))
        }
        fill(&ctx, m, 143, 108, 1, 19, p.dim.opacity(0.55))
        // Стол с раскрытой книгой
        fill(&ctx, m, 150, 131, 18, 3, p.panelHi)
        fill(&ctx, m, 150, 131, 18, 1, p.dim.opacity(0.5))
        fill(&ctx, m, 152, 134, 2, 8, p.panel)
        fill(&ctx, m, 164, 134, 2, 8, p.panel)
        fill(&ctx, m, 155, 128, 8, 4, p.bone.opacity(0.85))
        fill(&ctx, m, 155, 128, 1, 4, p.panel)
        fill(&ctx, m, 158, 128, 1, 4, p.background.opacity(0.45))
        fill(&ctx, m, 156, 130, 2, 1, p.background.opacity(0.45))
        fill(&ctx, m, 160, 130, 2, 1, p.background.opacity(0.45))
        // Свеча на столе
        fill(&ctx, m, 164, 126, 2, 5, p.bone.opacity(0.85))
        // Свитки у стены
        fill(&ctx, m, 103, 150, 6, 3, p.bone.opacity(0.4))
        fill(&ctx, m, 104, 148, 4, 2, p.bone.opacity(0.35))
    }

    private static func drawBookshelf(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette,
                                      x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, salt: Int) {
        fill(&ctx, m, x, y, w, h, p.panel)
        fill(&ctx, m, x, y, w, 1, p.panelHi)
        fill(&ctx, m, x, y, 1, h, p.panelHi)
        fill(&ctx, m, x + w - 1, y, 1, h, p.panelHi)
        let rows = 3
        let rowH = (h - 2) / CGFloat(rows)
        for row in 0..<rows {
            let baseY = y + 1 + CGFloat(row + 1) * rowH
            fill(&ctx, m, x + 1, baseY - 1, w - 2, 1, p.panelHi)
            var bx = x + 2
            var k = 0
            while bx < x + w - 3 {
                let r1 = rnd(row * 31 + k + salt * 97, 71)
                if r1 < 0.16 { bx += 2; k += 1; continue }
                let bw: CGFloat = r1 > 0.78 ? 2 : 1
                let bh: CGFloat = 3 + (r1 > 0.45 ? 1 : 0)
                let col: Color
                switch Int(r1 * 100) % 5 {
                case 0: col = p.red
                case 1: col = p.amber
                case 2: col = p.purple
                case 3: col = p.redBright
                default: col = p.bone.opacity(0.55)
                }
                fill(&ctx, m, bx, baseY - 1 - bh, bw, bh, col.opacity(0.85))
                bx += bw + 1
                k += 1
            }
        }
    }

    private static func drawLaboratory(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette, r: CGRect) {
        flagstones(&ctx, m, r: r, base: p.panel.opacity(0.45), deep: p.background.opacity(0.4), salt: 111)
        // Верстак с колбами
        fill(&ctx, m, 11, 174, 38, 3, p.panelHi)
        fill(&ctx, m, 11, 174, 38, 1, p.dim.opacity(0.5))
        fill(&ctx, m, 13, 177, 2, 9, p.panel)
        fill(&ctx, m, 45, 177, 2, 9, p.panel)
        let liquids: [Color] = [p.redBright, p.amberHi, p.purple, p.redBright]
        for i in 0..<4 {
            let fx = 16 + CGFloat(i) * 8
            fill(&ctx, m, fx, 167, 1, 3, p.dim.opacity(0.7))
            fill(&ctx, m, fx, 166, 1, 1, p.bone.opacity(0.5))
            fill(&ctx, m, fx - 1, 170, 3, 4, p.bone.opacity(0.30))
            fill(&ctx, m, fx - 1, 172, 3, 2, liquids[i % liquids.count].opacity(0.85))
        }
        // Полка со склянками
        fill(&ctx, m, 54, 175, 22, 2, p.panelHi)
        fill(&ctx, m, 54, 183, 22, 2, p.panelHi)
        for i in 0..<4 {
            let jx = 56 + CGFloat(i) * 5
            fill(&ctx, m, jx, 170, 3, 5, i % 2 == 0 ? p.amber.opacity(0.75) : p.purple.opacity(0.8))
            fill(&ctx, m, jx + 1, 169, 1, 1, p.bone.opacity(0.5))
            fill(&ctx, m, jx, 178, 3, 5, i % 2 == 0 ? p.redBright.opacity(0.7) : p.panelHi)
        }
        // Котёл
        fill(&ctx, m, 55, 189, 22, 2, p.dim)
        fill(&ctx, m, 57, 191, 18, 10, p.panelHi)
        fill(&ctx, m, 58, 191, 2, 8, p.dim.opacity(0.4))
        fill(&ctx, m, 57, 197, 18, 4, p.panel)
        fill(&ctx, m, 59, 190, 14, 2, p.redBright.opacity(0.85))
        fill(&ctx, m, 61, 201, 2, 3, p.panel)
        fill(&ctx, m, 70, 201, 2, 3, p.panel)
        fill(&ctx, m, 60, 204, 14, 2, p.panel)
        fill(&ctx, m, 62, 203, 10, 1, p.background.opacity(0.7))
    }

    private static func drawCrypt(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette, r: CGRect) {
        flagstones(&ctx, m, r: r, base: p.background.opacity(0.85), deep: p.panel.opacity(0.5), salt: 131)
        // Ниши со черепами
        for nx: CGFloat in [103, 162] {
            fill(&ctx, m, nx, 172, 8, 8, p.background)
            fill(&ctx, m, nx, 172, 8, 1, p.panelHi)
            fill(&ctx, m, nx + 2, 174, 4, 4, p.bone.opacity(0.5))
            fill(&ctx, m, nx + 2, 176, 1, 1, p.background)
            fill(&ctx, m, nx + 5, 176, 1, 1, p.background)
        }
        // Саркофаги
        drawSarcophagus(&ctx, m, p: p, x: 106, y: 183)
        drawSarcophagus(&ctx, m, p: p, x: 140, y: 183)
        // Свечи на крышках
        fill(&ctx, m, 110, 178, 2, 4, p.bone.opacity(0.8))
        fill(&ctx, m, 144, 178, 2, 4, p.bone.opacity(0.8))
        // Кости на полу
        for i in 0..<8 {
            let bx = (r.minX + 4 + rnd(i, 81) * (r.width - 8)).rounded(.down)
            let by = (r.minY + 28 + rnd(i, 82) * 22).rounded(.down)
            if bx > 136 && bx < 158 && by > 190 { continue }
            fill(&ctx, m, bx, by, 2, 1, p.bone.opacity(0.35))
        }
        // Паутина
        for i in 0..<4 {
            fill(&ctx, m, r.minX + 1 + CGFloat(i) * 2, r.minY + 1, 1, 4 - CGFloat(i), p.dim.opacity(0.2))
            fill(&ctx, m, r.maxX - 2 - CGFloat(i) * 2, r.minY + 1, 1, 4 - CGFloat(i), p.dim.opacity(0.2))
        }
    }

    private static func drawSarcophagus(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                        p: ThemePalette, x: CGFloat, y: CGFloat) {
        fill(&ctx, m, x, y + 3, 26, 8, p.panel)
        fill(&ctx, m, x - 1, y, 28, 4, p.panelHi)
        fill(&ctx, m, x - 1, y, 28, 1, p.dim.opacity(0.5))
        fill(&ctx, m, x, y + 11, 26, 1, p.background.opacity(0.6))
        fill(&ctx, m, x + 3, y + 4, 1, 6, p.background.opacity(0.4))
        fill(&ctx, m, x + 22, y + 4, 1, 6, p.background.opacity(0.4))
        fill(&ctx, m, x + 11, y + 1, 4, 2, p.bone.opacity(0.55))
        fill(&ctx, m, x + 12, y + 2, 2, 2, p.background.opacity(0.5))
        fill(&ctx, m, x, y + 12, 3, 2, p.panel)
        fill(&ctx, m, x + 23, y + 12, 3, 2, p.panel)
    }

    // MARK: Живой слой

    static func drawLiving(context ctx: inout GraphicsContext, metrics m: LivingTempleMetrics,
                           snapshot: LivingTempleSnapshot, palette p: ThemePalette,
                           time t: Double, selectedID: UUID?, candleBoost: Bool) {
        let unlocked = snapshot.unlockedRooms
        drawCourtyardLiving(&ctx, m, p: p, t: t, visitors: snapshot.visitors, travelers: snapshot.travelers)
        if unlocked.contains(.chapel) { drawChapelLiving(&ctx, m, p: p, t: t, boost: candleBoost) }
        if unlocked.contains(.dorm) { drawDormLiving(&ctx, m, p: p, t: t) }
        if unlocked.contains(.refectory) { drawRefectoryLiving(&ctx, m, p: p, t: t) }
        if unlocked.contains(.library) { drawLibraryLiving(&ctx, m, p: p, t: t) }
        if unlocked.contains(.laboratory) { drawLaboratoryLiving(&ctx, m, p: p, t: t) }
        if unlocked.contains(.crypt) { drawCryptLiving(&ctx, m, p: p, t: t) }
        drawCorridorLiving(&ctx, m, p: p, t: t)
        drawDust(&ctx, m, p: p, t: t, unlocked: unlocked)
        if candleBoost { drawCandleBoost(&ctx, m, p: p, t: t) }

        var drawn: [(actor: LivingTempleActor, state: LivingTempleMotionState)] = snapshot.actors.map {
            ($0, LivingTempleMotion.state(for: $0, time: t))
        }
        drawn.sort { a, b in
            if abs(a.state.point.y - b.state.point.y) > 0.5 { return a.state.point.y < b.state.point.y }
            return a.state.point.x < b.state.point.x
        }
        for item in drawn {
            drawActor(&ctx, m, p: p, actor: item.actor, state: item.state,
                      time: t, selected: item.actor.id == selectedID)
        }
        if let selectedID, let actor = snapshot.actors.first(where: { $0.id == selectedID }) {
            let state = LivingTempleMotion.state(for: actor, time: t)
            drawActorName(&ctx, m, p: p, name: actor.name, state: state)
        }
    }

    private static func drawCourtyardLiving(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                            p: ThemePalette, t: Double, visitors: Int, travelers: Int) {
        flame(&ctx, m, palette: p, x: 79.5, y: 3, phase: 0.4, time: t, size: 0.8)
        flame(&ctx, m, palette: p, x: 100.5, y: 3, phase: 2.1, time: t, size: 0.8)
        bigFire(&ctx, m, palette: p, x: 135, y: 23, phase: 1.2, time: t)
        // Послы из обращённых стран
        let visitorSpots: [(CGFloat, CGFloat)] = [(42, 20), (70, 24), (112, 19)]
        for i in 0..<min(visitors, visitorSpots.count) {
            drawVisitor(&ctx, m, palette: p, x: visitorSpots[i].0, y: visitorSpots[i].1, seed: i + 1, time: t)
        }
        // Те, кто ушёл в поручение: с узлом у ворот
        let travelerSpots: [(CGFloat, CGFloat)] = [(80, 16), (100, 16), (100, 24)]
        for i in 0..<min(travelers, travelerSpots.count) {
            drawTraveler(&ctx, m, palette: p, x: travelerSpots[i].0, y: travelerSpots[i].1, seed: i + 4, time: t)
        }
        // Тлеющие угли у стены
        for i in 0..<4 {
            let pulse = 0.35 + 0.35 * CGFloat(sin(t * 2.4 + Double(i) * 1.3))
            fill(&ctx, m, 150 + CGFloat(i) * 3, 26, 1, 1, p.amberHi.opacity(Double(pulse)))
        }
    }

    private static func drawVisitor(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, palette p: ThemePalette,
                                    x: CGFloat, y: CGFloat, seed: Int, time t: Double) {
        let bob: CGFloat = sin(t * 1.4 + Double(seed) * 1.3) > 0.55 ? -1 : 0
        let px = x.rounded(.down)
        let py = (y + bob).rounded(.down)
        ctx.fill(Path(m.rect(px - 4, y - 1.5, 9, 2)), with: .color(Color.black.opacity(0.32)))
        let coat: Color = seed % 2 == 0 ? CharacterPalette.brown : p.purple
        let coatDark: Color = seed % 2 == 0 ? CharacterPalette.brownHi.opacity(0.7) : p.panel
        fill(&ctx, m, px - 3, py - 9, 7, 9, coat)
        fill(&ctx, m, px - 3, py - 9, 1, 7, coatDark)
        fill(&ctx, m, px - 4, py - 9, 9, 1, p.background.opacity(0.6))
        fill(&ctx, m, px - 2, py - 5, 5, 1, p.amber.opacity(0.8))
        // Голова и широкая шляпа
        fill(&ctx, m, px - 2, py - 13, 5, 4, CharacterPalette.skin)
        fill(&ctx, m, px - 4, py - 13, 9, 1, p.background.opacity(0.85))
        fill(&ctx, m, px - 2, py - 15, 5, 2, p.background.opacity(0.85))
        fill(&ctx, m, px - 2, py - 15, 5, 1, p.amber.opacity(0.6))
        // Посох с флажком
        fill(&ctx, m, px + 5, py - 16, 1, 16, p.panel)
        fill(&ctx, m, px + 6, py - 16, 4, 3, p.red)
        fill(&ctx, m, px + 6, py - 16, 4, 1, p.amber)
    }

    private static func drawTraveler(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, palette p: ThemePalette,
                                     x: CGFloat, y: CGFloat, seed: Int, time t: Double) {
        let step: CGFloat = sin(t * 2.6 + Double(seed) * 1.4) > 0.2 ? 1 : 0
        let px = x.rounded(.down)
        let py = y.rounded(.down)
        ctx.fill(Path(m.rect(px - 4, y - 1.5, 9, 2)), with: .color(Color.black.opacity(0.3)))
        let coat = p.purple.opacity(0.95)
        fill(&ctx, m, px - 3, py - 9, 7, 9, coat)
        fill(&ctx, m, px - 3, py - 9, 1, 7, p.panel)
        fill(&ctx, m, px - 4, py - 9, 9, 1, p.background.opacity(0.6))
        fill(&ctx, m, px - 2, py - 5, 5, 1, p.amber.opacity(0.7))
        // Узел за спиной
        fill(&ctx, m, px + 2, py - 11, 4, 4, CharacterPalette.brown)
        fill(&ctx, m, px + 3, py - 12, 2, 1, CharacterPalette.brownHi)
        // Голова в капюшоне
        fill(&ctx, m, px - 3, py - 13, 7, 4, coat)
        fill(&ctx, m, px - 2, py - 12, 5, 3, p.panel)
        fill(&ctx, m, px - 1, py - 12, 3, 2, CharacterPalette.skin)
        // Посох
        fill(&ctx, m, px + 5, py - 15, 1, 15, p.panel)
        fill(&ctx, m, px + 4, py - 15, 3, 1, p.dim.opacity(0.7))
        // Ноги переступают на месте
        fill(&ctx, m, px - 3, py - 1 - step, 2, 1, p.background)
        fill(&ctx, m, px + 1, py - 2 + step, 2, 1, p.background)
    }

    private static func drawChapelLiving(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                         p: ThemePalette, t: Double, boost: Bool) {
        let shimmer = 1 + CGFloat(sin(t * 1.3)) * 0.22
        glow(&ctx, m, x: 44, y: 54, radius: (boost ? 46 : 34) * shimmer,
             color: p.amber.opacity(boost ? 0.20 : 0.10))
        // Цветные блики витража на полу
        for i in 0..<5 {
            let flick = 0.25 + 0.2 * CGFloat(sin(t * 1.1 + Double(i) * 1.4))
            fill(&ctx, m, 34 + CGFloat(i) * 4.5, 84 + CGFloat(i % 2) * 3, 3, 1.2,
                 (i % 2 == 0 ? p.redBright : p.amber).opacity(Double(flick) * 0.5))
        }
        let s: CGFloat = boost ? 1.35 : 1
        flame(&ctx, m, palette: p, x: 37, y: 54, phase: 0.3, time: t, size: s)
        flame(&ctx, m, palette: p, x: 52, y: 54, phase: 1.7, time: t, size: s)
        flame(&ctx, m, palette: p, x: 27, y: 58, phase: 2.6, time: t, size: s)
        flame(&ctx, m, palette: p, x: 63, y: 58, phase: 0.9, time: t, size: s)
        if boost {
            flame(&ctx, m, palette: p, x: 34, y: 57, phase: 1.1, time: t, size: 1.1)
            flame(&ctx, m, palette: p, x: 56, y: 57, phase: 2.9, time: t, size: 1.1)
        }
    }

    private static func drawDormLiving(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                       p: ThemePalette, t: Double) {
        let pulse = 0.6 + 0.25 * CGFloat(sin(t * 0.9))
        fill(&ctx, m, 134, 55, 3, 18, p.purple.opacity(Double(pulse) * 0.22))
        fill(&ctx, m, 139, 55, 2, 13, p.purple.opacity(Double(pulse) * 0.16))
        for i in 0..<4 {
            let ph = (t * 0.12 + Double(i) * 0.27).truncatingRemainder(dividingBy: 1)
            fill(&ctx, m, 134 + CGFloat(i) * 1.6 + CGFloat(sin(t + Double(i))) * 0.6,
                 56 + CGFloat(ph) * 15, 0.8, 0.8, p.bone.opacity(0.35))
        }
    }

    private static func drawRefectoryLiving(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                            p: ThemePalette, t: Double) {
        bigFire(&ctx, m, palette: p, x: 17, y: 120, phase: 0.6, time: t)
        // Кот в углу у очага
        let tail = CGFloat(sin(t * 1.7)) * 1.4
        let px: CGFloat = 72
        let py: CGFloat = 147
        fill(&ctx, m, px, py - 4, 5, 4, p.background)
        fill(&ctx, m, px + 1, py - 6, 3, 2, p.background)
        fill(&ctx, m, px + 1, py - 7, 1, 1, p.background)
        fill(&ctx, m, px + 3, py - 7, 1, 1, p.background)
        fill(&ctx, m, px + 5, py - 3 + tail * 0.4, 2, 1, p.background)
        fill(&ctx, m, px + 6, py - 2 - tail * 0.5, 1, 1, p.background)
        let blink: CGFloat = sin(t * 0.8 + 1.2) > 0.9 ? 0.0 : 1.0
        fill(&ctx, m, px + 1.6, py - 5.4, 0.7, 0.7 * blink, p.amberHi)
        fill(&ctx, m, px + 3.0, py - 5.4, 0.7, 0.7 * blink, p.amberHi)
        // Пар над столом
        for i in 0..<4 {
            let ph = (t * 0.14 + Double(i) * 0.25).truncatingRemainder(dividingBy: 1)
            fill(&ctx, m, 40 + CGFloat(i) * 4 + CGFloat(sin(t * 0.8 + Double(i))) * 1.2,
                 128 - CGFloat(ph) * 9, 1, 1, p.bone.opacity(Double((1 - ph) * 0.22)))
        }
    }

    private static func drawLibraryLiving(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                          p: ThemePalette, t: Double) {
        flame(&ctx, m, palette: p, x: 165, y: 126, phase: 1.3, time: t, size: 1)
        let pulse = 0.55 + 0.25 * CGFloat(sin(t * 1.8))
        glow(&ctx, m, x: 162, y: 128, radius: 22, color: p.amber.opacity(0.12 * Double(pulse)))
        for i in 0..<5 {
            let ph = (t * 0.1 + Double(i) * 0.23).truncatingRemainder(dividingBy: 1)
            fill(&ctx, m, 146 + CGFloat(i) * 3.5 + CGFloat(sin(t + Double(i))) * 0.8,
                 124 - CGFloat(ph) * 10, 0.9, 0.9, p.amberHi.opacity(Double((1 - ph) * 0.3)))
        }
        let blink: Double = sin(t * 0.7) > 0.85 ? 0.6 : 0.25
        fill(&ctx, m, 109, 113, 1, 1, p.amberHi.opacity(blink))
    }

    private static func drawLaboratoryLiving(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                             p: ThemePalette, t: Double) {
        bigFire(&ctx, m, palette: p, x: 66, y: 203.5, phase: 0.9, time: t)
        let pulse = 0.6 + 0.3 * CGFloat(sin(t * 2.1))
        glow(&ctx, m, x: 66, y: 191, radius: 18, color: p.redBright.opacity(0.14 * Double(pulse)))
        // Пузыри над котлом
        let colors: [Color] = [p.amberHi, p.redBright, p.bone]
        for i in 0..<7 {
            let ph = (t * (0.18 + Double(i % 3) * 0.05) + Double(i) * 0.31).truncatingRemainder(dividingBy: 1)
            let bx = 60 + CGFloat(i) * 2 + CGFloat(sin(t * 1.3 + Double(i) * 1.1)) * 1.2
            let by = 189 - CGFloat(ph) * 13
            let r: CGFloat = 0.5 + CGFloat(ph) * 0.9
            ctx.stroke(Path(ellipseIn: m.rect(bx - r, by - r, r * 2, r * 2)),
                       with: .color(colors[i % colors.count].opacity(Double((1 - ph) * 0.75))),
                       lineWidth: max(0.7, 0.4 * m.scale))
        }
        // Пузырьки в колбах
        for i in 0..<4 {
            let fx = 16 + CGFloat(i) * 8
            let ph = (t * 0.5 + Double(i) * 0.27).truncatingRemainder(dividingBy: 1)
            let r: CGFloat = 0.5 + CGFloat(ph) * 0.5
            fill(&ctx, m, fx - r * 0.5 + 0.5, 173 - CGFloat(ph) * 2, r, r,
                 p.bone.opacity(Double((1 - ph) * 0.6)))
        }
    }

    private static func drawCryptLiving(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                        p: ThemePalette, t: Double) {
        flame(&ctx, m, palette: p, x: 111, y: 178, phase: 0.7, time: t, size: 1)
        flame(&ctx, m, palette: p, x: 145, y: 178, phase: 2.3, time: t, size: 1)
        let pulse = 0.55 + 0.3 * CGFloat(sin(t * 1.4))
        glow(&ctx, m, x: 136, y: 190, radius: 30, color: p.purple.opacity(0.10 * Double(pulse)))
        for i in 0..<5 {
            let ph = (t * 0.09 + Double(i) * 0.21).truncatingRemainder(dividingBy: 1)
            fill(&ctx, m, 108 + CGFloat(i) * 10 + CGFloat(sin(t * 0.7 + Double(i))) * 1.2,
                 200 - CGFloat(ph) * 14, 0.9, 0.9, p.amberHi.opacity(Double((1 - ph) * 0.22)))
        }
    }

    private static func drawCorridorLiving(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                           p: ThemePalette, t: Double) {
        for (i, s) in corridorSconces.enumerated() {
            flame(&ctx, m, palette: p, x: s.x + 1, y: s.y, phase: 0.5 + Double(i) * 0.9, time: t, size: 0.85)
        }
    }

    private static func drawDust(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                 p: ThemePalette, t: Double, unlocked: Set<TempleRoom>) {
        // Пылинки в коридоре
        for i in 0..<12 {
            let span: CGFloat = 186
            let speed = 1.2 + rnd(i, 91) * 1.6
            let rise = (CGFloat(t) * speed + rnd(i, 92) * span).truncatingRemainder(dividingBy: span)
            let y = 228 - rise
            let x = 84 + rnd(i, 93) * 12 + CGFloat(sin(t * 0.6 + Double(i))) * 1.1
            fill(&ctx, m, x, y, 0.8, 0.8, p.bone.opacity(0.10 + 0.10 * Double(rnd(i, 94))))
        }
        // Искры от жаровни во дворе
        for i in 0..<6 {
            let span: CGFloat = 16
            let rise = (CGFloat(t) * (2.2 + rnd(i, 95) * 1.8) + rnd(i, 96) * span).truncatingRemainder(dividingBy: span)
            let y = 22 - rise
            let x = 133 + rnd(i, 97) * 5 + CGFloat(sin(t * 1.6 + Double(i))) * 0.9
            let fade = 1 - rise / span
            fill(&ctx, m, x, y, 0.9, 0.9, (i % 2 == 0 ? p.amberHi : p.redBright).opacity(Double(fade) * 0.65))
        }
        // Светлячки в открытых комнатах
        for (ri, room) in TempleRoom.chamberRooms.enumerated() where unlocked.contains(room) {
            let r = LivingTempleLayout.rect(room)
            for i in 0..<3 {
                let seed = ri * 13 + i
                let x = r.minX + 6 + rnd(seed, 101) * (r.width - 12) + CGFloat(sin(t * 0.35 + Double(seed))) * 2.4
                let y = r.minY + 8 + rnd(seed, 102) * (r.height - 18) + CGFloat(cos(t * 0.3 + Double(seed) * 1.3)) * 1.8
                let twinkle = 0.5 + 0.5 * CGFloat(sin(t * 1.1 + Double(seed) * 0.7))
                fill(&ctx, m, x, y, 0.8, 0.8, p.amberHi.opacity(Double(twinkle) * 0.22))
            }
        }
    }

    private static func drawCandleBoost(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                        p: ThemePalette, t: Double) {
        let pulse = 0.75 + 0.25 * CGFloat(sin(t * 6))
        let spots: [(CGFloat, CGFloat, CGFloat)] = [(44, 62, 56), (90, 110, 44), (44, 136, 30)]
        for s in spots {
            glow(&ctx, m, x: s.0, y: s.1, radius: s.2, color: p.amberHi.opacity(0.20 * Double(pulse)))
        }
    }

    // MARK: Обитатели

    private static func drawActor(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette,
                                  actor: LivingTempleActor, state: LivingTempleMotionState,
                                  time t: Double, selected: Bool) {
        let x = state.point.x.rounded(.down)
        let y = state.point.y.rounded(.down)
        let c = CharacterPalette.self
        let robe: Color
        let robeDark: Color
        let robeHi: Color
        let trim: Color?
        switch actor.robeTier {
        case 2:
            robe = c.crimson; robeDark = c.crimsonDark; robeHi = c.crimsonHi; trim = c.goldHi
        case 1:
            robe = c.crimsonDark; robeDark = c.ink; robeHi = c.crimson; trim = c.gold
        default:
            robe = c.robeMid; robeDark = c.robeDark; robeHi = c.robeLight; trim = nil
        }
        // Тень
        ctx.fill(Path(m.rect(x - 4, y - 1.5, 9, 2.2)), with: .color(Color.black.opacity(0.38)))
        let praying = actor.praying && !state.walking
        if praying {
            // Коленопреклонённая поза
            fill(&ctx, m, x - 4, y - 1, 9, 1, robeDark)
            fill(&ctx, m, x - 3, y - 7, 7, 6, robe)
            fill(&ctx, m, x - 3, y - 7, 1, 5, robeDark)
            fill(&ctx, m, x + 2, y - 6, 1, 4, robeHi)
            if let trim { fill(&ctx, m, x - 2, y - 2, 5, 1, trim) }
            fill(&ctx, m, x - 3, y - 11, 7, 4, robe)
            fill(&ctx, m, x - 2, y - 11, 5, 1, robeHi)
            fill(&ctx, m, x - 2, y - 10, 5, 3, robeDark)
            fill(&ctx, m, x - 1, y - 10, 3, 2, c.skin)
            fill(&ctx, m, x - 1, y - 10, 1, 1, c.ink)
            fill(&ctx, m, x + 1, y - 10, 1, 1, c.ink)
            fill(&ctx, m, x - 1, y - 5, 2, 2, c.skin)
            if actor.robeTier == 2 {
                fill(&ctx, m, x - 2, y - 14, 5, 3, c.goldHi)
                fill(&ctx, m, x, y - 14, 1, 3, c.crimson)
            }
        } else {
            let step = state.walking ? state.step % 2 : 0
            if state.walking && step == 0 {
                fill(&ctx, m, x - 3, y - 2, 2, 2, robeDark)
                fill(&ctx, m, x + 1, y - 3, 2, 3, robeDark)
            } else if state.walking && step == 1 {
                fill(&ctx, m, x - 3, y - 3, 2, 3, robeDark)
                fill(&ctx, m, x + 1, y - 2, 2, 2, robeDark)
            } else {
                fill(&ctx, m, x - 3, y - 3, 2, 3, robeDark)
                fill(&ctx, m, x + 1, y - 3, 2, 3, robeDark)
            }
            // Одеяние
            fill(&ctx, m, x - 3, y - 9, 7, 7, robe)
            fill(&ctx, m, x - 3, y - 9, 1, 6, robeDark)
            fill(&ctx, m, x + 2, y - 8, 1, 4, robeHi)
            fill(&ctx, m, x - 4, y - 9, 9, 1, robeDark)
            // Руки
            let swing: CGFloat = state.walking ? (step == 0 ? 1 : -1) : 0
            fill(&ctx, m, x - 4, y - 8 + swing, 1, 4, robeDark)
            fill(&ctx, m, x + 4, y - 8 - swing, 1, 4, robeDark)
            fill(&ctx, m, x - 4, y - 4 + swing, 1, 1, c.skin)
            fill(&ctx, m, x + 4, y - 4 - swing, 1, 1, c.skin)
            if let trim {
                fill(&ctx, m, x - 2, y - 5, 5, 1, trim)
                fill(&ctx, m, x - 2, y - 2, 5, 1, trim)
            }
            // Голова в капюшоне
            fill(&ctx, m, x - 3, y - 13, 7, 4, robe)
            fill(&ctx, m, x - 2, y - 13, 5, 1, robeHi)
            fill(&ctx, m, x - 2, y - 12, 5, 3, robeDark)
            fill(&ctx, m, x - 1, y - 12, 3, 2, c.skin)
            fill(&ctx, m, x - 1, y - 12, 1, 1, c.ink)
            fill(&ctx, m, x + 1, y - 12, 1, 1, c.ink)
            if actor.robeTier == 2 {
                fill(&ctx, m, x - 2, y - 16, 5, 3, c.goldHi)
                fill(&ctx, m, x, y - 16, 1, 3, c.crimson)
                fill(&ctx, m, x - 1, y - 17, 3, 1, c.goldHi)
            }
        }
        // Рамка выделения
        if selected {
            let glowA = 0.65 + 0.35 * CGFloat(sin(t * 4.2))
            let col = p.amberHi.opacity(glowA)
            let top = y - (actor.robeTier == 2 ? 19 : 17)
            fill(&ctx, m, x - 6, top, 3, 1, col)
            fill(&ctx, m, x - 6, top, 1, 3, col)
            fill(&ctx, m, x + 4, top, 3, 1, col)
            fill(&ctx, m, x + 6, top, 1, 3, col)
            fill(&ctx, m, x - 6, y + 1, 3, 1, col)
            fill(&ctx, m, x - 6, y - 1, 1, 3, col)
            fill(&ctx, m, x + 4, y + 1, 3, 1, col)
            fill(&ctx, m, x + 6, y - 1, 1, 3, col)
        }
        // Облачко мысли
        if let thought = actor.thought {
            let phase = (t * 0.065 + Double(actor.seed % 89) * 0.11).truncatingRemainder(dividingBy: 1)
            if selected || phase < 0.58 {
                let topY = max(8, y - (actor.robeTier == 2 ? 31 : 27))
                drawThought(&ctx, m, p: p, thought: thought, x: x, y: topY, seed: actor.seed, time: t)
            }
        }
    }

    private static func drawThought(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette,
                                    thought: LivingTempleThought, x: CGFloat, y: CGFloat, seed: UInt64, time t: Double) {
        let bob = CGFloat(sin(t * 2.1 + Double(seed % 17) * 0.7) * 1.1).rounded()
        let bx = min(168, max(8, x - 5)).rounded(.down)
        let by = max(7, y + bob).rounded(.down)
        fill(&ctx, m, bx, by, 12, 11, p.background.opacity(0.88))
        fill(&ctx, m, bx + 1, by + 1, 10, 9, p.bone.opacity(0.94))
        fill(&ctx, m, bx + 1, by + 9, 10, 1, p.bone.opacity(0.7))
        fill(&ctx, m, bx + 4, by + 11, 2, 1, p.background.opacity(0.88))
        fill(&ctx, m, bx + 5, by + 12, 1, 1, p.background.opacity(0.8))
        let col: Color
        switch thought {
        case .heart: col = p.redBright
        case .bolt: col = p.amber
        case .book: col = p.purple
        case .eye: col = p.redBright
        case .coin: col = p.amber
        case .question: col = p.red
        case .dagger: col = p.redBright
        case .candle: col = p.amber
        case .drop: col = p.purple
        }
        drawThoughtGlyph(&ctx, m, thought: thought, x: bx + 3, y: by + 2, color: col)
    }

    private static func drawThoughtGlyph(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics,
                                         thought: LivingTempleThought, x: CGFloat, y: CGFloat, color: Color) {
        switch thought {
        case .heart:
            fill(&ctx, m, x + 1, y, 1, 1, color)
            fill(&ctx, m, x + 4, y, 1, 1, color)
            fill(&ctx, m, x, y + 1, 6, 2, color)
            fill(&ctx, m, x + 1, y + 3, 4, 1, color)
            fill(&ctx, m, x + 2, y + 4, 2, 1, color)
        case .bolt:
            fill(&ctx, m, x + 3, y, 2, 1, color)
            fill(&ctx, m, x + 2, y + 1, 2, 1, color)
            fill(&ctx, m, x + 1, y + 2, 4, 1, color)
            fill(&ctx, m, x + 2, y + 3, 2, 1, color)
            fill(&ctx, m, x + 1, y + 4, 2, 1, color)
            fill(&ctx, m, x, y + 5, 2, 1, color)
        case .book:
            fill(&ctx, m, x + 1, y, 5, 1, color)
            fill(&ctx, m, x + 1, y + 5, 5, 1, color)
            fill(&ctx, m, x + 1, y, 1, 6, color)
            fill(&ctx, m, x + 5, y, 1, 6, color)
            fill(&ctx, m, x + 2, y + 1, 1, 4, color)
            fill(&ctx, m, x + 3, y + 2, 2, 1, color)
            fill(&ctx, m, x + 3, y + 4, 2, 1, color)
        case .eye:
            fill(&ctx, m, x + 2, y, 2, 1, color)
            fill(&ctx, m, x + 1, y + 1, 4, 1, color)
            fill(&ctx, m, x, y + 2, 6, 2, color)
            fill(&ctx, m, x + 1, y + 4, 4, 1, color)
            fill(&ctx, m, x + 2, y + 5, 2, 1, color)
        case .coin:
            fill(&ctx, m, x + 2, y, 2, 1, color)
            fill(&ctx, m, x + 1, y + 1, 1, 1, color)
            fill(&ctx, m, x + 4, y + 1, 1, 1, color)
            fill(&ctx, m, x, y + 2, 1, 2, color)
            fill(&ctx, m, x + 5, y + 2, 1, 2, color)
            fill(&ctx, m, x + 1, y + 4, 1, 1, color)
            fill(&ctx, m, x + 4, y + 4, 1, 1, color)
            fill(&ctx, m, x + 2, y + 5, 2, 1, color)
            fill(&ctx, m, x + 2, y + 2, 2, 2, color)
        case .question:
            fill(&ctx, m, x + 1, y, 4, 1, color)
            fill(&ctx, m, x, y + 1, 2, 1, color)
            fill(&ctx, m, x + 4, y + 1, 2, 1, color)
            fill(&ctx, m, x + 4, y + 2, 2, 1, color)
            fill(&ctx, m, x + 3, y + 3, 2, 1, color)
            fill(&ctx, m, x + 2, y + 4, 2, 2, color)
        case .dagger:
            fill(&ctx, m, x + 2, y, 2, 4, color)
            fill(&ctx, m, x, y + 4, 6, 1, color)
            fill(&ctx, m, x + 2, y + 5, 2, 1, color)
        case .candle:
            fill(&ctx, m, x + 2, y, 2, 1, color)
            fill(&ctx, m, x + 2, y + 1, 1, 1, color)
            fill(&ctx, m, x + 1, y + 2, 4, 1, color)
            fill(&ctx, m, x + 2, y + 3, 2, 3, color)
        case .drop:
            fill(&ctx, m, x + 2, y, 2, 1, color)
            fill(&ctx, m, x + 1, y + 1, 4, 2, color)
            fill(&ctx, m, x, y + 3, 6, 2, color)
            fill(&ctx, m, x + 1, y + 5, 4, 1, color)
        }
    }

    private static func drawActorName(_ ctx: inout GraphicsContext, _ m: LivingTempleMetrics, p: ThemePalette,
                                      name: String, state: LivingTempleMotionState) {
        let w: CGFloat = min(100, max(20, CGFloat(name.count) * 3.4 + 10))
        let cx = min(176 - w / 2, max(w / 2 + 4, state.point.x.rounded(.down)))
        let cy = max(8, state.point.y - 37)
        fill(&ctx, m, cx - w / 2, cy - 3.5, w, 7, p.background.opacity(0.82))
        fill(&ctx, m, cx - w / 2, cy - 3.5, w, 1, p.amber.opacity(0.55))
        ctx.draw(Text(name).font(.pixel(6, weight: .heavy)).foregroundStyle(p.bone),
                 at: m.point(cx, cy), anchor: .center)
    }
}
