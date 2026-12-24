import SwiftUI
import Combine

struct TempleView: View {
    @EnvironmentObject private var game: GameState
    @State private var floats: [FloatText] = []
    @State private var pulsing = false
    @State private var breathing = false
    @State private var showCalendar = false
    @State private var showBroadcast = false
    @State private var showOmen = false
    @State private var showReliquary = false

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
            VStack(spacing: 10) {
                SectionHeader(title: "ПРОПОВЕДЬ У АЛТАРЯ",
                              subtitle: "Тапни по алтарю: каждая проповедь приносит влияние и учеников.")
                altar
                    .frame(maxHeight: .infinity)
                tapInfo
                incomeGrid
                templeDefensePanel
                HStack(spacing: 8) {
                    calendarButton
                    broadcastButton
                    reliquaryButton
                }
                omenButton
                preachButton
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            .frame(maxHeight: .infinity)
        }
        .sheet(isPresented: $showCalendar) {
            CalendarView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showBroadcast) {
            BroadcastView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showOmen) {
            OmenView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showReliquary) {
            ReliquaryView()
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
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(penalty > 0 ? Color.inkRed.opacity(0.85) : Color.inkAmber.opacity(0.55), lineWidth: 2))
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
        .accessibilityLabel("Календарь праздников")
    }

    /// Кнопка прямого эфира: живая проповедь.
    private var broadcastButton: some View {
        let ready = game.broadcastReady
        let remain = game.broadcastCooldownRemaining()
        return Button {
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
                    Text(ready ? "Попыток: \(game.broadcastAttemptsLeft)" : "Через \(Fmt.clock(remain))")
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
        .accessibilityLabel("Знамение дня")
    }

    /// Индикатор активных обрядов и военных бустов под верхней панелью.
    @ViewBuilder
    private var activeEffectsBanner: some View {
        let now = Date()
        let actives = RitualDef.all.filter { (game.ritualEnds[$0.id] ?? .distantPast) > now }
        let warBoost = game.rivalWarBoost
        let omenIncome = game.omenIncomeActive
        let omenTap = game.omenTapActive
        if !actives.isEmpty || warBoost > 1 || omenIncome || omenTap {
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
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
            }
            .background(Color.inkPanelHi.opacity(0.6))
        }
    }

    private var altar: some View {
        ZStack {
            if UIStyle.isModern {
                Circle()
                    .fill(RadialGradient(colors: [Color.inkRed.opacity(breathing ? 0.42 : 0.22), Color.clear],
                                         center: .center,
                                         startRadius: 8,
                                         endRadius: 150))
                    .frame(width: 300, height: 300)
                    .blur(radius: 22)
                    .scaleEffect(breathing ? 1.1 : 0.92)
                    .animation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true), value: breathing)
                    .allowsHitTesting(false)
            }
            AltarArt(theme: game.theme)
            ForEach(floats) { f in
                FloatLabel(text: f.text)
                    .offset(x: f.x, y: -30)
            }
        }
        .scaleEffect(pulsing ? (UIStyle.isModern ? 1.065 : 1.04) : 1)
        .animation(UIStyle.isModern ? .spring(response: 0.28, dampingFraction: 0.55) : .easeOut(duration: 0.07), value: pulsing)
        .contentShape(Rectangle())
        .onTapGesture { preach() }
        .onAppear { breathing = true }
        .accessibilityLabel("Алтарь — проповедь")
    }

    private var tapInfo: some View {
        VStack(spacing: 3) {
            Text("За проповедь: +\(Fmt.rate(game.tapValue)) влияния")
                .font(.pixel(11, weight: .heavy))
                .foregroundColor(.inkAmberHi)
            if game.followersPerTap > 0 {
                Text("+\(Fmt.rate(game.followersPerTap)) учеников за проповедь")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
        }
    }

    private var incomeGrid: some View {
        let sources = game.incomeBreakdown
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 6) {
            if sources.isEmpty {
                Text("Доход появится, когда придут первые ученики.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .gridCellColumns(2)
            } else {
                ForEach(Array(sources.prefix(4).enumerated()), id: \.offset) { _, source in
                    HStack(spacing: 6) {
                        Text(source.label)
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                        Spacer()
                        Text("+\(Fmt.rate(source.value)) /с")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkAmberHi.opacity(0.9))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.inkPanel.opacity(0.85))
                    .cornerRadius(3)
                    .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.inkPurple.opacity(0.45), lineWidth: 1))
                }
            }
        }
    }

    private var preachButton: some View {
        Button {
            preach()
        } label: {
            VStack(spacing: 2) {
                Text("ПРОПОВЕДОВАТЬ")
                    .font(.pixel(17, weight: .heavy))
                Text("+\(Fmt.n(game.tapValue)) влияния")
                    .font(.pixel(11, weight: .heavy))
                    .opacity(0.85)
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(PixelButtonStyle(base: .inkRed))
        .accessibilityLabel("Проповедовать")
    }

    private func preach() {
        game.tap()
        SoundManager.shared.playTap()
        floats.append(
            FloatText(text: "+\(Fmt.n(game.tapValue))",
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
