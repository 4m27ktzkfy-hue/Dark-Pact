import SwiftUI

// MARK: - Пиксельная руна знамения

struct OmenRuneArt: View {
    let glyph: [String]
    let tint: Color

    var body: some View {
        Canvas { context, size in
            let cols = glyph.first?.count ?? 9
            let rows = max(glyph.count, 1)
            let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
            let ox = (size.width - cell * CGFloat(cols)) / 2
            let oy = (size.height - cell * CGFloat(rows)) / 2
            for (y, row) in glyph.enumerated() {
                for (x, ch) in row.enumerated() {
                    let color: Color?
                    switch ch {
                    case "#": color = tint
                    case "b": color = .inkAmberHi
                    default: color = nil
                    }
                    if let color {
                        context.fill(
                            Path(CGRect(x: ox + CGFloat(x) * cell, y: oy + CGFloat(y) * cell, width: cell, height: cell)),
                            with: .color(color)
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Экран «Знамение дня»

struct OmenView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var flash = false

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ЗНАМЕНИЕ ДНЯ",
                                  subtitle: "Бездна шепчет раз в сутки. Выбери одно из трёх знамений — оно исполнится, а остальные растают в тумане.")
                    activeEffectsSection
                    ForEach(game.omenOffer) { id in
                        if let def = OmenDef.def(id) {
                            OmenCard(def: def,
                                     chosen: game.omenChosen == id,
                                     locked: game.omenChosen != nil)
                            { pulseFlash() }
                        }
                    }
                    TimelineView(.periodic(from: .now, by: 1)) { timeline in
                        let remain = game.secondsUntilNextOmen(now: timeline.date)
                        Text("Новые знамения через: \(Fmt.hms(remain))")
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkAmber)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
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
        .overlay(
            Color.inkAmberHi
                .opacity(flash ? 0.20 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.3), value: flash)
        )
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var activeEffectsSection: some View {
        let incomeOn = game.omenIncomeActive
        let tapOn = game.omenTapActive
        if incomeOn || tapOn {
            TimelineView(.periodic(from: .now, by: 1)) { _ in
                VStack(spacing: 8) {
                    SectionHeader(title: "АКТИВНЫЕ ЗНАМЕНИЯ")
                    if incomeOn {
                        omenEffectRow(symbol: "sunrise.fill",
                                      text: "Кровавый рассвет: доход ×2",
                                      remain: game.omenIncomeRemaining)
                    }
                    if tapOn {
                        omenEffectRow(symbol: "map.fill",
                                      text: "Тень на карте: сила проповедей ×2",
                                      remain: game.omenTapRemaining)
                    }
                }
            }
        }
    }

    private func omenEffectRow(symbol: String, text: String, remain: TimeInterval) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.pixel(11))
                .foregroundColor(.inkAmberHi)
            Text(text)
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkBone)
            Spacer(minLength: 4)
            Text("ещё \(Fmt.clock(remain))")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkAmberHi)
        }
        .padding(10)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Карточка-руна знамения

private struct OmenCard: View {
    @EnvironmentObject private var game: GameState
    let def: OmenDef
    let chosen: Bool
    let locked: Bool
    let onChoose: () -> Void

    var body: some View {
        VStack(spacing: 9) {
            ZStack {
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .fill(Color.inkPanelHi)
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(chosen ? Color.inkAmberHi : Color.inkPurple.opacity(0.5), lineWidth: 2)
                OmenRuneArt(glyph: def.glyph, tint: chosen ? def.tint : def.tint.opacity(0.85))
                    .padding(12)
            }
            .frame(width: 72, height: 72)

            HStack(spacing: 6) {
                Text(def.name)
                    .font(.pixel(14, weight: .heavy))
                    .foregroundColor(chosen ? .inkAmberHi : (locked ? .inkDim : .inkBone))
                    .multilineTextAlignment(.center)
                if chosen {
                    PixelBadge(text: "ВЫБРАНО", color: .inkAmberHi)
                }
            }
            Text(def.desc)
                .font(.pixel(10))
                .foregroundColor(locked && !chosen ? .inkDim.opacity(0.75) : .inkDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(game.omenRewardPreviewText(def.id))
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(locked && !chosen ? .inkDim : .inkAmberHi)
                .multilineTextAlignment(.center)

            Button {
                if game.chooseOmen(def.id) { onChoose() }
            } label: {
                Text(chosen ? "ПРИНЯТО" : "ПРИНЯТЬ")
                    .font(.pixel(14, weight: .heavy))
                    .padding(.vertical, 4)
            }
            .buttonStyle(PixelButtonStyle(
                base: chosen ? .inkPanelHi : (locked ? .inkPanelHi : .inkRed),
                text: chosen ? .inkAmberHi : (locked ? .inkDim : .inkBone)
            ))
            .disabled(locked)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.inkPanel.opacity(locked && !chosen ? 0.55 : 1))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(chosen ? Color.inkAmberHi : (locked ? Color.inkPurple.opacity(0.3) : Color.inkAmber.opacity(0.7)),
                        lineWidth: chosen ? 3 : 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmber.opacity(chosen ? 0.08 : 0))
                .allowsHitTesting(false)
        )
    }
}
