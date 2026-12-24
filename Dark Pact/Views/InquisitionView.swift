import SwiftUI

// MARK: - Экран «Дела инквизиции»

struct InquisitionView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var result: HeresyResult?
    @State private var flash = false

    private var sortedCases: [HeresyCase] {
        game.heresyCases.sorted { $0.expiresAt < $1.expiresAt }
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ДЕЛА ИНКВИЗИЦИИ",
                                  subtitle: "В обращённых странах вспыхивает ересь. Отправь инквизиторов за влияние, пока дело не закрылось само: промедление снижает доход страны.")
                    headerPanel
                    investigatorsSection
                    if sortedCases.isEmpty {
                        emptyState
                    } else {
                        ForEach(sortedCases) { heresy in
                            HeresyScrollCard(heresy: heresy) { outcome in
                                result = outcome
                                pulseFlash()
                            }
                        }
                    }
                    penaltiesSection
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

    // MARK: Сводка

    private var headerPanel: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: "magnifyingglass", tint: .inkAmberHi, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text("Дел в работе: \(game.heresyCases.count) из \(GameState.maxHeresyCases)")
                    .font(.pixel(13, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Text("Успех даёт влияние, трофей или эссенцию бездны. Просроченное дело снижает доход страны вдвое на \(Fmt.duration(GameState.heresyPenaltyDuration)).")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    // MARK: Дознаватели

    private var investigatorsSection: some View {
        let count = game.heresyInvestigators
        let maxCount = GameState.maxInvestigators
        let cost = game.investigatorCost()
        let maxed = count >= maxCount
        let affordable = !maxed && game.influence >= cost
        return VStack(spacing: 10) {
            SectionHeader(title: "ДОЗНАВАТЕЛИ",
                          subtitle: "Каждый дознаватель раз в 2 минуты сам выходит на облаву и пытается закрыть самое срочное дело. Успех — 60%, при провале дело остаётся в работе. Влияние за попытку не тратится.")
            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    PixelIconBox(symbol: "binoculars.fill",
                                 tint: count > 0 ? .inkAmberHi : .inkDim,
                                 size: 44)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Дознаватели: \(count) из \(maxCount)")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                        if count > 0 {
                            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                                let remain = game.investigatorRaidRemaining(now: timeline.date)
                                Text("До следующей облавы: \(Fmt.clock(remain))")
                                    .font(.pixel(10, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            }
                        } else {
                            Text("Нанятые дознаватели сохраняются между сессиями.")
                                .font(.pixel(10))
                                .foregroundColor(.inkDim)
                        }
                    }
                    Spacer(minLength: 0)
                }
                if maxed {
                    Text("ВСЕ ДОЗНАВАТЕЛИ НАНЯТЫ")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.inkPanelHi)
                        .cornerRadius(UIStyle.smallRadius)
                        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
                } else {
                    Button {
                        if game.hireInvestigator() { pulseFlash() }
                    } label: {
                        VStack(spacing: 3) {
                            Text("НАНЯТЬ ДОЗНАВАТЕЛЯ")
                                .font(.pixel(14, weight: .heavy))
                            Text("\(Fmt.n(cost)) влияния")
                                .font(.pixel(10, weight: .heavy))
                                .opacity(0.9)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                                  text: affordable ? .inkBone : .inkDim))
                    .disabled(!affordable)
                    if !affordable {
                        Text("Не хватает влияния.")
                            .font(.pixel(9))
                            .foregroundColor(.inkRed.opacity(0.95))
                    }
                }
            }
            .padding(12)
            .pixelPanel(border: count > 0 ? .inkAmber.opacity(0.75) : .inkPurple.opacity(0.6))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: game.countryCount == 0 ? "flag.fill" : "checkmark.seal.fill")
                .font(.pixel(22))
                .foregroundColor(.inkDim)
            Text(game.countryCount == 0
                 ? "Секте пока негде ереси пустить корни: сначала обрати страну."
                 : "Пока тихо. Ересь вспыхнет в обращённых странах сама, когда придёт время.")
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }

    // MARK: Последствия ереси

    @ViewBuilder
    private var penaltiesSection: some View {
        let active = game.heresyPenalties.values
            .filter { $0.endsAt > Date() }
            .sorted { $0.endsAt < $1.endsAt }
        if !active.isEmpty {
            VStack(spacing: 10) {
                SectionHeader(title: "ПОСЛЕДСТВИЯ ЕРЕСИ")
                VStack(spacing: 8) {
                    ForEach(active, id: \.countryID) { penalty in
                        TimelineView(.periodic(from: .now, by: 1)) { timeline in
                            let remain = game.penaltyRemaining(penalty, now: timeline.date)
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.pixel(11))
                                    .foregroundColor(.inkRedBright)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(CountryDef.def(penalty.countryID)?.name ?? "Страна")
                                        .font(.pixel(11, weight: .heavy))
                                        .foregroundColor(.inkBone)
                                    Text("Доход страны −\(Int(((1 - penalty.incomeFactor) * 100).rounded()))%")
                                        .font(.pixel(9))
                                        .foregroundColor(.inkAmberHi)
                                }
                                Spacer(minLength: 4)
                                Text("ещё \(Fmt.duration(remain))")
                                    .font(.pixel(10, weight: .heavy))
                                    .foregroundColor(.inkRedBright)
                            }
                        }
                    }
                }
                .padding(12)
                .pixelPanel(border: .inkRed.opacity(0.6))
            }
        }
    }

    // MARK: Оверлеи

    private var flashOverlay: some View {
        Color.inkAmberHi
            .opacity(flash ? 0.16 : 0)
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
                    Image(systemName: result.success ? "checkmark.seal.fill" : "xmark.seal.fill")
                        .font(.pixel(28))
                        .foregroundColor(result.success ? .inkAmberHi : .inkRedBright)
                    Text(result.success ? "ЕРЕСЬ ИСКОРЕНЕНА" : "ЕРЕСЬ УЦЕЛЕЛА")
                        .font(.pixel(15, weight: .heavy))
                        .foregroundColor(result.success ? .inkAmberHi : .inkRedBright)
                        .tracking(2)
                        .multilineTextAlignment(.center)
                    Text("\(result.title) · \(result.countryName)")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .multilineTextAlignment(.center)
                    Text(result.text)
                        .font(.pixel(11))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                    Button("ПОНЯТНО") {
                        self.result = nil
                    }
                    .buttonStyle(PixelButtonStyle(base: result.success ? .inkRed : .inkPanelHi))
                }
                .padding(16)
                .background(Color.inkPanel)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke((result.success ? Color.inkAmber : Color.inkRed).opacity(0.8), lineWidth: 2))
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

