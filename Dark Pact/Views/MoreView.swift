import SwiftUI

struct MoreView: View {
    @EnvironmentObject private var game: GameState
    @State private var confirmReset = false
    @State private var confirmRebirth = false
    @State private var showStats = false
    @State private var showInquisition = false
    @State private var showBlackMarket = false
    @State private var showAlchemy = false
    @State private var showAchievements = false
    @State private var showFool = false
    @State private var showCharacters = false

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 14) {
                    statsButton
                    charactersButton
                    foolButton
                    inquisitionButton
                    blackMarketButton
                    alchemyButton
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
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showCharacters) {
            CharactersView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showInquisition) {
            InquisitionView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showBlackMarket) {
            BlackMarketView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showAlchemy) {
            AlchemyView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showAchievements) {
            AchievementsView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showFool) {
            FoolView()
                .uiScaleSheet()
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
            Text("Влияние, USDT, ученики, улучшения, страны, сферы, миссии, СМИ и звёзды сгорят. Реликвии, печати, престиж, темы и скины останутся.")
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
                    Text("Расширенная летопись: доход по источникам, сферы мира, СМИ, секта")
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var foolButton: some View {
        Button {
            showFool = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "suit.spade.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ДУРАК")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Карточная игра · побед: \(game.foolProfile.wins) · поражений: \(game.foolProfile.losses) · серия: \(game.foolProfile.streak)")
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var charactersButton: some View {
        Button {
            showCharacters = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "person.crop.rectangle.stack.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ПЕРСОНАЖИ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Скины лидеров, людей секты и соперников Дурака · покровитель: \(game.selectedLeader.name)")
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var cryptButton: some View {
        EmptyView()
    }

    private var treasuryButton: some View {
        EmptyView()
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.moreInquisition))
    }

    private var blackMarketButton: some View {
        Button {
            game.acknowledgeBadge(.moreMarket)
            showBlackMarket = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "cart.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ЧЁРНЫЙ РЫНОК")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("USDT: \(Fmt.rate(game.usdt)) · влияние: \(Fmt.n(game.influence)) · куплено сегодня: \(game.blackMarketPurchasedCount()) из \(BlackMarketLotDef.all.count)")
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.moreMarket))
    }

    private var alchemyStatusText: String {
        let brewing = game.alchemyBrews.count
        if brewing > 0 {
            return "Слотов открыто: \(game.alchemySlotCount) из \(AlchemyRule.slots) · варится: \(brewing)"
        }
        return "Слотов открыто: \(game.alchemySlotCount) из \(AlchemyRule.slots) · четыре эликсира за фиксированную цену"
    }

    private var alchemyButton: some View {
        Button {
            showAlchemy = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "testtube.2", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("АЛХИМИЧЕСКАЯ ЛАБОРАТОРИЯ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(alchemyStatusText)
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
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
                StatRow(label: "Доход USDT в секунду", value: "+\(Fmt.rate(game.incomePerSecond))", valueColor: .inkUsdt)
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
                          subtitle: "Открыто \(game.unlockedThemeCount) из \(GameTheme.allCases.count). У каждой темы свои рамки, узоры фона, разделители, кнопки и вкладки. Новые темы открываются на этапах игры.")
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
            StatRow(label: "Доход от стран", value: "+\(Fmt.n(game.weeklyIncomeBySource["countries"] ?? 0)) USDT")
            StatRow(label: "Доход от СМИ", value: "+\(Fmt.n(game.weeklyIncomeBySource["media"] ?? 0)) USDT")
            StatRow(label: "От служек", value: "+\(Fmt.n(game.weeklyIncomeBySource["acolytes"] ?? 0)) USDT")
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
        }
        .padding(12)
        .pixelPanel()
    }

    // MARK: Престиж

    private var prestigeSection: some View {
        let earned = game.sealsForRebirth()
        let threshold = game.nextSealThreshold()
        let remaining = game.influenceToNextSeal()
        let unlockRemaining = game.prestigeUnlockRemaining
        return VStack(spacing: 10) {
            SectionHeader(title: "ПЕЧАТИ ПАКТА",
                          subtitle: "Печать даётся за каждое удвоение влияния за забег: 5М, 10М, 20М, 40М… Перерождение открывается через 4 дня забега. Каждая ветвь даёт не больше +200%.")
            VStack(spacing: 9) {
                StatRow(label: "Печатей на руках", value: "\(game.seals)")
                StatRow(label: "Перерождений", value: "\(game.rebirths)")
                Divider().background(Color.inkPurple.opacity(0.5))
                StatRow(label: "Влияние за забег", value: Fmt.n(game.runInfluence), valueColor: .inkAmberHi)
                StatRow(label: "Открытие перерождения",
                        value: game.isPrestigeUnlocked ? "открыто" : Fmt.duration(unlockRemaining),
                        valueColor: game.isPrestigeUnlocked ? .inkAmberHi : .inkBone)
                StatRow(label: "Порог следующей печати", value: Fmt.n(threshold))
                StatRow(label: "До следующей печати", value: Fmt.n(remaining))
                Divider().background(Color.inkPurple.opacity(0.5))
                StatRow(label: "Перерождение принесёт",
                        value: "+\(earned) \(sealWord(earned))",
                        valueColor: earned > 0 ? .inkAmberHi : .inkBone)
            }
            .padding(12)
            .pixelPanel(border: .inkAmber.opacity(0.6))
            ForEach(PrestigeDef.all) { def in
                PrestigeRow(def: def)
            }
            Button {
                confirmRebirth = true
            } label: {
                Text(earned > 0 ? "ПЕРЕРОДИТЬСЯ  +\(earned) \(sealWord(earned).uppercased())" : (game.isPrestigeUnlocked ? "ПЕРЕРОДИТЬСЯ" : "ПЕРЕРОДИТЬСЯ · ЧЕРЕЗ \(Fmt.duration(unlockRemaining).uppercased())"))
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
        let total = AchievementCatalog.all.count
        let claimed = game.claimedAchievements.count
        let fraction = total > 0 ? Double(claimed) / Double(total) : 0
        return VStack(spacing: 10) {
            SectionHeader(title: "ДОСТИЖЕНИЯ",
                          subtitle: "Взято \(claimed) из \(total) · категорий пройдено \(game.claimedAchievementCategoryRewards.count) из \(AchievementCategory.allCases.count)")
            Button {
                showAchievements = true
            } label: {
                VStack(spacing: 8) {
                    HStack(spacing: 10) {
                        PixelIconBox(symbol: "trophy.fill", tint: .inkAmberHi, size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("ДЕРЕВО ДОСТИЖЕНИЙ")
                                .font(.pixel(12, weight: .heavy))
                                .foregroundColor(.inkBone)
                            Text("Категории, поиск, фильтры и награды · \(claimed) / \(total)")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkDim)
                                .lineLimit(2)
                                .minimumScaleFactor(0.75)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.pixel(11))
                            .foregroundColor(.inkDim)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.inkPurple.opacity(0.35))
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.inkAmberHi)
                                .frame(width: max(0, geo.size.width * CGFloat(min(1, max(0, fraction)))))
                        }
                    }
                    .frame(height: 8)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.inkPanel)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.65), lineWidth: 2))
                .contentShape(Rectangle())
            }
            .buttonStyle(PixelPressStyle())
            .notifBadge(game.badgeCount(.moreAchievements))
            .accessibilityLabel("Открыть достижения")
        }
    }

    private var settingsSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "НАСТРОЙКИ")
            VStack(spacing: 10) {
                DesignStyleSwitcher()
                Divider().background(Color.inkPurple.opacity(0.5))
                VStack(alignment: .leading, spacing: 9) {
                    Text("ИНТЕРФЕЙС")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkDim)
                    HStack {
                        Text("Масштаб интерфейса")
                            .font(.pixel(11))
                            .foregroundColor(.inkDim)
                        Spacer(minLength: 4)
                        Text("\(Int((game.interfaceScale * 100).rounded()))%")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .frame(width: 38, alignment: .trailing)
                    }
                    Slider(value: $game.interfaceScale, in: 0.85...1.30, step: 0.05, onEditingChanged: { editing in
                        if !editing { game.save() }
                    })
                    .tint(.inkAmber)
                    .onChange(of: game.interfaceScale) { _, _ in
                        game.applyInterfaceSettings()
                    }
                    Toggle(isOn: $game.compactInterface) {
                        Text("Компактный режим")
                            .font(.pixel(12))
                            .foregroundColor(.inkBone)
                    }
                    .tint(.inkRed)
                    .onChange(of: game.compactInterface) { _, _ in
                        game.applyInterfaceSettings(saveNow: true)
                    }
                    Button {
                        game.resetInterfaceScale()
                    } label: {
                        Text("СБРОСИТЬ К 100%")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.inkPanelHi)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                .stroke(Color.inkPurple.opacity(0.6), lineWidth: 1))
                    }
                    .buttonStyle(PixelPressStyle())
                }
                Divider().background(Color.inkPurple.opacity(0.5))
                VStack(alignment: .leading, spacing: 9) {
                    Text("АНИМАЦИИ И ФОН")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkDim)
                    appearanceSlider(title: "Фоновые анимации",
                                     value: $game.backgroundAnimationIntensity)
                    appearanceSlider(title: "Частицы",
                                     value: $game.particleIntensity)
                    appearanceSlider(title: "Скорость появления карточек",
                                     value: $game.cardAppearSpeed)
                    Toggle(isOn: $game.buttonGlowEnabled) {
                        Text("Свечение кнопок")
                            .font(.pixel(12))
                            .foregroundColor(.inkBone)
                    }
                    .tint(.inkRed)
                    .onChange(of: game.buttonGlowEnabled) { _, _ in
                        game.applyAppearanceSettings(saveNow: true)
                    }
                    Toggle(isOn: $game.borderGlowEnabled) {
                        Text("Свечение рамок")
                            .font(.pixel(12))
                            .foregroundColor(.inkBone)
                    }
                    .tint(.inkRed)
                    .onChange(of: game.borderGlowEnabled) { _, _ in
                        game.applyAppearanceSettings(saveNow: true)
                    }
                    Toggle(isOn: $game.crtEffectEnabled) {
                        Text("Эффект развёртки")
                            .font(.pixel(12))
                            .foregroundColor(.inkBone)
                    }
                    .tint(.inkRed)
                    .onChange(of: game.crtEffectEnabled) { _, _ in
                        game.applyAppearanceSettings(saveNow: true)
                    }
                    Toggle(isOn: $game.reduceMotionEnabled) {
                        Text("Уменьшить движение")
                            .font(.pixel(12))
                            .foregroundColor(.inkBone)
                    }
                    .tint(.inkRed)
                    .onChange(of: game.reduceMotionEnabled) { _, _ in
                        game.applyAppearanceSettings(saveNow: true)
                    }
                }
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
                VStack(alignment: .leading, spacing: 6) {
                    Text("Тот, кто за пределами")
                        .font(.pixel(12))
                        .foregroundColor(.inkBone)
                    Text("Частота вмешательств")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                    HStack(spacing: 6) {
                        ForEach(BeyondFrequency.allCases) { option in
                            let selected = game.beyondFrequency == option
                            Button {
                                game.setBeyondFrequency(option)
                            } label: {
                                Text(option.title.uppercased())
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(selected ? .inkAmberHi : .inkDim)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.65)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 7)
                                    .frame(maxWidth: .infinity)
                                    .background(selected ? Color.inkRed.opacity(0.35) : Color.inkPanelHi.opacity(0.6))
                                    .cornerRadius(UIStyle.smallRadius)
                                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                        .stroke(selected ? Color.inkAmberHi : Color.inkPurple.opacity(0.4), lineWidth: selected ? 2 : 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text(game.beyondFrequency.detail)
                        .font(.pixel(8))
                        .foregroundColor(.inkDim.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Divider().background(Color.inkPurple.opacity(0.5))
                StatRow(label: "Оффлайн-доход", value: "60% · до 4 ч")
                StatRow(label: "Автосохранение", value: "каждые 5 с")
            }
            .padding(12)
            .pixelPanel()
        }
    }

    private func appearanceSlider(title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(title)
                    .font(.pixel(11))
                    .foregroundColor(.inkDim)
                Spacer(minLength: 4)
                Text("\(Int((value.wrappedValue * 100).rounded()))%")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .frame(width: 38, alignment: .trailing)
            }
            Slider(value: value, in: 0...1, onEditingChanged: { editing in
                if !editing { game.save() }
            })
            .tint(.inkAmber)
            .onChange(of: value.wrappedValue) { _, _ in
                game.applyAppearanceSettings()
            }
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
        let shape = ThemePanelShape(style: theme.cornerStyle)
        let tint = unlocked ? theme.palette.amberHi : theme.palette.dim
        Button {
            game.selectTheme(theme)
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 8) {
                    ZStack {
                        shape.fill(theme.palette.panel)
                        shape.stroke(unlocked ? theme.palette.amber.opacity(0.8) : Color.inkPurple.opacity(0.4), lineWidth: 1.5)
                        ThemeMotifMark(tint: unlocked ? theme.palette.amberHi : Color.inkDim,
                                       opacity: unlocked ? 0.95 : 0.45,
                                       theme: theme)
                            .frame(width: 20, height: 20)
                    }
                    .frame(width: 30, height: 30)
                    Text(theme.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(unlocked ? theme.palette.bone : theme.palette.dim.opacity(0.85))
                    Spacer()
                    if active {
                        PixelBadge(text: "АКТИВНА", color: theme.palette.amberHi)
                    } else if unlocked {
                        PixelBadge(text: "ОТКРЫТА", color: theme.palette.amber)
                    } else {
                        PixelGlyph(symbol: "lock.fill", tint: theme.palette.red.opacity(0.8), size: 12)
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
                structurePreview(shape: shape, tint: tint)
                Text(unlocked ? theme.tagline : theme.unlockText)
                    .font(.pixel(9))
                    .foregroundColor(unlocked ? theme.palette.dim : theme.palette.redBright.opacity(0.9))
                    .multilineTextAlignment(.leading)
                Text(theme.structureSummary)
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(unlocked ? tint.opacity(0.85) : theme.palette.dim.opacity(0.6))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(theme.palette.panel.opacity(unlocked ? 1 : 0.55)))
            .overlay(
                shape.stroke(active ? theme.palette.amberHi.opacity(0.9)
                              : unlocked ? theme.palette.purple.opacity(0.8)
                              : theme.palette.purple.opacity(0.35), lineWidth: 2)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!unlocked || active)
    }

    private func structurePreview(shape: ThemePanelShape, tint: Color) -> some View {
        HStack(spacing: 7) {
            ZStack {
                shape.fill(theme.palette.panelHi)
                shape.stroke(tint.opacity(0.8), lineWidth: 1.4)
                ThemeMotifMark(tint: tint.opacity(0.9), opacity: 0.8, theme: theme)
                    .frame(width: 14, height: 14)
            }
            .frame(width: 48, height: 28)
            ZStack {
                shape.fill(unlocked ? theme.palette.red : theme.palette.panelHi.opacity(0.8))
                shape.stroke(theme.palette.amber.opacity(0.75), lineWidth: 1.2)
                Text("КНОПКА")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(theme.palette.bone.opacity(unlocked ? 0.95 : 0.6))
            }
            .frame(width: 58, height: 26)
            ThemeDividerLine(style: theme.dividerStyle, tint: theme.palette.amber.opacity(unlocked ? 0.8 : 0.45))
                .frame(height: 10)
                .frame(maxWidth: .infinity)
        }
        .opacity(unlocked ? 1 : 0.55)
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
