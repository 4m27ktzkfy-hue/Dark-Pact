import SwiftUI

/// Пиксельная сцена операции: маленькая в списке и анимированная в итоге хода.
struct RaidOperationScene: View {
    let op: RaidOpID
    let palette: RaidPalette
    var size: CGFloat = 46
    var playing: Bool = false
    var success: Bool = true

    private var borderColor: Color {
        if playing && !success { return .inkRedBright }
        return palette.primary
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(palette.secondary.opacity(0.22))
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.black.opacity(0.4))
            if playing {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    sceneCanvas(time: timeline.date.timeIntervalSinceReferenceDate)
                }
            } else {
                sceneCanvas(time: 0)
            }
        }
        .frame(width: size, height: size)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(borderColor.opacity(0.9), lineWidth: 2)
        )
        .shadow(color: borderColor.opacity(0.35), radius: 4, x: 0, y: 2)
        .accessibilityHidden(true)
    }

    private func sceneCanvas(time: TimeInterval) -> some View {
        Canvas(rendersAsynchronously: true) { context, canvasSize in
            let glyph = RaidSceneArt.glyph(for: op)
            let rows = glyph.count
            let cols = glyph.map(\.count).max() ?? 9
            let cell = min(canvasSize.width / CGFloat(cols), canvasSize.height / CGFloat(rows))
            let ox = (canvasSize.width - cell * CGFloat(cols)) / 2
            let oy = (canvasSize.height - cell * CGFloat(rows)) / 2
            let primary = playing && !success ? Color.inkRedBright.opacity(0.85) : palette.primary
            let secondary = playing && !success ? Color.inkRedBright.opacity(0.5) : palette.secondary
            for (y, row) in glyph.enumerated() {
                for (x, ch) in row.enumerated() {
                    let color: Color?
                    switch ch {
                    case "#": color = primary
                    case "o": color = secondary
                    case "a": color = Color.inkAmberHi
                    default: color = nil
                    }
                    guard let color else { continue }
                    context.fill(
                        Path(CGRect(x: ox + CGFloat(x) * cell,
                                    y: oy + CGFloat(y) * cell,
                                    width: cell,
                                    height: cell)),
                        with: .color(color)
                    )
                }
            }
            if playing {
                let speed = success ? 6.0 : 2.5
                let emberColor = success ? Color.inkAmberHi : Color.inkRedBright
                for i in 0..<5 {
                    let phase = (time * speed + Double(i) * 1.9).truncatingRemainder(dividingBy: 9.0)
                    let y = 8.5 - phase
                    let x = Double((i * 2 + 1) % 9)
                    let rect = CGRect(x: ox + CGFloat(x) * cell,
                                      y: oy + CGFloat(y) * cell,
                                      width: cell * 0.8,
                                      height: cell * 0.8)
                    context.fill(Path(rect), with: .color(emberColor.opacity(0.9)))
                }
            }
        }
        .padding(size * 0.14)
    }
}

