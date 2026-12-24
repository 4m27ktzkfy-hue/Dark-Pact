import SwiftUI

// MARK: - Пиксельная шкала эфира

struct BroadcastScaleArt: View {
    let marker: Double?
    let zoneHalfWidth: Double

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            GeometryReader { geo in
                let zoneWidth = max(0.06, zoneHalfWidth * 2)
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.inkPanelHi.opacity(0.75))
                    Capsule()
                        .fill(LinearGradient(colors: [Color(red: 0.32, green: 0.82, blue: 0.42).opacity(0.35),
                                                       Color(red: 0.32, green: 0.82, blue: 0.42).opacity(0.9),
                                                       Color(red: 0.32, green: 0.82, blue: 0.42).opacity(0.35)],
                                             startPoint: .leading,
                                             endPoint: .trailing))
                        .frame(width: geo.size.width * CGFloat(zoneWidth))
                        .offset(x: geo.size.width * CGFloat(0.5 - zoneHalfWidth))
                        .shadow(color: Color(red: 0.32, green: 0.82, blue: 0.42).opacity(0.5), radius: 8)
                    if let marker {
                        let x = geo.size.width * CGFloat(max(0, min(1, marker)))
                        Capsule()
                            .fill(Color.inkAmberHi)
                            .frame(width: 4)
                            .shadow(color: Color.inkAmberHi.opacity(0.95), radius: 8)
                            .offset(x: x - 2)
                    }
                }
            }
            .frame(height: 46)
        } else {
            Canvas { context, size in
                let cols = 31
                let cellW = size.width / CGFloat(cols)
                let barH: CGFloat = max(24, size.height - 40)
                let barY: CGFloat = size.height - barH - 8

                for i in 0..<cols {
                    let pos = (Double(i) + 0.5) / Double(cols)
                    let inZone = abs(pos - 0.5) <= zoneHalfWidth
                    let rect = CGRect(x: CGFloat(i) * cellW + 1,
                                      y: barY,
                                      width: max(1, cellW - 2),
                                      height: barH)
                    context.fill(Path(rect),
                                 with: .color(inZone ? Color(red: 0.32, green: 0.82, blue: 0.42) : Color.inkPanelHi))
                }
                context.stroke(Path(CGRect(x: 0, y: barY, width: size.width, height: barH)),
                               with: .color(Color.inkPurple.opacity(0.7)), lineWidth: 2)

                if let marker {
                    let x = CGFloat(max(0, min(1, marker))) * size.width
                    var triangle = Path()
                    triangle.move(to: CGPoint(x: x, y: barY - 12))
                    triangle.addLine(to: CGPoint(x: x - 8, y: barY - 24))
                    triangle.addLine(to: CGPoint(x: x + 8, y: barY - 24))
                    triangle.closeSubpath()
                    context.fill(triangle, with: .color(.inkAmberHi))
                    context.fill(Path(CGRect(x: x - 2.5, y: barY - 8, width: 5, height: barH + 16)),
                                 with: .color(.inkAmberHi))
                }
            }
            .frame(height: 110)
        }
    }
}

// MARK: - Экран «Прямой эфир»

struct BroadcastView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var lastResult: BroadcastResult?

    /// Метка бегает по шкале туда-обратно; позиция считается от времени.
    private func markerPosition(at date: Date) -> Double {
        let period: Double = 2.4
        let t = date.timeIntervalSinceReferenceDate
        var phase = (t / period).truncatingRemainder(dividingBy: 1)
        if phase < 0 { phase += 1 }
        return phase < 0.5 ? phase * 2 : 2 - phase * 2
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ПРЯМОЙ ЭФИР",
                                  subtitle: "Останови метку в зелёной зоне. Чем точнее попадание, тем мощнее всплеск влияния и учеников; промах даёт малый результат.")
                    scalePanel
                    accuracyPanel
                    if let result = lastResult {
                        resultPanel(result)
                    }
                    attemptsPanel
                    preachButton
                    Button {
                        dismiss()
                    } label: {
                        Text("ЗАКРЫТЬ")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
                    .padding(.top, 4)
                }
                .padding(14)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: Шкала

    private var scalePanel: some View {
        let active = game.broadcastAttemptsLeft > 0
        return VStack(spacing: 6) {
            if active {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    BroadcastScaleArt(marker: markerPosition(at: timeline.date),
                                      zoneHalfWidth: GameState.broadcastZoneHalfWidth)
                }
            } else {
                BroadcastScaleArt(marker: nil, zoneHalfWidth: GameState.broadcastZoneHalfWidth)
            }
            Text(active ? "Тапни по шкале или жми кнопку" : "Эфир завершён")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.65), lineWidth: 2))
        .contentShape(Rectangle())
        .onTapGesture { fireTap() }
    }

    // MARK: Точность

    private var accuracyPanel: some View {
        HStack {
            Text("ТОЧНОСТЬ")
                .font(.pixel(11, weight: .heavy))
                .foregroundColor(.inkDim)
            Spacer()
            if let result = lastResult {
                Text(result.isHit ? "\(Int((result.accuracy * 100).rounded()))% · в зелёной зоне" : "0% · мимо")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(result.isHit ? .inkAmberHi : .inkRedBright)
            } else {
                Text("—")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkDim)
            }
        }
        .padding(12)
        .pixelPanel()
    }

    private func resultPanel(_ result: BroadcastResult) -> some View {
        VStack(spacing: 5) {
            Text(result.isHit ? "ВСПЛЕСК ЭФИРА" : "СЛАБЫЙ ОТКЛИК")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(result.isHit ? .inkAmberHi : .inkDim)
            HStack(spacing: 12) {
                Text("+\(Fmt.n(result.influence)) влияния")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Text("+\(Fmt.n(result.followers, decimals: 1)) учеников")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkRedBright)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: result.isHit ? .inkAmber.opacity(0.75) : .inkPurple.opacity(0.5))
    }

    // MARK: Попытки

    private var attemptsPanel: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text("ПОПЫТКИ")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkDim)
                Spacer()
                HStack(spacing: 5) {
                    ForEach(0..<GameState.broadcastMaxAttempts, id: \.self) { index in
                        Circle()
                            .fill(index < game.broadcastAttemptsLeft ? Color.inkAmberHi : Color.inkPurple.opacity(0.4))
                            .frame(width: 10, height: 10)
                    }
                }
                Text("\(game.broadcastAttemptsLeft) / \(GameState.broadcastMaxAttempts)")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
            }
            if game.broadcastAttemptsLeft == 0 {
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    let remain = game.broadcastCooldownRemaining(now: timeline.date)
                    Text("Следующий эфир через \(Fmt.clock(remain))")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmber)
                }
            }
        }
        .padding(12)
        .pixelPanel()
    }

    // MARK: Кнопка

    private var preachButton: some View {
        let active = game.broadcastAttemptsLeft > 0
        return Button {
            fireTap()
        } label: {
            Text("ПРОПОВЕДОВАТЬ В ЭФИР")
                .font(.pixel(17, weight: .heavy))
                .padding(.vertical, 6)
        }
        .buttonStyle(PixelButtonStyle(base: active ? .inkRed : .inkPanelHi,
                                      text: active ? .inkBone : .inkDim))
        .disabled(!active)
    }

    private func fireTap() {
        guard game.broadcastAttemptsLeft > 0 else { return }
        let position = markerPosition(at: Date())
        if let result = game.performBroadcastTap(offset: abs(position - 0.5)) {
            lastResult = result
        }
    }
}
