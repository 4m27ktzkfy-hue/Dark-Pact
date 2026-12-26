import SwiftUI

/// Расширенная статистика: влияние, паства, мир, сферы, СМИ, звёзды, война.
struct StatsView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "СТАТИСТИКА",
                                  subtitle: "Полная летопись секты: все цифры, сферы и победы.")
                    influencePanel
                    incomePanel
                    flockPanel
                    worldPanel
                    mediaPanel
                    warPanel
                    miscPanel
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

    private func panelTitle(_ text: String) -> some View {
        Text(text)
            .font(.pixel(10, weight: .heavy))
            .foregroundColor(.inkAmberHi)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var influencePanel: some View {
        VStack(spacing: 9) {
            panelTitle("ВЛИЯНИЕ")
            StatRow(label: "Всего собрано", value: Fmt.n(game.totalInfluence))
            StatRow(label: "За текущий забег", value: Fmt.n(game.runInfluence))
            StatRow(label: "Сейчас на руках", value: Fmt.n(game.influence))
            if game.passiveInfluencePerSecond > 0 {
                StatRow(label: "Пассивный доход влияния", value: "+\(Fmt.rate(game.passiveInfluencePerSecond))/с", valueColor: .inkAmberHi)
            }
            StatRow(label: "Общий множитель", value: "×\(Fmt.rate(game.multiplier))", valueColor: .inkAmberHi)
            Divider().background(Color.inkPurple.opacity(0.5))
            panelTitle("USDT")
            StatRow(label: "На руках", value: Fmt.n(game.usdt), valueColor: .inkUsdt)
            StatRow(label: "Доход USDT в секунду", value: "+\(Fmt.rate(game.incomePerSecond)) USDT/с", valueColor: .inkUsdt)
            StatRow(label: "Лучший доход USDT", value: "+\(Fmt.rate(game.bestIncome)) USDT/с")
            StatRow(label: "Оффлайн-доход всего", value: Fmt.n(game.offlineInfluenceTotal) + " USDT")
        }
        .padding(12)
        .pixelPanel()
    }

    private var incomePanel: some View {
        let sources = game.incomeBreakdown
        let total = sources.reduce(0.0) { $0 + $1.value }
        return VStack(spacing: 9) {
            panelTitle("ДОХОД USDT ПО ИСТОЧНИКАМ")
            if sources.isEmpty {
                Text("Доход пока отсутствует.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            } else {
                ForEach(Array(sources.enumerated()), id: \.offset) { _, source in
                    VStack(spacing: 4) {
                        HStack {
                            Text(source.label)
                                .font(.pixel(11))
                                .foregroundColor(.inkDim)
                            Spacer()
                            Text("+\(Fmt.rate(source.value)) USDT/с · \(Int((source.value / max(total, 0.000001) * 100).rounded()))%")
                                .font(.pixel(11, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.inkRedBright)
                                    .frame(width: max(2, geo.size.width * CGFloat(source.value / max(total, 0.000001))))
                            }
                        }
                        .frame(height: 6)
                    }
                }
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.5))
    }

    private var flockPanel: some View {
        VStack(spacing: 9) {
            panelTitle("ПАСТВА")
            StatRow(label: "Учеников сейчас", value: Fmt.n(game.followers))
            StatRow(label: "Пик паствы", value: Fmt.n(game.peakFollowers))
            StatRow(label: "Всего обращено", value: Fmt.n(game.totalFollowersGained))
            StatRow(label: "Учеников в секунду", value: "+\(Fmt.rate(game.followersPerSecond))")
            StatRow(label: "Учеников за проповедь", value: "+\(Fmt.rate(game.followersPerTap))")
            StatRow(label: "Всего проповедей", value: Fmt.n(Double(game.totalTaps)))
            StatRow(label: "Сила проповеди", value: "+\(Fmt.rate(game.tapValue))", valueColor: .inkAmberHi)
            StatRow(label: "Служек нанято", value: "\(game.acolytes) · +\(Fmt.rate(game.acolyteIncomePerSecond)) USDT/с")
        }
        .padding(12)
        .pixelPanel()
    }

    private var worldPanel: some View {
        VStack(spacing: 9) {
            panelTitle("МИР И СФЕРЫ")
            StatRow(label: "Стран под началом", value: "\(game.countryCount) из \(CountryDef.all.count)")
            StatRow(label: "Полностью под Пактом", value: "\(game.capturedCountryCount) из \(CountryDef.all.count)", valueColor: .inkAmberHi)
            StatRow(label: "Сфер под контролем", value: "\(game.controlledSphereCount) из \(CountryDef.all.count * SphereID.allCases.count)")
            StatRow(label: "Куплено сегментов сфер", value: Fmt.n(Double(game.totalSpheresBought)))
            Divider().background(Color.inkPurple.opacity(0.5))
            ForEach(SphereDef.all) { sphere in
                let avg = game.sphereWorldAverage(sphere.id)
                HStack(spacing: 8) {
                    Image(systemName: sphere.symbol)
                        .font(.pixel(10))
                        .foregroundColor(.inkAmber)
                        .frame(width: 18)
                    Text(sphere.name)
                        .font(.pixel(10))
                        .foregroundColor(.inkBone)
                        .frame(width: 58, alignment: .leading)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.inkRedBright)
                                .frame(width: max(2, geo.size.width * CGFloat(avg / 100)))
                        }
                    }
                    .frame(height: 8)
                    Text("\(Int(avg.rounded()))%")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .frame(width: 34, alignment: .trailing)
                }
            }
            if !game.ownedCountries.isEmpty {
                Divider().background(Color.inkPurple.opacity(0.5))
                Text("ЗАХВАТ ПО СТРАНАМ")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkDim)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ForEach(CountryDef.all.filter { game.countryOwned($0.id) }) { def in
                    HStack {
                        Text(def.name)
                            .font(.pixel(10))
                            .foregroundColor(.inkBone)
                        Spacer()
                        Text("сферы \(Int(game.countrySpherePercent(def.id).rounded()))% · +\(Fmt.rate(game.countryIncome(def))) USDT/с")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(game.isCountryCaptured(def.id) ? .inkAmberHi : .inkDim)
                    }
                }
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.5))
    }

    private var mediaPanel: some View {
        VStack(spacing: 9) {
            panelTitle("СМИ И ЗВЁЗДЫ")
            StatRow(label: "Медиа-охват", value: Fmt.n(game.mediaReach), valueColor: .inkAmberHi)
            StatRow(label: "Бонус медиа", value: "×\(Fmt.rate(game.mediaBoost))")
            StatRow(label: "Уровней СМИ куплено", value: "\(game.mediaTotalLevels)")
            StatRow(label: "Доход СМИ", value: "+\(Fmt.rate(game.mediaIncomePerSecond)) USDT/с")
            StatRow(label: "Звёзд завербовано", value: "\(game.starsTotalLevels)")
            StatRow(label: "Сила звёзд", value: Fmt.rate(game.starPower))
            StatRow(label: "Бонус звёзд", value: "×\(Fmt.rate(game.starsMultiplier))")
        }
        .padding(12)
        .pixelPanel()
    }

    private var warPanel: some View {
        VStack(spacing: 9) {
            panelTitle("ВОЙНА СЕКТ")
            StatRow(label: "Сила рейдов", value: Fmt.n(game.raidPower), valueColor: .inkAmberHi)
            StatRow(label: "Побед / поражений", value: "\(game.totalRaidsWon) / \(game.totalRaidsLost)")
            StatRow(label: "Разгромлено сект", value: "\(game.totalRaidsDefeated)")
            StatRow(label: "Трофеи", value: "\(game.raidTrophies) · ×\(Fmt.rate(game.raidTrophyMultiplier))")
            StatRow(label: "Главный соперник", value: "\(game.rivalName) · \(Fmt.n(game.rivalInfluence))")
            Divider().background(Color.inkPurple.opacity(0.5))
            ForEach(RaidTargetDef.all) { def in
                let state = game.raidState(def.id)
                HStack {
                    Image(systemName: def.symbol)
                        .font(.pixel(10))
                        .foregroundColor(.inkRedBright)
                        .frame(width: 18)
                    Text(def.name)
                        .font(.pixel(10))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer()
                    Text("\(Fmt.n(state.power))\(state.defeated > 0 ? " · ×\(state.defeated)" : "")")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                }
            }
        }
        .padding(12)
        .pixelPanel()
    }

    private var miscPanel: some View {
        VStack(spacing: 9) {
            panelTitle("ПРОЧЕЕ")
            StatRow(label: "Проведено обрядов", value: "\(game.totalRituals)")
            StatRow(label: "Пережито событий", value: "\(game.totalEvents)")
            StatRow(label: "Реликвий собрано", value: "\(game.collectedRelics.count) из \(RelicDef.all.count) · ×\(Fmt.rate(game.relicMultiplier))")
            StatRow(label: "Перерождений", value: "\(game.rebirths)")
            StatRow(label: "Печатей Пакта", value: "\(game.seals)")
            StatRow(label: "Тем открыто", value: "\(game.unlockedThemeCount) из \(GameTheme.allCases.count)")
            StatRow(label: "Достижений взято", value: "\(game.claimedAchievements.count) из \(AchievementCatalog.all.count)")
            StatRow(label: "Время в игре", value: Fmt.duration(game.playSeconds))
            StatRow(label: "Секта основана", value: Fmt.duration(Date().timeIntervalSince(game.startedAt)) + " назад")
        }
        .padding(12)
        .pixelPanel()
    }
}
