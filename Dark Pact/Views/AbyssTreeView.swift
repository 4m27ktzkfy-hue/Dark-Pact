import SwiftUI

// MARK: - Пиксельные иконки узлов древа

struct AbyssNodeArt: View {
    let blessing: AbyssBlessingDef
    let tint: Color

    private static let glyphs: [String: [String]] = [
        "rage1": [
            ".........",
            ".##...##.",
            ".##...##.",
            ".##...##.",
            ".##...##.",
            ".##...##.",
            "..##.##..",
            "...###...",
            ".........",
        ],
        "rage2": [
            "....#....",
            "....#....",
            "...###...",
            "...###...",
            "..#####..",
            "..#####..",
            ".#######.",
            ".#######.",
            "..#####..",
        ],
        "rage3": [
            "..#...#..",
            "..#.#.#..",
            ".##.#.##.",
            ".#######.",
            ".###b###.",
            ".#######.",
            "..#####..",
            "...###...",
            "....#....",
        ],
        "greed1": [
            "..#####..",
            ".#######.",
            "###bbb###",
            "###b#b###",
            "###b#b###",
            "###bbb###",
            ".#######.",
            "..#####..",
            ".........",
        ],
        "greed2": [
            ".........",
            ".#######.",
            "#########",
            "##b###b##",
            "#########",
            ".###b###.",
            ".###b###.",
            ".#######.",
            ".........",
        ],
        "greed3": [
            "..#...#..",
            "..#.#.#..",
            ".#######.",
            ".#b#b#b#.",
            ".#######.",
            ".#######.",
            "..#####..",
            ".........",
            ".........",
        ],
        "mystery1": [
            ".........",
            "...###...",
            ".##...##.",
            "##..b..##",
            "##..b..##",
            ".##...##.",
            "...###...",
            ".........",
            ".........",
        ],
        "mystery2": [
            "..####...",
            ".##..##..",
            ".##..##..",
            "..####...",
            "...#.....",
            "...#.....",
            "...#.#...",
            "...#..#..",
            "...#.....",
        ],
        "mystery3": [
            "....#....",
            "....#....",
            "..#####..",
            "...###...",
            ".#######.",
            "...###...",
            "..#####..",
            "....#....",
            "....#....",
        ],
    ]

