import SwiftUI

struct MoreView: View {
    @EnvironmentObject private var game: GameState
    @State private var confirmReset = false
    @State private var confirmRebirth = false

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 14) {
                    ledgerSection
                    prestigeSection
                    chronicleSection
                    achievementsSection
                    settingsSection
                    dangerSection
                    footer
                }
                .padding(14)
            }
        }
        .confirmationDialog("Сжечь всё?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Сжечь всё и начать заново", role: .destructive) {
                game.reset()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Прогресс будет потерян навсегда. Тьма не прощает.")
        }
        .confirmationDialog("Переродиться?", isPresented: $confirmRebirth, titleVisibility: .visible) {
            Button("Переродиться: +\(game.sealsForRebirth()) печатей") {
                game.rebirth()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Влияние, ученики, улучшения, регионы и филиалы сгорят. Реликвии, печати и престиж останутся.")
        }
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

    private var ledgerSection: some View {
        VStack(spacing: 10) {
            Text("ЛЕТОПИСЬ СЕКТЫ")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            VStack(spacing: 9) {
                statRow("Всего влияния собрано", Fmt.n(game.totalInfluence))
                statRow("Всего проповедей", Fmt.n(Double(game.totalTaps)))
                statRow("Учеников сейчас", Fmt.n(game.followers))
                statRow("Доход в секунду", "+\(Fmt.rate(game.incomePerSecond))")
                statRow("Множитель артефактов", "×\(Fmt.rate(game.multiplier))")
                statRow("В секте уже", Fmt.duration(Date().timeIntervalSince(game.startedAt)))
            }
            .padding(12)
            .pixelPanel()
        }
    }

    private var prestigeSection: some View {
        let earned = game.sealsForRebirth()
        return VStack(spacing: 10) {
            Text("ПЕЧАТИ ПАКТА")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            VStack(spacing: 9) {
                statRow("Печатей на руках", "\(game.seals)")
                statRow("Перерождений", "\(game.rebirths)")
                Divider().background(Color.inkPurple.opacity(0.5))
                statRow(earned > 0 ? "Перерождение принесёт" : "Влияние за забег",
                        earned > 0 ? "+\(earned) печатей" : Fmt.n(game.runInfluence))
                if earned == 0 {
                    Text("До первой печати: \(Fmt.n(game.runInfluence)) / \(Fmt.n(game.nextSealThreshold())) влияния за забег (печать даётся за каждый порядок величины от 1М)")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.85))
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(12)
            .pixelPanel(border: .inkAmber.opacity(0.6))
            ForEach(PrestigeDef.all) { def in
                PrestigeRow(def: def)
            }
            Button {
                confirmRebirth = true
            } label: {
                Text(earned > 0 ? "ПЕРЕРОДИТЬСЯ  +\(earned) ПЕЧАТЕЙ" : "ПЕРЕРОДИТЬСЯ")
            }
            .buttonStyle(PixelButtonStyle(base: .inkRed))
            .disabled(earned == 0)
        }
    }

    private var chronicleSection: some View {
        VStack(spacing: 10) {
            Text("ХРОНИКА")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            if game.chronicle.isEmpty {
                Text("Пока тихо. Виральные всплески начнутся, когда проповедь уйдёт в интернет, а перерождения — когда секта окрепнет.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(game.chronicle.prefix(20))) { entry in
                        HStack(alignment: .top, spacing: 8) {
                            Text(Fmt.logDate(entry.date))
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                                .frame(width: 62, alignment: .leading)
                            Text(entry.text)
                                .font(.pixel(10))
                                .foregroundColor(.inkBone.opacity(0.9))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .padding(12)
                .pixelPanel()
            }
        }
    }

    private var achievementsSection: some View {
        VStack(spacing: 10) {
            Text("ДОСТИЖЕНИЯ")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            ForEach(AchievementDef.all) { def in
                AchievementRow(def: def)
            }
        }
    }

    private var settingsSection: some View {
        VStack(spacing: 12) {
            Text("НАСТРОЙКИ")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            VStack(spacing: 10) {
                Toggle(isOn: $game.hapticsOn) {
                    Text("Тактильный отклик")
                        .font(.pixel(12))
                        .foregroundColor(.inkBone)
                }
                .tint(.inkRed)
                .onChange(of: game.hapticsOn) { _, _ in game.save() }
                Divider().background(Color.inkPurple.opacity(0.5))
                statRow("Оффлайн-доход", "60% · до 4 ч")
                statRow("Автосохранение", "каждые 5 с")
            }
            .padding(12)
            .pixelPanel()
        }
    }

    private var dangerSection: some View {
        VStack(spacing: 8) {
            Button {
                confirmReset = true
            } label: {
                Text("СЖЕЧЬ ВСЁ И НАЧАТЬ ЗАНОВО")
            }
            .buttonStyle(PixelButtonStyle(base: .inkRed))
        }
    }

    private var footer: some View {
        Text("Dark Pact · Тёмный Пакт · v1.0\nТапни алтарь. Вербуй. Распространяйся.")
            .font(.pixel(9))
            .foregroundColor(.inkDim.opacity(0.7))
            .multilineTextAlignment(.center)
    }
}

private func sealWord(_ n: Int) -> String {
    let mod100 = n % 100
    if mod100 >= 12 && mod100 <= 14 { return "печатей" }
    switch n % 10 {
    case 1: return "печать"
    case 2, 3, 4: return "печати"
    default: return "печатей"
    }
}

struct PrestigeRow: View {
    @EnvironmentObject private var game: GameState
    let def: PrestigeDef

    @State private var flash = false

    private var level: Int { game.prestigeLevel(def.id) }
    private var maxed: Bool { level >= def.maxLevel }
    private var cost: Int { def.cost(level) }
    private var affordable: Bool { !maxed && game.seals >= cost }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: def.symbol)
                    .font(.pixel(18))
                    .foregroundColor(maxed ? .inkAmberHi : .inkAmber.opacity(0.7))
            }
            .frame(width: 46, height: 46)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(def.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("ур. \(level)/\(def.maxLevel)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.inkPurple.opacity(0.6))
                        .cornerRadius(2)
                }
                Text(def.effectText(level))
                    .font(.pixel(10))
                    .foregroundColor(.inkAmberHi.opacity(0.9))
                Text(maxed ? "Предел достигнут" : "След. уровень: \(def.effectText(level + 1))")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
            Spacer()
            if maxed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(16))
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
                .stroke(affordable ? Color.inkAmber.opacity(0.8) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private var buyButton: some View {
        Button {
            if game.buyPrestige(def.id) {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
            }
        } label: {
            VStack(spacing: 2) {
                Text("УЛУЧШИТЬ")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(affordable ? .inkBone : .inkDim)
                Text("\(cost) \(sealWord(cost))")
                    .font(.pixel(10, weight: .heavy))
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

struct AchievementRow: View {
    @EnvironmentObject private var game: GameState
    let def: AchievementDef

    @State private var flash = false

    private var claimed: Bool { game.achievementClaimed(def.id) }
    private var met: Bool { def.isMet(game) }
    private var revealed: Bool { claimed || met }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: revealed ? def.symbol : "questionmark")
                    .font(.pixel(18))
                    .foregroundColor(claimed ? .inkAmberHi : met ? .inkAmber : .inkDim)
            }
            .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(revealed ? def.name : "?????")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(revealed ? .inkBone : .inkDim)
                    statusBadge
                }
                Text(def.desc)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                Text(met || claimed ? "Награда: влияние по текущему доходу" : "Прогресс: \(def.progressText(game))")
                    .font(.pixel(9))
                    .foregroundColor(claimed ? .inkAmberHi : .inkDim)
            }
            Spacer()
            if claimed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(15))
                    .foregroundColor(.inkAmberHi)
            } else if met {
                Image(systemName: "hand.tap.fill")
                    .font(.pixel(15))
                    .foregroundColor(.inkRedBright)
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(13))
                    .foregroundColor(.inkRedBright.opacity(0.6))
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(4)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(claimed ? Color.inkAmber.opacity(0.8) : met ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
        .onTapGesture {
            guard met, !claimed else { return }
            if game.claimAchievement(def.id) {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
            }
        }
        .accessibilityLabel(revealed ? "Достижение \(def.name)" : "Запечатанное достижение")
    }

    @ViewBuilder
    private var statusBadge: some View {
        if claimed {
            badge("ВЗЯТО", .inkAmberHi)
        } else if met {
            badge("ГОТОВО", .inkRedBright)
        } else {
            badge("ЗАПЕЧАТАНО", .inkDim)
        }
    }

    private func badge(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.pixel(9, weight: .heavy))
            .foregroundColor(color)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(Color.inkPurple.opacity(0.6))
            .cornerRadius(2)
    }
}
