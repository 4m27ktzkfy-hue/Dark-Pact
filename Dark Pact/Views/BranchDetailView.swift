import SwiftUI

// MARK: - Пиксельный вид филиала, меняющийся по мере роста

struct BranchArt: View {
    let stage: Int
    let tint: Color

    private static let glyphs: [[String]] = [
        [
            "...........",
            "...........",
            "...........",
            "...........",
            ".....#.....",
            "....###....",
            "...#####...",
            "..#######..",
            "###########",
            "###.#.#.###",
            "###########",
        ],
        [
            "...........",
            "...........",
            ".....#.....",
            "....###....",
            "...#####...",
            "..#######..",
            ".#########.",
            "##.#.#.#.##",
            "###########",
            "###.#.#.###",
            "###########",
        ],
        [
            ".....#.....",
            "....###....",
            ".....#.....",
            "...#####...",
            "..#######..",
            ".#########.",
            "##.#.#.#.##",
            "###########",
            "##.#.#.#.##",
            "###.#.#.###",
            "###########",
        ],
        [
            ".....#.....",
            "..#.###.#..",
            ".....#.....",
            "...#####...",
            "..#######..",
            ".#########.",
            "##.#.#.#.##",
            "###########",
            "##.#.#.#.##",
            "###.#.#.###",
            "###########",
        ],
        [
            ".....#.....",
            "....###....",
            "..#..#..#..",
            "...#####...",
            "..#######..",
            ".#########.",
            "##.#.#.#.##",
            "###########",
            "##.#.#.#.##",
            "###.#.#.###",
            "###########",
        ],
    ]

    var body: some View {
        let glyph = Self.glyphs[min(max(0, stage), Self.glyphs.count - 1)]
        Canvas { context, size in
            let rows = glyph.count
            let cols = glyph.map(\.count).max() ?? 11
            let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
            let ox = (size.width - cell * CGFloat(cols)) / 2
            let oy = (size.height - cell * CGFloat(rows)) / 2
            for (y, row) in glyph.enumerated() {
                for (x, ch) in row.enumerated() where ch == "#" {
                    context.fill(
                        Path(CGRect(x: ox + CGFloat(x) * cell,
                                    y: oy + CGFloat(y) * cell,
                                    width: cell,
                                    height: cell)),
                        with: .color(tint)
                    )
                }
            }
        }
    }
}

struct BranchIconArt: View {
    let stage: Int
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.black.opacity(0.35))
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkAmber.opacity(0.75), lineWidth: 2)
            BranchArt(stage: stage, tint: .inkAmberHi)
                .padding(size * 0.14)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Карточка филиала с деревом структур