// MARK: - Карточка-свиток дела

private struct HeresyScrollCard: View {
    @EnvironmentObject private var game: GameState
    let heresy: HeresyCase
    let onResolve: (HeresyResult) -> Void

    @State private var flash = false

    private var countryName: String {
        CountryDef.def(heresy.countryID)?.name ?? "Страна"
    }

    private var affordable: Bool { game.influence >= heresy.cost }

    var body: some View {
        let template = HeresyTrialTemplate.def(heresy.templateID)
        let title = template?.title ?? "Ересь"
        let symbol = template?.symbol ?? "exclamationmark.triangle.fill"
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .top, spacing: 10) {
                PixelIconBox(symbol: symbol, tint: .inkAmber, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                    Text("Страна: \(countryName)")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                }
                Spacer(minLength: 4)
                sealBadge
            }
            Text(template?.desc ?? "Вера дала трещину. Инквизиторы ждут приказа.")
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
            Text("Если не успеть — доход страны \(countryName) упадёт вдвое на \(Fmt.duration(GameState.heresyPenaltyDuration)).")
                .font(.pixel(9))
                .foregroundColor(.inkRed.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let remain = game.heresyRemaining(heresy, now: timeline.date)
                let ratio = game.heresyProgress(heresy, now: timeline.date)
                VStack(spacing: 5) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.inkPurple.opacity(0.3))
                            RoundedRectangle(cornerRadius: 2)
                                .fill(remain < 120 ? Color.inkRedBright : Color.inkAmberHi)
                                .frame(width: max(2, geo.size.width * CGFloat(ratio)))
                        }
                    }
                    .frame(height: 8)
                    HStack {
                        Text("Осталось: \(heresyRemainingText(remain))")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(remain < 120 ? .inkRedBright : .inkAmberHi)
                        Spacer()
                        Text("Награда: влияние, трофей или эссенция")
                            .font(.pixel(8))
                            .foregroundColor(.inkDim)
                    }
                }
            }
            Button {
                if let outcome = game.sendInquisitors(to: heresy.id) {
                    onResolve(outcome)
                    pulseFlash()
                }
            } label: {
                VStack(spacing: 3) {
                    Text("ОТПРАВИТЬ ИНКВИЗИТОРОВ")
                        .font(.pixel(14, weight: .heavy))
                    Text("\(Fmt.n(heresy.cost)) влияния")
                        .font(.pixel(10, weight: .heavy))
                        .opacity(0.9)
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                          text: affordable ? .inkBone : .inkDim))
            .disabled(!affordable)
            if !affordable {
                Text("Не хватает влияния.")
                    .font(.pixel(9))
                    .foregroundColor(.inkRed.opacity(0.95))
            }
        }
        .padding(12)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkRed.opacity(0.85) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.26 : 0))
                .allowsHitTesting(false)
        )
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private var sealBadge: some View {
        ZStack {
            Circle().fill(Color.inkRed)
            Circle().stroke(Color.black.opacity(0.55), lineWidth: 2)
            Circle().stroke(Color.inkAmber.opacity(0.6), lineWidth: 1)
                .padding(4)
            Image(systemName: "flame.fill")
                .font(.pixel(11))
                .foregroundColor(.inkBone)
        }
        .frame(width: 32, height: 32)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

private func heresyRemainingText(_ seconds: TimeInterval) -> String {
    if seconds < 60 { return "менее 1 мин" }
    if seconds < 3600 { return "\(Int(seconds / 60)) мин" }
    let total = Int(seconds)
    return "\(total / 3600) ч \((total % 3600) / 60) мин"
}
