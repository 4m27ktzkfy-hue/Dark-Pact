import SwiftUI

// MARK: - Пиксельная эмблема этажа

struct AbyssTrialEmblemArt: View {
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

// MARK: - Экран «Испытания бездны»

struct AbyssTrialsView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var result: AbyssTrialResult?
    @State private var flash = false

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ИСПЫТАНИЯ БЕЗДНЫ",
                                  subtitle: "Пять этажей-порталов ведут вглубь. Каждый этаж требует силы рейда и платит эссенцией бездны; после пятого цикл усиливается втрое и начинается заново.")
                    headerPanel
                    VStack(spacing: 10) {
                        ForEach(AbyssFloorDef.all) { def in
                            AbyssFloorCard(def: def) { outcome in
                                result = outcome
                                pulseFlash()
                            }
                        }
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
        .overlay(flashOverlay)
        .overlay(resultOverlay)
        .preferredColorScheme(.dark)
    }

    private var headerPanel: some View {
        VStack(spacing: 9) {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "door.left.hand.open", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Цикл бездны №\(game.abyssTrialCycle + 1)")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Сила этажей ×\(Fmt.n(game.abyssTrialCycleMultiplier)) · после пятого этажа цикл усиливается втрое")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            StatRow(label: "Сила рейда", value: Fmt.n(game.raidPower), valueColor: .inkAmberHi)
            StatRow(label: "Эссенции", value: "\(game.abyssEssence)")
            StatRow(label: "Пройдено этажей", value: "\(game.abyssTrialFloor) / \(AbyssFloorDef.all.count)")
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    // MARK: Оверлеи

    private var flashOverlay: some View {
        Color.inkAmberHi
            .opacity(flash ? 0.18 : 0)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(.easeInOut(duration: 0.3), value: flash)
    }

    @ViewBuilder
    private var resultOverlay: some View {
        if let result {
            ZStack {
                Color.black.opacity(0.78).ignoresSafeArea()
                VStack(spacing: 12) {
                    Image(systemName: result.cycleReset ? "crown.fill" : "door.left.hand.open")
                        .font(.pixel(28))
                        .foregroundColor(.inkAmberHi)
                    Text(result.cycleReset ? "ЦИКЛ УСИЛЕН" : "ЭТАЖ ПРОЙДЕН")
                        .font(.pixel(15, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .tracking(2)
                        .multilineTextAlignment(.center)
                    Text(result.floorName)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .multilineTextAlignment(.center)
                    Text("+\(Fmt.n(result.influenceReward)) влияния · эссенция бездны +\(result.essenceReward) · трофей +\(result.trophyReward)")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .multilineTextAlignment(.center)
                    if result.cycleReset {
                        Text("Пятый этаж пал. Тьма окрепла втрое — лестница начинается снова с первого этажа.")
                            .font(.pixel(10))
                            .foregroundColor(.inkDim)
                            .multilineTextAlignment(.center)
                    }
                    Button("ПОНЯТНО") {
                        self.result = nil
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

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Карточка этажа-портала

private struct AbyssFloorCard: View {
    @EnvironmentObject private var game: GameState
    let def: AbyssFloorDef
    let onPassed: (AbyssTrialResult) -> Void

    var body: some View {
        let passed = def.index < game.abyssTrialFloor
        let current = def.index == game.abyssTrialFloor
        let required = game.abyssTrialRequiredPower(def)
        let enoughPower = game.raidPower >= required
        let enoughEssence = game.abyssEssence >= def.essenceCost
        let canAttempt = current && enoughPower && enoughEssence
        let rewardInfluence = game.abyssTrialInfluenceReward(def)

        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .fill(Color.inkPanelHi)
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(passed ? Color.inkAmberHi.opacity(0.9)
                                : current ? Color.inkAmber : Color.inkPurple.opacity(0.4), lineWidth: 2)
                    AbyssTrialEmblemArt(glyph: def.glyph,
                                        tint: passed || current ? def.tint : def.tint.opacity(0.4))
                        .padding(8)
                }
                .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        Text("\(def.index + 1). \(def.name)")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(passed || current ? .inkBone : .inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        if passed {
                            PixelBadge(text: "ПРОЙДЕН", color: .inkAmberHi)
                        } else if current {
                            PixelBadge(text: "ТЕКУЩИЙ", color: .inkRedBright)
                        } else {
                            PixelBadge(text: "ЗАПЕРТ", color: .inkDim)
                        }
                    }
                    Text(def.desc)
                        .font(.pixel(9))
                        .foregroundColor((passed || current) ? .inkDim : .inkDim.opacity(0.65))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            Text("Нужно силы рейда: \(Fmt.n(required))")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(passed ? .inkAmberHi : (enoughPower ? .inkAmberHi : .inkRedBright))
            Text("Награда: +\(Fmt.n(rewardInfluence)) влияния · эссенции +\(def.essenceReward) · трофеи +\(def.trophyReward)")
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkAmberHi.opacity(passed || current ? 0.9 : 0.5))
                .fixedSize(horizontal: false, vertical: true)

            if passed {
                Text("ЭТАЖ ПРОЙДЕН")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
            } else if !current {
                Text("Портал закрыт — сначала пройди предыдущий этаж")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim.opacity(0.8))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Color.inkPanelHi.opacity(0.5))
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.35), lineWidth: 1))
            } else {
                Button {
                    if let outcome = game.attemptAbyssTrial() {
                        onPassed(outcome)
                    }
                } label: {
                    VStack(spacing: 2) {
                        Text("ИСПЫТАТЬ")
                            .font(.pixel(15, weight: .heavy))
                        Text("Цена: \(def.essenceCost) эссенция\(essenceSuffix(def.essenceCost))")
                            .font(.pixel(10, weight: .heavy))
                            .opacity(0.9)
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(PixelButtonStyle(base: canAttempt ? .inkRed : .inkPanelHi,
                                              text: canAttempt ? .inkBone : .inkDim))
                .disabled(!canAttempt)
                if !enoughPower {
                    Text("Не хватает силы рейда: нужно \(Fmt.n(required)), есть \(Fmt.n(game.raidPower)).")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkRedBright)
                } else if !enoughEssence {
                    Text("Не хватает эссенции бездны.")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkRedBright)
                }
            }
        }
        .padding(12)
        .background(Color.inkPanel.opacity(current || passed ? 1 : 0.6))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(current ? Color.inkAmber : (passed ? Color.inkAmberHi.opacity(0.75) : Color.inkPurple.opacity(0.35)),
                        lineWidth: current ? 3 : 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmber.opacity(current ? 0.06 : 0))
                .allowsHitTesting(false)
        )
    }
}

private func essenceSuffix(_ n: Int) -> String {
    let mod100 = n % 100
    if mod100 >= 12 && mod100 <= 14 { return "ий" }
    switch n % 10 {
    case 1: return "я"
    case 2, 3, 4: return "и"
    default: return "ий"
    }
}
