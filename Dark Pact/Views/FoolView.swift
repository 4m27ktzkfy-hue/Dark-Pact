import SwiftUI
import Combine

// MARK: - Пиксельный портрет чудака

struct FoolPortraitArt: View {
    @EnvironmentObject private var game: GameState
    let character: FoolCharacter
    var size: CGFloat = 64

    private var skin: CharacterSkinDef {
        game.durakSkin(for: character.id)
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(
                    LinearGradient(colors: [Color(red: 0.11, green: 0.075, blue: 0.14),
                                            Color(red: 0.045, green: 0.025, blue: 0.07)],
                                   startPoint: .top, endPoint: .bottom)
                )
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.black.opacity(0.8), lineWidth: 2)
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(skin.variant == 1 ? Color.inkAmberHi.opacity(0.9)
                        : skin.variant == 2 ? Color.inkPurple.opacity(0.95)
                        : Color.inkAmber.opacity(0.75), lineWidth: 1.5)
                .padding(2)
            CharacterSpriteArt(kind: CharacterCatalog.durakSpriteKind(character.id),
                               hueDegrees: skin.hueDegrees, overlay: skin.overlay)
                .padding(size * 0.10)
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.5), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Карта

struct FoolCardView: View {
    let card: FoolCard
    var faceUp: Bool = true
    var width: CGFloat = 50
    var isPlayable: Bool = false
    var isSelected: Bool = false
    var dimmed: Bool = false

    private let paperTop = Color(red: 0.97, green: 0.93, blue: 0.84)
    private let paperBottom = Color(red: 0.86, green: 0.80, blue: 0.67)
    private let redInk = Color(red: 0.70, green: 0.08, blue: 0.10)
    private let darkInk = Color(red: 0.11, green: 0.08, blue: 0.13)

