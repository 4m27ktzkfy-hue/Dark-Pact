import SwiftUI

struct MoreView: View {
    @EnvironmentObject private var game: GameState
    @State private var confirmReset = false
    @State private var confirmRebirth = false
    @State private var showStats = false
    @State private var showCrypt = false
    @State private var showTreasury = false
    @State private var showInquisition = false
    @State private var showSect = false
    @State private var showBlackMarket = false

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 14) {
                    statsButton
                    sectButton
                    cryptButton
                    treasuryButton
                    inquisitionButton
                    blackMarketButton
                    ledgerSection
                    themesSection
                    weeklySection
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
        .sheet(isPresented: $showStats) {
            StatsView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showCrypt) {
            CryptView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showTreasury) {
            DarkTreasuryView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showInquisition) {
            InquisitionView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showSect) {
            SectView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showBlackMarket) {
            BlackMarketView()
                .presentationBackground(Color.inkBackground)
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
            Text("Влияние, ученики, улучшения, страны, сферы, СМИ и звёзды сгорят. Реликвии, печати, престиж, темы и трофеи останутся.")
        }
    }

    private var statsButton: some View {
        Button {
            showStats = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "chart.bar.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("СТАТИСТИКА")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Расширенная летопись: доход по источникам, сферы мира, СМИ, война")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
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
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.75), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var sectButton: some View {
        Button {
            showSect = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: game.sectEmblem, tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("СЕКТА И ПРОФИЛЬ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("\(game.sectName) · ранг «\(game.sectRank.title)» · людей: \(game.sectPeople.count)/\(SectPeopleInfo.maxPeople)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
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
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.75), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var cryptButton: some View {
        Button {
            showCrypt = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "hammer", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("КРИПТА")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Ковка артефактов из трофеев · трофеев: \(game.raidTrophies)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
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
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.75), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var treasuryButton: some View {
        Button {
            showTreasury = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "shippingbox.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("КАЗНА")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Обмен ресурсов: влияние → трофеи → эссенция → влияние")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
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
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.75), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var inquisitionButton: some View {
        Button {
            showInquisition = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "magnifyingglass", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ДЕЛА ИНКВИЗИЦИИ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(game.heresyCases.isEmpty
                         ? "Ересь в обращённых странах · дел нет"
                         : "Ересь в обращённых странах · дел: \(game.heresyCases.count)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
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
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.75), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var blackMarketButton: some View {
        Button {
            showBlackMarket = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "cart.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ЧЁРНЫЙ РЫНОК")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Трофеи: \(game.raidTrophies) · эссенции: \(game.abyssEssence) · куплено сегодня: \(game.blackMarketPurchasedCount()) из \(BlackMarketLotDef.all.count)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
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
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.75), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var ledgerSection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ЛЕТОПИСЬ СЕКТЫ")
            VStack(spacing: 9) {
                StatRow(label: "Всего влияния собрано", value: Fmt.n(game.totalInfluence))
                StatRow(label: "Всего проповедей", value: Fmt.n(Double(game.totalTaps)))
                StatRow(label: "Учеников сейчас", value: Fmt.n(game.followers))
                StatRow(label: "Доход в секунду", value: "+\(Fmt.rate(game.incomePerSecond))")
                StatRow(label: "Общий множитель", value: "×\(Fmt.rate(game.multiplier))")
                StatRow(label: "Стран под началом", value: "\(game.countryCount) из \(CountryDef.all.count)")
                StatRow(label: "В секте уже", value: Fmt.duration(Date().timeIntervalSince(game.startedAt)))
            }
            .padding(12)
            .pixelPanel()
        }
    }

    // MARK: Темы

    private var themesSection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ТЕМЫ ОФОРМЛЕНИЯ",
                          subtitle: "Открыто \(game.unlockedThemeCount) из \(GameTheme.allCases.count). Новые темы открываются на этапах игры.")
            ForEach(GameTheme.allCases) { theme in
                ThemeCard(theme: theme)
            }
        }
    }

    // MARK: Отчёт

    private var weeklySection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ОТЧЁТ СЕКТЫ")
            currentWeekPanel
            if !topSources.isEmpty {
                topSourcesPanel
            }
            if let prev = game.weeklyReports.first {
                previousWeekPanel(prev)
            }
        }
    }

    private var currentWeekPanel: some View {
        VStack(spacing: 9) {
            Text("НЕДЕЛЯ \(game.currentWeekNumber + 1) · ИДЁТ")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkAmberHi)
            StatRow(label: "Влияние за неделю", value: Fmt.n(game.weeklyInfluence))
            StatRow(label: "Проповеди", value: Fmt.n(Double(game.weeklyTaps)))
            StatRow(label: "Доход от стран", value: "+\(Fmt.n(game.weeklyIncomeBySource["countries"] ?? 0))")
            StatRow(label: "Доход от СМИ", value: "+\(Fmt.n(game.weeklyIncomeBySource["media"] ?? 0))")
            StatRow(label: "От служек", value: "+\(Fmt.n(game.weeklyIncomeBySource["acolytes"] ?? 0))")
            StatRow(label: "Встречи с соперником",
                    value: "атаки \(game.weeklyAttacks) · действий \(game.weeklyRivalActions)")
        }
        .padding(12)
        .pixelPanel()
    }

    private static let sourceNames: [String: String] = [
        "taps": "Проповеди",
        "followers": "Ученики",
        "countries": "Страны",
        "regions": "Страны",
        "acolytes": "Служки",
        "media": "СМИ",
        "raids": "Рейды",
        "events": "События",
        "achievements": "Достижения",
    ]

    private var topSources: [(String, Double)] {
        let total = game.weeklyIncomeBySource.values.reduce(0, +)
        guard total > 0 else { return [] }
        return game.weeklyIncomeBySource
            .filter { $0.value > 0 }
            .sorted { $0.value > $1.value }
            .map { (Self.sourceNames[$0.key] ?? $0.key, $0.value / total * 100) }
    }

    private var topSourcesPanel: some View {
        VStack(spacing: 9) {
            Text("ТОП-ИСТОЧНИКИ ВЛИЯНИЯ")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkDim)
            ForEach(Array(topSources.prefix(5).enumerated()), id: \.offset) { index, source in
                StatRow(label: "\(index + 1). \(source.0)", value: "\(Int(source.1.rounded()))%")
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    private func previousWeekPanel(_ report: WeeklyReport) -> some View {
        VStack(spacing: 9) {
            Text("НЕДЕЛЯ \(report.weekNumber + 1) · ЗАВЕРШЕНА")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkDim)
            StatRow(label: "Влияние за неделю", value: Fmt.n(report.influence))
            StatRow(label: "Проповеди", value: Fmt.n(Double(report.taps)))
            StatRow(label: "Атаки на соперника", value: "\(report.attacks)")
            StatRow(label: "Действий соперника", value: "\(report.rivalActions)")
        }
        .padding(12)
        .pixelPanel()
    }

    // MARK: Престиж

    private var prestigeSection: some View {
        let earned = game.sealsForRebirth()
        return VStack(spacing: 10) {
            SectionHeader(title: "ПЕЧАТИ ПАКТА")
            VStack(spacing: 9) {
                StatRow(label: "Печатей на руках", value: "\(game.seals)")
                StatRow(label: "Перерождений", value: "\(game.rebirths)")
                Divider().background(Color.inkPurple.opacity(0.5))
                StatRow(label: earned > 0 ? "Перерождение принесёт" : "Влияние за забег",
                        value: earned > 0 ? "+\(earned) печатей" : Fmt.n(game.runInfluence))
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

    // MARK: Хроника

    private var chronicleSection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ХРОНИКА")
            if game.chronicle.isEmpty {
                Text("Пока тихо. Виральные всплески начнутся, когда проповедь уйдёт в интернет, а перерождения — когда секта окрепнет.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(game.chronicle.prefix(25))) { entry in
                        HStack(alignment: .top, spacing: 8) {
                            Text(Fmt.logDate(entry.date))
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                                .frame(width: 62, alignment: .leading)
                            if let icon = entry.icon {
                                Image(systemName: icon)
                                    .font(.pixel(9))
                                    .foregroundColor(.inkAmber)
                                    .frame(width: 14)
                            }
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
            SectionHeader(title: "ДОСТИЖЕНИЯ",
                          subtitle: "Взято \(game.claimedAchievements.count) из \(AchievementDef.all.count)")
            ForEach(AchievementDef.all) { def in
                AchievementRow(def: def)
            }
        }
    }

    private var settingsSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "НАСТРОЙКИ")
            VStack(spacing: 10) {
                DesignStyleSwitcher()
                Divider().background(Color.inkPurple.opacity(0.5))
                Toggle(isOn: $game.hapticsOn) {
                    Text("Тактильный отклик")
                        .font(.pixel(12))
                        .foregroundColor(.inkBone)
                }
                .tint(.inkRed)
                .onChange(of: game.hapticsOn) { _, _ in game.save() }
                Divider().background(Color.inkPurple.opacity(0.5))
                Toggle(isOn: $game.effectsOn) {
                    Text("Звуки (удар, колокол)")
                        .font(.pixel(12))
                        .foregroundColor(.inkBone)
                }
                .tint(.inkRed)
                .onChange(of: game.effectsOn) { _, _ in game.save() }
                Divider().background(Color.inkPurple.opacity(0.5))
                Toggle(isOn: $game.ambientOn) {
                    Text("Эмбиент храма")
                        .font(.pixel(12))
                        .foregroundColor(.inkBone)
                }
                .tint(.inkRed)
                .onChange(of: game.ambientOn) { _, _ in game.applySoundSettings() }
                HStack {
                    Text("Громкость эмбиента")
                        .font(.pixel(11))
                        .foregroundColor(.inkDim)
                    Slider(value: $game.ambientVolume, in: 0...1)
                        .tint(.inkAmber)
                        .onChange(of: game.ambientVolume) { _, _ in
                            SoundManager.shared.updateAmbient(on: game.ambientOn, volume: game.ambientVolume)
                        }
                        .onDisappear { game.applySoundSettings() }
                    Text("\(Int(game.ambientVolume * 100))%")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .frame(width: 34, alignment: .trailing)
                }
                Divider().background(Color.inkPurple.opacity(0.5))
                StatRow(label: "Оффлайн-доход", value: "60% · до 4 ч")
                StatRow(label: "Автосохранение", value: "каждые 5 с")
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
        Text("Dark Pact · Тёмный Пакт\nТапни алтарь. Вербуй. Распространяйся.")
            .font(.pixel(9))
            .foregroundColor(.inkDim.opacity(0.7))
            .multilineTextAlignment(.center)
    }
}

// MARK: - Карточка темы

struct ThemeCard: View {
    @EnvironmentObject private var game: GameState
    let theme: GameTheme

    private var unlocked: Bool { game.themeUnlocked(theme) }
    private var active: Bool { game.theme == theme }

    var body: some View {
        Button {
            game.selectTheme(theme)
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 6) {
                    Image(systemName: theme.symbol)
                        .font(.pixel(13))
                        .foregroundColor(unlocked ? (active ? .inkAmberHi : .inkAmber) : .inkDim)
                    Text(theme.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(unlocked ? .inkBone : .inkDim)
                    Spacer()
                    if active {
                        PixelBadge(text: "АКТИВНА", color: .inkAmberHi)
                    } else if unlocked {
                        PixelBadge(text: "ОТКРЫТА", color: .inkAmber)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.pixel(12))
                            .foregroundColor(.inkRed.opacity(0.7))
                    }
                }
                HStack(spacing: 4) {
                    swatch(theme.palette.background)
                    swatch(theme.palette.panel)
                    swatch(theme.palette.purple)
                    swatch(theme.palette.redBright)
                    swatch(theme.palette.amber)
                    swatch(theme.palette.bone)
                }
                Text(unlocked ? theme.tagline : theme.unlockText)
                    .font(.pixel(9))
                    .foregroundColor(unlocked ? .inkDim : .inkRed.opacity(0.9))
                    .multilineTextAlignment(.leading)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkPanel.opacity(unlocked ? 1 : 0.55))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(active ? Color.inkAmber.opacity(0.9)
                            : unlocked ? Color.inkPurple.opacity(0.55)
                            : Color.inkPurple.opacity(0.28), lineWidth: 2)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!unlocked || active)
    }

    private func swatch(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(height: 14)
            .frame(maxWidth: .infinity)
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.black.opacity(0.4), lineWidth: 1))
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
            PixelIconBox(symbol: def.symbol,
                         tint: maxed ? .inkAmberHi : .inkAmber.opacity(0.7),
                         size: 46)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(def.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    PixelBadge(text: "ур. \(level)/\(def.maxLevel)", color: .inkAmberHi)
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
                PixelBuyButton(title: "УЛУЧШИТЬ", caption: "\(cost) \(sealWord(cost))", affordable: affordable) {
                    if game.buyPrestige(def.id) { pulseFlash() }
                }
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkAmber.opacity(0.8) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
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

struct AchievementRow: View {
    @EnvironmentObject private var game: GameState
    let def: AchievementDef

    @State private var flash = false

    private var claimed: Bool { game.achievementClaimed(def.id) }
    private var met: Bool { def.isMet(game) }
    private var revealed: Bool { claimed || met }

    var body: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: revealed ? def.symbol : "questionmark",
                         tint: claimed ? .inkAmberHi : met ? .inkAmber : .inkDim,
                         size: 44)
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
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(claimed ? Color.inkAmber.opacity(0.8) : met ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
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
            PixelBadge(text: "ВЗЯТО", color: .inkAmberHi)
        } else if met {
            PixelBadge(text: "ГОТОВО", color: .inkRedBright)
        } else {
            PixelBadge(text: "ЗАПЕЧАТАНО", color: .inkDim)
        }
    }
}
