import SwiftUI

// MARK: - Пиксельная крепость в три яруса

struct VaticanFortressArt: View {
    let brokenPhases: Int
    let currentPhase: Int?

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            TimelineView(.animation(minimumInterval: 1.0 / 15.0)) { timeline in
                let pulse = 0.5 + 0.5 * sin(timeline.date.timeIntervalSinceReferenceDate * 2.4)
                VStack(spacing: 5) {
                    fortressTier(index: 2, title: "Престол", icon: "crown.fill", width: 96, pulse: pulse)
                    fortressTier(index: 1, title: "Библиотека", icon: "books.vertical.fill", width: 156, pulse: pulse)
                    fortressTier(index: 0, title: "Святая гвардия", icon: "shield.fill", width: 216, pulse: pulse)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                Canvas(rendersAsynchronously: true) { context, size in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let pulse = 0.5 + 0.5 * sin(t * 2.4)
                    let cols: CGFloat = 31
                    let rows: CGFloat = 22
                    let cell = min(size.width / cols, size.height / rows)
                    let ox = (size.width - cell * cols) / 2
                    let oy = (size.height - cell * rows) / 2

                    func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
                        context.fill(
                            Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                            with: .color(color)
                        )
                    }

                    let stone = Color.inkPanelHi
                    let stoneDark = Color.inkPanel
                    let stoneLite = Color.inkPurple
                    let bone = Color.inkBone

                    func tierBase(_ index: Int) -> Color {
                        if index < brokenPhases { return .inkRedBright }
                        if index == currentPhase { return .inkAmber }
                        return stone
                    }

                    // Подсветка яруса, который сейчас штурмуют
                    if let currentPhase {
                        let glow = 0.10 + 0.10 * pulse
                        switch currentPhase {
                        case 0: px(1, 11, 29, 10, .inkAmber.opacity(glow))
                        case 1: px(7, 6, 17, 6, .inkAmber.opacity(glow))
                        default: px(10, 0, 11, 7, .inkAmber.opacity(glow))
                        }
                    }

                    // Верхний ярус — Престол
                    let c3 = tierBase(2)
                    px(15, 0, 1, 2, bone)
                    px(13, 2, 5, 1, c3)
                    px(12, 3, 7, 4, c3)
                    px(12, 3, 7, 1, stoneLite)
                    px(13, 5, 1, 2, stoneDark)
                    px(17, 5, 1, 2, stoneDark)
                    px(15, 4, 1, 3, stoneDark)

                    // Средний ярус — Библиотека
                    let c2 = tierBase(1)
                    px(9, 7, 13, 5, c2)
                    px(9, 7, 13, 1, stoneLite)
                    let windows: [CGFloat] = [10, 13, 16, 19]
                    for x in windows {
                        px(x, 8, 1, 2, stoneDark)
                    }
                    px(14, 10, 3, 2, stoneDark)

                    // Нижний ярус — Святая гвардия
                    let c1 = tierBase(0)
                    px(3, 12, 25, 9, c1)
                    px(3, 12, 25, 1, stoneLite)
                    for x in stride(from: 3, to: 28, by: 3) {
                        px(CGFloat(x), 11, 2, 1, c1)
                    }
                    px(14, 16, 3, 5, stoneDark)
                    px(9, 14, 2, 2, stoneDark)
                    px(20, 14, 2, 2, stoneDark)
                    px(2, 20, 27, 1, stoneDark)
                    px(1, 21, 29, 1, stone)
                }
            }
            .aspectRatio(31 / 22, contentMode: .fit)
        }
    }

    private func fortressTier(index: Int, title: String, icon: String, width: CGFloat, pulse: Double) -> some View {
        let broken = index < brokenPhases
        let current = index == currentPhase
        let tint: Color = broken ? .inkRedBright : current ? .inkAmberHi : .inkAmber.opacity(0.55)
        return HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(tint)
            Text(title)
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(broken || current ? .inkBone : .inkDim)
                .lineLimit(1)
        }
        .frame(width: width, height: 42)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.inkPanel.opacity(0.88))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(tint.opacity(current ? 0.95 : 0.4), lineWidth: current ? 2 : 1)
        )
        .shadow(color: current ? Color.inkAmber.opacity(0.25 + 0.3 * pulse) : .clear, radius: 14)
    }
}

// MARK: - Экран «Осада Ватикана»