    var body: some View {
        Canvas { context, size in
            let rows = Self.glyphs[blessing.id] ?? []
            let cols = 9
            let count = max(rows.count, 1)
            let cell = min(size.width / CGFloat(cols), size.height / CGFloat(count))
            let ox = (size.width - cell * CGFloat(cols)) / 2
            let oy = (size.height - cell * CGFloat(count)) / 2
            for (y, row) in rows.enumerated() {
                for (x, ch) in row.enumerated() {
                    let color: Color?
                    switch ch {
                    case "#": color = tint
                    case "b": color = .inkBone.opacity(0.9)
                    default: color = nil
                    }
                    if let color {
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

// MARK: - Экран «Древо бездны»

struct AbyssTreeView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedID: String?
    @State private var flash = false

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ДРЕВО БЕЗДНЫ",
                                  subtitle: "Эссенция бездны добывается за разгром чужих сект. Благословения постоянные — по три ранга в каждой ветви.")
                    treePanel
                    if let selected = selectedDef {
                        selectedPanel(selected)
                    }
                    essenceLine
                    blessButton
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

    // MARK: Дерево

    private var treePanel: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(AbyssBranch.allCases) { branch in
                branchColumn(branch)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkAmber.opacity(0.55))
    }

    private func branchColumn(_ branch: AbyssBranch) -> some View {
        let defs = AbyssBlessingDef.defs(in: branch)
        return VStack(spacing: 0) {
            Text(branch.title)
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(branch.tint)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(branch.subtitle)
                .font(.pixel(8))
                .foregroundColor(.inkDim)
                .padding(.bottom, 6)

            ForEach(Array(defs.enumerated()), id: \.element.id) { index, def in
                let purchased = game.isBlessingPurchased(def.id)
                let unlocked = game.isBlessingUnlocked(def)
                let affordable = unlocked && !purchased && game.abyssEssence >= def.essenceCost
                let selected = selectedDef?.id == def.id

                AbyssNodeSquare(def: def,
                                purchased: purchased,
                                unlocked: unlocked,
                                affordable: affordable,
                                selected: selected) {
                    selectedID = def.id
                }

                if index < defs.count - 1 {
                    Rectangle()
                        .fill(purchased ? Color.inkAmberHi.opacity(0.85) : Color.inkPurple.opacity(0.45))
                        .frame(width: 2, height: 16)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Выбранное благословение

    private var selectedDef: AbyssBlessingDef? {
        if let id = selectedID, let def = AbyssBlessingDef.def(id) { return def }
        if let available = AbyssBlessingDef.all.first(where: { game.isBlessingUnlocked($0) && !game.isBlessingPurchased($0.id) }) {
            return available
        }
        if let next = AbyssBlessingDef.all.first(where: { !game.isBlessingPurchased($0.id) }) {
            return next
        }
        return AbyssBlessingDef.all.first
    }

    private func selectedPanel(_ def: AbyssBlessingDef) -> some View {
        let purchased = game.isBlessingPurchased(def.id)
        let unlocked = game.isBlessingUnlocked(def)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(def.name)
                    .font(.pixel(14, weight: .heavy))
                    .foregroundColor(.inkBone)
                PixelBadge(text: "\(def.branch.title) · РАНГ \(def.rank)",
                           color: def.branch.tint)
                Spacer(minLength: 0)
            }
            Text(def.effectText)
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(.inkAmberHi)
            Text(def.flavor)
                .font(.pixel(9))
                .foregroundColor(.inkDim)
            if purchased {
                Text("БЛАГОСЛОВЕНИЕ ПОЛУЧЕНО")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
            } else if !unlocked {
                let prevName = def.requires.flatMap(AbyssBlessingDef.def)?.name ?? "предыдущее"
                Text("Откроется после благословения «\(prevName)»")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkRed.opacity(0.95))
            } else {
                Text("Цена: \(def.essenceCost) \(essenceWord(def.essenceCost)) бездны")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(game.abyssEssence >= def.essenceCost ? .inkAmberHi : .inkRedBright)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel()
    }

    // MARK: Эссенция и кнопка

    private var essenceLine: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.pixel(13))
                .foregroundColor(.inkAmberHi)
            Text("Эссенции: \(game.abyssEssence)")
                .font(.pixel(15, weight: .heavy))
                .foregroundColor(.inkAmberHi)
            Spacer()
            Text("Благословений: \(game.abyssBlessings.count) из \(AbyssBlessingDef.all.count)")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    private var blessButton: some View {
        let def = selectedDef
        let purchased = def.map { game.isBlessingPurchased($0.id) } ?? true
        let unlocked = def.map { game.isBlessingUnlocked($0) } ?? false
        let affordable = def.map { game.canBuyBlessing($0) } ?? false
        let title: String
        if purchased {
            title = "БЛАГОСЛОВЛЕНО"
        } else if !unlocked {
            title = "ЗАКРЫТО"
        } else if let def {
            title = "БЛАГОСЛОВИТЬ · \(def.essenceCost) \(essenceWord(def.essenceCost))"
        } else {
            title = "БЛАГОСЛОВИТЬ"
        }
        return Button {
            guard let def else { return }
            if game.buyBlessing(def.id) {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
            }
        } label: {
            Text(title)
                .font(.pixel(16, weight: .heavy))
                .padding(.vertical, 6)
        }
        .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                      text: affordable ? .inkBone : .inkDim))
        .disabled(!affordable)
    }
}

// MARK: - Узел-квадрат

struct AbyssNodeSquare: View {
    let def: AbyssBlessingDef
    let purchased: Bool
    let unlocked: Bool
    let affordable: Bool
    let selected: Bool
    let action: () -> Void

    private var borderColor: Color {
        if purchased { return .inkAmberHi }
        if unlocked { return Color.inkAmber.opacity(affordable ? 0.95 : 0.55) }
        return Color.inkPurple.opacity(0.4)
    }

    private var iconTint: Color {
        if purchased { return def.branch.tint }
        if unlocked { return def.branch.tint.opacity(0.85) }
        return .inkDim.opacity(0.5)
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .fill(purchased ? Color.inkPurple.opacity(0.5) : Color.inkPanelHi)
                AbyssNodeArt(blessing: def, tint: iconTint)
                    .padding(9)
                if selected {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(Color.inkAmberHi.opacity(0.35), lineWidth: 6)
                        .padding(-3)
                }
            }
            .frame(width: 62, height: 62)
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(borderColor, lineWidth: selected ? 3 : 2)
            )
            .overlay(alignment: .topTrailing) {
                if purchased {
                    Image(systemName: "checkmark")
                        .font(.pixel(7, weight: .heavy))
                        .foregroundColor(.inkBackground)
                        .padding(2)
                        .background(Color.inkAmberHi)
                        .clipShape(Circle())
                        .offset(x: 3, y: -3)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .accessibilityLabel(def.name)
    }
}

private func essenceWord(_ n: Int) -> String {
    let mod100 = n % 100
    if mod100 >= 12 && mod100 <= 14 { return "эссенций" }
    switch n % 10 {
    case 1: return "эссенция"
    case 2, 3, 4: return "эссенции"
    default: return "эссенций"
    }
}
