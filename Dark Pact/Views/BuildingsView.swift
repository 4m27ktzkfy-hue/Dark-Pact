import SwiftUI

// MARK: - Пиксельный силуэт строения

struct BuildingArt: View {
    let silhouette: BuildingSilhouette
    let progress: Double
    let tint: Color

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            let clamped = max(0, min(1, progress))
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [tint.opacity(0.38), tint.opacity(0.03)],
                                         center: .center,
                                         startRadius: 2,
                                         endRadius: 44))
                Circle()
                    .stroke(Color.inkPurple.opacity(0.4), lineWidth: 2)
                    .padding(4)
                Circle()
                    .trim(from: 0, to: max(0.03, CGFloat(clamped)))
                    .stroke(tint, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(4)
                Image(systemName: silhouette.systemSymbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(tint.opacity(clamped > 0 ? 1 : 0.55))
                    .shadow(color: tint.opacity(0.55), radius: 7)
            }
        } else {
            Canvas { context, size in
                let rows = silhouette.glyph.count
                let cols = silhouette.glyph.map(\.count).max() ?? 11
                let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
                let ox = (size.width - cell * CGFloat(cols)) / 2
                let oy = (size.height - cell * CGFloat(rows)) / 2
                let clamped = max(0, min(1, progress))
                var filledCells = 0
                var totalCells = 0
                for row in silhouette.glyph {
                    for ch in row where ch == "#" { totalCells += 1 }
                }
                filledCells = Int((clamped * Double(totalCells)).rounded())
                var drawn = 0
                for (y, row) in silhouette.glyph.enumerated() {
                    for (x, ch) in row.enumerated() where ch == "#" {
                        let filled = drawn < filledCells
                        let color = filled ? tint : Color.inkDim.opacity(0.35)
                        context.fill(
                            Path(CGRect(x: ox + CGFloat(x) * cell,
                                        y: oy + CGFloat(y) * cell,
                                        width: cell,
                                        height: cell)),
                            with: .color(color)
                        )
                        drawn += 1
                    }
                }
            }
        }
    }
}

// MARK: - Экран «Строения»

struct BuildingsView: View {
    @EnvironmentObject private var game: GameState

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "СТРОЕНИЯ",
                                  subtitle: "Долгие стройки секты. Фазы сменяются сами, даже пока приложение закрыто, а построенное даёт постоянный бонус.")
                    summaryPanel
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(BuildingDef.all) { def in
                            BuildingCard(def: def)
                        }
                    }
                }
                .padding(14)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var summaryPanel: some View {
        let built = game.completedBuildings.count
        let active = game.buildingStartDates.count
        return VStack(spacing: 6) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: "hammer.fill", tint: .inkAmberHi, size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Построено: \(built) из \(BuildingDef.all.count)")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text(active > 0 ? "Идёт строек: \(active)" : "Сейчас ничего не строится")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                }
                Spacer(minLength: 0)
            }
            Divider().background(Color.inkPurple.opacity(0.5))
            StatRow(label: "Предел секты", value: "\(game.sectPeopleLimit) людей", valueColor: .inkAmberHi)
            if let next = game.nextBuildingDef {
                Text(nextBuildingSummary(next))
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmber)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("Все сооружения возведены — секта вмещает \(game.sectPeopleLimit) людей.")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmber)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkAmber.opacity(0.7))
    }

    private func nextBuildingSummary(_ next: BuildingDef) -> String {
        let gain = max(0, next.peopleLimitAfter - game.sectPeopleLimit)
        if gain > 0 {
            return "Следующее сооружение «\(next.name)» поднимет предел до \(next.peopleLimitAfter) (+\(gain) мест)."
        }
        return "Следующее сооружение «\(next.name)»: лимит до \(next.peopleLimitAfter) людей."
    }
}

// MARK: - Карточка строения

struct BuildingCard: View {
    @EnvironmentObject private var game: GameState
    let def: BuildingDef

