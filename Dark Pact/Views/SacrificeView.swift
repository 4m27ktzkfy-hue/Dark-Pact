import SwiftUI

// MARK: - Пиксельный алтарь с кинжалом и тремя чашами

struct SacrificeAltarArt: View {
    private let glyph: [String] = [
        ".....................",
        ".........aaa.........",
        "..........b..........",
        "........bbbbb........",
        "..........b..........",
        "..........b..........",
        ".aaa.....aaa.....aaa.",
        ".ara.....ara.....ara.",
        ".aaa....bbbbb....aaa.",
        ".sssssssssssssssssss.",
        ".###################.",
        "..#################..",
        "..#sss###rrr###sss#..",
        "..#rrr#########rrr#..",
        "..#################..",
    ]

    var body: some View {
        Canvas { context, size in
            let cols = glyph.first?.count ?? 21
            let rows = max(glyph.count, 1)
            let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
            let ox = (size.width - cell * CGFloat(cols)) / 2
            let oy = (size.height - cell * CGFloat(rows)) / 2
            for (y, row) in glyph.enumerated() {
                for (x, ch) in row.enumerated() {
                    let color: Color?
                    switch ch {
                    case "#": color = .inkPanelHi
                    case "s": color = .inkBone.opacity(0.7)
                    case "r": color = .inkRedBright
                    case "a": color = .inkAmberHi
                    case "b": color = .inkBone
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
        .accessibilityHidden(true)
    }
}

// MARK: - Экран «Жертвенник»

struct SacrificeView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedGift: [String: SacrificeGiftKind] = [:]
    @State private var flash = false

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    SectionHeader(title: "ЖЕРТВЕННИК",
                                  subtitle: "Раз в сутки алтарь принимает одно из трёх подношений. Выбери дар: временное усиление или вечный бонус.")
                    headerPanel
                    altarPanel
                    ForEach(SacrificeOfferingDef.all) { def in
                        offeringCard(def)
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
        .overlay(
            Color.inkAmberHi
                .opacity(flash ? 0.18 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.3), value: flash)
        )
        .preferredColorScheme(.dark)
    }

    // MARK: Шапка: таймер обновления, полоса силы даров, активные дары

    private var headerPanel: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let remain = game.secondsUntilNextSacrifice(now: timeline.date)
            let power = game.sacrificeGiftPowerPercent
            let fraction = min(1, max(0, Double(power) / SacrificeRule.powerBarMaxPercent))
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "hourglass")
                        .font(.pixel(11))
                        .foregroundColor(.inkAmberHi)
                    Text("До обновления: \(Fmt.duration(remain))")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Spacer(minLength: 0)
                }
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.pixel(11))
                        .foregroundColor(.inkRedBright)
                    Text("СИЛА ДАРОВ: \(power)%")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Spacer(minLength: 0)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.inkPurple.opacity(0.35))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.inkAmberHi)
                            .frame(width: max(4, geo.size.width * CGFloat(fraction)))
                    }
                }
                .frame(height: 10)
                permanentGiftRows
                activeBoostRows(now: timeline.date)
                if game.sacrificeOfferedToday != nil {
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.pixel(10))
                            .foregroundColor(.inkAmberHi)
                        Text("Сегодняшний дар принесён. Следующее подношение — после обновления.")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .pixelPanel(border: .inkAmber.opacity(0.6))
        }
    }

    @ViewBuilder
    private var permanentGiftRows: some View {
        let rows = SacrificePermanentDef.all.filter { game.sacrificePermanentBonus($0.id) > 0 }
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(rows) { def in
                    let percent = Int((game.sacrificePermanentBonus(def.id) * 100).rounded())
                    HStack(spacing: 6) {
                        Image(systemName: def.symbol)
                            .font(.pixel(9))
                            .foregroundColor(.inkAmberHi)
                        Text("\(def.name): +\(percent)%")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func activeBoostRows(now: Date) -> some View {
        let active = SacrificeBoostDef.all.filter { game.sacrificeBoostActive($0.id, now: now) }
        if !active.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(active) { def in
                    let remain = game.sacrificeBoostRemaining(def.id, now: now)
                    HStack(spacing: 6) {
                        Image(systemName: def.symbol)
                            .font(.pixel(9))
                            .foregroundColor(.inkRedBright)
                        Text("\(def.name): \(def.desc.replacingOccurrences(of: " на 15 минут", with: "")) · ещё \(Fmt.clock(remain))")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                    }
                }
            }
        }
    }

    // MARK: Алтарь

    private var altarPanel: some View {
        ZStack {
            RadialGradient(colors: [Color.inkRed.opacity(0.28), Color.clear],
                           center: .center,
                           startRadius: 10,
                           endRadius: 140)
                .allowsHitTesting(false)
            SacrificeAltarArt()
                .frame(height: 168)
                .padding(.horizontal, 18)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.inkPanel.opacity(0.85))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
            .stroke(Color.inkRed.opacity(0.65), lineWidth: 2))
    }

    // MARK: Карточка подношения

    private func offeringCard(_ def: SacrificeOfferingDef) -> some View {
        let offeredToday = game.sacrificeOfferedToday == def.id
        let dayUsed = game.sacrificeOfferedToday != nil
        let locked = dayUsed && !offeredToday
        let affordable = game.canAffordSacrifice(def)
        let selected = selectedGift[def.id] ?? .temporary
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 9) {
                PixelIconBox(symbol: def.symbol,
                             tint: offeredToday ? .inkAmberHi : (locked ? .inkDim : .inkRedBright),
                             size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(def.name.uppercased())
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(locked ? .inkDim : .inkBone)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                        if offeredToday {
                            PixelBadge(text: "ПРИНЕСЕНО", color: .inkAmberHi)
                        }
                    }
                    Text(def.desc)
                        .font(.pixel(9))
                        .foregroundColor(locked ? .inkDim.opacity(0.75) : .inkDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 6) {
                Text("Цена: \(game.sacrificePriceText(def))")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(offeredToday ? .inkAmberHi : (affordable ? .inkAmberHi : .inkRedBright))
                Spacer(minLength: 0)
            }
            if offeredToday {
                offeredStatus(def)
            } else {
                giftOptionRow(def, selected: selected, locked: locked)
                Button {
                    let gift = selectedGift[def.id] ?? .temporary
                    if game.offerSacrifice(def.id, gift: gift) { pulseFlash() }
                } label: {
                    Text(locked ? "ЖДЁТ ОБНОВЛЕНИЯ" : "ПРИНЕСТИ")
                        .font(.pixel(14, weight: .heavy))
                        .padding(.vertical, 4)
                }
                .buttonStyle(PixelButtonStyle(
                    base: locked || !affordable ? .inkPanelHi : .inkRed,
                    text: locked || !affordable ? .inkDim : .inkBone
                ))
                .disabled(locked || !affordable)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanel.opacity(locked ? 0.55 : 1))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(offeredToday ? Color.inkAmberHi : (locked ? Color.inkPurple.opacity(0.3) : Color.inkAmber.opacity(0.7)),
                        lineWidth: offeredToday ? 3 : 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmber.opacity(offeredToday ? 0.08 : 0))
                .allowsHitTesting(false)
        )
    }

    private func giftOptionRow(_ def: SacrificeOfferingDef, selected: SacrificeGiftKind, locked: Bool) -> some View {
        HStack(spacing: 8) {
            giftOption(def, kind: .temporary, selected: selected == .temporary, locked: locked) {
                selectedGift[def.id] = .temporary
            }
            giftOption(def, kind: .permanent, selected: selected == .permanent, locked: locked) {
                selectedGift[def.id] = .permanent
            }
        }
    }

    private func giftOption(_ def: SacrificeOfferingDef,
                            kind: SacrificeGiftKind,
                            selected: Bool,
                            locked: Bool,
                            action: @escaping () -> Void) -> some View {
        let title = kind == .temporary ? def.boost.name : def.permanent.name
        let desc = kind == .temporary ? def.boost.desc : def.permanent.desc
        let symbol = kind == .temporary ? def.boost.symbol : def.permanent.symbol
        return Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    Image(systemName: symbol)
                        .font(.pixel(9))
                        .foregroundColor(selected ? .inkAmberHi : .inkDim)
                    Text(kind.title.uppercased())
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(selected ? .inkAmberHi : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }
                Text(title)
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(locked ? .inkDim : (selected ? .inkBone : .inkBone.opacity(0.8)))
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(desc)
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(locked ? .inkDim.opacity(0.7) : (selected ? .inkAmberHi : .inkDim))
                    .lineLimit(3)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Color.inkRed.opacity(0.18) : Color.inkPanelHi.opacity(0.55))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(selected ? Color.inkAmberHi : Color.inkPurple.opacity(0.35), lineWidth: selected ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(locked)
    }

    @ViewBuilder
    private func offeredStatus(_ def: SacrificeOfferingDef) -> some View {
        if game.sacrificeGiftToday == .permanent {
            let total = Int((game.sacrificePermanentBonus(def.permanent.id) * 100).rounded())
            HStack(spacing: 6) {
                Image(systemName: def.permanent.symbol)
                    .font(.pixel(11))
                    .foregroundColor(.inkAmberHi)
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(def.permanent.name) · +\(Int((SacrificeRule.permanentBonus * 100).rounded()))%")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Вечный дар · всего +\(total)%")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                }
                Spacer(minLength: 0)
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkAmber.opacity(0.10))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.55), lineWidth: 1))
        } else {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let remain = game.sacrificeBoostRemaining(def.boost.id, now: timeline.date)
                HStack(spacing: 6) {
                    Image(systemName: def.boost.symbol)
                        .font(.pixel(11))
                        .foregroundColor(remain > 0 ? .inkRedBright : .inkDim)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("\(def.boost.name) · \(def.boost.desc)")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(remain > 0 ? .inkBone : .inkDim)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(remain > 0 ? "Осталось: \(Fmt.clock(remain))" : "Временный дар отгорел")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(remain > 0 ? .inkAmberHi : .inkDim)
                    }
                    Spacer(minLength: 0)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.inkRed.opacity(remain > 0 ? 0.14 : 0.06))
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(remain > 0 ? Color.inkRed.opacity(0.6) : Color.inkPurple.opacity(0.4), lineWidth: 1))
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
