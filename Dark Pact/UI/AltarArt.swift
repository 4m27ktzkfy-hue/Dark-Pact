import SwiftUI
import Foundation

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

/// Пиксельный алтарь: камень, пентаграмма, свечи. Всё рисуется кодом, без ассетов.
struct AltarArt: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 15.0)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let cols: CGFloat = 27
                let rows: CGFloat = 26
                let cell = min(size.width / cols, size.height / rows)
                let ox = (size.width - cell * cols) / 2
                let oy = (size.height - cell * rows) / 2

                let stone = Color(red: 0.19, green: 0.12, blue: 0.27)
                let stoneDark = Color(red: 0.12, green: 0.07, blue: 0.18)
                let stoneLite = Color(red: 0.26, green: 0.17, blue: 0.35)
                let wax = Color(red: 0.82, green: 0.76, blue: 0.66)
                let bone = Color.inkBone

                func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
                    context.fill(
                        Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                        with: .color(color)
                    )
                }

                func flame(_ cx: CGFloat, _ base: CGFloat, phase: Double, big: Bool) {
                    let flick = sin(t * 9 + phase) * 0.6 + sin(t * 21 + phase * 3) * 0.4
                    let hInt = max(1, Int(((big ? 3.2 : 2.2) + flick * 0.8).rounded()))
                    px(cx - 2, base - CGFloat(hInt) - 1, 5, CGFloat(hInt) + 1, .inkAmber.opacity(0.10))
                    for i in 0..<hInt {
                        let w = max(1.0, (big ? 3.0 : 2.0) - CGFloat(i) * 0.8)
                        px(cx - w / 2, base - CGFloat(i) - 1, w, 1, .inkAmber)
                    }
                    px(cx - 0.5, base - 1, 1, 1, .inkAmberHi)
                    if hInt >= 2 {
                        px(cx - 0.5, base - 2, 1, 1, .inkAmberHi)
                    }
                }

                func candle(_ x: CGFloat, _ baseY: CGFloat, phase: Double, tall: Bool) {
                    let h: CGFloat = tall ? 5 : 3
                    px(x, baseY - h, 3, h, wax)
                    px(x, baseY - h, 3, 1, .inkAmber)
                    if tall {
                        px(x, baseY - h + 1, 1, 3, wax)
                    } else {
                        px(x + 2, baseY - h + 1, 1, 2, wax)
                    }
                    flame(x + 1.5, baseY - h, phase: phase, big: tall)
                }

                func skull(_ x: CGFloat, _ y: CGFloat) {
                    px(x, y, 3, 2, bone)
                    px(x + 0.4, y + 0.4, 0.8, 0.8, .black)
                    px(x + 1.8, y + 0.4, 0.8, 0.8, .black)
                    px(x + 1.1, y + 1.2, 0.6, 0.6, .black)
                }

                let pulse = 0.5 + 0.5 * sin(t * 1.6)

                // Стена за пентаграммой
                for y in 11..<18 {
                    for x in 7..<20 {
                        let shade = (x * 7 + y * 13) % 9
                        let c = shade == 0 ? stoneDark : (shade == 5 ? stoneLite : stone)
                        px(CGFloat(x), CGFloat(y), 1, 1, c)
                    }
                }

                // Пульсирующее зарево позади пентаграммы
                px(7, 11, 13, 7, .inkRedBright.opacity(0.05 + 0.04 * pulse))
                px(9, 12, 9, 5, .inkRedBright.opacity(0.06 + 0.05 * pulse))

                // Пентаграмма: круг и пятиконечная звезда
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
                        if on {
                            px(CGFloat(x), CGFloat(y), 1, 1, .inkRedBright.opacity(0.20 + 0.12 * pulse))
                        }
                        var core = abs(dist - r) < 0.34
                        i = 0
                        while i < 5 && !core {
                            let a = pts[i]
                            let b = pts[(i + 2) % 5]
                            core = segmentDistance(pxd, pyd, a.0, a.1, b.0, b.1) < 0.30
                            i += 1
                        }
                        if core {
                            px(CGFloat(x), CGFloat(y), 1, 1, .inkRedBright)
                        }
                    }
                }

                // Архитрав со черепами
                px(3, 9, 21, 2, stone)
                px(3, 9, 21, 1, stoneLite)
                px(3, 10, 21, 1, stoneDark)
                skull(6, 9)
                skull(18, 9)

                // Колонны
                for y in 11..<18 {
                    px(4, CGFloat(y), 2, 1, y % 3 == 0 ? stoneLite : stone)
                    px(21, CGFloat(y), 2, 1, y % 3 == 0 ? stoneLite : stone)
                }
                px(4, 17, 2, 1, stoneDark)
                px(21, 17, 2, 1, stoneDark)

                // Стол алтаря
                px(2, 18, 23, 2, stone)
                px(2, 18, 23, 1, stoneLite)
                px(2, 19, 23, 1, stoneDark)
                px(3, 20, 21, 3, stoneDark)
                for x in stride(from: 4, to: 24, by: 5) {
                    px(CGFloat(x), 21, 1, 1, stone)
                }

                // Кровь, стекающая с пентаграммы по столу
                px(13, 18, 1, 2, .inkRed.opacity(0.75))
                px(13, 20, 1, 2, .inkRed.opacity(0.45))

                // Ступени
                px(1, 23, 25, 1, stone)
                px(0, 24, 27, 2, stoneDark)

                // Свечи
                candle(11.5, 9, phase: 0, tall: true)
                candle(2.5, 18, phase: 2.1, tall: false)
                candle(21.5, 18, phase: 4.2, tall: false)
            }
        }
        .aspectRatio(27 / 26, contentMode: .fit)
    }
}
