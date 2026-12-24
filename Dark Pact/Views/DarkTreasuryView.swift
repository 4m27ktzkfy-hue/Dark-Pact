import SwiftUI

// MARK: - Экран «Казна»

struct DarkTreasuryView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "КАЗНА",
                                  subtitle: "Обмен ресурсами: влияние — в трофеи, трофеи — в эссенцию, эссенция — в большое влияние. Курс слегка меняется раз в сутки.")
                    resourceStrip
                    exchangeCards
                    rateTimerPanel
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

    // MARK: Запасы

    private var resourceStrip: some View {
        HStack(spacing: 4) {
            resourceCard(title: "ВЛИЯНИЕ", symbol: "flame.fill", value: Fmt.n(game.influence), tint: .inkAmberHi)
            arrowGlyph
            resourceCard(title: "ТРОФЕИ", symbol: "shield.fill", value: "\(game.raidTrophies)", tint: .inkRedBright)
            arrowGlyph
            resourceCard(title: "ЭССЕНЦИЯ", symbol: "sparkles", value: "\(game.abyssEssence)", tint: .inkPurple)
        }
    }

    private var arrowGlyph: some View {
        Image(systemName: "arrow.right")
            .font(.pixel(11, weight: .heavy))
            .foregroundColor(.inkAmber)
    }

    private func resourceCard(title: String, symbol: String, value: String, tint: Color) -> some View {
        VStack(spacing: 5) {
            PixelIconBox(symbol: symbol, tint: tint, size: 40)
            Text(title)
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(.inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(value)
                .font(.pixel(13, weight: .heavy))
                .foregroundColor(.inkBone)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(tint.opacity(0.55), lineWidth: 2))
    }

    // MARK: Обмен

    private var exchangeCards: some View {
        VStack(spacing: 10) {
            TreasuryExchangeCard(
                symbol: "shield.fill",
                title: "ВЛИЯНИЕ → ТРОФЕЙ",
                detail: "Получить 1 трофей",
                price: "Цена: \(Fmt.n(game.treasuryInfluencePerTrophy())) влияния",
                shortfall: "Не хватает влияния",
                enabled: game.canExchangeInfluenceForTrophy()
            ) {
                game.exchangeInfluenceForTrophy()
            }
            TreasuryExchangeCard(
                symbol: "sparkles",
                title: "ТРОФЕИ → ЭССЕНЦИЯ",
                detail: "Получить 1 эссенцию",
                price: "Цена: \(game.treasuryTrophiesPerEssence()) \(trophyWord(game.treasuryTrophiesPerEssence()))",
                shortfall: "Не хватает трофеев — разбивай чужие секты во вкладке «Рейды»",
                enabled: game.canExchangeTrophiesForEssence()
            ) {
                game.exchangeTrophiesForEssence()
            }
            TreasuryExchangeCard(
                symbol: "flame.fill",
                title: "ЭССЕНЦИЯ → ВЛИЯНИЕ",
                detail: "Получить +\(Fmt.n(game.treasuryInfluencePerEssence())) влияния",
                price: "Цена: 1 эссенция",
                shortfall: "Нет эссенции — добудь её в обмене трофеев или в Бездне",
                enabled: game.canExchangeEssenceForInfluence()
            ) {
                game.exchangeEssenceForInfluence()
            }
        }
    }

    // MARK: Таймер курса

    private var rateTimerPanel: some View {
        HStack(spacing: 10) {
            PixelIconBox(symbol: "clock.fill", tint: .inkAmberHi, size: 38)
            VStack(alignment: .leading, spacing: 3) {
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    Text("Курс обновится через \(Fmt.duration(FestivalCalendar.secondsUntilNextDay(now: timeline.date)))")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text("Каждую полночь казна слегка меняет цены обмена.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }
}

// MARK: - Карточка обмена

private struct TreasuryExchangeCard: View {
    let symbol: String
    let title: String
    let detail: String
    let price: String
    let shortfall: String
    let enabled: Bool
    let action: () -> Bool

    @State private var flash = false

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                PixelIconBox(symbol: symbol, tint: enabled ? .inkAmber : .inkDim, size: 42)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(detail)
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }

            Button {
                if action() { pulseFlash() }
            } label: {
                VStack(spacing: 3) {
                    Text("ОБМЕНЯТЬ")
                        .font(.pixel(15, weight: .heavy))
                    Text(price)
                        .font(.pixel(10, weight: .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .buttonStyle(PixelButtonStyle(base: enabled ? .inkAmber : .inkPanelHi,
                                          text: enabled ? .inkBackground : .inkDim))
            .disabled(!enabled)

            if !enabled {
                Text(shortfall)
                    .font(.pixel(9))
                    .foregroundColor(.inkRed.opacity(0.95))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(12)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(enabled ? Color.inkAmber.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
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
