import SwiftUI

/// Влияние на СМИ и звёзд: медиаимперия и завербованные знаменитости.
struct MediaStarsView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "СМИ И ЗВЁЗДЫ",
                                  subtitle: "Медиаимперия разносит слово Пакта по миру, а кумиры делают его модным.")
                    statsPanel
                    SectionHeader(title: "СМИ",
                                  subtitle: "Каждый уровень: +охват, +доход СМИ и +бонус к наградам всплесков и пропаганде.")
                    ForEach(MediaOutletDef.all) { def in
                        MediaOutletRow(def: def)
                    }
                    SectionHeader(title: "ЗВЁЗДЫ",
                                  subtitle: "Завербованные звёзды дают постоянный процент ко всему доходу и усиливают публичные разоблачения.")
                    ForEach(StarDef.all) { def in
                        StarRow(def: def)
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

    private var statsPanel: some View {
        VStack(spacing: 9) {
            StatRow(label: "Медиа-охват", value: Fmt.n(game.mediaReach), valueColor: .inkAmberHi)
            StatRow(label: "Бонус медиа", value: "×\(Fmt.rate(game.mediaBoost))", valueColor: .inkAmberHi)
            StatRow(label: "Доход СМИ", value: "+\(Fmt.rate(game.mediaIncomePerSecond)) USDT/с", valueColor: .inkUsdt)
            Divider().background(Color.inkPurple.opacity(0.5))
            StatRow(label: "Звёзд завербовано", value: "\(game.starsTotalLevels)")
            StatRow(label: "Сила звёзд", value: Fmt.rate(game.starPower), valueColor: .inkAmberHi)
            StatRow(label: "Бонус звёзд", value: "×\(Fmt.rate(game.starsMultiplier))", valueColor: .inkAmberHi)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }
}

// MARK: - Строка СМИ

struct MediaOutletRow: View {
    @EnvironmentObject private var game: GameState
    let def: MediaOutletDef

    @State private var flash = false

    private var lvl: Int { game.mediaOutletLevel(def.id) }
    private var unlocked: Bool { game.isMediaOutletUnlocked(def) }
    private var maxed: Bool { lvl >= def.maxLevel }
    private var cost: Double { def.cost(lvl) }
    private var affordable: Bool { unlocked && !maxed && game.usdt >= cost }

    var body: some View {
        HStack(spacing: 10) {
            PixelIconBox(symbol: unlocked ? def.symbol : "lock.fill",
                         tint: unlocked ? (lvl > 0 ? .inkAmberHi : .inkAmber.opacity(0.75)) : .inkDim.opacity(0.7),
                         size: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(def.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(unlocked ? .inkBone : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    if lvl > 0 {
                        PixelBadge(text: "ур. \(lvl)/\(def.maxLevel)", color: .inkAmber)
                    }
                    if maxed {
                        PixelBadge(text: "МАКС", color: .inkAmberHi)
                    }
                }
                if unlocked {
                    Text("За ур.: охват +\(Fmt.n(def.reachPerLevel)) · доход +\(Fmt.rate(def.incomePerLevel)) USDT/с · бонус медиа +\(Fmt.rate(def.boostPerLevel * 100))%")
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi.opacity(0.85))
                    Text("Сейчас: охват +\(Fmt.n(def.reachPerLevel * Double(lvl))) · доход +\(Fmt.rate(def.incomePerLevel * Double(lvl))) USDT/с")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                    Text(def.flavor)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.75))
                } else {
                    Text("Откроется при \(Fmt.n(def.unlockAt)) всего влияния")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkRed.opacity(0.95))
                    Text(def.flavor)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.65))
                }
            }
            Spacer(minLength: 4)
            if maxed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(15))
                    .foregroundColor(.inkAmberHi)
            } else if unlocked {
                PixelBuyButton(title: lvl == 0 ? "ОТКРЫТЬ" : "УЛУЧШИТЬ", caption: "\(Fmt.n(cost))", affordable: affordable, currency: "USDT") {
                    if game.buyMediaOutlet(def.id) { pulseFlash() }
                }
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRed.opacity(0.6))
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkRed.opacity(0.9)
                        : unlocked ? Color.inkPurple.opacity(0.5)
                        : Color.inkPurple.opacity(0.28), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Строка звезды

struct StarRow: View {
    @EnvironmentObject private var game: GameState
    let def: StarDef

    @State private var flash = false

    private var lvl: Int { game.starLevel(def.id) }
    private var unlocked: Bool { game.isStarUnlocked(def) }
    private var maxed: Bool { lvl >= def.maxLevel }
    private var cost: Double { def.cost(lvl) }
    private var affordable: Bool { unlocked && !maxed && game.usdt >= cost }

    var body: some View {
        HStack(spacing: 10) {
            PixelIconBox(symbol: unlocked ? def.symbol : "lock.fill",
                         tint: unlocked ? (lvl > 0 ? .inkAmberHi : .inkAmber.opacity(0.75)) : .inkDim.opacity(0.7),
                         size: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(def.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(unlocked ? .inkBone : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    if lvl > 0 {
                        PixelBadge(text: "ур. \(lvl)/\(def.maxLevel)", color: .inkAmber)
                    }
                    if maxed {
                        PixelBadge(text: "МАКС", color: .inkAmberHi)
                    }
                }
                if unlocked {
                    Text("За ур.: +\(Fmt.rate(def.bonusPerLevel * 100))% ко всему доходу · сила звёзд +1")
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi.opacity(0.85))
                    Text(def.flavor)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.75))
                } else {
                    Text("Откроется при \(Fmt.n(def.unlockAt)) всего влияния")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkRed.opacity(0.95))
                    Text(def.flavor)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.65))
                }
            }
            Spacer(minLength: 4)
            if maxed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(15))
                    .foregroundColor(.inkAmberHi)
            } else if unlocked {
                PixelBuyButton(title: lvl == 0 ? "НАНЯТЬ" : "УЛУЧШИТЬ", caption: "\(Fmt.n(cost))", affordable: affordable, currency: "USDT") {
                    if game.buyStar(def.id) { pulseFlash() }
                }
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRed.opacity(0.6))
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkRed.opacity(0.9)
                        : unlocked ? Color.inkPurple.opacity(0.5)
                        : Color.inkPurple.opacity(0.28), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}
