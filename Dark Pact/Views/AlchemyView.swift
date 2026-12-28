import SwiftUI
import Combine

/// Экран «Алхимическая лаборатория»: два слота варки, четыре эликсира
/// с фиксированными ценами. Готовый эликсир приходит в уведомление с кнопкой «Забрать».
struct AlchemyView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    private let brewTimer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    SectionHeader(title: "АЛХИМИЧЕСКАЯ ЛАБОРАТОРИЯ",
                                  subtitle: "Два слота варки. Эликсиры готовятся от 5 до 30 минут, цены фиксированные и не зависят от дохода.")
                    headerPanel()
                    activeEffectsSection
                    slotsSection
                    SectionHeader(title: "РЕЦЕПТЫ",
                                  subtitle: "Выбери эликсир и свободный слот. Готовый эликсир появится в уведомлении с кнопкой «Забрать».")
                    ForEach(AlchemyElixirID.allCases) { id in
                        elixirCard(id)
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
        .onReceive(brewTimer) { _ in
            game.refreshAlchemy()
        }
    }

    // MARK: Заголовочная панель

    private func headerPanel() -> some View {
        let canUnlock = game.canUnlockAlchemySecondSlot()
        return VStack(spacing: 8) {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "testtube.2", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("USDT: \(Fmt.rate(game.usdt)) · Влияние: \(Fmt.n(game.influence))")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text("Открыто слотов: \(game.alchemySlotCount) из \(AlchemyRule.slots)")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                }
                Spacer(minLength: 0)
            }
            if !game.alchemySecondSlotUnlocked {
                Button {
                    _ = game.unlockAlchemySecondSlot()
                } label: {
                    VStack(spacing: 2) {
                        Text("ОТКРЫТЬ ВТОРОЙ СЛОТ")
                        Text("\(Fmt.rate(AlchemyRule.secondSlotCost)) USDT")
                            .font(.pixel(10, weight: .heavy))
                            .opacity(0.85)
                    }
                }
                .buttonStyle(PixelButtonStyle(base: canUnlock ? .inkAmber : .inkPanelHi,
                                              text: canUnlock ? .inkBackground : .inkDim))
                .disabled(!canUnlock)
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    // MARK: Активные эффекты

    @ViewBuilder
    private var activeEffectsSection: some View {
        let tapOn = game.alchemyTapActive
        let incomeOn = game.alchemyIncomeActive
        let faithOn = game.alchemyFaithActive
        if tapOn || incomeOn || faithOn {
            TimelineView(.periodic(from: .now, by: 1)) { _ in
                VStack(spacing: 8) {
                    SectionHeader(title: "АКТИВНЫЕ ЭЛИКСИРЫ")
                    if tapOn {
                        effectRow(symbol: "bolt.fill",
                                  text: "Ярость: сила проповеди ×3",
                                  remain: game.alchemyTapRemaining,
                                  tint: .inkRedBright)
                    }
                    if incomeOn {
                        effectRow(symbol: "dollarsign.circle.fill",
                                  text: "Казна: весь доход USDT ×2",
                                  remain: game.alchemyIncomeRemaining,
                                  tint: .inkUsdt)
                    }
                    if faithOn {
                        effectRow(symbol: "flame.fill",
                                  text: "Вера людей секты ×2",
                                  remain: game.alchemyFaithRemaining,
                                  tint: .inkAmber)
                    }
                }
            }
        }
    }

    private func effectRow(symbol: String, text: String, remain: TimeInterval, tint: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.pixel(11))
                .foregroundColor(tint)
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

    // MARK: Слоты варки

    private var slotsSection: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            VStack(spacing: 8) {
                ForEach(0..<AlchemyRule.slots, id: \.self) { slot in
                    if slot == 1 && !game.alchemySecondSlotUnlocked {
                        lockedSlotPanel()
                    } else if let brew = game.alchemyBrew(in: slot) {
                        brewingSlotPanel(brew, slot: slot, now: timeline.date)
                    } else {
                        emptySlotPanel(slot)
                    }
                }
            }
        }
    }

    private func emptySlotPanel(_ slot: Int) -> some View {
        VStack(spacing: 4) {
            Text("СЛОТ \(slot + 1) · СВОБОДЕН")
                .font(.pixel(11, weight: .heavy))
                .tracking(1.1)
                .foregroundColor(.inkBone)
            Text("Выбери рецепт ниже, чтобы начать варку.")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .pixelPanel(border: .inkPurple.opacity(0.5))
    }

    private func lockedSlotPanel() -> some View {
        VStack(spacing: 4) {
            Text("СЛОТ 2 · ЗАКРЫТ")
                .font(.pixel(11, weight: .heavy))
                .tracking(1.1)
                .foregroundColor(.inkDim)
            Text("Открой второй слот за \(Fmt.rate(AlchemyRule.secondSlotCost)) USDT в панели выше.")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .pixelPanel(border: .inkPurple.opacity(0.4))
    }

    private func brewingSlotPanel(_ brew: AlchemyBrew, slot: Int, now: Date) -> some View {
        let remaining = brew.remaining(now: now)
        let progress = brew.progress(now: now)
        return VStack(spacing: 8) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: brew.symbol, tint: brew.elixir.tint, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text("СЛОТ \(slot + 1) · ВАРКА ИДЁТ")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.1)
                        .foregroundColor(.inkDim)
                    Text(brew.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(brew.elixir.effectText)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(brew.elixir.tint)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color.inkBackground.opacity(0.75))
                    Rectangle().fill(Color.inkAmber)
                        .frame(width: max(0, geo.size.width * progress))
                }
            }
            .frame(height: 8)
            .overlay(Rectangle().stroke(Color.black.opacity(0.65), lineWidth: 1))
            .overlay(Rectangle().stroke(Color.inkAmber.opacity(0.45), lineWidth: 1).padding(1))
            HStack {
                Text("Осталось: \(Fmt.clock(remaining))")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmber)
                Spacer()
                Text("\(Int((progress * 100).rounded()))%")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkDim)
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    // MARK: Карточка рецепта

    private func elixirCard(_ id: AlchemyElixirID) -> some View {
        let affordable = game.canAffordAlchemy(id)
        let availableInAny = game.canStartAlchemy(id, slot: 0) || game.canStartAlchemy(id, slot: 1)
        return VStack(spacing: 9) {
            HStack(alignment: .top, spacing: 12) {
                PixelIconBox(symbol: id.symbol, tint: id.tint, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text(id.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(id.desc)
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(id.effectText)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(id.tint)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Варка: \(Fmt.duration(id.brewDuration)) · Цена: \(id.priceText)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(affordable ? .inkAmberHi : .inkRedBright)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 7) {
                ForEach(0..<AlchemyRule.slots, id: \.self) { slot in
                    let unlocked = game.alchemySlotUnlocked(slot)
                    let busy = game.alchemyBrew(in: slot) != nil
                    let can = game.canStartAlchemy(id, slot: slot)
                    Button {
                        _ = game.startAlchemy(id, slot: slot)
                    } label: {
                        VStack(spacing: 1) {
                            Text("СЛОТ \(slot + 1)")
                                .font(.pixel(11, weight: .heavy))
                            Text(!unlocked ? "закрыт" : (busy ? "занят" : "свободен"))
                                .font(.pixel(8, weight: .heavy))
                                .opacity(0.85)
                        }
                    }
                    .buttonStyle(PixelButtonStyle(base: can ? .inkRed : .inkPanelHi,
                                                  text: can ? .inkBone : .inkDim))
                    .disabled(!can)
                }
            }
            if !affordable {
                Text(id.priceKind == .usdt ? "Не хватает USDT." : "Не хватает влияния.")
                    .font(.pixel(9))
                    .foregroundColor(.inkRed.opacity(0.95))
            } else if !availableInAny {
                Text("Нет свободного слота для варки.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
        }
        .padding(12)
        .pixelPanel(border: availableInAny ? id.tint.opacity(0.8) : .inkPurple.opacity(0.55))
    }
}
