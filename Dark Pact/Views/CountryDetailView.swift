import SwiftUI

private struct BranchSelection: Identifiable {
    let index: Int
    var id: Int { index }
}

/// Экран страны: шесть сфер влияния, филиалы в реальных городах и доход.
struct CountryDetailView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    let country: CountryDef
    @State private var showLegates = false
    @State private var guardFlash = false
    @State private var selectedBranch: BranchSelection?

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    header
                    incomePanel
                    progressPanel
                    legatesButton
                    SectionHeader(title: "СФЕРЫ ВЛИЯНИЯ",
                                  subtitle: "Каждая операция поднимает сферу на \(100 / SphereID.segments)%. Цена операций — в USDT. У каждой сферы свой бонус; все шесть до 100% — страна под Пактом: +50% к доходу и особый бонус.")
                    ForEach(SphereDef.all) { sphere in
                        SphereRow(country: country, sphere: sphere)
                    }
                    SectionHeader(title: "ФИЛИАЛЫ В ГОРОДАХ",
                                  subtitle: "Каждый филиал даёт +\(Fmt.rate(GameState.branchIncomeBonus * 100))% к доходу страны и усиливает особую сферу «\(country.specialtyDef.name)» на +50% к её вкладу.")
                    branchesProgressPanel
                    ForEach(country.cities.indices, id: \.self) { index in
                        BranchRow(country: country, cityIndex: index) {
                            selectedBranch = BranchSelection(index: index)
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
                .padding(16)
            }
        }
        .sheet(isPresented: $showLegates) {
            LegatesView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(item: $selectedBranch) { selection in
            BranchDetailView(country: country, cityIndex: selection.index)
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .onAppear { game.acknowledgeCapture(country.id) }
        .preferredColorScheme(.dark)
    }

    private var legatesButton: some View {
        Button {
            showLegates = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "person.crop.circle.badge.checkmark", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ЛЕГАТЫ ПАКТА")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(legateSubtitle)
                        .font(.pixel(10))
                        .foregroundColor(game.hasLegate(country.id) ? .inkAmberHi : .inkDim)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.pixel(12))
                    .foregroundColor(.inkDim)
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(game.hasLegate(country.id) ? Color.inkAmber.opacity(0.9) : Color.inkAmber.opacity(0.6), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var legateSubtitle: String {
        if game.hasLegate(country.id) {
            return "Легат на службе · операция через \(Fmt.clock(game.legateRemaining(country.id)))"
        }
        return "Свободных легатов: \(game.legatesFree) · нанято \(game.legatesHired) из \(GameState.maxLegates)"
    }

    // MARK: Стражи границ

    private var borderGuardsPanel: some View {
        let guards = game.borderGuardCount(country.id)
        let protection = game.borderGuardProtectionRemaining(country.id)
        let cost = game.borderGuardCost(country.id)
        let affordable = game.canAssignBorderGuard(country.id)
        let maxed = guards >= GameState.maxBorderGuards
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: "shield.fill", tint: guards > 0 ? .inkAmberHi : .inkAmber.opacity(0.75), size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text("СТРАЖИ ГРАНИЦ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Стражей: \(guards) из \(GameState.maxBorderGuards)")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(guards > 0 ? .inkAmberHi : .inkDim)
                }
                Spacer(minLength: 0)
            }
            if protection > 0 {
                StatRow(label: "Срок защиты", value: "ещё \(Fmt.duration(protection))", valueColor: .inkAmberHi)
                Text("Захват страны соперником заблокирован.")
                    .font(.pixel(9))
                    .foregroundColor(.inkAmberHi.opacity(0.9))
            } else if guards > 0 {
                let slowdown = Int(((1 - game.borderGuardSlowdown(country.id)) * 100).rounded())
                StatRow(label: "Замедление соперника", value: "−\(slowdown)%", valueColor: .inkAmberHi)
                if !maxed {
                    Text("Третий страж заблокирует захват страны на сутки.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                }
            } else {
                Text("Стражи замедляют рост влияния соперника, а трое блокируют захват страны на сутки.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
            if maxed {
                Text("СТРАЖА НА СЛУЖБЕ")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
            } else {
                Button {
                    if game.assignBorderGuard(country.id) {
                        withAnimation(.easeOut(duration: 0.25)) { guardFlash = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            withAnimation(.easeOut(duration: 0.35)) { guardFlash = false }
                        }
                    }
                } label: {
                    VStack(spacing: 2) {
                        Text("НАЗНАЧИТЬ")
                            .font(.pixel(15, weight: .heavy))
                        Text("\(Fmt.n(cost)) влияния")
                            .font(.pixel(10, weight: .heavy))
                            .opacity(0.9)
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                              text: affordable ? .inkBone : .inkDim))
                .disabled(!affordable)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(protection > 0 ? Color.inkAmber.opacity(0.95)
                        : guards > 0 ? Color.inkAmber.opacity(0.6)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(guardFlash ? 0.25 : 0))
                .allowsHitTesting(false)
        )
        .animation(.easeInOut(duration: 0.3), value: guardFlash)
    }

    private var level: Int { game.branchCount(country.id) }
    private var captured: Bool { game.isCountryCaptured(country.id) }

    private var header: some View {
        VStack(spacing: 8) {
            PixelIconBox(symbol: country.symbol, tint: .inkAmberHi, size: 56)
            Text(country.name)
                .font(.pixel(19, weight: .heavy))
                .foregroundColor(.inkBone)
            Text("\(captured ? "Под Пактом" : "Под началом") · филиалы \(level)/\(country.cities.count) · сложность ×\(Fmt.rate(country.difficulty))")
                .font(.pixel(10))
                .foregroundColor(captured ? .inkAmberHi : .inkDim)
                .multilineTextAlignment(.center)
            Text(country.desc)
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
        }
    }

    private var incomePanel: some View {
        let specialty = country.specialtyDef
        return VStack(spacing: 9) {
            StatRow(label: "Доход страны", value: "+\(Fmt.rate(game.countryIncome(country))) USDT/с", valueColor: .inkUsdt)
            StatRow(label: "Базовый доход", value: "+\(Fmt.rate(game.countryBaseIncome(country))) USDT/с")
            StatRow(label: "ВВП (номинал)", value: country.gdpText, valueColor: .inkAmber)
            StatRow(label: "Цена захвата", value: "\(Fmt.n(game.countryCost(country))) USDT",
                    valueColor: game.countryOwned(country.id) ? .inkDim : .inkAmberHi)
            StatRow(label: "Окупаемость", value: game.countryPaybackText(country), valueColor: .inkAmber)
            StatRow(label: "Особая сфера", value: "«\(specialty.name)» · +\(Fmt.rate(game.sphereBonus(country.specialty) * 100))%", valueColor: .inkAmber)
            StatRow(label: "Захват страны", value: "+50% к доходу · +10% к сфере «\(specialty.name)»",
                    valueColor: captured ? .inkAmberHi : .inkBone)
        }
        .padding(12)
        .pixelPanel()
    }

    private var progressPanel: some View {
        let totalSegments = SphereID.allCases.reduce(0) { $0 + game.sphereSegments(country.id, $1) }
        let total = SphereID.allCases.count * SphereID.segments
        return VStack(spacing: 8) {
            SegmentBar(total: total, filled: totalSegments, color: captured ? .inkAmberHi : .inkRedBright, height: 8)
            Text(captured
                 ? "Страна полностью обращена: доход страны +50%, особый бонус +10% к эффекту сферы «\(country.specialtyDef.name)»."
                 : "Сферы страны: \(Int((Double(totalSegments) / Double(total) * 100).rounded()))% · сегментов \(totalSegments) из \(total)")
                .font(.pixel(10))
                .foregroundColor(captured ? .inkAmberHi : .inkDim)
                .multilineTextAlignment(.center)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    private var branchesProgressPanel: some View {
        let total = country.cities.count
        let owned = game.branchCount(country.id)
        let specialtyName = country.specialtyDef.name
        let currentBoost = Int((Double(owned) * GameState.branchSphereBoost * 100).rounded())
        return VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "building.2.fill")
                    .font(.pixel(10))
                    .foregroundColor(.inkAmberHi)
                Text("Филиалы: \(owned) из \(total)")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkBone)
                Spacer(minLength: 2)
                if owned >= total {
                    PixelBadge(text: "ВСЕ ОТКРЫТЫ", color: .inkAmberHi)
                }
            }
            SegmentBar(total: total, filled: owned,
                       color: owned >= total ? .inkAmberHi : .inkRedBright, height: 8)
            Text("Сейчас филиалы дают +\(Int((GameState.branchIncomeBonus * Double(owned) * 100).rounded()))% к доходу страны и +\(currentBoost)% к вкладу сферы «\(specialtyName)».")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .frame(maxWidth: .infinity, alignment: .leading)
            if owned < total {
                let nextCity = country.cities[owned]
                let nextCost = game.branchCost(country.id, index: owned)
                let nextBoost = Int((Double(owned + 1) * GameState.branchSphereBoost * 100).rounded())
                Text("Следующий филиал «\(nextCity)»: +\(Fmt.rate(GameState.branchIncomeBonus * 100))% к доходу страны и +50% к вкладу сферы «\(specialtyName)» (итого +\(nextBoost)%) · цена \(Fmt.n(nextCost)) влияния")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("Все филиалы открыты.")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmber.opacity(0.55))
    }
}

// MARK: - Строка сферы

struct SphereRow: View {
    @EnvironmentObject private var game: GameState
    let country: CountryDef
    let sphere: SphereDef

    @State private var flash = false

    private var segments: Int { game.sphereSegments(country.id, sphere.id) }
    private var complete: Bool { segments >= SphereID.segments }
    private var unlocked: Bool { game.sphereOperationUnlocked(country.id, sphere.id) }
    private var gate: String? { game.sphereGateText(country.id, sphere.id) }
    private var cost: Double { game.sphereSegmentCost(country, sphere.id) }
    private var affordable: Bool { unlocked && !complete && game.usdt >= cost }

    var body: some View {
        HStack(spacing: 10) {
            PixelIconBox(symbol: sphere.symbol,
                         tint: complete ? .inkAmberHi : unlocked ? .inkAmber : .inkDim,
                         size: 40)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(sphere.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("\(segments * 100 / SphereID.segments)%")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(complete ? .inkAmberHi : .inkDim)
                }
                SegmentBar(total: SphereID.segments, filled: segments,
                           color: complete ? .inkAmberHi : .inkRedBright, height: 8)
                Text(sphere.desc)
                    .font(.pixel(9))
                    .foregroundColor(.inkDim.opacity(0.85))
                Text("Бонус: +\(Fmt.rate(game.sphereBonus(sphere.id) * 100))% \(sphere.bonusText)")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.85))
                if let gate {
                    Text("ЗАПЕРТО · \(gate)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkRed.opacity(0.95))
                }
            }
            Spacer(minLength: 4)
            if complete {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(15))
                    .foregroundColor(.inkAmberHi)
            } else if unlocked {
                PixelBuyButton(title: "ОПЕРАЦИЯ", caption: "\(Fmt.n(cost))", affordable: affordable, currency: "USDT") {
                    if game.buySphereSegment(country: country.id, sphere: sphere.id) { pulseFlash() }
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
                .stroke(complete ? Color.inkAmber.opacity(0.85)
                        : affordable ? Color.inkRed.opacity(0.9)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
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

// MARK: - Строка филиала (город)

struct BranchRow: View {
    @EnvironmentObject private var game: GameState
    let country: CountryDef
    let cityIndex: Int
    var onOpen: () -> Void = {}

    @State private var flash = false

    private var owned: Bool { game.branchCount(country.id) > cityIndex }
    private var isNext: Bool { game.branchCount(country.id) == cityIndex }
    private var cost: Double { game.branchCost(country.id, index: cityIndex) }
    private var affordable: Bool { game.influence >= cost }

    var body: some View {
        HStack(spacing: 12) {
            if owned {
                BranchIconArt(stage: game.branchGrowthStage(countryID: country.id, cityIndex: cityIndex), size: 44)
            } else {
                PixelIconBox(symbol: "building.2.fill", tint: .inkDim, size: 44)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(country.cities[cityIndex])
                    .font(.pixel(13, weight: .heavy))
                    .foregroundColor(.inkBone)
                if owned {
                    Text("Филиал секты · +\(Fmt.rate(GameState.branchIncomeBonus * 100))% к доходу страны и +50% к вкладу сферы «\(country.specialtyDef.name)»")
                        .font(.pixel(10))
                        .foregroundColor(.inkAmberHi)
                    Text("Развитие: \(game.branchTotalStructureLevels(countryID: country.id, cityIndex: cityIndex)) из \(game.branchMaxStructureLevels) · вид \(game.branchGrowthStage(countryID: country.id, cityIndex: cityIndex) + 1)/5")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                } else if isNext {
                    Text("Даёт: +\(Fmt.rate(GameState.branchIncomeBonus * 100))% к доходу страны и +50% к вкладу сферы «\(country.specialtyDef.name)»")
                        .font(.pixel(10))
                        .foregroundColor(.inkAmberHi)
                } else {
                    Text("Сначала филиал «\(country.cities[max(0, cityIndex - 1)])»")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                }
            }
            Spacer()
            if owned {
                Image(systemName: "chevron.right")
                    .font(.pixel(14))
                    .foregroundColor(.inkAmberHi)
            } else if isNext {
                PixelBuyButton(title: "ФИЛИАЛ", caption: "\(Fmt.n(cost)) влияния", affordable: affordable) {
                    if game.buyBranch(country.id) { pulseFlash() }
                }
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRedBright.opacity(0.7))
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(owned ? Color.inkAmber.opacity(0.8)
                        : isNext && affordable ? Color.inkRed.opacity(0.9)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if owned { onOpen() }
        }
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}