    var body: some View {
        let suitColor = card.suit.isRed ? redInk : darkInk
        let radius = width * 0.11
        ZStack {
            RoundedRectangle(cornerRadius: radius)
                .fill(
                    faceUp
                    ? LinearGradient(colors: [paperTop, paperBottom],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)
                    : LinearGradient(colors: [Color(red: 0.27, green: 0.06, blue: 0.13),
                                              Color(red: 0.13, green: 0.05, blue: 0.19)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            if faceUp {
                FoolCardFaceTexture(tint: suitColor)
                    .clipShape(RoundedRectangle(cornerRadius: radius - 1))
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        VStack(spacing: 0) {
                            Text(card.rankLabel)
                                .font(.pixel(width * 0.27, weight: .heavy))
                                .foregroundColor(suitColor)
                            Image(systemName: card.suit.symbolName)
                                .font(.system(size: width * 0.15, weight: .bold))
                                .foregroundColor(suitColor)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.leading, width * 0.09)
                    .padding(.top, width * 0.07)
                    Spacer(minLength: 0)
                    centerFace(suitColor: suitColor)
                    Spacer(minLength: 0)
                    HStack(spacing: 0) {
                        Spacer(minLength: 0)
                        VStack(spacing: 0) {
                            Text(card.rankLabel)
                                .font(.pixel(width * 0.27, weight: .heavy))
                                .foregroundColor(suitColor)
                            Image(systemName: card.suit.symbolName)
                                .font(.system(size: width * 0.15, weight: .bold))
                                .foregroundColor(suitColor)
                        }
                        .rotationEffect(.degrees(180))
                    }
                    .padding(.trailing, width * 0.09)
                    .padding(.bottom, width * 0.07)
                }
            } else {
                FoolCardBackPattern(width: width)
                Image(systemName: "suit.spade.fill")
                    .font(.system(size: width * 0.30, weight: .bold))
                    .foregroundColor(Color(red: 1.0, green: 0.86, blue: 0.48).opacity(0.92))
                    .shadow(color: Color.black.opacity(0.65), radius: 1.5, x: 0, y: 1)
            }
            RoundedRectangle(cornerRadius: radius)
                .stroke(Color.black.opacity(0.88), lineWidth: max(1.2, width * 0.04))
            RoundedRectangle(cornerRadius: radius)
                .stroke(Color.white.opacity(faceUp ? 0.22 : 0.10), lineWidth: 0.8)
                .padding(1.2)
        }
        .frame(width: width, height: width * 1.45)
        .overlay(
            RoundedRectangle(cornerRadius: width * 0.12)
                .stroke(
                    isSelected ? Color.inkAmberHi : (isPlayable ? Color.inkAmber.opacity(0.9) : Color.clear),
                    lineWidth: isSelected ? 2.5 : 1.8
                )
                .padding(-1.5)
        )
        .shadow(color: isSelected ? Color.inkAmber.opacity(0.7) : Color.black.opacity(0.5),
                radius: isSelected ? 8 : max(2, width * 0.05), x: 0, y: isSelected ? 4 : 2)
        .scaleEffect(isSelected ? 1.08 : 1)
        .offset(y: isSelected ? -11 : (isPlayable ? -3 : 0))
        .opacity(dimmed ? 0.42 : 1)
        .animation(.spring(response: 0.24, dampingFraction: 0.72), value: isSelected)
        .animation(.easeOut(duration: 0.18), value: isPlayable)
    }

    @ViewBuilder
    private func centerFace(suitColor: Color) -> some View {
        if card.rank >= 11 {
            ZStack {
                Image(systemName: card.suit.symbolName)
                    .font(.system(size: width * 0.32, weight: .bold))
                    .foregroundColor(suitColor.opacity(0.16))
                Text(card.rankLabel)
                    .font(.pixel(width * 0.44, weight: .heavy))
                    .foregroundColor(suitColor)
                    .shadow(color: suitColor.opacity(0.25), radius: 0, x: 0.6, y: 0.8)
            }
        } else {
            FoolCardPips(rank: card.rank, suit: card.suit, tint: suitColor, width: width)
        }
    }
}

/// Мелкие масти на лицевой стороне числовых карт.
private struct FoolCardPips: View {
    let rank: Int
    let suit: FoolSuit
    let tint: Color
    let width: CGFloat

    private var rows: [Int] {
        switch rank {
        case 6: return [2, 2, 2]
        case 7: return [1, 2, 2, 2]
        case 8: return [2, 2, 2, 2]
        case 9: return [2, 2, 1, 2, 2]
        case 10: return [2, 1, 2, 2, 1, 2]
        default: return [2, 2, 2]
        }
    }

    var body: some View {
        VStack(spacing: max(0.5, width * 0.012)) {
            ForEach(rows.indices, id: \.self) { rowIndex in
                if rows[rowIndex] == 1 {
                    Image(systemName: suit.symbolName)
                        .font(.system(size: width * 0.13, weight: .bold))
                        .foregroundColor(tint.opacity(0.9))
                } else {
                    HStack(spacing: width * 0.12) {
                        Image(systemName: suit.symbolName)
                        Image(systemName: suit.symbolName)
                    }
                    .font(.system(size: width * 0.13, weight: .bold))
                    .foregroundColor(tint.opacity(0.9))
                }
            }
        }
    }
}

/// Лёгкая бумажная фактура и внутренняя рамка лицевой стороны карты.
private struct FoolCardFaceTexture: View {
    let tint: Color

    var body: some View {
        Canvas { context, size in
            var fibers = Path()
            var x = -size.height
            while x < size.width {
                fibers.move(to: CGPoint(x: x, y: size.height))
                fibers.addLine(to: CGPoint(x: x + size.height, y: 0))
                x += 6
            }
            context.stroke(fibers, with: .color(tint.opacity(0.05)), lineWidth: 1)

            let inner = CGRect(origin: .zero, size: size)
                .insetBy(dx: size.width * 0.075, dy: size.width * 0.075)
            guard inner.width > 3, inner.height > 3 else { return }
            context.stroke(Path(roundedRect: inner, cornerRadius: 2.5),
                           with: .color(tint.opacity(0.28)), lineWidth: 0.9)
            let mark = max(1.4, size.width * 0.045)
            for point in [CGPoint(x: inner.minX + 2, y: inner.minY + 2),
                          CGPoint(x: inner.maxX - 2 - mark, y: inner.maxY - 2 - mark)] {
                context.fill(Path(CGRect(origin: point, size: CGSize(width: mark, height: mark))),
                             with: .color(tint.opacity(0.25)))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Узор рубашки карты: ромбовая решётка и двойная рамка.
private struct FoolCardBackPattern: View {
    let width: CGFloat

    var body: some View {
        Canvas { context, size in
            let inset = max(2, width * 0.10)
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: inset, dy: inset)
            guard rect.width > 3, rect.height > 3 else { return }
            context.clip(to: Path(roundedRect: rect, cornerRadius: 3))
            var lattice = Path()
            let step = max(5, width * 0.16)
            var x = rect.minX - rect.height
            while x < rect.maxX {
                lattice.move(to: CGPoint(x: x, y: rect.maxY))
                lattice.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
                lattice.move(to: CGPoint(x: x + rect.height, y: rect.maxY))
                lattice.addLine(to: CGPoint(x: x, y: rect.minY))
                x += step
            }
            context.stroke(lattice, with: .color(Color.inkAmber.opacity(0.26)), lineWidth: 0.8)
            context.stroke(Path(roundedRect: rect, cornerRadius: 3),
                           with: .color(Color.inkAmber.opacity(0.65)), lineWidth: 1)
            let inner = rect.insetBy(dx: 3, dy: 3)
            if inner.width > 2, inner.height > 2 {
                context.stroke(Path(roundedRect: inner, cornerRadius: 2),
                               with: .color(Color.inkAmberHi.opacity(0.32)), lineWidth: 0.7)
            }
        }
        .padding(width * 0.04)
        .allowsHitTesting(false)
    }
}

// MARK: - Кнопка действия

private struct FoolActionButton: View {
    let title: String
    let enabled: Bool
    var base: Color = .inkRed
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(enabled ? .inkBone : .inkDim.opacity(0.65))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                            .fill(enabled ? base : Color.inkPanelHi)
                        RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                            .fill(
                                LinearGradient(colors: [Color.white.opacity(enabled ? 0.16 : 0.05),
                                                        .clear,
                                                        Color.black.opacity(0.22)],
                                               startPoint: .top, endPoint: .bottom)
                            )
                    }
                    .clipShape(RoundedRectangle(cornerRadius: UIStyle.smallRadius))
                    .shadow(color: Color.black.opacity(enabled ? 0.45 : 0.25), radius: 0, x: 0, y: 2)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(enabled ? Color.inkAmber.opacity(0.75) : Color.inkPurple.opacity(0.4), lineWidth: 1.5)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(Color.black.opacity(0.35), lineWidth: 1)
                        .padding(2.5)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!enabled)
    }
}

// MARK: - Полоса времени хода

private struct FoolTurnBar: View {
    let remaining: Int
    let total: Int

    var body: some View {
        let fraction = max(0, min(1, Double(remaining) / Double(max(1, total))))
        let color: Color = remaining <= 5 ? .inkRedBright : .inkAmber
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.inkBackground.opacity(0.8))
                RoundedRectangle(cornerRadius: 3)
                    .fill(LinearGradient(colors: [color.opacity(0.65), color],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(2, geo.size.width * CGFloat(fraction)))
                    .shadow(color: color.opacity(0.65), radius: 3)
                    .animation(.linear(duration: 0.25), value: remaining)
                HStack(spacing: 0) {
                    ForEach(0..<12, id: \.self) { index in
                        Rectangle()
                            .fill(Color.black.opacity(0.32))
                            .frame(width: 1)
                        if index < 11 { Spacer(minLength: 0) }
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.black.opacity(0.65), lineWidth: 1))
        }
        .frame(height: 7)
        .accessibilityHidden(true)
    }
}

// MARK: - Всплывающая печать события за столом

private struct FoolCallout: Equatable {
    let id = UUID()
    let text: String
    let tint: Color
}

private struct FoolCalloutView: View {
    let callout: FoolCallout

