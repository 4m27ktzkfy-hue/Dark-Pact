import SwiftUI

// MARK: - Пиксельная шкала эфира

struct BroadcastScaleArt: View {
    let marker: Double?
    let zoneHalfWidth: Double

    private var perfectHalfWidth: Double { zoneHalfWidth * 0.35 }

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            GeometryReader { geo in
                let zoneWidth = max(0.06, zoneHalfWidth * 2)
                let perfectWidth = max(0.03, perfectHalfWidth * 2)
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
                    Capsule()
                        .fill(Color.inkAmberHi.opacity(0.85))
                        .frame(width: geo.size.width * CGFloat(perfectWidth))
                        .offset(x: geo.size.width * CGFloat(0.5 - perfectHalfWidth))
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
            Canvas(rendersAsynchronously: true) { context, size in
                let cols = 31
                let cellW = size.width / CGFloat(cols)
                let barH: CGFloat = max(24, size.height - 40)
                let barY: CGFloat = size.height - barH - 8

                for i in 0..<cols {
                    let pos = (Double(i) + 0.5) / Double(cols)
                    let inZone = abs(pos - 0.5) <= zoneHalfWidth
                    let inPerfect = abs(pos - 0.5) <= perfectHalfWidth
                    let rect = CGRect(x: CGFloat(i) * cellW + 1,
                                      y: barY,
                                      width: max(1, cellW - 2),
                                      height: barH)
                    let color: Color = inPerfect
                        ? Color.inkAmberHi
                        : (inZone ? Color(red: 0.32, green: 0.82, blue: 0.42) : Color.inkPanelHi)
                    context.fill(Path(rect), with: .color(color))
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var lastResult: BroadcastResult?
    @State private var flash = false

    /// Метка бегает по шкале туда-обратно; с каждой попыткой эфир становится быстрее.
    private func markerPosition(at date: Date) -> Double {
        let used = GameState.broadcastMaxAttempts - game.broadcastAttemptsLeft
        let period = max(1.2, 2.4 - 0.35 * Double(used))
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
                                  subtitle: "Лови метку в золотой середине для идеального попадания. Серия попаданий усиливает награду: каждое следующее попадание выгоднее предыдущего.")
                    scalePanel
                    comboPanel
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
            if flash {
                Color.inkAmberHi.opacity(0.18).ignoresSafeArea().allowsHitTesting(false)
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
            Text(active
                 ? (game.broadcastAttemptsLeft < GameState.broadcastMaxAttempts ? "Метка ускорилась — не зевай" : "Тапни по шкале или жми кнопку")
                 : "Эфир завершён")
                .font(.pixel(9))
                .foregroundColor(active ? .inkAmberHi.opacity(0.9) : .inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
            .stroke(active ? Color.inkAmber.opacity(0.75) : Color.inkPurple.opacity(0.45),
                    style: StrokeStyle(lineWidth: 2, dash: active ? [] : [4, 3])))
        .contentShape(Rectangle())
        .onTapGesture { fireTap() }
    }

    // MARK: Серия и множитель

    private var comboPanel: some View {
        let preview = game.broadcastPreviewReward()
        let combo = game.broadcastCombo
        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(.pixel(11))
                    .foregroundColor(combo > 0 ? .inkAmberHi : .inkDim)
                Text("НАКАЛ ЭФИРА")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkDim)
                Spacer()
                HStack(spacing: 4) {
                    ForEach(0..<GameState.broadcastMaxAttempts, id: \.self) { index in
                        Circle()
                            .fill(index < combo ? Color.inkAmberHi : Color.inkPurple.opacity(0.4))
                            .frame(width: 9, height: 9)
                    }
                }
                Text("×\(Fmt.rate(preview.multiplier))")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(preview.multiplier > 1.05 ? .inkAmberHi : .inkDim)
            }
            Text(game.broadcastAttemptsLeft > 0
                 ? "Идеальное попадание: +\(Fmt.n(preview.influence)) влияния и +\(Fmt.n(preview.followers, decimals: 1)) учеников"
                 : "Эфир закончен — следующий начнётся после отката")
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(game.broadcastAttemptsLeft > 0 ? .inkBone.opacity(0.9) : .inkDim)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .fixedSize(horizontal: false, vertical: true)
            Text("Промах сбрасывает накал. Серия из трёх попаданий — максимальный множитель ×\(Fmt.rate(game.broadcastRewardMultiplier(forCombo: 2, accuracy: 1, hit: true))).")
                .font(.pixel(8))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: combo > 0 ? .inkAmber.opacity(0.75) : .inkPurple.opacity(0.5))
    }

    // MARK: Точность

    private var accuracyPanel: some View {
        HStack {
            Text("ТОЧНОСТЬ")
                .font(.pixel(11, weight: .heavy))
                .foregroundColor(.inkDim)
            Spacer()
            if let result = lastResult {
                Text(result.isHit
                     ? "\(Int((result.accuracy * 100).rounded()))% · \(result.isPerfect ? "ИДЕАЛЬНО" : "в зелёной зоне")"
                     : "0% · мимо")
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
            HStack(spacing: 6) {
                Text(result.isHit ? (result.isPerfect ? "ИДЕАЛЬНЫЙ ЭФИР" : "ВСПЛЕСК ЭФИРА") : "СЛАБЫЙ ОТКЛИК")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(result.isHit ? .inkAmberHi : .inkDim)
                if result.isPerfect {
                    PixelBadge(text: "×1.4", color: .inkAmberHi)
                }
                if result.isHit, result.combo > 1 {
                    PixelBadge(text: "СЕРИЯ ×\(result.combo)", color: .inkAmber)
                }
            }
            HStack(spacing: 12) {
                Text("+\(Fmt.n(result.influence)) влияния")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Text("+\(Fmt.n(result.followers, decimals: 1)) учеников")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkRedBright)
            }
            if !result.isHit {
                Text("Накал сброшен. Следующее попадание начнёт серию заново.")
                    .font(.pixel(8))
                    .foregroundColor(.inkDim)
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
            } else {
                Text("Каждая попытка делает метку быстрее. Промах обнуляет серию.")
                    .font(.pixel(8))
                    .foregroundColor(.inkDim)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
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
            if result.isHit, !reduceMotion {
                withAnimation(.easeOut(duration: 0.1)) { flash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    withAnimation(.easeOut(duration: 0.25)) { flash = false }
                }
            }
        }
    }
}