struct VaticanSiegeView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var stormResult: VaticanStormResult?
    @State private var flash = false

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ОСАДА ВАТИКАНА",
                                  subtitle: "Три фазы финального рейда. Каждая требует достаточной силы рейда и платы влиянием; за слом — награда и эссенция бездны.")
                    fortressPanel
                    phasesPanel
                    raidPowerPanel
                    stormSection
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
            Color.inkRedBright
                .opacity(flash ? 0.18 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.3), value: flash)
        )
        .overlay(resultOverlay)
        .preferredColorScheme(.dark)
    }

    // MARK: Крепость

    private var fortressPanel: some View {
        let broken = min(game.vaticanPhase, VaticanPhaseDef.all.count)
        let current: Int? = game.vaticanCompleted ? nil : game.vaticanPhase
        return VStack(spacing: 6) {
            VaticanFortressArt(brokenPhases: broken, currentPhase: current)
                .frame(maxWidth: .infinity)
            Text("Крепость: сломлено ярусов \(broken) из \(VaticanPhaseDef.all.count) · осад проведено: \(game.vaticanCompletions)")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    // MARK: Полосы фаз

    private var phasesPanel: some View {
        VStack(spacing: 8) {
            ForEach(VaticanPhaseDef.all) { phase in
                phaseRow(phase)
            }
        }
    }

    private func phaseRow(_ phase: VaticanPhaseDef) -> some View {
        let broken = phase.id < game.vaticanPhase
        let isCurrent = phase.id == game.vaticanPhase && !game.vaticanCompleted
        let required = game.vaticanRequiredPower(phase)
        let ratio: Double = broken ? 1 : (isCurrent ? min(1, game.raidPower / max(required, 1)) : 0)
        let fillColor: Color
        if broken {
            fillColor = .inkRedBright
        } else if isCurrent {
            fillColor = game.raidPower >= required ? .inkAmberHi : .inkAmber
        } else {
            fillColor = Color.inkPurple.opacity(0.4)
        }
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: phase.symbol)
                    .font(.pixel(10))
                    .foregroundColor(broken ? .inkAmberHi : isCurrent ? .inkAmber : .inkDim)
                Text("\(phase.id + 1). \(phase.name)")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(broken ? .inkAmberHi : isCurrent ? .inkBone : .inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 4)
                if broken {
                    PixelBadge(text: "СЛОМЛЕНА", color: .inkAmberHi)
                } else if isCurrent {
                    PixelBadge(text: "ЦЕЛЬ", color: .inkRedBright)
                } else {
                    PixelBadge(text: "ЗАПЕРТА", color: .inkDim)
                }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(fillColor)
                        .frame(width: max(2, geo.size.width * CGFloat(max(0, min(1, ratio)))))
                }
            }
            .frame(height: 8)
            if isCurrent {
                Text(phase.desc)
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                Text("Нужная сила рейда: \(Fmt.n(required))")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(game.raidPower >= required ? .inkAmberHi : .inkRedBright)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(broken ? Color.inkAmber.opacity(0.6)
                        : isCurrent ? Color.inkRed.opacity(0.8)
                        : Color.inkPurple.opacity(0.35), lineWidth: 2)
        )
    }

    // MARK: Сила рейда

    private var raidPowerPanel: some View {
        VStack(spacing: 9) {
            StatRow(label: "Сила рейда", value: Fmt.n(game.raidPower), valueColor: .inkAmberHi)
            if let phase = game.currentVaticanPhase {
                StatRow(label: "Нужно для штурма", value: Fmt.n(game.vaticanRequiredPower(phase)))
                StatRow(label: "Цена штурма", value: "\(Fmt.n(game.vaticanInfluenceCost(phase))) влияния")
                StatRow(label: "Награда", value: "+\(Fmt.n(game.vaticanReward(phase))) влияния · эссенция +\(phase.essenceReward)", valueColor: .inkAmberHi)
            }
        }
        .padding(12)
        .pixelPanel()
    }

    // MARK: Штурм и откат

    @ViewBuilder
    private var stormSection: some View {
        if game.vaticanCompleted {
            VStack(spacing: 8) {
                Text("ОСАДА ЗАВЕРШЕНА")
                    .font(.pixel(15, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Text("Престол пал. Защитники отстраивают стены — новая осада станет тяжелее.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .multilineTextAlignment(.center)
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    let remain = max(0, (game.vaticanCooldownEnds ?? .distantPast).timeIntervalSince(timeline.date))
                    Text("До новой осады: \(vaticanCooldownText(remain))")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkAmber)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .pixelPanel(border: .inkAmber.opacity(0.75))
        } else if let phase = game.currentVaticanPhase {
            let affordable = game.canStormVatican()
            let hasPower = game.raidPower >= game.vaticanRequiredPower(phase)
            let cost = game.vaticanInfluenceCost(phase)
            VStack(spacing: 8) {
                if !hasPower {
                    Text("Не хватает силы рейда: нужно \(Fmt.n(game.vaticanRequiredPower(phase)))")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkRedBright)
                        .multilineTextAlignment(.center)
                } else if game.influence < cost {
                    Text("Не хватает влияния на штурм.")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkRedBright)
                        .multilineTextAlignment(.center)
                }
                Button {
                    if let result = game.stormVatican() {
                        stormResult = result
                        withAnimation(.easeOut(duration: 0.25)) { flash = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            withAnimation(.easeOut(duration: 0.35)) { flash = false }
                        }
                    }
                } label: {
                    VStack(spacing: 2) {
                        Text("ШТУРМ")
                            .font(.pixel(17, weight: .heavy))
                        Text("\(Fmt.n(cost)) влияния")
                            .font(.pixel(11, weight: .heavy))
                            .opacity(0.9)
                    }
                    .padding(.vertical, 5)
                }
                .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                              text: affordable ? .inkBone : .inkDim))
                .disabled(!affordable)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .pixelPanel()
        }
    }

    @ViewBuilder
    private var resultOverlay: some View {
        if let result = stormResult {
            ZStack {
                Color.black.opacity(0.78).ignoresSafeArea()
                VStack(spacing: 12) {
                    Image(systemName: result.completed ? "crown.fill" : "shield.fill")
                        .font(.pixel(28))
                        .foregroundColor(.inkAmberHi)
                    Text(result.completed ? "ОСАДА ЗАВЕРШЕНА" : "ФАЗА СЛОМЛЕНА")
                        .font(.pixel(15, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .tracking(2)
                        .multilineTextAlignment(.center)
                    Text(result.phaseName)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("+\(Fmt.n(result.influenceReward)) влияния · эссенция бездны +\(result.essenceReward)")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .multilineTextAlignment(.center)
                    Button("ПОНЯТНО") {
                        stormResult = nil
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkRed))
                }
                .padding(16)
                .background(Color.inkPanel)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.8), lineWidth: 2))
                .padding(.horizontal, 30)
            }
        }
    }
}

private func vaticanCooldownText(_ seconds: TimeInterval) -> String {
    let total = Int(max(0, seconds))
    if total >= 86400 {
        return "\(total / 86400) д \((total % 86400) / 3600) ч"
    }
    return Fmt.duration(seconds)
}
