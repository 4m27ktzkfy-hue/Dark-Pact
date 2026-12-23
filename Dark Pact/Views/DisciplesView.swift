import SwiftUI

struct UpgradeRow: View {
    @EnvironmentObject private var game: GameState
    let def: UpgradeDef

    private var lvl: Int { game.level(def.id) }
    private var cost: Double { def.cost(level: lvl) }
    private var affordable: Bool { game.canAfford(def.id) }

    private var effectText: String {
        var text = def.effect(lvl)
        if def.id == .internet, game.channelTotalLevels > 0 {
            text += "  ·  каналы: интервал ×\(Fmt.rate(game.eventIntervalMultiplier)), награды ×\(Fmt.rate(game.eventRewardMultiplier))"
        }
        return text
    }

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
                    Text(effectText)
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
                    AcolytesSection()
                    ChannelsSection()
                    RelicsSection()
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

// MARK: - Служки

struct AcolytesSection: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 10) {
            Text("СЛУЖКИ")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            AcolyteRow()
        }
    }
}

struct AcolyteRow: View {
    @EnvironmentObject private var game: GameState

    @State private var flash = false

    private var cost: Double { game.acolyteCost() }
    private var affordable: Bool { game.influence >= cost }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: "person.wave.2.fill")
                    .font(.pixel(18))
                    .foregroundColor(game.acolytes > 0 ? .inkAmberHi : .inkAmber.opacity(0.7))
            }
            .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("Служки")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("нанято: \(game.acolytes)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.inkPurple.opacity(0.6))
                        .cornerRadius(2)
                }
                Text("Каждый сам проводит проповедь раз в секунду — с твоей текущей силой тапа.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                Text(game.acolytes > 0
                     ? "Авто-доход: +\(Fmt.rate(game.acolyteIncomePerSecond)) /с"
                     : "Пока никто не нанят")
                    .font(.pixel(10))
                    .foregroundColor(game.acolytes > 0 ? .inkAmberHi : .inkDim)
            }
            Spacer()
            buyButton
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(4)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(affordable ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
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
            if game.hireAcolyte() {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
            }
        } label: {
            VStack(spacing: 2) {
                Text("НАНЯТЬ")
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

// MARK: - Каналы

struct ChannelsSection: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 10) {
            Text("КАНАЛЫ")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            if game.level(.internet) == 0 {
                Text("Каналы откроются, когда проповедь уйдёт в интернет.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            } else {
                ForEach(ChannelDef.all) { def in
                    ChannelRow(def: def)
                }
            }
        }
    }
}

struct ChannelRow: View {
    @EnvironmentObject private var game: GameState
    let def: ChannelDef

    @State private var flash = false

    private var lvl: Int { game.channelLevel(def.id) }
    private var cost: Double { def.cost(lvl) }
    private var maxed: Bool { lvl >= def.maxLevel }
    private var affordable: Bool { !maxed && game.influence >= cost }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: def.symbol)
                    .font(.pixel(18))
                    .foregroundColor(lvl > 0 ? .inkAmberHi : .inkAmber.opacity(0.7))
            }
            .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(def.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("ур. \(lvl)/\(def.maxLevel)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.inkPurple.opacity(0.6))
                        .cornerRadius(2)
                }
                Text(def.flavor)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                Text("За уровень: всплески чаще на 8% · награды +12%")
                    .font(.pixel(9))
                    .foregroundColor(.inkAmberHi.opacity(0.85))
            }
            Spacer()
            if maxed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(15))
                    .foregroundColor(.inkAmberHi)
            } else {
                buyButton
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(4)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(affordable ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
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
            if game.buyChannel(def.id) {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
            }
        } label: {
            VStack(spacing: 2) {
                Text(lvl == 0 ? "ОТКРЫТЬ" : "УЛУЧШИТЬ")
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

// MARK: - Реликвии

struct RelicsSection: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 10) {
            Text("РЕЛИКВИИ")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            ForEach(RelicDef.all) { def in
                RelicRow(def: def)
            }
            Text("Артефакты выпадают при достижении вех. Каждый собранный — постоянный множитель ко всему доходу.")
                .font(.pixel(10))
                .foregroundColor(.inkDim.opacity(0.85))
                .multilineTextAlignment(.center)
        }
    }
}

struct RelicRow: View {
    @EnvironmentObject private var game: GameState
    let def: RelicDef

    @State private var flash = false
    @State private var gainedText: String?

    private var collected: Bool { game.relicCollected(def.id) }
    private var available: Bool { !collected && def.isMet(taps: game.totalTaps, influence: game.totalInfluence, followers: game.followers) }
    private var revealed: Bool { collected || available }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: revealed ? def.symbol : "questionmark")
                    .font(.pixel(19))
                    .foregroundColor(collected ? .inkAmberHi : available ? .inkAmber : .inkDim)
            }
            .frame(width: 46, height: 46)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(revealed ? def.name : "?????")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(revealed ? .inkBone : .inkDim)
                    statusBadge
                }
                Text(revealed ? "+\(Fmt.rate(def.bonus * 100))% ко всему доходу" : "Множитель скрыт тьмой")
                    .font(.pixel(10))
                    .foregroundColor(revealed ? .inkAmberHi : .inkDim)
                Text(def.flavor)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.8))
                Text(revealed
                     ? def.milestoneText()
                     : "\(def.milestoneText()) · \(def.progressText(taps: game.totalTaps, influence: game.totalInfluence, followers: game.followers))")
                    .font(.pixel(9))
                    .foregroundColor(available ? .inkRedBright : .inkDim)
            }
            Spacer()
            if collected {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(16))
                    .foregroundColor(.inkAmberHi)
            } else if available {
                Image(systemName: "hand.tap.fill")
                    .font(.pixel(16))
                    .foregroundColor(.inkRedBright)
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRedBright.opacity(0.6))
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(4)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(collected ? Color.inkAmber.opacity(0.8)
                        : available ? Color.inkRed.opacity(0.9)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
        .onTapGesture {
            guard available else { return }
            if game.collectRelic(def.id) {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                gainedText = "+\(Fmt.rate(def.bonus * 100))% ко всему доходу"
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    gainedText = nil
                }
            }
        }
        .accessibilityLabel(revealed ? "Реликвия \(def.name)" : "Запечатанная реликвия")
    }

    @ViewBuilder
    private var statusBadge: some View {
        if collected {
            relicBadge("СОБРАНО", .inkAmberHi)
        } else if available {
            relicBadge("ВЫПАЛА", .inkRedBright)
        } else {
            relicBadge("ЗАПЕЧАТАНО", .inkDim)
        }
    }

    private func relicBadge(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.pixel(9, weight: .heavy))
            .foregroundColor(color)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(Color.inkPurple.opacity(0.6))
            .cornerRadius(2)
    }
}
