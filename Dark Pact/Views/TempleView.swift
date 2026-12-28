import SwiftUI
import Combine

struct TempleView: View {
    @EnvironmentObject private var game: GameState
    @State private var floats: [FloatText] = []
    @State private var pulsing = false
    @State private var lastAltarTap: Date?
    @State private var showCalendar = false
    @State private var showBroadcast = false
    @State private var showOmen = false
    @State private var showReliquary = false
    @State private var showSacrifice = false
    @State private var showLivingTemple = false

    private let cleanTimer = Timer.publish(every: 0.3, on: .main, in: .common).autoconnect()

    struct FloatText: Identifiable {
        let id = UUID()
        var text: String
        var x: CGFloat
        var born: Date
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            activeEffectsBanner
            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    SectionHeader(title: "ПРОПОВЕДЬ У АЛТАРЯ",
                                  subtitle: "Тапни по алтарю: каждая проповедь приносит влияние и учеников.")
                    altar
                        .frame(maxWidth: .infinity)
                        .frame(height: UIStyle.isModern ? 156 : 184)
                    livingTempleCard
                    tapInfo
                    incomePanel
                    HStack(spacing: 8) {
                        calendarButton
                        broadcastButton
                        reliquaryButton
                    }
                    omenButton
                    sacrificeButton
                    preachButton
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .sheet(isPresented: $showCalendar) {
            CalendarView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showBroadcast) {
            BroadcastView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showOmen) {
            OmenView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showReliquary) {
            ReliquaryView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showSacrifice) {
            SacrificeView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showLivingTemple) {
            LivingTempleView()
                .presentationBackground(Color.inkBackground)
        }
        .onReceive(cleanTimer) { _ in
            let cutoff = Date().addingTimeInterval(-1.2)
            floats.removeAll { $0.born < cutoff }
        }
    }