/// Пиксельные сцены всех операций рейда.
enum RaidSceneArt {
    static func glyph(for op: RaidOpID) -> [String] {
        switch op {
        case .raid:
            return [
                "#########",
                "#.......#",
                "#..###..#",
                "#..#o#..#",
                "#..#o#..#",
                "#..###..#",
                "#.......#",
                "####.####",
                "...#.#...",
            ]
        case .arson:
            return [
                "..o...o..",
                "..o#.#o..",
                ".##o#o##.",
                "#########",
                "#oo#o#oo#",
                "#o#####o#",
                "#o#...#o#",
                "#o#.#.#o#",
                "#########",
            ]
        case .purge:
            return [
                "..#####..",
                ".#ooooo#.",
                "#oo#o#oo#",
                "#oo#o#oo#",
                "#ooooooo#",
                ".#o#o#o#.",
                ".#ooooo#.",
                "..#o#o#..",
                "...###...",
            ]
        case .archives:
            return [
                ".#######.",
                "#ooooooo#",
                "#o#####o#",
                "#ooooooo#",
                "#o#####o#",
                "#ooooooo#",
                "#o#####o#",
                "#ooooooo#",
                ".#######.",
            ]
        case .indoctrinate:
            return [
                "..#####..",
                ".#.....#.",
                ".#..#..#.",
                "..#####..",
                "...###...",
                "..#o#o#..",
                "..#.#.#..",
                "..#o#o#..",
                "..#.#.#..",
            ]
        case .blackPR:
            return [
                ".....##..",
                "....####.",
                "..#####o#",
                ".#ooo####",
                "#ooooo##.",
                "#ooooo#..",
                ".#ooo#...",
                "..###....",
                ".........",
            ]
        case .bribe:
            return [
                "....##...",
                "...#oo#..",
                "....##...",
                "..##oo##.",
                ".#oooooo#",
                "..######.",
                "..##oo##.",
                ".#oooooo#",
                "..######.",
            ]
        case .espionage:
            return [
                ".........",
                "..#####..",
                ".#ooooo#.",
                "#oo###oo#",
                "#oo#o#oo#",
                "#oo###oo#",
                ".#ooooo#.",
                "..#####..",
                ".........",
            ]
        case .relicTheft:
            return [
                "....o....",
                "...#o#...",
                "..#ooo#..",
                ".#ooooo#.",
                "..#####..",
                ".#######.",
                ".#o...o#.",
                ".#######.",
                ".........",
            ]
        case .exposure:
            return [
                "....o....",
                "...#o#...",
                "..#ooo#..",
                "ooooooooo",
                "..#ooo#..",
                "...#o#...",
                "....o....",
                "..#####..",
                ".#######.",
            ]
        case .crusade:
            return [
                ".#######.",
                "#ooooooo#",
                "#ooo#ooo#",
                "#ooo#ooo#",
                "#oo###oo#",
                "#ooo#ooo#",
                ".#oo#oo#.",
                "..#o#o#..",
                "...###...",
            ]
        }
    }
}

/// Видимая шкала ослабления секты с отметками этапов и порогом разгрома.
struct RaidWeakeningBar: View {
    let weakening: Double
    let stage: RaidWeakeningStage
    let color: Color
    var compact: Bool = false

    private let defeatThreshold = 0.80

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 3 : 5) {
            HStack(spacing: 6) {
                Text("ОСЛАБЛЕНИЕ СЕКТЫ")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkDim)
                Spacer(minLength: 4)
                Text("\(stage.shortTitle.uppercased()) · \(Int((min(1, max(0, weakening)) * 100).rounded()))%")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(stage == .intact ? .inkAmberHi : color)
            }
            Canvas(rendersAsynchronously: true) { context, size in
                let segments = 20
                let gap: CGFloat = 1.5
                let segW = max(1, (size.width - gap * CGFloat(segments - 1)) / CGFloat(segments))
                let filled = Int((min(1, max(0, weakening)) * CGFloat(segments)).rounded(.up))
                let barY = size.height * 0.5 - 4
                for i in 0..<segments {
                    let rect = CGRect(x: CGFloat(i) * (segW + gap), y: barY, width: segW, height: 8)
                    context.fill(Path(roundedRect: rect, cornerRadius: 1),
                                 with: .color(i < filled ? color : Color.inkPanelHi.opacity(0.75)))
                }
                for mark in [0.20, 0.45, 0.70, 0.80] {
                    let x = size.width * CGFloat(mark)
                    let rect = CGRect(x: min(size.width - 1.5, max(0, x - 0.75)),
                                      y: 0, width: 1.5, height: size.height)
                    context.fill(Path(rect),
                                 with: .color(mark >= defeatThreshold ? Color.inkRedBright : Color.inkAmberHi.opacity(0.8)))
                }
            }
            .frame(height: 16)
            if !compact {
                HStack(spacing: 4) {
                    Text("Этап: \(stage.title)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone.opacity(0.9))
                    Spacer(minLength: 4)
                    Text("Разгром при 80% или силе ≤1%")
                        .font(.pixel(8))
                        .foregroundColor(.inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ослабление секты \(Int((min(1, max(0, weakening)) * 100).rounded())) процентов, этап: \(stage.title)")
    }
}
