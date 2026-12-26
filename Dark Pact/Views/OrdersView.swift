import SwiftUI

// MARK: - Пиксельная эмблема ордена

struct OrderEmblemArt: View {
    let order: OrderID
    let tint: Color

    private static let glyphs: [OrderID: [String]] = [
        .inquisitors: [
            "#########",
            "###bbb###",
            "####b####",
            "###bbb###",
            "#########",
            ".#######.",
            "..#####..",
            "...###...",
            "....#....",
        ],
        .missionaries: [
            ".........",
            ".#######.",
            ".#.....#.",
            ".#.###.#.",
            ".#.#b#.#.",
            ".#.###.#.",
            ".#.....#.",
            ".#######.",
            ".........",
        ],
        .preachers: [
            "....#....",
            "...##....",
            "..###.#..",
            "..#####..",
            ".#######.",
            ".###b###.",
            ".###b###.",
            "..#####..",
            "...###...",
        ],
    ]

    private var modernSymbol: String {
        switch order {
        case .inquisitors: return "shield.lefthalf.filled"
        case .missionaries: return "person.2.fill"
        case .preachers: return "megaphone.fill"
        }
    }

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [tint.opacity(0.4), tint.opacity(0.04)],
                                         center: .center,
                                         startRadius: 2,
                                         endRadius: 40))
                Circle()
                    .stroke(tint.opacity(0.5), lineWidth: 1)
                    .padding(6)
                Image(systemName: modernSymbol)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(tint)
                    .shadow(color: tint.opacity(0.6), radius: 8)
            }
        } else {
            Canvas { context, size in
                let rows = Self.glyphs[order] ?? []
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
                        case "b": color = .inkAmberHi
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
}

// MARK: - Экран «Ордена»

struct OrdersView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ОРДЕНА",
                                  subtitle: "Служки Пакта делятся на три ордена. Каждый уровень ордена усиливает своё направление.")
                    headerPanel
                    ForEach(OrderDef.all) { def in
                        OrderCard(def: def)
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

    private var headerPanel: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: "shield.fill", tint: .inkAmberHi, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text("Суммарная численность орденов: \(game.totalOrderMembers)")
                    .font(.pixel(14, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text("Инквизиторы \(game.orderLevel(.inquisitors))/\(OrderDef.def(.inquisitors)?.maxLevel ?? 5) · Миссионеры \(game.orderLevel(.missionaries))/\(OrderDef.def(.missionaries)?.maxLevel ?? 5) · Проповедники \(game.orderLevel(.preachers))/\(OrderDef.def(.preachers)?.maxLevel ?? 5)")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                Text("Ордена растут за влияние и распускаются при перерождении.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim.opacity(0.8))
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }
}

// MARK: - Карточка ордена

struct OrderCard: View {
    @EnvironmentObject private var game: GameState
    let def: OrderDef

    @State private var flash = false

    private var level: Int { game.orderLevel(def.id) }
    private var maxed: Bool { game.isOrderMaxed(def) }
    private var cost: Double { game.orderCost(def) }
    private var affordable: Bool { game.canBuyOrder(def) }

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.inkPanelHi)
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.45), lineWidth: 2)
                    OrderEmblemArt(order: def.id, tint: def.tint)
                        .padding(10)
                }
                .frame(width: 64, height: 64)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(def.name)
                            .font(.pixel(15, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        PixelBadge(text: "ур. \(level)/\(def.maxLevel)", color: .inkAmberHi)
                    }
                    Text(def.desc)
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Text("Численность: \(game.orderMembers(def.id)) служителей")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.85))
                }
                Spacer(minLength: 0)
            }

            SegmentBar(total: def.maxLevel, filled: level, color: def.tint, height: 10)

            VStack(spacing: 5) {
                HStack {
                    Text("Сейчас")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text(def.bonusLine(level))
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(level > 0 ? .inkAmberHi : .inkDim)
                }
                HStack {
                    Text("Следующий уровень")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text(maxed ? "предел" : def.bonusLine(level + 1))
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(maxed ? .inkAmberHi : .inkBone)
                }
            }
            .padding(8)
            .background(Color.inkBackground.opacity(0.55))
            .cornerRadius(3)

            if maxed {
                Text("ОРДЕН ДОСТИГ ПРЕДЕЛА")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
            } else {
                Button {
                    if game.buyOrder(def.id) { pulseFlash() }
                } label: {
                    VStack(spacing: 2) {
                        Text("УКРЕПИТЬ")
                            .font(.pixel(16, weight: .heavy))
                        Text("\(Fmt.n(cost)) влияния")
                            .font(.pixel(10, weight: .heavy))
                            .opacity(0.9)
                    }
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
                .stroke(affordable ? Color.inkRed.opacity(0.9)
                        : maxed ? Color.inkAmber.opacity(0.6)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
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
