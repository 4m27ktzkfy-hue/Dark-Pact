import SwiftUI

// MARK: - Пиксельный силуэт собора

struct CathedralArt: View {
    let progress: Double
    let tint: Color

    private static let glyph: [String] = [
        ".....#.....",
        "....###....",
        ".....#.....",
        "....###....",
        "...#####...",
        "..#######..",
        ".#########.",
        "###########",
        "##.#.#.#.##",
        "###########",
        "###########",
    ]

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
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(tint.opacity(clamped > 0 ? 1 : 0.55))
                    .shadow(color: tint.opacity(0.55), radius: 7)
            }
        } else {
            Canvas { context, size in
                let rows = Self.glyph.count
                let cols = 11
                let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
                let ox = (size.width - cell * CGFloat(cols)) / 2
                let oy = (size.height - cell * CGFloat(rows)) / 2
                let clamped = max(0, min(1, progress))
                let filledRows = Int((clamped * Double(rows)).rounded())
                let cutoff = rows - filledRows
                for (y, row) in Self.glyph.enumerated() {
                    for (x, ch) in row.enumerated() where ch == "#" {
                        let color = y >= cutoff ? tint : Color.inkDim.opacity(0.35)
                        context.fill(
                            Path(CGRect(x: ox + CGFloat(x) * cell, y: oy + CGFloat(y) * cell, width: cell, height: cell)),
                            with: .color(color)
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Экран «Соборы»

struct CathedralsView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "СОБОРЫ",
                                  subtitle: "Великие стройки в полностью обращённых странах. Каждая стадия даёт постоянный глобальный множитель.")
                    summaryPanel
                    ForEach(CathedralDef.all) { def in
                        CathedralCard(def: def)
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
        .preferredColorScheme(.dark)
    }

    private var summaryPanel: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "building.columns.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Возведено соборов: \(game.cathedralBuiltCount) из \(CathedralDef.all.count)")
                        .font(.pixel(14, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Text("Соборы открываются после полного обращения страны во всех сферах.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                }
                Spacer(minLength: 0)
            }
            Divider().background(Color.inkPurple.opacity(0.5))
            StatRow(label: "Бонус к доходу",
                    value: "+\(Fmt.rate((game.cathedralIncomeMultiplier - 1) * 100))%")
            StatRow(label: "Бонус к силе проповеди",
                    value: "+\(Fmt.rate((game.cathedralRaidMultiplier - 1) * 100))%")
            StatRow(label: "Бонус к эффективности сфер",
                    value: "+\(Fmt.rate(game.cathedralSphereEfficiencyAdd * 100))%")
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.7))
    }
}

// MARK: - Карточка собора

struct CathedralCard: View {
    @EnvironmentObject private var game: GameState
    let def: CathedralDef

    @State private var flash = false

    private var country: CountryDef? { CountryDef.def(def.countryID) }
    private var stage: Int { game.cathedralStage(def.countryID) }
    private var built: Bool { game.isCathedralBuilt(def.countryID) }
    private var unlocked: Bool { game.cathedralUnlocked(def.countryID) }
    private var cost: Double { game.cathedralCost(def) }
    private var affordable: Bool { game.canBuildCathedral(def) }

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.black.opacity(0.35))
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.55), lineWidth: 2)
                    CathedralArt(progress: Double(stage) / Double(def.stages),
                                 tint: built ? .inkAmberHi : def.accent)
                        .padding(8)
                }
                .frame(width: 68, height: 68)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        Text(def.name)
                            .font(.pixel(14, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        if built {
                            PixelBadge(text: "ВОЗВЕДЁН", color: .inkAmberHi)
                        }
                    }
                    if let country {
                        Text("\(country.name) · стадия \(stage)/\(def.stages)")
                            .font(.pixel(10))
                            .foregroundColor(.inkDim)
                    }
                    Text(def.effectText())
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi.opacity(0.85))
                    Text("Сейчас: \(def.effectLine(stage))")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(stage > 0 ? .inkAmberHi : .inkDim)
                }
                Spacer(minLength: 0)
            }

            SegmentBar(total: def.stages, filled: stage,
                       color: built ? .inkAmberHi : def.accent, height: 10)

            if !unlocked {
                HStack(spacing: 6) {
                    Image(systemName: "lock.fill")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Text("Откроется после полного обращения страны \(country?.name ?? "")")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color.inkPanelHi.opacity(0.6))
                .cornerRadius(3)
            } else if built {
                VStack(spacing: 4) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.pixel(18))
                        .foregroundColor(.inkAmberHi)
                    Text("СОБОР ВОЗВЕДЁН")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Постоянный бонус: \(def.effectLine(def.stages))")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            } else {
                Text("Цена стадии: \(Fmt.n(cost)) влияния")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(affordable ? .inkAmberHi : .inkRedBright)
                    .multilineTextAlignment(.center)
                Button {
                    if game.buildCathedral(def.countryID) { pulseFlash() }
                } label: {
                    Text("ВОЗВЕСТИ")
                        .font(.pixel(16, weight: .heavy))
                        .padding(.vertical, 4)
                }
                .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                              text: affordable ? .inkBone : .inkDim))
                .disabled(!affordable)
            }
        }
        .padding(12)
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
