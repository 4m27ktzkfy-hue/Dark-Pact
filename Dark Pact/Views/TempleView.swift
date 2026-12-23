import SwiftUI
import Combine

struct TempleView: View {
    @EnvironmentObject private var game: GameState
    @State private var floats: [FloatText] = []
    @State private var pulsing = false

    private let cleanTimer = Timer.publish(every: 0.3, on: .main, in: .common).autoconnect()

    struct FloatText: Identifiable {
        let id = UUID()
        var text: String
        var x: CGFloat
        var born: Date
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            activeRitualBanner
            VStack(spacing: 12) {
                Text("ПРОПОВЕДЬ У АЛТАРЯ")
                    .font(.pixel(11))
                    .tracking(3)
                    .foregroundColor(.inkDim)
                altar
                Text("За проповедь: +\(Fmt.rate(game.tapValue)) влияния\(game.followersPerTap > 0 ? "  ·  +\(Fmt.rate(game.followersPerTap)) учеников" : "")")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                if game.acolytes > 0 {
                    Text("Служки: \(game.acolytes)  ·  +\(Fmt.rate(game.acolyteIncomePerSecond)) /с")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.9))
                }
                Spacer()
                Button {
                    preach()
                } label: {
                    Text("ПРОПОВЕДОВАТЬ  +\(Fmt.n(game.tapValue))")
                }
                .buttonStyle(PixelButtonStyle(base: .inkRed))
                .padding(.bottom, 18)
            }
            .padding(.horizontal, 16)
            .frame(maxHeight: .infinity)
        }
        .onReceive(cleanTimer) { _ in
            let cutoff = Date().addingTimeInterval(-1.2)
            floats.removeAll { $0.born < cutoff }
        }
    }

    /// Индикатор активных обрядов под верхней панелью.
    @ViewBuilder
    private var activeRitualBanner: some View {
        let now = Date()
        let actives = RitualDef.all.filter { (game.ritualEnds[$0.id] ?? .distantPast) > now }
        if !actives.isEmpty {
            HStack(spacing: 8) {
                ForEach(actives) { def in
                    TimelineView(.periodic(from: .now, by: 0.5)) { timeline in
                        let remain = (game.ritualEnds[def.id] ?? .distantPast).timeIntervalSince(timeline.date)
                        HStack(spacing: 4) {
                            Image(systemName: def.symbol)
                                .font(.pixel(9))
                                .foregroundColor(.inkAmberHi)
                            Text("\(def.name) · \(Fmt.clock(remain))")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(Color.inkPurple.opacity(0.8))
                        .cornerRadius(2)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(Color.inkPanelHi.opacity(0.6))
        }
    }

    private var altar: some View {
        ZStack {
            AltarArt()
            ForEach(floats) { f in
                FloatLabel(text: f.text)
                    .offset(x: f.x, y: -30)
            }
        }
        .scaleEffect(pulsing ? 1.05 : 1)
        .animation(.easeOut(duration: 0.07), value: pulsing)
        .contentShape(Rectangle())
        .onTapGesture { preach() }
        .accessibilityLabel("Алтарь — проповедь")
    }

    private func preach() {
        game.tap()
        floats.append(
            FloatText(text: "+\(Fmt.n(game.tapValue))",
                      x: .random(in: -40...40),
                      born: Date())
        )
        if game.followersPerTap > 0 {
            floats.append(
                FloatText(text: "+\(Fmt.rate(game.followersPerTap)) учеников",
                          x: .random(in: -55...55),
                          born: Date())
            )
        }
        pulsing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            pulsing = false
        }
    }
}
