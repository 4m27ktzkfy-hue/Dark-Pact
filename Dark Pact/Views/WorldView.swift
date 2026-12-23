import SwiftUI
import Foundation

/// Пиксельная карта мира: шесть регионов, завоёванные подсвечены и несут флаг секты.
struct WorldMapArt: View {
    let owned: Set<RegionID>

    private static let rects: [(RegionID, Int, Int, Int, Int)] = [
        (.capital, 9, 2, 6, 4),
        (.suburbs, 5, 4, 4, 4),
        (.harbor, 15, 4, 5, 4),
        (.mountainKeep, 4, 8, 5, 5),
        (.wasteland, 9, 6, 6, 4),
        (.outlands, 15, 8, 6, 5),
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 15.0)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let pulse = 0.5 + 0.5 * sin(t * 1.6)
                let cols: CGFloat = 24
                let rows: CGFloat = 16
                let cell = min(size.width / cols, size.height / rows)
                let ox = (size.width - cell * cols) / 2
                let oy = (size.height - cell * rows) / 2

                func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
                    context.fill(
                        Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                        with: .color(color)
                    )
                }

                // Море
                for y in 0..<16 {
                    for x in 0..<24 {
                        let shade = (x * 7 + y * 13) % 11
                        let c = shade == 0
                            ? Color(red: 0.09, green: 0.06, blue: 0.14)
                            : Color(red: 0.05, green: 0.03, blue: 0.09)
                        px(CGFloat(x), CGFloat(y), 1, 1, c)
                    }
                }

                let land = Color(red: 0.10, green: 0.07, blue: 0.16)
                let landLite = Color(red: 0.15, green: 0.10, blue: 0.22)
                let claimed = Color(red: 0.29, green: 0.10, blue: 0.40)
                let claimedLite = Color(red: 0.36, green: 0.15, blue: 0.48)
                let bone = Color.inkBone
                let flagRed = Color.inkRedBright

                for (id, rx, ry, rw, rh) in Self.rects {
                    let isOwned = owned.contains(id)
                    if isOwned {
                        px(CGFloat(rx - 1), CGFloat(ry - 1), CGFloat(rw + 2), CGFloat(rh + 2), .inkRedBright.opacity(0.10 + 0.08 * pulse))
                    }
                    // Рамка региона
                    let border = isOwned ? flagRed.opacity(0.85) : Color.inkPurple.opacity(0.4)
                    px(CGFloat(rx), CGFloat(ry), CGFloat(rw), CGFloat(rh), border)
                    // Внутренность с шумом
                    let base = isOwned ? claimed : land
                    let lite = isOwned ? claimedLite : landLite
                    for y in 1..<(rh - 1) {
                        for x in 1..<(rw - 1) {
                            let shade = (x * 5 + y * 11 + rx * 3) % 7
                            px(CGFloat(rx + x), CGFloat(ry + y), 1, 1, shade == 0 ? lite : base)
                        }
                    }
                    // Флаг секты на завоёванном
                    if isOwned {
                        px(CGFloat(rx + 1), CGFloat(ry + 1), 1, 4, bone)
                        px(CGFloat(rx + 2), CGFloat(ry + 1), 2, 1, flagRed)
                        px(CGFloat(rx + 2), CGFloat(ry + 2), 2, 1, .inkRed)
                    }
                }
            }
        }
        .aspectRatio(24 / 16, contentMode: .fit)
    }
}

struct RegionRow: View {
    @EnvironmentObject private var game: GameState
    let def: RegionDef
    var onOpen: () -> Void = {}

    @State private var flash = false

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: def.symbol)
                    .font(.pixel(19))
                    .foregroundColor(game.regionOwned(def.id) ? .inkAmberHi : .inkAmber.opacity(0.7))
            }
            .frame(width: 46, height: 46)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(def.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    if game.branchCount(def.id) > 0 {
                        Text("ур. \(game.branchCount(def.id))")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.inkPurple.opacity(0.6))
                            .cornerRadius(2)
                    }
                    if game.regionOwned(def.id) {
                        Text("ПРИНЯТО")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.inkPurple.opacity(0.6))
                            .cornerRadius(2)
                    }
                }
                Text(def.desc)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                Text(game.regionOwned(def.id)
                     ? "+\(Fmt.rate(def.income * game.multiplier * game.branchMultiplier(def.id))) /с · филиалов: \(game.branchCount(def.id)) из \(def.cities.count)"
                     : "Требуется \(Fmt.n(def.cost)) влияния")
                    .font(.pixel(10))
                    .foregroundColor(game.regionOwned(def.id) ? .inkAmberHi : .inkDim)
            }
            Spacer()
            if game.regionOwned(def.id) {
                Image(systemName: "flag.fill")
                    .font(.pixel(16))
                    .foregroundColor(.inkRedBright)
            } else {
                conquestButton
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(4)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(game.regionOwned(def.id)
                        ? Color.inkAmber.opacity(0.9)
                        : game.influence >= def.cost ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45),
                        lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
        .onTapGesture {
            if game.regionOwned(def.id) { onOpen() }
        }
    }

    private var conquestButton: some View {
        let affordable = game.influence >= def.cost
        return Button {
            if game.buyRegion(def.id) {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
            }
        } label: {
            VStack(spacing: 2) {
                Text("ОБРАТИТЬ")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(affordable ? .inkBone : .inkDim)
                Text(Fmt.n(def.cost))
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(affordable ? .inkAmberHi : .inkDim)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(affordable ? Color.inkRed : Color.inkPanelHi)
            .cornerRadius(4)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.5), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!affordable)
    }
}

struct WorldView: View {
    @EnvironmentObject private var game: GameState
    @State private var selectedRegion: RegionDef?

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 10) {
                    Text("КАРТА МИРА")
                        .font(.pixel(11))
                        .tracking(3)
                        .foregroundColor(.inkDim)
                    Text("Обращай регионы за влияние — каждый платит секте вечно.")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim.opacity(0.85))
                        .multilineTextAlignment(.center)
                    WorldMapArt(owned: game.ownedRegions)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                    summaryPanel
                    ForEach(RegionDef.all) { def in
                        RegionRow(def: def) {
                            selectedRegion = def
                        }
                    }
                }
                .padding(14)
            }
        }
        .sheet(item: $selectedRegion) { region in
            RegionDetailView(region: region)
                .presentationBackground(Color.inkBackground)
        }
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.pixel(11))
                .foregroundColor(.inkDim)
            Spacer()
            Text(value)
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(.inkBone)
        }
    }

    private var summaryPanel: some View {
        VStack(spacing: 9) {
            statRow("Завоёвано регионов", "\(game.ownedRegions.count) из \(RegionID.allCases.count)")
            Divider().background(Color.inkPurple.opacity(0.5))
            statRow("Сводный доход регионов", "+\(Fmt.rate(game.regionIncomePerSecond * game.multiplier)) /с")
            statRow("Общий доход секты", "+\(Fmt.rate(game.incomePerSecond)) /с")
        }
        .padding(12)
        .pixelPanel()
    }
}
