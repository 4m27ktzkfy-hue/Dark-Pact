import SwiftUI

// MARK: - Пиксельный силуэт святыни

struct ShrineGlyphArt: View {
    let glyph: [String]
    let tint: Color

    var body: some View {
        Canvas { context, size in
            let cols = glyph.first?.count ?? 7
            let rows = max(glyph.count, 1)
            let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
            let ox = (size.width - cell * CGFloat(cols)) / 2
            let oy = (size.height - cell * CGFloat(rows)) / 2
            for (y, row) in glyph.enumerated() {
                for (x, ch) in row.enumerated() where ch == "#" {
                    let rect = CGRect(x: ox + CGFloat(x) * cell,
                                      y: oy + CGFloat(y) * cell,
                                      width: cell,
                                      height: cell)
                    context.fill(Path(rect), with: .color(tint))
                }
            }
        }
    }
}

extension ShrineBonusKind {
    var tint: Color {
        switch self {
        case .income: return .inkAmberHi
        case .raidPower: return .inkRedBright
        case .inquisition: return .inkAmber
        case .eventReward: return .inkGlow
        }
    }
}

// MARK: - Экран «Реликварий»

struct ReliquaryView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "РЕЛИКВАРИЙ",
                                  subtitle: "Двенадцать святынь выпадают из дел инквизиции, знамений, чёрного рынка и наград. Вставь святыню в слот ради постоянного бонуса, а лишние копии разбери в влияние.")
                    headerPanel
                    slotsSection
                    collectionSection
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

    // MARK: Шапка

    private var headerPanel: some View {
        VStack(spacing: 9) {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "shippingbox.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Святынь найдено: \(game.shrineFoundCount) из \(ShrineDef.all.count)")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Двенадцать святынь: дела инквизиции, знамения, чёрный рынок и награды.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            StatRow(label: "Влияние в казне", value: Fmt.n(game.influence), valueColor: .inkAmber)
            StatRow(label: "Слотов занято", value: "\(game.reliquaryInsertedCount) из \(ReliquaryRule.slotCount)")
            Divider().background(Color.inkPurple.opacity(0.5))
            bonusSummary
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    @ViewBuilder
    private var bonusSummary: some View {
        if game.reliquaryInsertedCount == 0 {
            Text("Вставь святыню в слот, чтобы получить постоянный бонус.")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            ForEach(ShrineBonusKind.allCases, id: \.rawValue) { kind in
                let value = game.reliquaryBonus(kind)
                if value > 0 {
                    HStack(spacing: 6) {
                        Text(kind.title)
                            .font(.pixel(10))
                            .foregroundColor(.inkDim)
                        Spacer()
                        Text("+\(Fmt.rate(value * 100))%")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(kind.tint)
                    }
                }
            }
        }
    }

    // MARK: Слоты

    private var slotsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("СЛОТЫ РЕЛИКВАРИЯ")
                .font(.pixel(10, weight: .heavy))
                .tracking(2)
                .foregroundColor(.inkDim)
            Text("Нажми на занятый слот, чтобы вынуть святыню.")
                .font(.pixel(9))
                .foregroundColor(.inkDim.opacity(0.85))
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(Array(game.reliquarySlots.enumerated()), id: \.offset) { index, shrine in
                    if let shrine, let def = ShrineDef.def(shrine) {
                        Button {
                            game.removeShrine(fromSlot: index)
                        } label: {
                            occupiedSlot(def: def)
                        }
                        .buttonStyle(PixelPressStyle())
                        .accessibilityLabel("Слот реликвария: \(def.name). Нажми, чтобы вынуть святыню.")
                    } else {
                        emptySlot
                    }
                }
            }
        }
    }

    private func occupiedSlot(def: ShrineDef) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkPanel)
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkAmber, lineWidth: 2)
            VStack(spacing: 4) {
                ShrineGlyphArt(glyph: def.glyph, tint: def.bonusKind.tint)
                    .frame(width: 54, height: 54)
                Text(def.name.uppercased())
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
                Text(def.bonusText(atLevel: game.shrineLevel(def.id)))
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
                Text("УБРАТЬ")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkDim)
            }
            .padding(8)
        }
        .aspectRatio(1, contentMode: .fit)
        .contentShape(Rectangle())
    }

    private var emptySlot: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkPanel.opacity(0.45))
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkPurple.opacity(0.8), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            VStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.pixel(16))
                    .foregroundColor(.inkDim)
                Text("ПУСТО")
                    .font(.pixel(9, weight: .heavy))
                    .tracking(1)
                    .foregroundColor(.inkDim)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    // MARK: Коллекция

    private var collectionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("СВЯТЫНИ")
                .font(.pixel(10, weight: .heavy))
                .tracking(2)
                .foregroundColor(.inkDim)
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8),
            ], spacing: 8) {
                ForEach(ShrineDef.all) { def in
                    ShrineCard(def: def)
                }
            }
        }
    }
}

