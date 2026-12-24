import SwiftUI

// MARK: - Экран «Чёрный рынок»

struct BlackMarketView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ЧЁРНЫЙ РЫНОК",
                                  subtitle: "Торговцы тьмы раз в сутки выкладывают четыре лота: реликвии и обмен ресурсов за трофеи или эссенцию бездны. Каждый лот можно купить один раз.")
                    headerPanel
                    activeEffectsSection
                    ForEach(BlackMarketLotDef.all) { lot in
                        BlackMarketLotCard(lot: lot)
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
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "cart.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Трофеи: \(game.raidTrophies) · Эссенции: \(game.abyssEssence)")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text("Куплено сегодня: \(game.blackMarketPurchasedCount()) из \(BlackMarketLotDef.all.count)")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                }
                Spacer(minLength: 0)
            }
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                Text("Новые лоты через: \(Fmt.duration(game.blackMarketSecondsUntilRefresh(now: timeline.date)))")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkAmber)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    @ViewBuilder
    private var activeEffectsSection: some View {
        let incomeOn = game.blackMarketIncomeActive
        let raidOn = game.blackMarketRaidActive
        if incomeOn || raidOn {
            TimelineView(.periodic(from: .now, by: 1)) { _ in
                VStack(spacing: 8) {
                    SectionHeader(title: "АКТИВНЫЕ ЭФФЕКТЫ")
                    if incomeOn {
                        effectRow(symbol: "flame.fill",
                                  text: "Кровавая свеча: ×2 ко всему доходу",
                                  remain: game.blackMarketIncomeRemaining)
                    }
                    if raidOn {
                        effectRow(symbol: "shield.fill",
                                  text: "Печать террора: ×1,5 к силе рейдов",
                                  remain: game.blackMarketRaidRemaining)
                    }
                }
            }
        }
    }

    private func effectRow(symbol: String, text: String, remain: TimeInterval) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.pixel(11))
                .foregroundColor(.inkAmberHi)
            Text(text)
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkBone)
            Spacer(minLength: 4)
            Text("ещё \(Fmt.duration(remain))")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkAmberHi)
        }
        .padding(10)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }
}

// MARK: - Карточка лота

private struct BlackMarketLotCard: View {
    @EnvironmentObject private var game: GameState
    let lot: BlackMarketLotDef

    @State private var flash = false

    var body: some View {
        let bought = game.blackMarketLotBought(lot)
        let canBuy = game.canBuyBlackMarketLot(lot)
        let priceText = lotPriceText(lot)
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                PixelIconBox(symbol: lot.symbol,
                             tint: bought ? .inkDim : lot.tint,
                             size: 46)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(lot.name)
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(bought ? .inkDim : .inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        if bought {
                            PixelBadge(text: "КУПЛЕНО", color: .inkAmberHi)
                        }
                    }
                    Text(lot.desc)
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            Text("Цена: \(priceText)")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(bought ? .inkDim : (canBuy ? .inkAmberHi : .inkRedBright))
            Button {
                if game.buyBlackMarketLot(lot.id) { pulseFlash() }
            } label: {
                Text("КУПИТЬ")
                    .font(.pixel(14, weight: .heavy))
                    .padding(.vertical, 4)
            }
            .buttonStyle(PixelButtonStyle(base: canBuy ? .inkAmber : .inkPanelHi,
                                          text: canBuy ? .inkBackground : .inkDim))
            .disabled(!canBuy)
            if !bought && !canBuy {
                Text(lot.priceKind == .trophies ? "Не хватает трофеев." : "Не хватает эссенции бездны.")
                    .font(.pixel(9))
                    .foregroundColor(.inkRed.opacity(0.95))
            }
        }
        .padding(12)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(bought ? Color.inkPurple.opacity(0.4)
                        : canBuy ? Color.inkAmber.opacity(0.95)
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

private func lotPriceText(_ lot: BlackMarketLotDef) -> String {
    switch lot.priceKind {
    case .trophies:
        return "\(lot.price) \(trophyWord(lot.price))"
    case .essence:
        return "\(lot.price) \(essenceWord(lot.price))"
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

private func essenceWord(_ n: Int) -> String {
    let mod100 = n % 100
    if mod100 >= 12 && mod100 <= 14 { return "эссенций" }
    switch n % 10 {
    case 1: return "эссенция"
    case 2, 3, 4: return "эссенции"
    default: return "эссенций"
    }
}