    @State private var flash = false

    private var built: Bool { game.isBuildingBuilt(def.id) }
    private var startedAt: Date? { game.buildingStartDates[def.id] }
    private var unlocked: Bool { game.isBuildingUnlocked(def) }
    private var affordable: Bool { game.canStartBuilding(def) }

    var body: some View {
        let now = Date()
        let state = startedAt.map { def.progressState(startedAt: $0, now: now) }
        let artProgress = built ? 1 : (state?.totalFraction ?? 0)
        let tint = built ? Color.inkAmberHi : (unlocked ? def.accent : Color.inkDim)

        return VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.black.opacity(0.35))
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(built ? Color.inkAmber.opacity(0.9) : Color.inkPurple.opacity(0.5), lineWidth: 2)
                BuildingArt(silhouette: def.silhouette, progress: artProgress, tint: tint)
                    .padding(8)
            }
            .frame(height: 72)
            .frame(maxWidth: .infinity)

            HStack(spacing: 4) {
                Text(def.name.uppercased())
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                if built {
                    PixelBadge(text: "ГОТОВО", color: .inkAmberHi)
                }
                Spacer(minLength: 0)
            }

            Text(def.flavor)
                .font(.pixel(8))
                .foregroundColor(.inkDim)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            Text("Эффект: \(def.effectText())")
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkAmberHi.opacity(built ? 1 : 0.85))
                .lineLimit(2)
                .minimumScaleFactor(0.75)

            Text("Лимит людей: до \(def.peopleLimitAfter) (+\(def.peopleCapGain))")
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkAmberHi.opacity(unlocked ? 0.9 : 0.55))
                .lineLimit(2)
                .minimumScaleFactor(0.7)

            Spacer(minLength: 0)

            if built {
                VStack(spacing: 3) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.pixel(14))
                        .foregroundColor(.inkAmberHi)
                    Text("ПОСТРОЕНО")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Бонус действует")
                        .font(.pixel(8))
                        .foregroundColor(.inkDim)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            } else if let startedAt, let state {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Фаза \(min(def.phases, state.completedPhases + 1)) из \(def.phases)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3).fill(Color.inkPurple.opacity(0.35))
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.inkAmberHi)
                                .frame(width: max(2, geo.size.width * CGFloat(state.phaseFraction)))
                        }
                    }
                    .frame(height: 7)
                    SegmentBar(total: def.phases, filled: state.completedPhases,
                               color: .inkAmberHi, height: 5)
                    Text("До конца фазы: \(Fmt.duration(state.phaseRemaining))")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            } else if !unlocked {
                VStack(spacing: 3) {
                    Image(systemName: "lock.fill")
                        .font(.pixel(12))
                        .foregroundColor(.inkDim)
                    Text("Сначала постройте «\(def.previousDef?.name ?? "предыдущее сооружение")»")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.75)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
            } else {
                VStack(spacing: 4) {
                    Text("Цена: \(Fmt.n(def.cost)) влияния")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(affordable ? .inkAmberHi : .inkRedBright)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Button {
                        if game.startBuilding(def.id) { pulseFlash() }
                    } label: {
                        Text("НАЧАТЬ СТРОЙКУ")
                            .font(.pixel(9, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                                  text: affordable ? .inkBone : .inkDim))
                    .disabled(!affordable)
                    Text("\(def.phases) фаз · \(Fmt.duration(def.totalDuration))")
                        .font(.pixel(7))
                        .foregroundColor(.inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(built ? 0.06 : 0))
                .allowsHitTesting(false)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(built ? Color.inkAmber.opacity(0.95)
                        : startedAt != nil ? Color.inkAmber.opacity(0.65)
                        : affordable ? Color.inkRed.opacity(0.9)
                        : unlocked ? Color.inkPurple.opacity(0.5)
                        : Color.inkPurple.opacity(0.28), lineWidth: 2)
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