// MARK: - Карточка святыни

struct ShrineCard: View {
    @EnvironmentObject private var game: GameState
    let def: ShrineDef

    @State private var flash = false

    private var copies: Int { game.shrineCopies(def.id) }
    private var owned: Bool { copies > 0 }
    private var inserted: Bool { game.shrineIsInserted(def.id) }
    private var canInsert: Bool { game.canInsertShrine(def.id) }
    private var canDismantle: Bool { game.canDismantleShrine(def.id) }
    private var level: Int { game.shrineLevel(def.id) }
    private var upgradeCost: Int? { game.shrineUpgradeCost(def.id) }
    private var canUpgrade: Bool { game.canUpgradeShrine(def.id) }

    private var borderColor: Color {
        if inserted { return .inkAmber.opacity(0.9) }
        if owned { return .inkPurple.opacity(0.75) }
        return .inkPurple.opacity(0.3)
    }

    var body: some View {
        VStack(spacing: 4) {
            ShrineGlyphArt(glyph: def.glyph, tint: owned ? def.bonusKind.tint : .inkDim.opacity(0.45))
                .frame(width: 40, height: 40)
            Text(def.name.uppercased())
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(owned ? .inkBone : .inkDim)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .frame(minHeight: 22, alignment: .top)
            Text(def.bonusText(atLevel: level))
                .font(.pixel(7, weight: .heavy))
                .foregroundColor(owned ? .inkAmberHi.opacity(0.9) : .inkDim.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .frame(minHeight: 18, alignment: .top)
            if owned {
                Text("Ур. \(level) из \(ShrineDef.maxUpgradeLevel)")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(level > 0 ? .inkAmberHi : .inkDim)
            }
            Text("Копий: \(copies)")
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(owned ? .inkBone : .inkDim)
            if inserted {
                Text("В СЛОТЕ")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(Color.inkAmber.opacity(0.18))
                    .cornerRadius(2)
            }
            if canInsert {
                Button {
                    if game.insertShrine(def.id) { pulseFlash() }
                } label: {
                    Text("ВСТАВИТЬ")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(Color.inkRed)
                        .cornerRadius(2)
                        .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.black.opacity(0.45), lineWidth: 1))
                }
                .buttonStyle(PixelPressStyle())
                .accessibilityLabel("Вставить святыню \(def.name)")
            }
            if canDismantle {
                Button {
                    if game.dismantleShrine(def.id) { pulseFlash() }
                } label: {
                    VStack(spacing: 1) {
                        Text("РАЗОБРАТЬ")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Text("+\(Fmt.n(Double(def.dismantleInfluence))) влияния")
                            .font(.pixel(6, weight: .heavy))
                            .foregroundColor(.inkDim)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .background(Color.inkPanelHi)
                    .cornerRadius(2)
                    .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.inkAmber.opacity(0.6), lineWidth: 1))
                }
                .buttonStyle(PixelPressStyle())
                .accessibilityLabel("Разобрать святыню \(def.name)")
            }
            if owned, let cost = upgradeCost {
                Button {
                    if game.upgradeShrine(def.id) { pulseFlash() }
                } label: {
                    VStack(spacing: 1) {
                        Text("УСИЛИТЬ")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(canUpgrade ? .inkBone : .inkDim)
                        Text("\(Fmt.n(Double(cost))) влияния")
                            .font(.pixel(6, weight: .heavy))
                            .foregroundColor(canUpgrade ? .inkAmberHi : .inkDim)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .background(canUpgrade ? Color.inkRed : Color.inkPanelHi)
                    .cornerRadius(2)
                    .overlay(RoundedRectangle(cornerRadius: 2)
                        .stroke(canUpgrade ? Color.inkAmber.opacity(0.7) : Color.inkPurple.opacity(0.45), lineWidth: 1))
                }
                .buttonStyle(PixelPressStyle())
                .disabled(!canUpgrade)
                .accessibilityLabel("Усилить святыню \(def.name) за \(cost) влияния")
            } else if owned {
                Text("МАКС. УРОВЕНЬ")
                    .font(.pixel(6, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.85))
            }
            if !owned {
                Text("НЕ НАЙДЕНА")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(.inkDim.opacity(0.8))
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(borderColor, lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.22 : 0))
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