    var body: some View {
        Text(callout.text)
            .font(.pixel(21, weight: .heavy))
            .tracking(2)
            .foregroundColor(callout.tint)
            .shadow(color: Color.black.opacity(0.8), radius: 0, x: 0, y: 2)
            .shadow(color: callout.tint.opacity(0.55), radius: 9)
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .background(Color.inkBackground.opacity(0.78))
            .overlay(Rectangle().stroke(callout.tint.opacity(0.8), lineWidth: 1.5))
            .overlay(Rectangle().stroke(Color.black.opacity(0.6), lineWidth: 1).padding(2))
            .rotationEffect(.degrees(-4))
            .allowsHitTesting(false)
    }
}

/// Сукно карточного стола: тёмная фактура, ромбовая сетка и двойная рамка.
private struct FoolTableSurface: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(
                    LinearGradient(colors: [Color(red: 0.13, green: 0.055, blue: 0.10),
                                            Color(red: 0.055, green: 0.03, blue: 0.07)],
                                   startPoint: .top, endPoint: .bottom)
                )
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)
                context.clip(to: Path(roundedRect: rect.insetBy(dx: 3, dy: 3), cornerRadius: 8))
                var lattice = Path()
                let step: CGFloat = 26
                var offset: CGFloat = -size.height
                while offset < size.width {
                    lattice.move(to: CGPoint(x: offset, y: size.height))
                    lattice.addLine(to: CGPoint(x: offset + size.height, y: 0))
                    lattice.move(to: CGPoint(x: offset + size.height, y: size.height))
                    lattice.addLine(to: CGPoint(x: offset, y: 0))
                    offset += step
                }
                context.stroke(lattice, with: .color(Color.inkAmber.opacity(0.055)), lineWidth: 1)
                let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                    (10, 10, 1, 1), (size.width - 10, 10, -1, 1),
                    (10, size.height - 10, 1, -1), (size.width - 10, size.height - 10, -1, -1),
                ]
                for corner in corners {
                    var mark = Path()
                    mark.move(to: CGPoint(x: corner.0 + corner.2 * 11, y: corner.1))
                    mark.addLine(to: CGPoint(x: corner.0, y: corner.1))
                    mark.addLine(to: CGPoint(x: corner.0, y: corner.1 + corner.3 * 11))
                    context.stroke(mark, with: .color(Color.inkAmber.opacity(0.28)), lineWidth: 1)
                }
            }
            RadialGradient(colors: [Color.inkRed.opacity(0.16), .clear],
                           center: .center, startRadius: 12, endRadius: 175)
        }
        .clipShape(RoundedRectangle(cornerRadius: UIStyle.smallRadius))
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.8), lineWidth: 2))
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkAmber.opacity(0.38), lineWidth: 1)
                .padding(2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkPurple.opacity(0.35), lineWidth: 1)
                .padding(4)
        )
        .shadow(color: Color.black.opacity(0.45), radius: 0, x: 0, y: 3)
        .allowsHitTesting(false)
    }
}

/// Заголовок итога партии с пружинным появлением.
private struct FoolResultTitle: View {
    let won: Bool
    let reduceMotion: Bool
    @State private var shown = false

    var body: some View {
        Text(won ? "ПОБЕДА" : "ПОРАЖЕНИЕ")
            .font(.pixel(26, weight: .heavy))
            .tracking(2)
            .foregroundColor(won ? .inkAmberHi : .inkRedBright)
            .shadow(color: (won ? Color.inkAmber : Color.inkRedBright).opacity(0.55), radius: 10)
            .scaleEffect(shown || reduceMotion ? 1 : 0.62)
            .opacity(shown || reduceMotion ? 1 : 0)
            .onAppear {
                if reduceMotion {
                    shown = true
                } else {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.56)) {
                        shown = true
                    }
                }
            }
    }
}

/// Пиксельные искры на экране итога: золотые при победе, пепельные при поражении.
private struct FoolResultBurst: View {
    let won: Bool
    let animated: Bool

