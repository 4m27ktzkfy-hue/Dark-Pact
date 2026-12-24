import SwiftUI

struct RitualsView: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 10) {
                    SectionHeader(title: "ОБРЯДЫ",
                                  subtitle: "Тьма отвечает тем, кто платит. Сила обрядов ×\(Fmt.rate(game.ritualPower)) · проведено: \(game.totalRituals)")
                    ForEach(RitualDef.all) { def in
                        RitualRow(def: def)
                    }
                    Text("Тайные обряды и апокрифы усиливают каждый ритуал. Обряды не требуют перерождения, но у каждого свой откат.")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding(14)
            }
        }
    }
}

struct RitualRow: View {
    @EnvironmentObject private var game: GameState
    let def: RitualDef

    @State private var flash = false
    @State private var gainedText: String?

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { timeline in
            let now = timeline.date
            let unlocked = game.totalInfluence >= def.unlockAt
            let activeRemain = (game.ritualEnds[def.id] ?? .distantPast).timeIntervalSince(now)
            let active = activeRemain > 0
            let cdRemain = (game.cooldownEnds[def.id] ?? .distantPast).timeIntervalSince(now)
            let cooling = cdRemain > 0
            let canAct = unlocked && !active && !cooling && game.influence >= def.cost

            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.inkPanelHi)
                    Image(systemName: def.symbol)
                        .font(.pixel(19))
                        .foregroundColor(active ? .inkAmberHi : .inkAmber.opacity(0.7))
                }
                .frame(width: 46, height: 46)

                VStack(alignment: .leading, spacing: 3) {
                    Text(def.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(def.effectDesc)
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    statusText(unlocked: unlocked,
                               active: active,
                               activeRemain: activeRemain,
                               cooling: cooling,
                               cdRemain: cdRemain,
                               canAct: canAct)
                }
                Spacer()
                if unlocked {
                    actButton(canAct: canAct, cooling: cooling)
                } else {
                    Image(systemName: "lock.fill")
                        .font(.pixel(16))
                        .foregroundColor(.inkRedBright)
                }
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(active ? Color.inkAmber.opacity(0.9) : canAct ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                    .allowsHitTesting(false)
            )
            .contentShape(Rectangle())
            .animation(.easeInOut(duration: 0.3), value: flash)
        }
        .overlay(alignment: .bottom) {
            if let text = gainedText {
                FloatLabel(text: text)
                    .offset(y: -6)
            }
        }
    }

    @ViewBuilder
    private func statusText(
        unlocked: Bool,
        active: Bool,
        activeRemain: TimeInterval,
        cooling: Bool,
        cdRemain: TimeInterval,
        canAct: Bool
    ) -> some View {
        if !unlocked {
            Text("ЗАПЕЧАТАНО · от \(Fmt.n(def.unlockAt)) влияния")
                .font(.pixel(9))
                .foregroundColor(.inkRed.opacity(0.9))
        } else if active {
            Text("АКТИВНО · ещё \(Fmt.clock(activeRemain))")
                .font(.pixel(9))
                .foregroundColor(.inkAmberHi)
        } else if cooling {
            Text("ОТКАТ · \(Fmt.clock(cdRemain))")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
        } else if canAct {
            Text("ГОТОВ К ПРОВЕДЕНИЮ")
                .font(.pixel(9))
                .foregroundColor(.inkRedBright)
        } else {
            Text("НУЖНО \(Fmt.n(def.cost)) ВЛИЯНИЯ")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
        }
    }

    private func actButton(canAct: Bool, cooling: Bool) -> some View {
        Button {
            perform()
        } label: {
            VStack(spacing: 2) {
                Text(cooling ? "ОТКАТ" : "ПРОВЕСТИ")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(canAct ? .inkBone : .inkDim)
                Text(Fmt.n(def.cost))
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(canAct ? .inkAmberHi : .inkDim)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(canAct ? Color.inkRed : Color.inkPanelHi)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.5), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!canAct)
    }

    private func perform() {
        guard let gained = game.activateRitual(def.id) else { return }
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
        if def.id == .abyssCall && gained > 0 {
            gainedText = "+\(Fmt.n(gained, decimals: 1)) учеников"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                gainedText = nil
            }
        }
    }
}
