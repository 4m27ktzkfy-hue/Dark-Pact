import SwiftUI

// MARK: - Пиксельный силуэт фамильяра

struct FamiliarSilhouetteArt: View {
    let glyph: [String]
    var symbol: String = "pawprint.fill"
    let tint: Color

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [tint.opacity(0.38), tint.opacity(0.04)],
                                         center: .center,
                                         startRadius: 2,
                                         endRadius: 34))
                Circle()
                    .stroke(tint.opacity(0.45), lineWidth: 1)
                    .padding(6)
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(tint)
                    .shadow(color: tint.opacity(0.65), radius: 8)
            }
        } else {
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
                        case "b": color = Color.inkBone.opacity(0.9)
                        default: color = nil
                        }
                        if let color {
                            context.fill(
                                Path(CGRect(x: ox + CGFloat(x) * cell,
                                            y: oy + CGFloat(y) * cell,
                                            width: cell,
                                            height: cell)),
                                with: .color(color)
                            )
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Экран «Фамильяры»

struct FamiliarsView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
    ]

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ФАМИЛЬЯРЫ",
                                  subtitle: "Эссенция бездны и трофеи тратятся на приручение фамильяров. У каждого пять уровней, и каждый уровень усиливает его дар навсегда.")
                    headerPanel
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(FamiliarDef.all) { def in
                            FamiliarCard(def: def)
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
        .preferredColorScheme(.dark)
    }

    private var headerPanel: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: "pawprint.fill", tint: .inkAmberHi, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text("Эссенции: \(game.abyssEssence) · Трофеи: \(game.raidTrophies)")
                    .font(.pixel(13, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text("Приручено уровней: \(game.familiarTotalLevels) из \(FamiliarDef.all.count * 5)")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }
}

// MARK: - Карточка фамильяра

private struct FamiliarCard: View {
    @EnvironmentObject private var game: GameState
    let def: FamiliarDef

    @State private var flash = false

    var body: some View {
        let level = game.familiarLevel(def.id)
        let maxed = level >= def.maxLevel
        let affordable = game.canUpgradeFamiliar(def)
        let cost = game.familiarCost(def)
        VStack(spacing: 7) {
            HStack(alignment: .top, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.inkPanelHi)
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.45), lineWidth: 2)
                    FamiliarSilhouetteArt(glyph: def.glyph,
                                          symbol: def.symbol,
                                          tint: level > 0 ? def.tint : def.tint.opacity(0.55))
                        .padding(8)
                }
                .frame(width: 56, height: 56)
                VStack(alignment: .leading, spacing: 3) {
                    Text(def.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    PixelBadge(text: "ур. \(level)/\(def.maxLevel)",
                               color: level > 0 ? .inkAmberHi : .inkDim)
                    Text(level > 0 ? "Сейчас: \(def.bonusText(level: level))" : "Ещё не приручён")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(level > 0 ? .inkAmberHi : .inkDim)
                        .lineLimit(2)
                        .minimumScaleFactor(0.65)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            Text(def.desc)
                .font(.pixel(8))
                .foregroundColor(.inkDim)
                .lineLimit(4)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            SegmentBar(total: def.maxLevel, filled: level, color: .inkAmberHi, height: 8)
            Text(maxed ? "Предел силы" : "Далее: \(def.bonusText(level: level + 1))")
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(maxed ? .inkAmberHi : .inkBone)
                .lineLimit(2)
                .minimumScaleFactor(0.65)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            if maxed {
                Text("ПРЕДЕЛ")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 1))
            } else {
                Button {
                    if game.upgradeFamiliar(def.id) { pulseFlash() }
                } label: {
                    VStack(spacing: 2) {
                        Text(level == 0 ? "ПРИРУЧИТЬ" : "УКРЕПИТЬ")
                            .font(.pixel(12, weight: .heavy))
                        Text(familiarCostText(def, cost: cost))
                            .font(.pixel(9, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                            .opacity(0.9)
                    }
                    .foregroundColor(affordable ? .inkBackground : .inkDim)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(affordable ? Color.inkAmber : Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.5), lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
                .disabled(!affordable)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(maxed ? Color.inkAmber.opacity(0.6)
                        : affordable ? Color.inkAmber.opacity(0.95)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.26 : 0))
                .allowsHitTesting(false)
        )
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

private func familiarCostText(_ def: FamiliarDef, cost: Int) -> String {
    switch def.payKind {
    case .essence:
        return "\(cost) \(familiarEssenceWord(cost))"
    case .trophies:
        return "\(cost) \(familiarTrophyWord(cost))"
    }
}

private func familiarTrophyWord(_ n: Int) -> String {
    let mod100 = n % 100
    if mod100 >= 12 && mod100 <= 14 { return "трофеев" }
    switch n % 10 {
    case 1: return "трофей"
    case 2, 3, 4: return "трофея"
    default: return "трофеев"
    }
}

private func familiarEssenceWord(_ n: Int) -> String {
    let mod100 = n % 100
    if mod100 >= 12 && mod100 <= 14 { return "эссенций" }
    switch n % 10 {
    case 1: return "эссенция"
    case 2, 3, 4: return "эссенции"
    default: return "эссенций"
    }
}
