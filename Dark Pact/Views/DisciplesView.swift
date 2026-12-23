import SwiftUI

struct UpgradeRow: View {
    @EnvironmentObject private var game: GameState
    let def: UpgradeDef

    private var lvl: Int { game.level(def.id) }
    private var cost: Double { def.cost(level: lvl) }
    private var affordable: Bool { game.canAfford(def.id) }

    var body: some View {
        Button {
            game.buy(def.id)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                    Image(systemName: def.symbol)
                        .font(.pixel(19))
                        .foregroundColor(def.tint)
                }
                .frame(width: 46, height: 46)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(def.name)
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                        Text("ур. \(lvl)")
                            .font(.pixel(10))
                            .foregroundColor(.inkAmber)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.inkPurple.opacity(0.6))
                            .cornerRadius(2)
                    }
                    Text(def.effect(lvl))
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                }
                Spacer()
                VStack(spacing: 2) {
                    Text(Fmt.n(cost))
                        .font(.pixel(14, weight: .heavy))
                        .foregroundColor(affordable ? .inkAmberHi : .inkDim)
                    Text("влияния")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                }
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(affordable ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }
}

struct DisciplesView: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 10) {
                    Text("УЧЕНИКИ И УЧЕНИЕ")
                        .font(.pixel(11))
                        .tracking(3)
                        .foregroundColor(.inkDim)
                    ForEach(UpgradeDef.all) { def in
                        UpgradeRow(def: def)
                    }
                    Text("Каждый ученик приносит влияние каждую секунду. Учение, реликвии и вербовка умножают всё вместе.")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)
                }
                .padding(14)
            }
        }
    }
}
