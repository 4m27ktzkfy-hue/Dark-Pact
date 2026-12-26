import SwiftUI

/// Экран «Легаты Пакта»: наместники в обращённых странах сами двигают сферы за счёт казны.
struct LegatesView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    private var ownedCountries: [CountryDef] {
        CountryDef.all.filter { game.countryOwned($0.id) }
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ЛЕГАТЫ ПАКТА",
                                  subtitle: "Наместник раз в 25 секунд сам проводит операцию в самой отстающей доступной сфере своей страны — оплачивая её из казны секты.")
                    freePanel
                    hirePanel
                    if ownedCountries.isEmpty {
                        Text("Пока нет обращённых стран. Обрати первую страну на карте мира — и назначь в неё легата.")
                            .font(.pixel(10))
                            .foregroundColor(.inkDim.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .padding(.top, 4)
                    } else {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            VStack(spacing: 10) {
                                ForEach(ownedCountries) { def in
                                    LegateCountryRow(country: def)
                                }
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
        .preferredColorScheme(.dark)
    }

    private var freePanel: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: "person.crop.circle.badge.checkmark", tint: .inkAmberHi, size: 46)
            VStack(alignment: .leading, spacing: 3) {
                Text("Свободных легатов: \(game.legatesFree)")
                    .font(.pixel(16, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Text("Нанято \(game.legatesHired) из \(GameState.maxLegates) · на службе \(game.legatesAssigned)")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            }
            Spacer()
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    private var hirePanel: some View {
        let cost = game.legateCost()
        let affordable = game.canHireLegate && game.influence >= cost
        return VStack(spacing: 8) {
            if game.canHireLegate {
                Button {
                    game.hireLegate()
                } label: {
                    VStack(spacing: 2) {
                        Text("НАНЯТЬ ЛЕГАТА")
                            .font(.pixel(15, weight: .heavy))
                        Text("\(Fmt.n(cost)) влияния")
                            .font(.pixel(11, weight: .heavy))
                            .opacity(0.9)
                    }
                    .padding(.vertical, 5)
                }
                .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi))
                .disabled(!affordable)
                Text("Цена — 2 минуты среднего дохода обращённых стран и растёт ×4 с каждым новым легатом. Перерождение распускает наместников.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            } else {
                Text("Все \(GameState.maxLegates) легатов наняты")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Text("Отзывай наместника из одной страны, чтобы назначить его в другую.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(12)
        .pixelPanel()
    }
}

// MARK: - Строка страны с легатом

struct LegateCountryRow: View {
    @EnvironmentObject private var game: GameState
    let country: CountryDef

    @State private var flash = false

    private var hasLegate: Bool { game.hasLegate(country.id) }
    private var captured: Bool { game.isCountryCaptured(country.id) }
    private var percent: Double { game.countrySpherePercent(country.id) }
    private var canAssign: Bool { game.legatesFree > 0 }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: country.symbol,
                             tint: captured ? .inkAmberHi : .inkAmber,
                             size: 42)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 5) {
                        Text(country.name)
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        if captured {
                            PixelBadge(text: "ПОД ПАКТОМ", color: .inkAmberHi)
                        }
                        if hasLegate {
                            PixelBadge(text: "ЛЕГАТ", color: .inkAmber)
                        }
                    }
                    Text("Захват сфер: \(Int(percent.rounded()))%")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.inkPurple.opacity(0.3))
                            RoundedRectangle(cornerRadius: 2)
                                .fill(captured ? Color.inkAmberHi : Color.inkRedBright)
                                .frame(width: max(2, geo.size.width * CGFloat(percent / 100)))
                        }
                    }
                    .frame(height: 8)
                    SphereMiniBars(countryID: country.id)
                }
                Spacer(minLength: 4)
                actionButton
            }
            if hasLegate {
                legateStatusLine
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(hasLegate ? Color.inkAmber.opacity(0.95) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.26 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private var actionButton: some View {
        Button {
            let changed: Bool
            if hasLegate {
                changed = game.recallLegate(from: country.id)
            } else {
                changed = game.assignLegate(to: country.id)
            }
            if changed { pulseFlash() }
        } label: {
            Text(hasLegate ? "ОТОЗВАТЬ" : "НАЗНАЧИТЬ")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(hasLegate ? .inkBone : (canAssign ? .inkBone : .inkDim))
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                .background(hasLegate ? Color.inkPanelHi : (canAssign ? Color.inkRed : Color.inkPanelHi))
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.5), lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!hasLegate && !canAssign)
    }

    @ViewBuilder
    private var legateStatusLine: some View {
        if let next = game.legateNextOperation(for: country.id) {
            HStack(spacing: 6) {
                Image(systemName: "clock.fill")
                    .font(.pixel(9))
                    .foregroundColor(.inkAmberHi)
                Text("До операции: \(Fmt.clock(game.legateRemaining(country.id)))")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Spacer(minLength: 4)
                Text("\(next.sphere.name) · \(Fmt.n(next.cost))")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmber)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Color.inkAmber.opacity(0.10))
            .cornerRadius(3)
        } else {
            Text("Все доступные сферы обработаны — легат ждёт")
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkAmber)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Color.inkAmber.opacity(0.10))
                .cornerRadius(3)
        }
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}