    /// Блок «Защита храма»: таймер до облавы и установка щитов-оберегов.
    private var templeDefensePanel: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let now = timeline.date
            let remain = game.templeRaidRemaining(now: now)
            let penalty = game.templeRaidPenaltyRemaining(now: now)
            let shielded = game.templeShields
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .font(.pixel(12))
                        .foregroundColor(penalty > 0 ? .inkRedBright : .inkAmberHi)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("ЗАЩИТА ХРАМА")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkBone)
                        if penalty > 0 {
                            Text("Облава идёт: доход учеников и СМИ ×0,5 · \(Fmt.clock(penalty))")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(.inkRedBright)
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                        } else {
                            Text("До облавы: \(Fmt.clock(remain))")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(.inkAmberHi.opacity(0.9))
                        }
                    }
                    Spacer(minLength: 0)
                    HStack(spacing: 3) {
                        ForEach(0..<GameState.maxTempleShields, id: \.self) { index in
                            Image(systemName: index < shielded ? "shield.fill" : "shield")
                                .font(.pixel(11))
                                .foregroundColor(index < shielded ? .inkAmberHi : .inkDim.opacity(0.55))
                        }
                    }
                }
                if shielded >= GameState.maxTempleShields {
                    Text("Обереги выставлены: \(shielded) из \(GameState.maxTempleShields). Каждый отбивает одну облаву.")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    HStack(spacing: 8) {
                        shieldButton(title: "ЩИТ ЗА \(game.templeShieldTrophyCost) ТРОФ.",
                                     can: game.canPlaceTempleShieldWithTrophies()) {
                            game.placeTempleShield(withTrophies: true)
                        }
                        shieldButton(title: "ЩИТ ЗА \(Fmt.n(game.templeShieldInfluenceCost())) ВЛИЯНИЯ",
                                     can: game.canPlaceTempleShieldWithInfluence()) {
                            game.placeTempleShield(withTrophies: false)
                        }
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .pixelPanel(border: penalty > 0 ? .inkRed.opacity(0.85) : .inkAmber.opacity(0.55))
        }
    }

    /// Блок «Проклятия побеждённых сект»: таймеры, описание и досрочное снятие.
    @ViewBuilder
    private var sectCursesPanel: some View {
        let curses = game.activeSectCurses
        if !curses.isEmpty {
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.pixel(11))
                        .foregroundColor(.inkRedBright)
                    Text("ПРОКЛЯТИЯ ПОБЕЖДЁННЫХ СЕКТ")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer(minLength: 4)
                    PixelBadge(text: "\(curses.count)", color: .inkRedBright)
                }
                ForEach(curses, id: \.targetID) { curse in
                    SectCurseCard(curse: curse)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity)
            .pixelPanel(border: .inkRed.opacity(0.75))
        }
    }

    private func shieldButton(title: String, can: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(can ? .inkBone : .inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(can ? Color.inkRed : Color.inkPanelHi)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.45), lineWidth: 1))
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!can)
    }

    /// Кнопка календаря праздников и постов.
    private var calendarButton: some View {
        let festival = game.currentFestival
        return Button {
            game.acknowledgeBadge(.templeCalendar)
            showCalendar = true
        } label: {
            HStack(spacing: 7) {
                Image(systemName: festival.symbol)
                    .font(.pixel(12))
                    .foregroundColor(.inkAmberHi)
                VStack(alignment: .leading, spacing: 1) {
                    Text("КАЛЕНДАРЬ")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(festival.name)
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.templeCalendar))
        .accessibilityLabel("Календарь праздников")
    }

    /// Кнопка прямого эфира: живая проповедь.
    private var broadcastButton: some View {
        let ready = game.broadcastReady
        let remain = game.broadcastCooldownRemaining()
        return Button {
            game.acknowledgeBadge(.templeBroadcast)
            showBroadcast = true
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.pixel(12))
                    .foregroundColor(ready ? .inkRedBright : .inkDim)
                VStack(alignment: .leading, spacing: 1) {
                    Text("ПРЯМОЙ ЭФИР")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(ready ? "Попыток: \(game.broadcastAttemptsLeft) · ×\(Fmt.rate(game.broadcastRewardMultiplier(forCombo: game.broadcastCombo, accuracy: 1, hit: true)))" : "Через \(Fmt.clock(remain))")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(ready ? .inkAmberHi : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(ready ? Color.inkRed.opacity(0.85) : Color.inkPurple.opacity(0.5), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.templeBroadcast))
        .accessibilityLabel("Прямой эфир")
    }

    /// Кнопка реликвария: коллекция святынь и слоты постоянных бонусов.
    private var reliquaryButton: some View {
        Button {
            showReliquary = true
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "shippingbox.fill")
                    .font(.pixel(12))
                    .foregroundColor(.inkAmberHi)
                VStack(alignment: .leading, spacing: 1) {
                    Text("РЕЛИКВАРИЙ")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text("Святынь: \(game.shrineFoundCount) из \(ShrineDef.all.count)")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .accessibilityLabel("Реликварий")
    }

    /// Кнопка знамения дня: раз в сутки три случайных знамения бездны.
    private var omenButton: some View {
        let available = game.omenAvailable
        return Button {
            game.acknowledgeBadge(.templeOmen)
            showOmen = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.pixel(12))
                    .foregroundColor(available ? .inkAmberHi : .inkDim)
                VStack(alignment: .leading, spacing: 1) {
                    Text("ЗНАМЕНИЕ ДНЯ")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone)
                    if let chosen = game.omenChosen, let def = OmenDef.def(chosen) {
                        TimelineView(.periodic(from: .now, by: 1)) { timeline in
                            Text("\(def.name) · новые через \(Fmt.clock(game.secondsUntilNextOmen(now: timeline.date)))")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(.inkAmberHi.opacity(0.9))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                    } else {
                        Text("Три знамения бездны ждут выбора")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkAmberHi.opacity(0.9))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(available ? Color.inkAmber.opacity(0.7) : Color.inkPurple.opacity(0.5), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.templeOmen))
        .accessibilityLabel("Знамение дня")
    }

    /// Кнопка жертвенника: раз в сутки три подношения и выбор дара.
    private var sacrificeButton: some View {
        let offered = game.sacrificeOfferedToday != nil
        let boosts = SacrificeBoostDef.all.filter { game.sacrificeBoostActive($0.id) }
        return Button {
            game.acknowledgeBadge(.templeSacrifice)
            showSacrifice = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "flame.fill")
                    .font(.pixel(12))
                    .foregroundColor(offered ? .inkDim : .inkRedBright)
                VStack(alignment: .leading, spacing: 1) {
                    Text("ЖЕРТВЕННИК")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone)
                    if boosts.isEmpty {
                        TimelineView(.periodic(from: .now, by: 1)) { timeline in
                            Text(offered
                                 ? "Дар принесён · обновление через \(Fmt.duration(game.secondsUntilNextSacrifice(now: timeline.date)))"
                                 : "Три подношения и два дара · раз в сутки")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(offered ? .inkDim : .inkAmberHi.opacity(0.9))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                    } else {
                        TimelineView(.periodic(from: .now, by: 1)) { timeline in
                            let next = boosts.compactMap { def -> (SacrificeBoostDef, TimeInterval)? in
                                let remain = game.sacrificeBoostRemaining(def.id, now: timeline.date)
                                return remain > 0 ? (def, remain) : nil
                            }.min(by: { $0.1 < $1.1 })
                            Text(next.map { "\($0.0.name) · \(Fmt.clock($0.1))" } ?? "Дар принесён")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                        }
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(offered ? Color.inkPurple.opacity(0.5) : Color.inkRed.opacity(0.7), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.templeSacrifice))
        .accessibilityLabel("Жертвенник")
    }

    /// Индикатор активных обрядов и военных бустов под верхней панелью.
    @ViewBuilder
    private var activeEffectsBanner: some View {
        let now = Date()
        let actives = RitualDef.all.filter { (game.ritualEnds[$0.id] ?? .distantPast) > now }
        let warBoost = game.rivalWarBoost
        let omenIncome = game.omenIncomeActive
        let omenTap = game.omenTapActive
        let rewardTap = game.rewardTapBoostActive
        let rewardIncome = game.rewardIncomeBoostActive
        let alchemyTap = game.alchemyTapActive
        let alchemyIncome = game.alchemyIncomeActive
        let alchemyFaith = game.alchemyFaithActive
        let beyondIncome = game.beyondIncomeMultiplier != 1
        if !actives.isEmpty || warBoost > 1 || omenIncome || omenTap || rewardTap || rewardIncome || beyondIncome || alchemyTap || alchemyIncome || alchemyFaith {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(actives) { def in
                        TimelineView(.periodic(from: .now, by: 0.5)) { timeline in
                            let remain = (game.ritualEnds[def.id] ?? .distantPast).timeIntervalSince(timeline.date)
                            HStack(spacing: 4) {
                                Image(systemName: def.symbol)
                                    .font(.pixel(9))
                                    .foregroundColor(.inkAmberHi)
                                Text("\(def.name) · \(Fmt.clock(remain))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                    if warBoost > 1 {
                        HStack(spacing: 4) {
                            Image(systemName: "shield.fill")
                                .font(.pixel(9))
                                .foregroundColor(.inkRedBright)
                            Text("Война ×\(Fmt.rate(warBoost))")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkRedBright)
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(Color.inkPurple.opacity(0.8))
                        .cornerRadius(2)
                    }
                    if omenIncome {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            HStack(spacing: 4) {
                                Image(systemName: "sunrise.fill")
                                    .font(.pixel(9))
                                    .foregroundColor(.inkAmberHi)
                                Text("Кровавый рассвет ×2 · \(Fmt.clock(game.omenIncomeRemaining))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                    if omenTap {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            HStack(spacing: 4) {
                                Image(systemName: "map.fill")
                                    .font(.pixel(9))
                                    .foregroundColor(.inkAmberHi)
                                Text("Тень на карте ×2 · \(Fmt.clock(game.omenTapRemaining))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                    if rewardTap {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.pixel(9))
                                    .foregroundColor(.inkRedBright)
                                Text("Пламя проповеди ×2 · \(Fmt.clock(game.rewardTapBoostRemaining))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkRedBright)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                    if rewardIncome {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            HStack(spacing: 4) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.pixel(9))
                                    .foregroundColor(.inkAmberHi)
                                Text("Волна изобилия ×2 · \(Fmt.clock(game.rewardIncomeBoostRemaining))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                    if alchemyTap {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            HStack(spacing: 4) {
                                Image(systemName: "bolt.fill")
                                    .font(.pixel(9))
                                    .foregroundColor(.inkRedBright)
                                Text("Эликсир ярости ×3 · \(Fmt.clock(game.alchemyTapRemaining))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkRedBright)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                    if alchemyIncome {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            HStack(spacing: 4) {
                                Image(systemName: "dollarsign.circle.fill")
                                    .font(.pixel(9))
                                    .foregroundColor(.inkUsdt)
                                Text("Эликсир казны ×2 · \(Fmt.clock(game.alchemyIncomeRemaining))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkUsdt)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                    if alchemyFaith {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.pixel(9))
                                    .foregroundColor(.inkAmberHi)
                                Text("Эликсир веры ×2 · \(Fmt.clock(game.alchemyFaithRemaining))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                    if beyondIncome {
                        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
                            let pct = Int(((game.beyondIncomeMultiplier - 1) * 100).rounded())
                            HStack(spacing: 4) {
                                Image(systemName: "eye.fill")
                                    .font(.pixel(9))
                                    .foregroundColor(pct >= 0 ? .inkAmberHi : .inkRedBright)
                                Text("Взгляд извне \(pct >= 0 ? "+" : "−")\(abs(pct))% · \(Fmt.clock(game.beyondIncomeRemaining()))")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.inkPurple.opacity(0.8))
                            .cornerRadius(2)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
            }
            .background(Color.inkPanelHi.opacity(0.6))
        }
    }

    /// Пиксельная сцена алтаря: ниша с заревом, рамкой и орнаментами темы.
    private var pixelAltarStage: some View {
        let theme = ThemeManager.currentTheme
        let shape = ThemePanelShape(style: theme.cornerStyle)
        return ZStack {
            ZStack {
                shape.fill(Color.inkBackground.opacity(0.78))
                RadialGradient(colors: [Color.inkRed.opacity(pulsing ? 0.44 : 0.24),
                                        Color.inkPurple.opacity(0.12),
                                        .clear],
                               center: .center, startRadius: 4, endRadius: 175)
                AltarArt(theme: game.theme)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
            }
            .clipShape(shape)
            .shadow(color: Color.black.opacity(0.55), radius: 0, x: 0, y: 3)
            .shadow(color: Color.black.opacity(0.30), radius: 12, x: 0, y: 6)

            shape.stroke(Color.black.opacity(0.75), lineWidth: 3)
            ThemePanelShape(style: theme.cornerStyle, inset: 2.8)
                .stroke(Color.inkAmber.opacity(0.5), lineWidth: 1)
            ThemePanelShape(style: theme.cornerStyle, inset: 4.4)
                .stroke(Color.inkAmber.opacity(0.14), lineWidth: 0.8)
            ThemePanelDecoration(style: theme.cornerStyle, border: .inkAmber.opacity(0.8), compact: false)
        }
    }

    private var altar: some View {
        ZStack {
            if UIStyle.isModern {
                AltarArt(theme: game.theme)
            } else {
                pixelAltarStage
            }
            ForEach(floats) { f in
                FloatLabel(text: f.text)
                    .offset(x: f.x, y: -24)
            }
        }
        .scaleEffect(pulsing ? 1.03 : 1)
        .animation(UIStyle.isModern ? .spring(response: 0.28, dampingFraction: 0.55) : .easeOut(duration: 0.07), value: pulsing)
        .contentShape(Rectangle())
        .onTapGesture { preach() }
        .accessibilityLabel("Алтарь — проповедь")
    }

    /// Живое окошко обители: миниатюра храма, по которой видно, что в нём происходит.
    private var livingTempleCard: some View {
        Button {
            showLivingTemple = true
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        Image(systemName: "eye.fill")
                            .font(.pixel(10))
                            .foregroundColor(.inkAmberHi)
                        Text("ЖИВОЙ ХРАМ")
                            .font(.pixel(10, weight: .heavy))
                            .tracking(1.1)
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Spacer(minLength: 0)
                    }
                    Text(livingTempleSummary)
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.92))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    HStack(spacing: 4) {
                        Text("ЗАГЛЯНУТЬ")
                            .font(.pixel(8, weight: .heavy))
                            .tracking(0.8)
                            .foregroundColor(.inkBone)
                        Image(systemName: "chevron.right")
                            .font(.pixel(8))
                            .foregroundColor(.inkDim)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                LivingTempleDiorama(snapshot: LivingTempleScene.make(for: game, now: Date()),
                                    selectedID: nil, compact: true)
                    .frame(width: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.7), lineWidth: 2))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.inkAmber.opacity(0.35), lineWidth: 1).padding(2))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.7), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .accessibilityLabel("Живой храм")
    }

    private var livingTempleSummary: String {
        let people = game.sectPeople.count
        if people == 0 {
            return "Обитель пуста. Первые люди поселятся здесь, как только придут в секту."
        }
        let word = SectPeopleInfo.peopleWord(people)
        let away = game.activeAssignmentCount
        let anxious = game.sectPeople.filter { $0.faith < 30 || $0.cardLoyalty < 35 }.count
        let affairs = game.activeAffairs.count
        var parts = ["В обители \(people) \(word)"]
        if away > 0 { parts.append("\(away) в поручениях") }
        if affairs > 0 { parts.append("тайных дел: \(affairs)") }
        if anxious > 0 {
            parts.append("тревог: \(anxious)")
        } else if affairs == 0 {
            parts.append("всё спокойно")
        }
        return parts.joined(separator: " · ")
    }

    private var tapInfo: some View {
        HStack(spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: "flame.fill")
                    .font(.pixel(10))
                    .foregroundColor(.inkAmberHi)
                Text("+\(Fmt.rate(game.tapValue)) влияния")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkBone)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(Color.inkPanel.opacity(0.9))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkAmber.opacity(0.45), lineWidth: 1))

            if game.followersPerTap > 0 {
                HStack(spacing: 5) {
                    Image(systemName: "person.2.fill")
                        .font(.pixel(9))
                        .foregroundColor(.inkRedBright)
                    Text("+\(Fmt.rate(game.followersPerTap)) учеников")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone.opacity(0.9))
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(Color.inkPanel.opacity(0.9))
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(Color.inkRed.opacity(0.45), lineWidth: 1))
            }
        }
    }

    private var incomePanel: some View {
        let sources = game.incomeBreakdown
        return VStack(spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.pixel(11))
                    .foregroundColor(.inkUsdt)
                Text("ДОХОД USDT")
                    .font(.pixel(9, weight: .heavy))
                    .tracking(1.3)
                    .foregroundColor(.inkDim)
                Spacer(minLength: 4)
                Text("+\(Fmt.rate(game.incomePerSecond)) USDT/с")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkUsdt)
                    .contentTransition(.numericText())
                    .animation(.easeOut(duration: 0.2), value: game.incomePerSecond)
            }
            if sources.isEmpty {
                Text("USDT начнёт капать, когда придут первые ученики.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 5) {
                    ForEach(Array(sources.prefix(4).enumerated()), id: \.offset) { _, source in
                        HStack(spacing: 5) {
                            Text(source.label)
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                            Spacer(minLength: 2)
                            Text("+\(Fmt.rate(source.value))/с")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkUsdt.opacity(0.95))
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(Color.inkBackground.opacity(0.45))
                        .cornerRadius(4)
                        .overlay(RoundedRectangle(cornerRadius: 4)
                            .stroke(Color.inkUsdt.opacity(0.25), lineWidth: 1))
                    }
                }
            }
            Text("Влияние не растёт само по себе — его дают проповеди, события и дела.")
                .font(.pixel(8))
                .foregroundColor(.inkDim.opacity(0.85))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkUsdt.opacity(0.35))
    }

    private var preachButton: some View {
        Button {
            preach()
        } label: {
            VStack(spacing: 2) {
                Text("ПРОПОВЕДОВАТЬ")
                    .font(.pixel(17, weight: .heavy))
                Text("+\(Fmt.n(game.tapValue)) влияния · +\(Fmt.rate(game.followersPerTap)) учеников")
                    .font(.pixel(10, weight: .heavy))
                    .opacity(0.86)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.vertical, 5)
        }
        .buttonStyle(PixelButtonStyle(base: .inkRed))
        .accessibilityLabel("Проповедовать")
    }

    private func preach() {
        game.tap()
        if game.effectsOn { SoundManager.shared.playTap() }
        lastAltarTap = Date()
        floats.append(
            FloatText(text: "+\(Fmt.n(game.tapValue)) влияния",
                      x: .random(in: -40...40),
                      born: Date())
        )
        if game.followersPerTap > 0 {
            floats.append(
                FloatText(text: "+\(Fmt.rate(game.followersPerTap)) учеников",
                          x: .random(in: -55...55),
                          born: Date())
            )
        }
        pulsing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            pulsing = false
        }
    }
}
