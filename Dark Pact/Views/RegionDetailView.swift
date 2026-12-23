import SwiftUI

/// Отдельный экран региона: филиалы в городах, покупка и прогресс до следующего уровня.
struct RegionDetailView: View {
    @EnvironmentObject private var game: GameState
    let region: RegionDef

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    header
                    incomePanel
                    progressPanel
                    ForEach(region.cities.indices, id: \.self) { index in
                        BranchRow(region: region, cityIndex: index)
                    }
                }
                .padding(16)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var level: Int { game.branchCount(region.id) }

    private var header: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: region.symbol)
                    .font(.pixel(26))
                    .foregroundColor(.inkAmberHi)
            }
            .frame(width: 56, height: 56)
            Text(region.name)
                .font(.pixel(19, weight: .heavy))
                .foregroundColor(.inkBone)
            Text("Уровень \(level) · \(region.desc)")
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
        }
    }

    private var incomePanel: some View {
        VStack(spacing: 9) {
            statRow("Доход региона", "+\(Fmt.rate(region.income * game.multiplier * game.branchMultiplier(region.id))) /с")
            statRow("Множитель филиалов", "×\(Fmt.rate(game.branchMultiplier(region.id)))")
            statRow("Базовый доход", "+\(Fmt.rate(region.income)) /с")
        }
        .padding(12)
        .pixelPanel()
    }

    private var progressPanel: some View {
        VStack(spacing: 9) {
            HStack(spacing: 6) {
                ForEach(region.cities.indices, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(index < level ? Color.inkRedBright : Color.inkPurple.opacity(0.35))
                        .frame(height: 10)
                }
            }
            Text(level >= region.cities.count
                 ? "Регион полностью обращён. Все города под знаменем."
                 : "До следующего уровня: \(region.cities[level]) · ×1,25 к доходу региона")
                .font(.pixel(10))
                .foregroundColor(level >= region.cities.count ? .inkAmberHi : .inkDim)
                .multilineTextAlignment(.center)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.pixel(11))
                .foregroundColor(.inkDim)
            Spacer()
            Text(value)
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(.inkBone)
        }
    }
}

struct BranchRow: View {
    @EnvironmentObject private var game: GameState
    let region: RegionDef
    let cityIndex: Int

    @State private var flash = false

    private var owned: Bool { game.branchCount(region.id) > cityIndex }
    private var isNext: Bool { game.branchCount(region.id) == cityIndex }
    private var cost: Double { game.branchCost(region.id, index: cityIndex) }
    private var affordable: Bool { game.influence >= cost }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: "building.2.fill")
                    .font(.pixel(18))
                    .foregroundColor(owned ? .inkAmberHi : .inkDim)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(region.cities[cityIndex])
                    .font(.pixel(13, weight: .heavy))
                    .foregroundColor(.inkBone)
                Text(owned ? "Филиал секты · ×1,25 к доходу региона"
                            : isNext ? "Филиал даст ×1,25 к доходу региона"
                            : "Сначала предыдущий город")
                    .font(.pixel(10))
                    .foregroundColor(owned ? .inkAmberHi : .inkDim)
            }
            Spacer()
            if owned {
                Image(systemName: "flag.fill")
                    .font(.pixel(15))
                    .foregroundColor(.inkRedBright)
            } else if isNext {
                buyButton
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRedBright.opacity(0.7))
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(4)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(owned ? Color.inkAmber.opacity(0.8)
                        : isNext && affordable ? Color.inkRed.opacity(0.9)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private var buyButton: some View {
        Button {
            if game.buyBranch(region.id) {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
            }
        } label: {
            VStack(spacing: 2) {
                Text("ФИЛИАЛ")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(affordable ? .inkBone : .inkDim)
                Text(Fmt.n(cost))
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(affordable ? .inkAmberHi : .inkDim)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(affordable ? Color.inkRed : Color.inkPanelHi)
            .cornerRadius(4)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.5), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!affordable)
    }
}
