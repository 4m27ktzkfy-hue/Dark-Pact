import SwiftUI

// MARK: - Пиксельная свеча для активного дня

struct CandleArt: View {
    @State private var flicker = false

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color.inkAmberHi.opacity(0.45), .clear],
                                         center: .center,
                                         startRadius: 1,
                                         endRadius: 22))
                    .frame(width: 40, height: 40)
                Image(systemName: "flame.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.inkAmberHi)
                    .shadow(color: Color.inkAmber.opacity(0.8), radius: 8)
                    .scaleEffect(flicker ? 1.12 : 0.93)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: flicker)
            }
            .onAppear { flicker = true }
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                Canvas(rendersAsynchronously: true) { context, size in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let flick = sin(t * 9) * 0.5 + sin(t * 17) * 0.5
                    let cols: CGFloat = 7
                    let rows: CGFloat = 12
                    let cell = min(size.width / cols, size.height / rows)
                    let ox = (size.width - cell * cols) / 2
                    let oy = (size.height - cell * rows) / 2

                    func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
                        context.fill(
                            Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                            with: .color(color)
                        )
                    }

                    // Воск
                    px(2, 5, 3, 6, Color.inkBone.opacity(0.9))
                    px(2, 5, 3, 1, Color.inkAmber)
                    px(2, 6, 1, 4, Color.inkBone.opacity(0.7))
                    // Фитиль
                    px(3, 4, 1, 1, Color.inkBone.opacity(0.65))
                    // Пламя с мерцанием
                    let h = max(1, Int((2.2 + flick * 0.6).rounded()))
                    for i in 0..<h {
                        let w = max(1.0, 2.0 - CGFloat(i) * 0.7)
                        px(3.5 - w / 2, 3 - CGFloat(i), w, 1, i == 0 ? Color.inkAmber : Color.inkAmberHi)
                    }
                    px(3, 1, 1, 1, Color.inkAmberHi)
                    // Подставка
                    px(1, 11, 5, 1, Color.inkPanelHi)
                }
            }
        }
    }
}

// MARK: - Экран «Календарь»

struct CalendarView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var flash = false
    @State private var rewardText: String?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "КАЛЕНДАРЬ",
                                  subtitle: "Недельный круг праздников и постов. День недели считается от даты основания секты.")
                    weekGrid
                    festivalPanel
                    celebrateSection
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
        .overlay(
            Color.inkAmberHi
                .opacity(flash ? 0.22 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.3), value: flash)
        )
        .preferredColorScheme(.dark)
    }

    // MARK: Сетка семи дней

    private var weekGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(FestivalDef.all) { festival in
                let active = festival.id == game.festivalWeekday
                VStack(spacing: 4) {
                    Text(festival.shortDay)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(active ? .inkAmberHi : .inkDim)
                    if active {
                        CandleArt()
                            .frame(width: 26, height: 40)
                    } else {
                        Image(systemName: festival.symbol)
                            .font(.pixel(16))
                            .foregroundColor(.inkDim)
                            .frame(width: 26, height: 40)
                    }
                    Text(festival.name)
                        .font(.pixel(7, weight: .heavy))
                        .foregroundColor(active ? .inkBone : .inkDim)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .frame(height: 18, alignment: .top)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, minHeight: 104)
                .background(active ? Color.inkPurple.opacity(0.5) : Color.inkPanel)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(active ? Color.inkAmber.opacity(0.95) : Color.inkPurple.opacity(0.45),
                                lineWidth: active ? 3 : 2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .fill(Color.inkAmber.opacity(active ? 0.08 : 0))
                        .allowsHitTesting(false)
                )
            }
        }
    }

    // MARK: Описание активного праздника

    private var festivalPanel: some View {
        let festival = game.currentFestival
        return VStack(spacing: 8) {
            HStack(spacing: 6) {
                PixelBadge(text: festival.isFeast ? "ПРАЗДНИК" : "ПОСТ",
                           color: festival.isFeast ? .inkAmberHi : .inkDim)
                PixelBadge(text: festival.dayName.uppercased(), color: .inkDim)
            }
            Text(festival.name)
                .font(.pixel(19, weight: .heavy))
                .foregroundColor(.inkAmberHi)
                .multilineTextAlignment(.center)
            Text(festival.bonusText)
                .font(.pixel(13, weight: .heavy))
                .foregroundColor(.inkBone)
                .multilineTextAlignment(.center)
            Text(festival.flavor)
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let remain = FestivalCalendar.secondsUntilNextDay(now: timeline.date)
                HStack(spacing: 6) {
                    Image(systemName: "clock.fill")
                        .font(.pixel(10))
                        .foregroundColor(.inkAmber)
                    Text("До смены дня: \(Fmt.hms(remain))")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                }
            }
            .padding(.top, 2)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkAmber.opacity(0.65))
    }

    // MARK: Отметить праздник

    private var celebrateSection: some View {
        let cost = game.festivalCelebrationCost()
        let preview = game.festivalRewardPreview()
        let celebrated = game.festivalCelebratedToday
        let affordable = game.influence >= cost
        return VStack(spacing: 8) {
            if celebrated {
                VStack(spacing: 5) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.pixel(20))
                        .foregroundColor(.inkAmberHi)
                    Text("ПРАЗДНИК ОТМЕЧЕН")
                        .font(.pixel(14, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Возвращайся после смены дня — следующий праздник уже ждёт.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            } else {
                VStack(spacing: 4) {
                    Text("Награда: \(preview.influence > 0 ? "+\(Fmt.n(preview.influence)) влияния" : "+\(Fmt.n(preview.followers, decimals: 1)) учеников")")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Цена обряда: \(Fmt.n(cost)) влияния")
                        .font(.pixel(10))
                        .foregroundColor(affordable ? .inkDim : .inkRedBright)
                }
                Button {
                    if let reward = game.celebrateFestival() {
                        rewardText = reward.influence > 0
                            ? "+\(Fmt.n(reward.influence)) влияния"
                            : "+\(Fmt.n(reward.followers, decimals: 1)) учеников"
                        pulseFlash()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            rewardText = nil
                        }
                    }
                } label: {
                    Text("ОТМЕТИТЬ ПРАЗДНИК")
                        .font(.pixel(17, weight: .heavy))
                        .padding(.vertical, 4)
                }
                .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                              text: affordable ? .inkBone : .inkDim))
                .disabled(!affordable)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .pixelPanel()
        .overlay(alignment: .top) {
            if let rewardText {
                FloatLabel(text: rewardText)
                    .offset(y: 6)
            }
        }
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}