    var body: some View {
        Group {
            if animated {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    Canvas { context, size in
                        draw(&context, size: size, t: timeline.date.timeIntervalSinceReferenceDate)
                    }
                }
            } else {
                Canvas { context, size in
                    draw(&context, size: size, t: 0)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func draw(_ context: inout GraphicsContext, size: CGSize, t: Double) {
        let w = max(size.width, 1)
        let h = max(size.height, 1)
        for i in 0..<26 {
            let seed = Double(i) * 12.9898
            let r1 = fract(sin(seed + 78.233) * 43758.5453)
            let r2 = fract(sin(seed + 156.466) * 24634.6345)
            let r3 = fract(sin(seed + 234.699) * 14375.854)
            let phase = (t * (0.05 + r2 * 0.09) + r3).truncatingRemainder(dividingBy: 1)
            let x = CGFloat(r1) * w + CGFloat(sin(t * 0.8 + Double(i))) * 10
            let y = won ? h * (1 - phase) : h * phase
            let pixel = CGFloat(1.4 + r3 * 2.4)
            let color = i % 3 == 0 ? Color.inkAmberHi : (i % 3 == 1 ? Color.inkAmber : Color.inkRedBright)
            let flicker = 0.7 + 0.3 * sin(t * 4 + Double(i))
            let alpha = (won ? (0.22 + 0.55 * (1 - phase)) : 0.24) * flicker
            context.fill(
                Path(CGRect(x: x, y: y, width: pixel, height: pixel)),
                with: .color(color.opacity(alpha))
            )
        }
    }

    private func fract(_ value: Double) -> Double {
        value - floor(value)
    }
}

// MARK: - Экран «Дурак»

struct FoolView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var selectedCardID: String?
    @State private var now = Date()
    @State private var callout: FoolCallout?
    private let timer = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            RadialGradient(colors: [Color.inkRed.opacity(0.16), .clear],
                           center: .top, startRadius: 20, endRadius: 420)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            content
        }
        .preferredColorScheme(.dark)
        .onReceive(timer) { date in
            now = date
            _ = game.foolEnsureDaily(now: date)
            if let match = game.foolMatch, !match.finished {
                game.foolTick(now: date)
            }
        }
        .onAppear {
            now = Date()
            _ = game.foolEnsureDaily(now: now)
            if game.foolMatch != nil, game.foolMatch?.finished == false {
                game.foolResume(now: now)
            }
        }
        .onChange(of: game.foolMatch?.id) { _, _ in
            selectedCardID = nil
            callout = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                showCalloutForCurrentEvent()
            }
        }
        .onChange(of: game.foolMatch?.lastEventSeq) { _, _ in
            selectedCardID = nil
            showCalloutForCurrentEvent()
        }
    }

    private func showCalloutForCurrentEvent() {
        guard let match = game.foolMatch, !match.finished else {
            callout = nil
            return
        }
        let text: String
        let tint: Color
        switch match.lastEvent {
        case "deal": text = "РАЗДАЧА"; tint = .inkBone
        case "attack": text = "АТАКА"; tint = .inkAmber
        case "aiAttack": text = "СОПЕРНИК АТАКУЕТ"; tint = .inkRedBright
        case "beat": text = "БИТО!"; tint = .inkAmberHi
        case "aiBeat": text = "СОПЕРНИК ПОБИЛ"; tint = .inkAmberHi
        case "transfer": text = "ПЕРЕВОД!"; tint = .inkAmber
        case "take": text = "ВЗЯЛ КАРТЫ"; tint = .inkRedBright
        case "aiTake": text = "СОПЕРНИК ВЗЯЛ"; tint = .inkAmberHi
        case "pass": text = "ПАС"; tint = .inkBone
        case "aiPass": text = "СОПЕРНИК ПАС"; tint = .inkBone
        default:
            callout = nil
            return
        }
        let badge = FoolCallout(text: text, tint: tint)
        withAnimation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.62)) {
            callout = badge
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            if callout?.id == badge.id {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.22)) {
                    callout = nil
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let match = game.foolMatch {
            if match.finished {
                resultScreen(match)
            } else {
                tableScreen(match)
            }
        } else {
            selectionScreen
        }
    }

    // MARK: Заголовок

    private func header(title: String, subtitle: String) -> some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.pixel(14, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                Text(subtitle)
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 4)
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .frame(width: 34, height: 34)
                    .background(Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.65), lineWidth: 1.5))
                    .contentShape(Rectangle())
            }
            .buttonStyle(PixelPressStyle())
            .accessibilityLabel("Закрыть")
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 6)
    }

    private var statsPanel: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                statTile(title: "ПОБЕД", value: "\(game.foolProfile.wins)", tint: .inkAmberHi)
                statTile(title: "ПОРАЖЕНИЙ", value: "\(game.foolProfile.losses)", tint: .inkRedBright)
                statTile(title: "СЕРИЯ", value: "\(game.foolProfile.streak)", tint: game.foolProfile.streak > 0 ? .inkAmberHi : .inkDim)
                statTile(title: "РЕКОРД", value: "\(game.foolProfile.bestStreak)", tint: .inkAmber)
            }
        }
        .padding(10)
        .pixelPanel(border: .inkAmber.opacity(0.55))
    }

    private func statTile(title: String, value: String, tint: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.pixel(14, weight: .heavy))
                .foregroundColor(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.pixel(7, weight: .heavy))
                .foregroundColor(.inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(Color.inkPanelHi.opacity(0.65))
        .cornerRadius(UIStyle.smallRadius)
    }

    // MARK: Выбор соперника

    private var selectionScreen: some View {
        FoolLobbyScreen(now: now, onClose: { dismiss() })
    }

    private var selectionScreenLegacy: some View {
        VStack(spacing: 0) {
            header(title: "ДУРАК", subtitle: "ПОДКИДНОЙ ДУРАК · 36 КАРТ · 6 НА РУКЕ")
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    statsPanel
                    dailyChallengePanel
                    rulesPanel
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        ForEach(FoolCharacter.all) { character in
                            characterCard(character)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }
            startButton
        }
    }

    @ViewBuilder
    private var dailyChallengePanel: some View {
        if let daily = game.foolDaily {
            let character = FoolCharacter.def(daily.opponentID) ?? FoolCharacter.all[0]
            let rule = daily.ruleDef
            let countdown = foolCountdownText(game.foolDailySecondsRemaining(now: now))
            if daily.completed {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.pixel(11))
                            .foregroundColor(.inkAmberHi)
                        Text("ВЫЗОВ ДНЯ ПРОЙДЕН")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Spacer(minLength: 0)
                        Text(daily.dateKey)
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkDim)
                    }
                    Text("Результат: победа · \(character.name) · \(rule.title.lowercased())")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                    Text("Новый вызов через: \(countdown)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .pixelPanel(border: .inkAmber.opacity(0.55))
            } else {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .font(.pixel(11))
                            .foregroundColor(.inkAmberHi)
                        Text("ВЫЗОВ ДНЯ")
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Spacer(minLength: 0)
                        Text(daily.dateKey)
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkDim)
                    }
                    HStack(alignment: .top, spacing: 9) {
                        FoolPortraitArt(character: character, size: 54)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Соперник: \(character.name)")
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .lineLimit(2)
                                .minimumScaleFactor(0.75)
                            HStack(spacing: 5) {
                                Image(systemName: rule.symbol)
                                    .font(.pixel(9))
                                    .foregroundColor(.inkAmber)
                                Text(rule.title)
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.65)
                            }
                            Text(rule.desc)
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    HStack(spacing: 6) {
                        Text("Награда ×2: \(game.foolDailyRewardPreview(daily).text)")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Spacer(minLength: 0)
                        if daily.result == "lose" {
                            Text("Прошлая попытка: поражение")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(.inkRedBright)
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                        }
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "timer")
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                        Text("Новый вызов через: \(countdown)")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    Button {
                        selectedCardID = nil
                        now = Date()
                        if game.foolStartDailyChallenge(now: now) {
                            if game.hapticsOn { Haptics.tapBeat() }
                        }
                    } label: {
                        Text("ПРИНЯТЬ ВЫЗОВ")
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.inkRed)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.85), lineWidth: 2))
                    }
                    .buttonStyle(PixelPressStyle())
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .pixelPanel(border: .inkAmber.opacity(0.85))
            }
        }
    }

    private var rulesPanel: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "suit.spade.fill")
                    .font(.pixel(10))
                    .foregroundColor(.inkAmberHi)
                Text("ПРАВИЛА СТОЛА")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkBone)
            }
            Text("Козырь — нижняя карта колоды. Бей старшей картой той же масти или козырем. Подкидывай карты в масть стола — не больше шести на столе и не больше, чем карт у защищающегося. Переводи атаку картой того же достоинства, пока стол не побит. Кто первым остался без карт — победил. На каждый ход даётся 30 секунд.")
                .font(.pixel(8))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkPurple.opacity(0.55))
    }

    private func characterCard(_ character: FoolCharacter) -> some View {
        let selected = game.foolProfile.selectedOpponentID == character.id
        let reward = game.foolRewardPreview(character: character, streak: 0)
        let wins = game.foolProfile.winsByOpponent[character.id] ?? 0
        return Button {
            selectedCardID = nil
            game.foolSetOpponent(character.id)
            if game.hapticsOn { Haptics.tapBeat() }
        } label: {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    FoolPortraitArt(character: character, size: 50)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(character.name)
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                        Text(character.title)
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkAmberHi.opacity(0.9))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        Text(character.style.title.uppercased())
                            .font(.pixel(7, weight: .heavy))
                            .foregroundColor(.inkDim)
                    }
                    Spacer(minLength: 0)
                }
                Text(character.bio)
                    .font(.pixel(8))
                    .foregroundColor(.inkDim.opacity(0.9))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                Text("Награда: \(reward.text)")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                let skins = CharacterCatalog.durakSkins(for: character.id)
                let currentSkin = game.durakSkin(for: character.id)
                HStack(spacing: 4) {
                    ForEach(skins) { skin in
                        let isSelected = skin.id == currentSkin.id
                        Button {
                            game.setDurakSkin(opponentID: character.id, skinID: skin.id)
                        } label: {
                            Text("СКИН \(skin.variant + 1)")
                                .font(.pixel(7, weight: .heavy))
                                .foregroundColor(isSelected ? .inkBone : .inkDim)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                                .background(isSelected ? Color.inkRed : Color.inkPanelHi)
                                .cornerRadius(4)
                                .overlay(RoundedRectangle(cornerRadius: 4)
                                    .stroke(isSelected ? Color.inkAmberHi : Color.inkPurple.opacity(0.5),
                                            lineWidth: isSelected ? 1.5 : 1))
                        }
                        .buttonStyle(PixelPressStyle())
                        .accessibilityLabel("Скин \(skin.name)")
                    }
                }
                if wins > 0 {
                    Text("Побед против: \(wins)")
                        .font(.pixel(7, weight: .heavy))
                        .foregroundColor(.inkDim)
                }
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Color.inkRed.opacity(0.42) : Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(selected ? Color.inkAmberHi : Color.inkPurple.opacity(0.55), lineWidth: selected ? 2 : 1.5)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var startButton: some View {
        let character = FoolCharacter.def(game.foolProfile.selectedOpponentID) ?? FoolCharacter.all[0]
        let preview = game.foolRewardPreview(character: character)
        return VStack(spacing: 6) {
            Button {
                selectedCardID = nil
                var id = game.foolProfile.selectedOpponentID
                if FoolCharacter.def(id) == nil { id = FoolCharacter.all[0].id }
                game.foolStartMatch(opponentID: id)
                now = Date()
                if game.hapticsOn { Haptics.tapBeat() }
            } label: {
                Text("СЕСТЬ ЗА СТОЛ · \(character.name.uppercased())")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.inkRed)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.85), lineWidth: 2))
                    .contentShape(Rectangle())
            }
            .buttonStyle(PixelPressStyle())
            Text("Награда за победу: \(preview.text) · серия побед повышает ставку")
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(.inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
        .padding(.bottom, 12)
        .background(Color.inkBackground.opacity(0.92))
    }

    // MARK: Стол

    private func tableScreen(_ match: FoolMatch) -> some View {
        FoolTableScreen(match: match, now: now, onClose: { dismiss() })
    }

    private func tableScreenLegacy(_ match: FoolMatch) -> some View {
        let character = FoolCharacter.def(match.opponentID) ?? FoolCharacter.all[0]
        let validIDs = game.foolValidCardIDs()
        let canBeat = game.foolCanBeat(selectedCardID)
        let canAdd = game.foolCanAdd(selectedCardID)
        let canTransfer = game.foolCanTransfer(selectedCardID)
        let dailyRule = match.dailyRule.flatMap(FoolDailyRule.init(rawValue:))
        let isDaily = match.isDailyChallenge == true
        let title = isDaily
            ? "ДУРАК · ВЫЗОВ ДНЯ"
            : "ДУРАК · \(character.name.uppercased())"
        let trumpLine = match.effectiveTrump == nil ? "без козырей" : "козырь \(match.trump.glyph)"
        let subtitle = isDaily
            ? "\(dailyRule?.title ?? "ОСОБЫЙ ВЫЗОВ") · ×2 · \(trumpLine)"
            : "Подкидной · \(trumpLine) · колода \(match.deck.count)"
        return VStack(spacing: 0) {
            header(title: title, subtitle: subtitle)
            opponentPanel(match, character: character)
            tableArea(match)
                .padding(.horizontal, 12)
                .padding(.top, 4)
            statusStrip(match)
                .padding(.horizontal, 12)
                .padding(.top, 6)
            actionBar(match, canBeat: canBeat, canAdd: canAdd, canTransfer: canTransfer)
                .padding(.horizontal, 12)
                .padding(.top, 6)
            Spacer(minLength: 2)
            handArea(match, validIDs: validIDs)
            footerBar(match, character: character)
        }
        .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: match.lastEventSeq)
        .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: match.playerHand)
        .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: match.table)
    }

    private func opponentPanel(_ match: FoolMatch, character: FoolCharacter) -> some View {
        let line = match.opponentLine.isEmpty
            ? (character.greetings.randomElement() ?? "")
            : match.opponentLine
        let backCount = min(8, max(1, match.aiHand.count))
        return HStack(alignment: .top, spacing: 9) {
            FoolPortraitArt(character: character, size: 48)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    Text(character.name)
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    PixelBadge(text: character.style.title.uppercased(), color: .inkAmber)
                    Spacer(minLength: 2)
                    HStack(spacing: -9) {
                        ForEach(0..<backCount, id: \.self) { index in
                            FoolCardView(card: FoolCard(suit: .spades, rank: 6), faceUp: false, width: 16)
                                .rotationEffect(.degrees(Double(index) * 3.2 - Double(backCount - 1) * 1.6))
                                .offset(y: CGFloat(abs(Double(index) - Double(backCount - 1) / 2)) * 1.1)
                                .zIndex(Double(index))
                        }
                    }
                    Text("\(match.aiHand.count)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.inkPanelHi)
                        .cornerRadius(4)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.inkAmber.opacity(0.45), lineWidth: 1))
                }
                Text(line)
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.95))
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.inkBackground.opacity(0.55))
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.3), lineWidth: 1))
                    .id(line)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: -4)), removal: .opacity))
            }
        }
        .padding(8)
        .background(Color.inkPanel.opacity(0.82))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.55), lineWidth: 1.5))
        .animation(reduceMotion ? nil : .easeOut(duration: 0.22), value: line)
        .padding(.horizontal, 12)
        .padding(.bottom, 2)
    }

    private func tableArea(_ match: FoolMatch) -> some View {
        VStack(spacing: 6) {
            HStack(alignment: .center, spacing: 8) {
                deckView(match)
                trumpView(match)
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 4) {
                    Text(game.foolRoleText(match))
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(roleTint(match))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.inkPanelHi.opacity(0.9))
                        .cornerRadius(4)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(roleTint(match).opacity(0.55), lineWidth: 1))
                    turnIndicator(match)
                }
            }
            if let remaining = game.foolRemainingSeconds(now: now) {
                FoolTurnBar(remaining: remaining, total: Int(GameState.foolTurnSeconds))
            }
            ZStack {
                FoolTableSurface()
                if match.table.isEmpty {
                    VStack(spacing: 5) {
                        Image(systemName: "suit.spade.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.inkDim.opacity(0.35))
                        Text("ОТБОЙНАЯ ЗОНА")
                            .font(.pixel(8, weight: .heavy))
                            .tracking(1.4)
                            .foregroundColor(.inkDim.opacity(0.65))
                    }
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 64), spacing: 4)], spacing: 4) {
                        ForEach(match.table) { slot in
                            tableSlotView(slot, trump: match.trump)
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.6).combined(with: .opacity).combined(with: .offset(y: 16)),
                                    removal: .scale(scale: 0.75).combined(with: .opacity)
                                ))
                        }
                    }
                    .padding(7)
                }
                if let callout {
                    FoolCalloutView(callout: callout)
                        .transition(.scale(scale: 1.35).combined(with: .opacity))
                        .id(callout.id)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 132)
            .animation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.7), value: callout)
        }
        .frame(maxWidth: .infinity)
    }

    private func roleTint(_ match: FoolMatch) -> Color {
        if match.turnIsPlayer { return .inkAmberHi }
        return .inkDim
    }

    private func deckView(_ match: FoolMatch) -> some View {
        VStack(spacing: 2) {
            ZStack {
                if match.deck.isEmpty {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.inkDim.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .frame(width: 34, height: 48)
                } else {
                    let layers = min(4, max(1, match.deck.count / 6 + 1))
                    ForEach(0..<layers, id: \.self) { index in
                        FoolCardView(card: FoolCard(suit: .spades, rank: 6), faceUp: false, width: 34)
                            .offset(x: CGFloat(index) * 2.2, y: CGFloat(-index) * 1.8)
                            .shadow(color: Color.black.opacity(0.4), radius: 1, x: 0, y: 1)
                    }
                }
            }
            .frame(width: 48, height: 54)
            Text("Колода: \(match.deck.count)")
                .font(.pixel(7, weight: .heavy))
                .foregroundColor(.inkDim)
                .lineLimit(1)
        }
    }

    private func trumpView(_ match: FoolMatch) -> some View {
        VStack(spacing: 2) {
            if match.noTrump == true {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.inkPanelHi)
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.inkDim.opacity(0.65), lineWidth: 1.5)
                    Image(systemName: "nosign")
                        .font(.pixel(14))
                        .foregroundColor(.inkBone)
                }
                .frame(width: 34, height: 48)
                Text("Без козырей")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(.inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            } else if let trumpCard = match.deck.last {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.inkPanelHi.opacity(0.55))
                        .frame(width: 38, height: 52)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.inkAmber.opacity(0.35), lineWidth: 1)
                        )
                    FoolCardView(card: trumpCard, faceUp: true, width: 34)
                        .rotationEffect(.degrees(90))
                        .shadow(color: Color.inkAmber.opacity(0.48), radius: 4)
                }
                .frame(width: 52, height: 54)
                Text("Козырь \(match.trump.glyph)")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(1)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.inkPanelHi)
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.inkAmber.opacity(0.75), lineWidth: 1.5)
                    Image(systemName: match.trump.symbolName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(match.trump.isRed ? .inkRedBright : .inkBone)
                }
                .frame(width: 34, height: 48)
                .shadow(color: Color.inkAmber.opacity(0.35), radius: 4)
                Text("Козырь \(match.trump.glyph)")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private func turnIndicator(_ match: FoolMatch) -> some View {
        if let remaining = game.foolRemainingSeconds(now: now) {
            let urgent = remaining <= 5
            HStack(spacing: 4) {
                Image(systemName: "timer")
                    .font(.pixel(9))
                Text("\(remaining)с")
                    .font(.pixel(11, weight: .heavy))
            }
            .foregroundColor(urgent ? .inkRedBright : .inkAmberHi)
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(Color.inkPanelHi)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke((urgent ? Color.inkRedBright : Color.inkAmber).opacity(0.65), lineWidth: 1))
            .accessibilityLabel("Осталось \(remaining) секунд на ход")
        }
    }

    private func tableSlotView(_ slot: FoolTableSlot, trump: FoolSuit) -> some View {
        ZStack(alignment: .topLeading) {
            FoolCardView(card: slot.attack, faceUp: true, width: 46)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            if let defense = slot.defense {
                FoolCardView(card: defense, faceUp: true, width: 46)
                    .rotationEffect(.degrees(4))
                    .offset(x: 15, y: 10)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .frame(width: 64, height: 78, alignment: .topLeading)
    }

    private func actionBar(_ match: FoolMatch, canBeat: Bool, canAdd: Bool, canTransfer: Bool) -> some View {
        Group {
            if match.turnIsPlayer {
                if match.attackerIsPlayer {
                    HStack(spacing: 8) {
                        FoolActionButton(title: match.table.isEmpty ? "ВЫЛОЖИТЬ КАРТУ" : "ПОДКИНУТЬ",
                                         enabled: canAdd, base: .inkRed) {
                            guard let id = selectedCardID else { return }
                            performAdd(id)
                        }
                        FoolActionButton(title: "ПАС", enabled: game.foolCanPass,
                                         base: .inkPurple.opacity(0.9)) {
                            if game.foolPlayerPass(now: Date()) { resetAfterAction() }
                        }
                    }
                } else {
                    HStack(spacing: 6) {
                        FoolActionButton(title: "БИТЬ", enabled: canBeat, base: .inkRed) {
                            guard let id = selectedCardID else { return }
                            performBeat(id)
                        }
                        FoolActionButton(title: "ПЕРЕВЕСТИ", enabled: canTransfer,
                                         base: .inkAmber.opacity(0.88)) {
                            guard let id = selectedCardID else { return }
                            performTransfer(id)
                        }
                        FoolActionButton(title: "ВЗЯТЬ", enabled: game.foolCanTake,
                                         base: .inkPurple.opacity(0.9)) {
                            if game.foolPlayerTake(now: Date()) { resetAfterAction() }
                        }
                    }
                }
            } else {
                HStack(spacing: 6) {
                    Image(systemName: "ellipsis.bubble.fill")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    if reduceMotion {
                        Text(game.foolRoleText(match))
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    } else {
                        TimelineView(.periodic(from: .now, by: 0.35)) { timeline in
                            let dots = String(repeating: ".", count: Int(timeline.date.timeIntervalSinceReferenceDate * 2.85) % 3 + 1)
                            Text(game.foolRoleText(match) + dots)
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkDim)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 11)
                .frame(maxWidth: .infinity)
                .background(Color.inkPanel.opacity(0.65))
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(Color.inkPurple.opacity(0.35), lineWidth: 1))
            }
        }
    }

    private func performBeat(_ id: String) {
        if game.foolPlayerBeat(id, now: Date()) { resetAfterAction() }
    }

    private func performAdd(_ id: String) {
        if game.foolPlayerAdd(id, now: Date()) { resetAfterAction() }
    }

    private func performTransfer(_ id: String) {
        if game.foolPlayerTransfer(id, now: Date()) { resetAfterAction() }
    }

    private func resetAfterAction() {
        selectedCardID = nil
        now = Date()
    }

    private func statusText(_ match: FoolMatch) -> String {
        if match.turnIsPlayer {
            if match.attackerIsPlayer {
                if match.table.isEmpty {
                    return "Выбери карту и выложи её на стол"
                }
                if match.playerHand.isEmpty { return "Карт нет — нажми «Пас»" }
                return "Соперник отбился: подкинь карту в масть или нажми «Пас»"
            }
            let pending = match.table.filter { $0.defense == nil }.count
            if pending > 1 { return "Побей все карты, переведи атаку или возьми" }
            return "Побей карту, переведи атаку или возьми"
        }
        return match.attackerIsPlayer ? "Соперник думает, чем отбиться…" : "Соперник выбирает карту для атаки…"
    }

    private func selectionHint(_ match: FoolMatch, canBeat: Bool, canAdd: Bool, canTransfer: Bool) -> String? {
        guard match.turnIsPlayer, let id = selectedCardID,
              let card = match.playerHand.first(where: { $0.id == id }) else { return nil }
        let title = "\(card.rankLabel)\(card.suit.glyph)"
        if canBeat { return "Выбрано: \(title) · нажми «БИТЬ» или тапни карту ещё раз" }
        if canTransfer { return "Выбрано: \(title) · можно перевести атаку" }
        if canAdd { return "Выбрано: \(title) · нажми «\(match.table.isEmpty ? "ВЫЛОЖИТЬ КАРТУ" : "ПОДКИНУТЬ")» или тапни ещё раз" }
        return "Выбрано: \(title)"
    }

    private func statusStrip(_ match: FoolMatch) -> some View {
        let hint = selectionHint(match, canBeat: game.foolCanBeat(selectedCardID),
                                 canAdd: game.foolCanAdd(selectedCardID),
                                 canTransfer: game.foolCanTransfer(selectedCardID))
        let event = game.foolLastEventText(match)
        return VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Image(systemName: match.turnIsPlayer ? "hand.tap.fill" : "ellipsis.bubble.fill")
                    .font(.pixel(9))
                    .foregroundColor(match.turnIsPlayer ? .inkAmberHi : .inkDim)
                Text(hint ?? statusText(match))
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(hint != nil ? .inkAmberHi : (match.turnIsPlayer ? .inkBone : .inkDim))
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
                Spacer(minLength: 0)
            }
            if let event, event != hint {
                HStack(spacing: 4) {
                    Text("ХОД:")
                        .font(.pixel(7, weight: .heavy))
                        .foregroundColor(.inkDim.opacity(0.8))
                    Text(event)
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkAmber.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(Color.inkPanel.opacity(0.75))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.4), lineWidth: 1))
    }

    private func handArea(_ match: FoolMatch, validIDs: Set<String>) -> some View {
        let trumpCount = match.effectiveTrump.map { trump in
            match.playerHand.filter { $0.suit == trump }.count
        } ?? 0
        let cardWidth: CGFloat = match.playerHand.count <= 4 ? 56 : (match.playerHand.count <= 6 ? 51 : 45)
        return VStack(spacing: 2) {
            HStack(spacing: 5) {
                Text("ТВОЯ РУКА")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(.inkDim)
                Text("\(match.playerHand.count)")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Color.inkPanelHi.opacity(0.8))
                    .cornerRadius(3)
                if trumpCount > 0, let trump = match.effectiveTrump {
                    HStack(spacing: 2) {
                        Image(systemName: trump.symbolName)
                            .font(.system(size: 9, weight: .bold))
                        Text("\(trumpCount)")
                            .font(.pixel(8, weight: .heavy))
                    }
                    .foregroundColor(.inkAmber)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Color.inkPanelHi.opacity(0.8))
                    .cornerRadius(3)
                    .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.inkAmber.opacity(0.45), lineWidth: 1))
                }
                Spacer(minLength: 0)
                if match.turnIsPlayer, !validIDs.isEmpty {
                    Text("тап — выбрать · ещё тап — сыграть")
                        .font(.pixel(7, weight: .heavy))
                        .foregroundColor(.inkDim.opacity(0.85))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .padding(.horizontal, 14)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(match.playerHand) { card in
                        let playable = match.turnIsPlayer && validIDs.contains(card.id)
                        Button {
                            guard match.turnIsPlayer, !match.finished, playable else { return }
                            if selectedCardID == card.id {
                                if match.attackerIsPlayer {
                                    performAdd(card.id)
                                } else if game.foolCanBeat(card.id) {
                                    performBeat(card.id)
                                } else if game.foolCanTransfer(card.id) {
                                    performTransfer(card.id)
                                }
                            } else {
                                selectedCardID = card.id
                                if game.hapticsOn { Haptics.tapBeat() }
                            }
                        } label: {
                            FoolCardView(
                                card: card,
                                faceUp: true,
                                width: cardWidth,
                                isPlayable: playable,
                                isSelected: selectedCardID == card.id,
                                dimmed: match.turnIsPlayer && !playable
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(!match.turnIsPlayer)
                        .accessibilityLabel("\(card.rankLabel) \(card.suit.title)")
                        .accessibilityHint(playable ? "Нажмите, чтобы выбрать, затем ещё раз, чтобы сыграть" : "")
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.85)),
                            removal: .scale(scale: 0.7).combined(with: .opacity)
                        ))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 5)
                .padding(.bottom, 3)
                .frame(maxWidth: .infinity, alignment: match.playerHand.count <= 6 ? .center : .leading)
            }
            .frame(height: 90)
        }
    }

    private func footerBar(_ match: FoolMatch, character: FoolCharacter) -> some View {
        let preview = game.foolMatchRewardPreview(match)
        return HStack(spacing: 10) {
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.pixel(9))
                    .foregroundColor(game.foolProfile.streak > 0 ? .inkAmberHi : .inkDim)
                Text("Серия: \(game.foolProfile.streak) · рекорд \(game.foolProfile.bestStreak)")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(game.foolProfile.streak > 0 ? .inkAmberHi : .inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
            Text("Награда: \(preview.text)")
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(.inkAmber)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .padding(.horizontal, 14)
        .padding(.top, 2)
        .padding(.bottom, 8)
    }

    // MARK: Итог партии

    private func resultScreen(_ match: FoolMatch) -> some View {
        let character = FoolCharacter.def(match.opponentID) ?? FoolCharacter.all[0]
        let won = match.playerWon == true
        return ZStack {
            FoolTableBackdrop()
                .ignoresSafeArea()
            FoolResultBurst(won: won, animated: !reduceMotion)
                .ignoresSafeArea()
                .opacity(0.85)
            VStack(spacing: 0) {
                header(title: won ? "ДУРАК · ПОБЕДА" : "ДУРАК · ПОРАЖЕНИЕ",
                       subtitle: "СОПЕРНИК: \(character.name.uppercased())")
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        FoolResultTitle(won: won, reduceMotion: reduceMotion)
                        FoolPortraitArt(character: character, size: 96)
                        Text("\(character.name) · \(character.title)")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkDim)
                        Text(match.opponentLine)
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(Color.inkPanel)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.4), lineWidth: 1.5))
                        HStack(spacing: 8) {
                            statTile(title: "ПОБЕД ПОДРЯД", value: "\(game.foolProfile.streak)",
                                     tint: game.foolProfile.streak > 0 ? .inkAmberHi : .inkDim)
                            statTile(title: "ПОБИТО КАРТ", value: "\(match.playerBeats)", tint: .inkAmber)
                        }
                        VStack(spacing: 6) {
                            if match.isDailyChallenge == true, let rule = match.dailyRule.flatMap(FoolDailyRule.init(rawValue:)) {
                                Text("ВЫЗОВ ДНЯ · \(rule.title) · НАГРАДА ×2")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(.inkAmber)
                                    .multilineTextAlignment(.center)
                            }
                            if won, let reward = match.lastRewardText {
                                Text("Награда: \(reward)")
                                    .font(.pixel(13, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            } else if won {
                                Text("Награда: \(game.foolRewardPreview(character: character).text)")
                                    .font(.pixel(13, weight: .heavy))
                                    .foregroundColor(.inkAmberHi)
                            } else {
                                Text("Серия побед прервана. Тьма ждёт реванша.")
                                    .font(.pixel(10, weight: .heavy))
                                    .foregroundColor(.inkRedBright)
                            }
                            Text("Серия: \(game.foolProfile.streak) · рекорд: \(game.foolProfile.bestStreak) · побед: \(game.foolProfile.wins) · поражений: \(game.foolProfile.losses)")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkDim)
                                .multilineTextAlignment(.center)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .pixelPanel(border: won ? .inkAmber.opacity(0.65) : .inkPurple.opacity(0.6))
                        Button {
                            selectedCardID = nil
                            let canRetryDaily = match.isDailyChallenge == true && !won && game.foolDaily?.completed != true
                            if canRetryDaily {
                                _ = game.foolStartDailyChallenge()
                            } else {
                                game.foolStartMatch(opponentID: match.opponentID)
                            }
                            now = Date()
                        } label: {
                            Text(match.isDailyChallenge == true && !won && game.foolDaily?.completed != true ? "ПОВТОРИТЬ ВЫЗОВ" : "ЕЩЁ РАЗ")
                                .font(.pixel(12, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.inkRed)
                                .cornerRadius(UIStyle.smallRadius)
                                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.8), lineWidth: 2))
                        }
                        .buttonStyle(PixelPressStyle())
                        Button {
                            selectedCardID = nil
                            game.foolClearFinishedMatch()
                        } label: {
                            Text("К СОПЕРНИКАМ")
                                .font(.pixel(11, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(Color.inkPanelHi)
                                .cornerRadius(UIStyle.smallRadius)
                                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.65), lineWidth: 1.5))
                        }
                        .buttonStyle(PixelPressStyle())
                    }
                    .padding(14)
                }
            }
            FoolFrameMarks()
        }
    }
}