struct BranchDetailView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    let country: CountryDef
    let cityIndex: Int

    private var city: String { country.cities[cityIndex] }
    private var stage: Int { game.branchGrowthStage(countryID: country.id, cityIndex: cityIndex) }
    private var totalLevels: Int { game.branchTotalStructureLevels(countryID: country.id, cityIndex: cityIndex) }
    private var maxLevels: Int { max(1, game.branchMaxStructureLevels) }

    private func level(_ id: BranchStructureID) -> Int {
        game.branchStructureLevel(countryID: country.id, cityIndex: cityIndex, structureID: id)
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ФИЛИАЛ · \(city.uppercased())",
                                  subtitle: "Филиал развивается по нескольким структурам сразу. Развитие идёт по времени и продолжается, пока приложение закрыто.")
                    growthPanel
                    SectionHeader(title: "ДЕРЕВО ЭТАПОВ",
                                  subtitle: "Каждая структура развивается независимо от остальных: своя цена, время и эффект.")
                    VStack(spacing: 0) {
                        ForEach(Array(BranchStructureDef.all.enumerated()), id: \.element.id) { index, def in
                            BranchStructureBranchRow(country: country,
                                                      cityIndex: cityIndex,
                                                      def: def,
                                                      isLast: index == BranchStructureDef.all.count - 1)
                        }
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
                .padding(16)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var growthPanel: some View {
        let parish = level(.parish)
        let printing = level(.printing)
        let radio = level(.radio)
        let school = level(.school)
        let shelter = level(.shelter)
        return VStack(spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.black.opacity(0.35))
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(Color.inkAmber.opacity(0.85), lineWidth: 2)
                    BranchArt(stage: stage, tint: .inkAmberHi)
                        .padding(8)
                }
                .frame(width: 78, height: 78)
                VStack(alignment: .leading, spacing: 3) {
                    Text(city)
                        .font(.pixel(17, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text("Развитие: \(totalLevels) из \(maxLevels) уровней")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Вид филиала: стадия \(stage + 1) из 5")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                }
                Spacer(minLength: 0)
            }
            SegmentBar(total: maxLevels, filled: totalLevels,
                       color: totalLevels >= maxLevels ? .inkAmberHi : .inkRedBright, height: 8)
            VStack(spacing: 5) {
                if parish > 0 {
                    StatRow(label: "Приход",
                            value: "+\(Fmt.rate(Double(parish) * 10))% к доходу страны",
                            valueColor: .inkAmberHi)
                }
                if printing > 0 {
                    StatRow(label: "Типография",
                            value: "+\(Fmt.rate(Double(printing) * 2))% к сфере «СМИ»",
                            valueColor: .inkAmber)
                }
                if radio > 0 {
                    StatRow(label: "Радиостанция",
                            value: "+\(Fmt.rate(Double(radio) * 2))% к сфере «Вера»",
                            valueColor: .inkRedBright)
                }
                if school > 0 {
                    StatRow(label: "Школа",
                            value: "+\(Fmt.rate(Double(school) * 5))% к притоку учеников",
                            valueColor: .inkAmberHi)
                }
                if shelter > 0 {
                    StatRow(label: "Убежище",
                            value: "−\(Fmt.rate(min(75, Double(shelter) * 8)))% к скорости соперника",
                            valueColor: .inkRedBright)
                }
                if parish + printing + radio + school + shelter == 0 {
                    Text("Структуры пока не развиты — начни улучшение любой из них. Сам филиал уже даёт +\(Fmt.rate(GameState.branchIncomeBonus * 100))% к доходу страны.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.65))
    }
}

// MARK: - Узел дерева структур

struct BranchStructureBranchRow: View {
    @EnvironmentObject private var game: GameState
    let country: CountryDef
    let cityIndex: Int
    let def: BranchStructureDef
    let isLast: Bool

    @State private var flash = false

    private var level: Int {
        game.branchStructureLevel(countryID: country.id, cityIndex: cityIndex, structureID: def.id)
    }
    private var endsAt: Date? {
        game.branchStructureEndsAt(countryID: country.id, cityIndex: cityIndex, structureID: def.id)
    }
    private var maxed: Bool { level >= def.maxLevel }
    private var cost: Double {
        game.branchStructureCost(countryID: country.id, cityIndex: cityIndex,
                                 structureID: def.id, currentLevel: level)
    }
    private var affordable: Bool {
        game.canUpgradeBranchStructure(countryID: country.id, cityIndex: cityIndex, structureID: def.id)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(maxed ? Color.inkAmberHi : (endsAt != nil ? Color.inkAmber : Color.inkPurple.opacity(0.65)))
                        .frame(width: 14, height: 14)
                    Circle()
                        .fill(Color.inkBackground)
                        .frame(width: 6, height: 6)
                }
                if !isLast {
                    Rectangle()
                        .fill(Color.inkPurple.opacity(0.55))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 16)

            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top, spacing: 8) {
                    PixelIconBox(symbol: def.symbol,
                                 tint: maxed ? .inkAmberHi : def.accent,
                                 size: 36)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 5) {
                            Text(def.name)
                                .font(.pixel(12, weight: .heavy))
                                .foregroundColor(.inkBone)
                            Text("Ур. \(level) из \(def.maxLevel)")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(maxed ? .inkAmberHi : .inkDim)
                        }
                        Text(def.flavor)
                            .font(.pixel(8))
                            .foregroundColor(.inkDim)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }

                SegmentBar(total: def.maxLevel, filled: level,
                           color: maxed ? .inkAmberHi : def.accent, height: 7)

                Text("\(def.effect.perLevelText()) · сейчас: \(currentEffectLine)")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)

                if let endsAt {
                    let remaining = max(0, endsAt.timeIntervalSince(Date()))
                    let duration = max(1, def.duration(fromLevel: level))
                    let fraction = max(0, min(1, 1 - remaining / duration))
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text("Развитие до ур. \(level + 1)")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                            Spacer(minLength: 2)
                            Text("Осталось: \(Fmt.duration(remaining))")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3).fill(Color.inkPurple.opacity(0.35))
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.inkAmberHi)
                                    .frame(width: max(2, geo.size.width * CGFloat(fraction)))
                            }
                        }
                        .frame(height: 7)
                    }
                } else if maxed {
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.pixel(10))
                            .foregroundColor(.inkAmberHi)
                        Text("МАКСИМАЛЬНЫЙ УРОВЕНЬ")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                    }
                } else {
                    HStack(spacing: 8) {
                        Text("Время: \(Fmt.duration(def.duration(fromLevel: level)))")
                            .font(.pixel(8))
                            .foregroundColor(.inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Spacer(minLength: 2)
                        PixelBuyButton(title: "УЛУЧШИТЬ",
                                       caption: "\(Fmt.n(cost)) влияния",
                                       affordable: affordable) {
                            if game.upgradeBranchStructure(countryID: country.id,
                                                           cityIndex: cityIndex,
                                                           structureID: def.id) {
                                pulseFlash()
                            }
                        }
                    }
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(maxed ? Color.inkAmber.opacity(0.9)
                            : endsAt != nil ? Color.inkAmber.opacity(0.65)
                            : affordable ? Color.inkRed.opacity(0.85)
                            : Color.inkPurple.opacity(0.45), lineWidth: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .fill(Color.inkRedBright.opacity(flash ? 0.25 : 0))
                    .allowsHitTesting(false)
            )
            .animation(.easeInOut(duration: 0.25), value: flash)
        }
        .padding(.bottom, isLast ? 0 : 10)
    }

    private var currentEffectLine: String {
        switch def.effect {
        case .branchIncome(let value):
            return "+\(Fmt.rate(value * Double(level) * 100))% к доходу страны"
        case .sphere(_, let value):
            return "+\(Fmt.rate(value * Double(level) * 100))% к бонусу сферы"
        case .followers(let value):
            return "+\(Fmt.rate(value * Double(level) * 100))% к притоку учеников"
        case .rivalDefense(let value):
            return "−\(Fmt.rate(value * Double(level) * 100))% к скорости соперника"
        }
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}
