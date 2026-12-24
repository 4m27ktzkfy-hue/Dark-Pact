import SwiftUI

// MARK: - Пиксельная эмблема рецепта

struct CryptEmblemArt: View {
    let recipe: CryptRecipeID
    let tint: Color

    private static let glyphs: [CryptRecipeID: [String]] = [
        .inquisitorSeal: [
            "..#####..",
            ".#######.",
            "##.###.##",
            "###.#.###",
            "#########",
            "###.#.###",
            "##.###.##",
            ".#######.",
            "..#####..",
        ],
        .preacherMirror: [
            "..#####..",
            ".#######.",
            ".##bbb##.",
            ".###bb##.",
            ".#######.",
            "..#####..",
            "....#....",
            "....#....",
            "...###...",
        ],
        .legateBrand: [
            "....#....",
            "...###...",
            "..#####..",
            ".##b#b##.",
            ".###b###.",
            ".##b#b##.",
            "..#####..",
            "...###...",
            "....#....",
        ],
    ]

    private var modernSymbol: String {
        switch recipe {
        case .inquisitorSeal: return "checkmark.seal.fill"
        case .preacherMirror: return "megaphone.fill"
        case .legateBrand: return "crown.fill"
        }
    }

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [tint.opacity(0.4), tint.opacity(0.04)],
                                         center: .center,
                                         startRadius: 2,
                                         endRadius: 40))
                Circle()
                    .stroke(tint.opacity(0.5), lineWidth: 1)
                    .padding(6)
                Image(systemName: modernSymbol)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(tint)
                    .shadow(color: tint.opacity(0.6), radius: 9)
            }
        } else {
            Canvas { context, size in
                let rows = Self.glyphs[recipe] ?? []
                let cols = 9
                let count = max(rows.count, 1)
                let cell = min(size.width / CGFloat(cols), size.height / CGFloat(count))
                let ox = (size.width - cell * CGFloat(cols)) / 2
                let oy = (size.height - cell * CGFloat(count)) / 2
                for (y, row) in rows.enumerated() {
                    for (x, ch) in row.enumerated() {
                        let color: Color?
                        switch ch {
                        case "#": color = tint
                        case "b": color = .inkBone.opacity(0.9)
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
}

// MARK: - Экран «Крипта»

struct CryptView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "КРИПТА",
                                  subtitle: "Военные трофеи и влияние превращаются в кованые артефакты. У каждого рецепта три уровня ковки.")
                    headerPanel
                    ForEach(CryptRecipeDef.all) { def in
                        CryptRecipeCard(def: def)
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
        let forged = CryptRecipeID.allCases.reduce(0) { $0 + game.cryptLevel($1) }
        let total = CryptRecipeDef.all.reduce(0) { $0 + $1.maxLevel }
        return HStack(spacing: 12) {
            PixelIconBox(symbol: "hammer", tint: .inkAmberHi, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text("Трофеев в казне: \(game.raidTrophies)")
                    .font(.pixel(14, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Text("Выковано артефактов: \(forged) из \(total) · трофеи добываются в рейдах на чужие секты")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }
}

// MARK: - Карточка рецепта

struct CryptRecipeCard: View {
    @EnvironmentObject private var game: GameState
    let def: CryptRecipeDef

    @State private var flash = false

    private var level: Int { game.cryptLevel(def.id) }
    private var maxed: Bool { game.isCryptMaxed(def) }
    private var trophyCost: Int { game.cryptTrophyCost(def) }
    private var influenceCost: Double { game.cryptInfluenceCost(def) }
    private var enoughTrophies: Bool { game.raidTrophies >= trophyCost }
    private var enoughInfluence: Bool { game.influence >= influenceCost }
    private var affordable: Bool { game.canForgeCrypt(def) }

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.inkPanelHi)
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.45), lineWidth: 2)
                    CryptEmblemArt(recipe: def.id, tint: def.tint)
                        .padding(10)
                }
                .frame(width: 64, height: 64)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(def.name)
                            .font(.pixel(14, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                        PixelBadge(text: "ур. \(level)/\(def.maxLevel)", color: .inkAmberHi)
                    }
                    Text(def.desc)
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Text("Трофеев: \(game.raidTrophies)")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                }
                Spacer(minLength: 0)
            }

            SegmentBar(total: def.maxLevel, filled: level, color: .inkAmberHi, height: 10)

            VStack(spacing: 4) {
                HStack {
                    Text("Сейчас")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text(def.bonusLine(level))
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(level > 0 ? .inkAmberHi : .inkDim)
                }
                HStack {
                    Text("Следующий уровень")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text(maxed ? "предел" : def.bonusLine(level + 1))
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(maxed ? .inkAmberHi : .inkBone)
                }
            }
            .padding(8)
            .background(Color.inkBackground.opacity(0.55))
            .cornerRadius(3)

            if maxed {
                Text("АРТЕФАКТ ВЫКОВАН")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
            } else {
                Text("Цена: \(trophyCost) \(trophyWord(trophyCost)) · \(Fmt.n(influenceCost)) влияния")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(affordable ? .inkAmberHi : (enoughTrophies ? .inkRedBright : .inkDim))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                if !enoughTrophies {
                    Text("Не хватает трофеев — разбивай чужие секты во вкладке «Рейды».")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                } else if !enoughInfluence {
                    Text("Не хватает влияния.")
                        .font(.pixel(9))
                        .foregroundColor(.inkRed.opacity(0.95))
                        .multilineTextAlignment(.center)
                }
                Button {
                    if game.forgeCrypt(def.id) { pulseFlash() }
                } label: {
                    Text("ВЫКОВАТЬ")
                        .font(.pixel(16, weight: .heavy))
                        .padding(.vertical, 4)
                }
                .buttonStyle(PixelButtonStyle(base: affordable ? .inkAmber : .inkPanelHi,
                                              text: affordable ? .inkBackground : .inkDim))
                .disabled(!affordable)
            }
        }
        .padding(12)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkAmber.opacity(0.95)
                        : maxed ? Color.inkAmber.opacity(0.6)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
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

private func trophyWord(_ n: Int) -> String {
    let mod100 = n % 100
    if mod100 >= 12 && mod100 <= 14 { return "трофеев" }
    switch n % 10 {
    case 1: return "трофей"
    case 2, 3, 4: return "трофея"
    default: return "трофеев"
    }
}
