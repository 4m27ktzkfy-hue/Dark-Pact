import SwiftUI

// MARK: - Экран «Миссии»

struct MissionsView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    private var activeMissions: [MissionProgress] {
        game.missions.sorted { $0.endsAt < $1.endsAt }
    }

    private var targets: [CountryDef] {
        CountryDef.all.filter { game.missionTargetAvailable($0) }
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "МИССИИ",
                                  subtitle: "Отправляй миссионеров в ещё не обращённые страны. Успех даёт скидку 15% на обращение и по сегменту в двух сферах, провал сжигает влияние.")
                    headerPanel
                    if !activeMissions.isEmpty {
                        activeSection
                    }
                    targetsSection
                    if targets.isEmpty {
                        emptyTargetsPanel
                    }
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
        .onAppear { game.acknowledgeCompletedMissions() }
        .preferredColorScheme(.dark)
    }

    // MARK: Сводка

    private var headerPanel: some View {
        VStack(spacing: 9) {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "paperplane.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Миссионеры в пути: \(game.missions.count) из \(MissionRule.maxActive)")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Одновременно можно вести до трёх миссий. Прогресс сохраняется между сессиями.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            StatRow(label: "Влияние", value: Fmt.n(game.influence), valueColor: .inkAmberHi)
            StatRow(label: "Скидок получено", value: "\(game.missionCompletedCountries.count) из \(CountryDef.all.count)")
            StatRow(label: "Целей доступно", value: "\(targets.count)")
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    // MARK: Идущие миссии

    private var activeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("В ПУТИ")
                .font(.pixel(10, weight: .heavy))
                .tracking(2)
                .foregroundColor(.inkDim)
            ForEach(activeMissions) { mission in
                ActiveMissionCard(mission: mission)
            }
        }
    }

    // MARK: Доступные цели

    private var targetsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ДОСТУПНЫЕ ЦЕЛИ")
                .font(.pixel(10, weight: .heavy))
                .tracking(2)
                .foregroundColor(.inkDim)
            if !game.canStartAnyMission && !targets.isEmpty {
                Text("Все миссионеры в пути — дождись возвращения, чтобы отправить новых.")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmber)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(targets) { def in
                MissionTargetCard(def: def)
            }
        }
    }

    private var emptyTargetsPanel: some View {
        VStack(spacing: 6) {
            Image(systemName: "checkmark.seal.fill")
                .font(.pixel(22))
                .foregroundColor(.inkAmberHi)
            Text("Новых целей для миссий нет")
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(.inkBone)
            Text("Все страны уже обращены, охвачены миссиями или получить скидку по ним уже нельзя.")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkPurple.opacity(0.55))
    }
}

// MARK: - Карточка идущей миссии

struct ActiveMissionCard: View {
    let mission: MissionProgress

    private var def: CountryDef? {
        CountryDef.def(mission.countryID)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: def?.symbol ?? "paperplane.fill", tint: .inkAmberHi, size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text((def?.name ?? "Неизвестная страна").uppercased())
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text("Шанс успеха: \(Int((mission.chance * 100).rounded()))%")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                }
                Spacer(minLength: 0)
            }

            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let now = timeline.date
                let remain = mission.remaining(now: now)
                let ratio = mission.progress(now: now)
                let minutes = mission.remainingMinutes(now: now)
                VStack(spacing: 6) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.inkPurple.opacity(0.3))
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.inkAmberHi)
                                .frame(width: max(2, geo.size.width * CGFloat(ratio)))
                        }
                    }
                    .frame(height: 10)
                    HStack {
                        Text("Осталось: \(minutes) мин")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Spacer()
                        Text(Fmt.clock(remain))
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkDim)
                    }
                }
            }

            Text("Успех: скидка 15% на обращение и по сегменту в двух сферах · провал: влияние сгорает")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkAmber.opacity(0.85), lineWidth: 2)
        )
    }
}

// MARK: - Карточка доступной цели

struct MissionTargetCard: View {
    @EnvironmentObject private var game: GameState
    let def: CountryDef

    @State private var flash = false

    private var cost: Double { game.missionCost(def) }
    private var chance: Double { game.missionSuccessChance(def) }
    private var canSend: Bool { game.canStartMission(def) }
    private var affordable: Bool { game.influence >= cost }

    private var chanceColor: Color {
        if chance >= 0.65 { return .inkAmberHi }
        if chance >= 0.5 { return .inkAmber }
        return .inkRedBright
    }

    private var difficultyText: String {
        MissionRule.difficultyText(for: def)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: def.symbol, tint: .inkAmberHi, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(def.name.uppercased())
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    Text("Сложность \(difficultyText)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                }
                Spacer(minLength: 0)
                Text("\(Int((chance * 100).rounded()))%")
                    .font(.pixel(13, weight: .heavy))
                    .foregroundColor(chanceColor)
            }

            VStack(spacing: 4) {
                HStack {
                    Text("Шанс успеха")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text("\(Int((chance * 100).rounded()))%")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(chanceColor)
                }
                HStack {
                    Text("Время в пути")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text(Fmt.duration(game.missionDuration(def)))
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkBone)
                }
                HStack {
                    Text("Награда")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text("скидка 15% · +1 сегмент в 2 сферах")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }

            Text("Цена: \(Fmt.n(cost)) влияния")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(affordable ? .inkAmberHi : .inkRedBright)

            Button {
                if game.startMission(def) { pulseFlash() }
            } label: {
                VStack(spacing: 2) {
                    Text("ОТПРАВИТЬ МИССИЮ")
                        .font(.pixel(15, weight: .heavy))
                    Text("\(Fmt.n(cost)) влияния")
                        .font(.pixel(10, weight: .heavy))
                        .opacity(0.9)
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(PixelButtonStyle(base: canSend ? .inkRed : .inkPanelHi,
                                          text: canSend ? .inkBone : .inkDim))
            .disabled(!canSend)

            if !game.canStartAnyMission {
                Text("Все три миссионера уже в пути")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmber)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(canSend ? Color.inkRed.opacity(0.85) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.26 : 0))
                .allowsHitTesting(false)
        )
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}
