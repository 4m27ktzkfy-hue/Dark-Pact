import SwiftUI

// MARK: - Полноэкранный пиксельный стол «Дурака»

/// Игровой стол в духе мобильных «Дураков»: оппонент сверху, колода и козырь
/// на боковой стойке, карты боя по центру, рука веером снизу с перетаскиванием.
struct FoolTableScreen: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let match: FoolMatch
    let now: Date
    let onClose: () -> Void

    @State private var selectedCardID: String?
    @State private var dragCardID: String?
    @State private var dragTranslation: CGSize = .zero
    @State private var dragOverTable = false
    @State private var callout: FoolTableEventCallout?
    @State private var handDealt = false
    @State private var coachHintVisible = true
    @State private var lastEventSeq = 0
    @State private var showHelp = false
    @State private var suggestedCardID: String?
    @State private var suggestedDockAction: String?
    @State private var hintMessage: String?
    @State private var hintToken = UUID()

    private var character: FoolCharacter {
        FoolCharacter.def(match.opponentID) ?? FoolCharacter.all[0]
    }

    private var roleTint: Color {
        match.turnIsPlayer ? .inkAmberHi : .inkDim
    }

    var body: some View {
        GeometryReader { geo in
            let compact = geo.size.height < 720
            ZStack {
                FoolTableBackdrop()
                VStack(spacing: 0) {
                    topHUD(compact: compact)
                        .padding(.horizontal, 14)
                        .padding(.top, 6)
                    opponentStrip(compact: compact)
                        .padding(.horizontal, 10)
                        .padding(.top, 4)
                    centralZone(compact: compact)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    bottomZone(width: geo.size.width, compact: compact)
                        .frame(height: compact ? 186 : 212)
                }
                FoolFrameMarks()
                if let callout {
                    FoolTableCalloutBanner(callout: callout)
                        .transition(.scale(scale: 1.3).combined(with: .opacity))
                        .id(callout.id)
                        .offset(y: -36)
                        .allowsHitTesting(false)
                }
                if showHelp {
                    FoolHelpOverlay(onClose: {
                        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
                            showHelp = false
                        }
                    })
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    .zIndex(200)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .animation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.7), value: callout)
        }
        .onAppear {
            lastEventSeq = match.lastEventSeq
            startDealAnimation()
            scheduleCoachHintHide()
            if match.lastEvent == "deal" {
                let badge = FoolTableEventCallout(text: "РАЗДАЧА", tint: .inkBone)
                callout = badge
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    if callout?.id == badge.id {
                        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.22)) {
                            callout = nil
                        }
                    }
                }
            }
        }
        .onChange(of: match.id) { _, _ in
            selectedCardID = nil
            dragCardID = nil
            dragTranslation = .zero
            dragOverTable = false
            callout = nil
            showHelp = false
            suggestedCardID = nil
            suggestedDockAction = nil
            hintMessage = nil
            lastEventSeq = match.lastEventSeq
            startDealAnimation()
        }
        .onChange(of: match.lastEventSeq) { _, newValue in
            guard newValue != lastEventSeq else { return }
            lastEventSeq = newValue
            selectedCardID = nil
            suggestedCardID = nil
            suggestedDockAction = nil
            hintMessage = nil
            showCallout(for: match)
        }
    }

    // MARK: Анимации и подсказки

    private func startDealAnimation() {
        guard !reduceMotion else {
            handDealt = true
            return
        }
        handDealt = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.spring(response: 0.44, dampingFraction: 0.82)) {
                handDealt = true
            }
        }
    }

    private func scheduleCoachHintHide() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.6) {
            if coachHintVisible {
                withAnimation(.easeOut(duration: 0.5)) {
                    coachHintVisible = false
                }
            }
        }
    }

    private func dismissCoachHint() {
        if coachHintVisible {
            withAnimation(.easeOut(duration: 0.3)) {
                coachHintVisible = false
            }
        }
    }

    private func showCallout(for match: FoolMatch) {
        guard !match.finished else {
            callout = nil
            return
        }
        let text: String
        let tint: Color
        switch match.lastEvent {
        case "attack": text = "АТАКА"; tint = .inkAmber
        case "aiAttack": text = "СОПЕРНИК АТАКУЕТ"; tint = .inkRedBright
        case "beat": text = "БИТО!"; tint = .inkAmberHi
        case "aiBeat": text = "СОПЕРНИК ПОБИЛ"; tint = .inkAmberHi
        case "transfer": text = "ПЕРЕВОД!"; tint = .inkAmber
        case "take": text = "ВЗЯЛ КАРТЫ"; tint = .inkRedBright
        case "aiTake": text = "СОПЕРНИК ВЗЯЛ"; tint = .inkAmberHi
        case "pass": text = "БИТО"; tint = .inkBone
        case "aiPass": text = "СОПЕРНИК ПАС"; tint = .inkBone
        default:
            callout = nil
            return
        }
        let badge = FoolTableEventCallout(text: text, tint: tint)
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

    // MARK: Верхняя HUD-строка

    private func topHUD(compact: Bool) -> some View {
        let isDaily = match.isDailyChallenge == true
        let rule = match.dailyRule.flatMap(FoolDailyRule.init(rawValue:))
        return HStack(spacing: 8) {
            HStack(spacing: 5) {
                Text(isDaily ? "ВЫЗОВ ДНЯ" : "ДУРАК · ПОДКИДНОЙ")
                    .font(.pixel(7, weight: .heavy))
                    .tracking(1.5)
                    .foregroundColor(.inkBone.opacity(0.55))
                    .lineLimit(1)
                if isDaily, let rule {
                    Text("· \(rule.title)")
                        .font(.pixel(7, weight: .heavy))
                        .tracking(1.1)
                        .foregroundColor(.inkAmber)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }
            }
            Spacer(minLength: 4)
            Text("СЕРИЯ \(game.foolProfile.streak)")
                .font(.pixel(7, weight: .heavy))
                .tracking(1.2)
                .foregroundColor(game.foolProfile.streak > 0 ? .inkAmberHi : .inkDim)
            hudIconButton(systemName: "lightbulb.fill",
                          tint: match.turnIsPlayer ? .inkAmberHi : .inkDim,
                          label: "Подсказать ход") {
                suggestMove()
            }
            .disabled(!match.turnIsPlayer)
            hudIconButton(systemName: "questionmark", tint: .inkBone, label: "Как играть") {
                dismissCoachHint()
                withAnimation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.8)) {
                    showHelp = true
                }
            }
            hudIconButton(systemName: "xmark", tint: .inkBone, label: "Закрыть") {
                onClose()
            }
        }
    }

    private func hudIconButton(systemName: String, tint: Color, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 11, weight: .heavy))
                .foregroundColor(tint)
                .frame(width: 31, height: 31)
                .background(Color.inkBackground.opacity(0.65))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.inkAmber.opacity(0.55), lineWidth: 1.5)
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .contentShape(Rectangle())
        }
        .buttonStyle(FoolDockPressStyle())
        .accessibilityLabel(label)
    }

    // MARK: Противник

    private func opponentStrip(compact: Bool) -> some View {
        let line = match.opponentLine.isEmpty
            ? (character.greetings.randomElement() ?? "")
            : match.opponentLine
        let portraitSize: CGFloat = compact ? 40 : 46
        let backCount = min(8, match.aiHand.count)
        return VStack(spacing: 5) {
            HStack(alignment: .center, spacing: 8) {
                FoolPortraitArt(character: character, size: portraitSize)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Text(character.name)
                            .font(.pixel(compact ? 10 : 11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.68)
                        PixelBadge(text: character.style.title.uppercased(), color: .inkAmber)
                    }
                    Text(character.title.uppercased())
                        .font(.pixel(6.5, weight: .heavy))
                        .tracking(1.0)
                        .foregroundColor(.inkDim.opacity(0.85))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 2)
                HStack(spacing: 5) {
                    if backCount > 0 {
                        HStack(spacing: -10) {
                            ForEach(0..<backCount, id: \.self) { index in
                                let mid = Double(backCount - 1) / 2
                                FoolCardView(card: FoolCard(suit: .spades, rank: 6), faceUp: false, width: 18)
                                    .rotationEffect(.degrees((Double(index) - mid) * 3.6))
                                    .offset(y: CGFloat(abs(Double(index) - mid)) * 1.3)
                                    .zIndex(Double(index))
                            }
                        }
                    }
                    Text("\(match.aiHand.count)")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .frame(minWidth: 23, minHeight: 23)
                        .background(Color.inkBackground.opacity(0.7))
                        .overlay(Circle().stroke(Color.inkAmber.opacity(0.55), lineWidth: 1))
                        .clipShape(Circle())
                }
            }
            Text(line)
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(.inkAmberHi.opacity(0.92))
                .lineLimit(2)
                .minimumScaleFactor(0.72)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Color.inkBackground.opacity(0.45))
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(Color.inkAmber.opacity(0.22), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 7))
                .id(line)
                .transition(.opacity.combined(with: .offset(y: -3)))
        }
        .padding(8)
        .background(Color.inkBackground.opacity(0.42))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.6), lineWidth: 2))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.inkAmber.opacity(0.28), lineWidth: 1)
                .padding(2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.4), radius: 0, x: 0, y: 2)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.22), value: line)
    }

    // MARK: Центр: роли, таймер, колода и стол

    private func centralZone(compact: Bool) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 8) {
                Text(game.foolRoleText(match))
                    .font(.pixel(8, weight: .heavy))
                    .tracking(0.8)
                    .foregroundColor(roleTint)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.inkBackground.opacity(0.55))
                    .overlay(Capsule().stroke(roleTint.opacity(0.55), lineWidth: 1))
                    .clipShape(Capsule())
                if let remaining = game.foolRemainingSeconds(now: now) {
                    HStack(spacing: 4) {
                        Image(systemName: "timer")
                            .font(.system(size: 9, weight: .bold))
                        Text("\(remaining)с")
                            .font(.pixel(10, weight: .heavy))
                    }
                    .foregroundColor(remaining <= 5 ? .inkRedBright : .inkAmberHi)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.inkBackground.opacity(0.55))
                    .overlay(
                        Capsule().stroke((remaining <= 5 ? Color.inkRedBright : Color.inkAmber).opacity(0.55), lineWidth: 1)
                    )
                    .clipShape(Capsule())
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            if let remaining = game.foolRemainingSeconds(now: now) {
                FoolTableTimerBar(remaining: remaining, total: Int(GameState.foolTurnSeconds))
                    .padding(.horizontal, 12)
            }
            GeometryReader { geo in
                let railW: CGFloat = compact ? 48 : 54
                let fieldW = max(160, geo.size.width - railW - 28)
                HStack(alignment: .top, spacing: 8) {
                    tableRail(compact: compact)
                        .frame(width: railW)
                    playField(width: fieldW, height: geo.size.height, compact: compact)
                }
                .padding(.horizontal, 10)
                .padding(.top, 2)
            }
        }
    }

    private func tableRail(compact: Bool) -> some View {
        let backW: CGFloat = compact ? 34 : 38
        let trumpW: CGFloat = compact ? 28 : 32
        return VStack(spacing: 3) {
            ZStack {
                if match.deck.isEmpty {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.inkBone.opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .frame(width: backW, height: backW * 1.45)
                } else {
                    let layers = min(4, max(1, match.deck.count / 6 + 1))
                    ForEach(0..<layers, id: \.self) { index in
                        FoolCardView(card: FoolCard(suit: .spades, rank: 6), faceUp: false, width: backW)
                            .offset(x: CGFloat(index) * 1.7, y: CGFloat(-index) * 1.4)
                    }
                }
            }
            .frame(width: backW + 10, height: backW * 1.45 + 8)
            Text("\(match.deck.count)")
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(.inkBone)
                .contentTransition(.numericText())
            Text("КОЛОДА")
                .font(.pixel(6, weight: .heavy))
                .tracking(0.8)
                .foregroundColor(.inkDim.opacity(0.85))
                .lineLimit(1)
            Rectangle()
                .fill(Color.inkAmber.opacity(0.22))
                .frame(width: 24, height: 1)
                .padding(.vertical, 3)
            trumpBadge(width: trumpW)
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private func trumpBadge(width: CGFloat) -> some View {
        if match.noTrump == true {
            VStack(spacing: 2) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.inkBackground.opacity(0.6))
                    Image(systemName: "nosign")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.inkDim)
                }
                .frame(width: width + 6, height: width + 6)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.inkDim.opacity(0.4), lineWidth: 1))
                Text("БЕЗ КОЗЫРЯ")
                    .font(.pixel(6, weight: .heavy))
                    .tracking(0.6)
                    .foregroundColor(.inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
        } else if let card = match.deck.last {
            VStack(spacing: 2) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.inkBackground.opacity(0.45))
                    FoolCardView(card: card, faceUp: true, width: width)
                        .rotationEffect(.degrees(90))
                        .shadow(color: Color.inkAmber.opacity(0.5), radius: 4)
                }
                .frame(width: width * 1.6, height: width * 1.6)
                Text("КОЗЫРЬ \(match.trump.glyph)")
                    .font(.pixel(6.5, weight: .heavy))
                    .tracking(0.6)
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
        } else {
            VStack(spacing: 2) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.inkBackground.opacity(0.55))
                    Image(systemName: match.trump.symbolName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(match.trump.isRed ? .inkRedBright : .inkBone)
                }
                .frame(width: width + 8, height: width + 8)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.inkAmber.opacity(0.5), lineWidth: 1))
                Text("КОЗЫРЬ \(match.trump.glyph)")
                    .font(.pixel(6.5, weight: .heavy))
                    .tracking(0.6)
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
        }
    }

    private func isSelectedPlayable() -> Bool {
        guard match.turnIsPlayer, let id = selectedCardID else { return false }
        if match.attackerIsPlayer { return game.foolCanAdd(id) }
        return game.foolCanBeat(id) || game.foolCanTransfer(id)
    }

    private func playField(width: CGFloat, height: CGFloat, compact: Bool) -> some View {
        let selectedPlayable = isSelectedPlayable()
        let dropActive = dragOverTable || selectedPlayable
        let maxByWidth = (width - 24 - 12) / 3 - 22
        let maxByHeight = (height - 26 - 4) / 2 / 1.45 - 10
        let cardW = max(38, min(54, min(maxByWidth, maxByHeight)))
        return ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.black.opacity(0.24))
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)
                context.clip(to: Path(roundedRect: rect.insetBy(dx: 2, dy: 2), cornerRadius: 9))
                var lattice = Path()
                let step: CGFloat = 22
                var offset: CGFloat = -size.height
                while offset < size.width {
                    lattice.move(to: CGPoint(x: offset, y: size.height))
                    lattice.addLine(to: CGPoint(x: offset + size.height, y: 0))
                    lattice.move(to: CGPoint(x: offset + size.height, y: size.height))
                    lattice.addLine(to: CGPoint(x: offset, y: 0))
                    offset += step
                }
                context.stroke(lattice, with: .color(Color.inkAmber.opacity(0.05)), lineWidth: 1)
                let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                    (9, 9, 1, 1), (size.width - 9, 9, -1, 1),
                    (9, size.height - 9, 1, -1), (size.width - 9, size.height - 9, -1, -1),
                ]
                for corner in corners {
                    var mark = Path()
                    mark.move(to: CGPoint(x: corner.0 + corner.2 * 10, y: corner.1))
                    mark.addLine(to: CGPoint(x: corner.0, y: corner.1))
                    mark.addLine(to: CGPoint(x: corner.0, y: corner.1 + corner.3 * 10))
                    context.stroke(mark, with: .color(Color.inkAmber.opacity(0.26)), lineWidth: 1)
                }
            }
            RadialGradient(colors: [Color.inkRed.opacity(dropActive ? 0.24 : 0.12), .clear],
                           center: .center, startRadius: 10,
                           endRadius: max(width, height) * 0.56)
            if match.table.isEmpty {
                VStack(spacing: 5) {
                    Image(systemName: "suit.spade.fill")
                        .font(.system(size: compact ? 20 : 24, weight: .bold))
                        .foregroundColor(.inkBone.opacity(0.16))
                    Text("СТОЛ")
                        .font(.pixel(8, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(.inkBone.opacity(0.28))
                }
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 3), spacing: 4) {
                    ForEach(match.table) { slot in
                        tableSlot(slot, cardWidth: cardW)
                            .frame(maxWidth: .infinity)
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.55).combined(with: .opacity).combined(with: .offset(y: 14)),
                                removal: .scale(scale: 0.72).combined(with: .opacity)
                            ))
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.black.opacity(0.7), lineWidth: 2))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(dropActive ? Color.inkAmberHi.opacity(0.9) : Color.inkAmber.opacity(0.24),
                        lineWidth: dropActive ? 2 : 1)
                .padding(2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.inkPurple.opacity(0.28), lineWidth: 1)
                .padding(4)
        )
        .shadow(color: dropActive ? Color.inkAmber.opacity(0.35) : Color.black.opacity(0.35),
                radius: dropActive ? 8 : 0, x: 0, y: 3)
        .contentShape(Rectangle())
        .onTapGesture { playSelectedOnTable() }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: dropActive)
    }

    private func tableSlot(_ slot: FoolTableSlot, cardWidth: CGFloat) -> some View {
        let defenseOffset = cardWidth * 0.28
        let slotW = cardWidth + defenseOffset + 6
        let slotH = cardWidth * 1.45 + defenseOffset + 4
        return ZStack(alignment: .topLeading) {
            FoolCardView(card: slot.attack, faceUp: true, width: cardWidth)
            if let defense = slot.defense {
                FoolCardView(card: defense, faceUp: true, width: cardWidth)
                    .rotationEffect(.degrees(4))
                    .offset(x: defenseOffset, y: defenseOffset * 0.8)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .frame(width: slotW, height: slotH, alignment: .topLeading)
    }

    // MARK: Нижняя зона: статус, кнопки, рука

    private func bottomZone(width: CGFloat, compact: Bool) -> some View {
        let dockH: CGFloat = compact ? 38 : 42
        let statusH: CGFloat = 16
        let footerH: CGFloat = 12
        let spacing: CGFloat = compact ? 3 : 4
        let handH = max(78, (compact ? 186 : 212) - dockH - statusH - footerH - spacing * 3 - 4)
        return VStack(spacing: spacing) {
            statusLine(compact: compact)
                .frame(height: statusH)
            actionDock(compact: compact)
                .frame(height: dockH)
            footerMicroRow(match: match)
                .frame(height: footerH)
            handFan(match: match, validIDs: game.foolValidCardIDs(), width: width, height: handH, compact: compact)
                .frame(height: handH)
        }
        .padding(.bottom, 4)
    }

    private func statusText() -> String {
        if match.turnIsPlayer {
            if match.attackerIsPlayer {
                if match.table.isEmpty { return "Выложи карту на стол" }
                if match.playerHand.isEmpty { return "Карт нет — жми «Бито»" }
                if game.foolCanPass { return "Соперник отбился: подкинь карту или жми «Бито»" }
                if match.table.allSatisfy({ $0.defense != nil }) { return "Подкинь карту в масть или жми «Бито»" }
                return "Соперник отбивается"
            }
            let pending = match.table.filter { $0.defense == nil }.count
            return pending > 1 ? "Побей все карты, переведи или возьми" : "Побей карту, переведи или возьми"
        }
        return match.attackerIsPlayer ? "Соперник думает, чем отбиться" : "Соперник выбирает карту для атаки"
    }

    private func statusLine(compact: Bool) -> some View {
        let coach: String? = {
            if dragOverTable, dragCardID != nil { return "Отпусти карту — сыграть" }
            if let hintMessage { return hintMessage }
            guard coachHintVisible, match.turnIsPlayer else { return nil }
            if match.attackerIsPlayer {
                return match.table.isEmpty ? "Потяни карту на стол или тапни по ней" : "Потяни карту вверх, чтобы подкинуть"
            }
            return "Потяни карту вверх, чтобы побить, или выбери её"
        }()
        return HStack(spacing: 5) {
            Image(systemName: match.turnIsPlayer ? "hand.tap.fill" : "ellipsis.bubble.fill")
                .font(.system(size: 9, weight: .bold))
            Text(coach ?? statusText())
                .font(.pixel(compact ? 7.5 : 8, weight: .heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.62)
        }
        .foregroundColor(coach != nil ? .inkAmberHi : (match.turnIsPlayer ? .inkBone.opacity(0.9) : .inkDim))
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func actionDock(compact: Bool) -> some View {
        if match.turnIsPlayer {
            HStack(spacing: 7) {
                if match.attackerIsPlayer {
                    if selectedCardID != nil {
                        let canAdd = game.foolCanAdd(selectedCardID)
                        FoolDockButton(title: match.table.isEmpty ? "ВЫЛОЖИТЬ" : "ПОДКИНУТЬ",
                                       symbol: "arrow.up.doc.fill",
                                       enabled: canAdd,
                                       base: .inkRed,
                                       height: compact ? 34 : 38,
                                       highlighted: suggestedDockAction == "add") {
                            guard let id = selectedCardID else { return }
                            playCard(id)
                        }
                    }
                    FoolDockButton(title: "БИТО",
                                   symbol: "checkmark.seal.fill",
                                   enabled: game.foolCanPass,
                                   base: .inkAmber.opacity(0.9),
                                   height: compact ? 34 : 38,
                                   highlighted: suggestedDockAction == "pass") {
                        if game.foolPlayerPass(now: Date()) { resetAfterAction() }
                    }
                } else {
                    let canBeat = game.foolCanBeat(selectedCardID)
                    let canTransfer = game.foolCanTransfer(selectedCardID)
                    FoolDockButton(title: "БИТЬ",
                                   symbol: "shield.lefthalf.filled",
                                   enabled: canBeat,
                                   base: .inkRed,
                                   height: compact ? 34 : 38,
                                   highlighted: suggestedDockAction == "beat") {
                        guard let id = selectedCardID else { return }
                        playCard(id)
                    }
                    if match.table.allSatisfy({ $0.defense == nil }) {
                        FoolDockButton(title: "ПЕРЕВОД",
                                       symbol: "arrow.left.arrow.right",
                                       enabled: canTransfer,
                                       base: .inkAmber.opacity(0.9),
                                       height: compact ? 34 : 38,
                                       highlighted: suggestedDockAction == "transfer") {
                            guard let id = selectedCardID else { return }
                            playCard(id)
                        }
                    }
                    FoolDockButton(title: "ВЗЯТЬ",
                                   symbol: "hand.raised.fill",
                                   enabled: game.foolCanTake,
                                   base: .inkPurple.opacity(0.95),
                                   height: compact ? 34 : 38,
                                   highlighted: suggestedDockAction == "take") {
                        if game.foolPlayerTake(now: Date()) { resetAfterAction() }
                    }
                }
            }
            .padding(.horizontal, 14)
        } else {
            TimelineView(.periodic(from: .now, by: 0.35)) { timeline in
                let dots = reduceMotion
                    ? "…"
                    : String(repeating: ".", count: Int(timeline.date.timeIntervalSinceReferenceDate * 2.85) % 3 + 1)
                HStack(spacing: 6) {
                    Image(systemName: "ellipsis.bubble.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.inkDim)
                    Text(game.foolRoleText(match) + dots)
                        .font(.pixel(compact ? 8 : 9, weight: .heavy))
                        .foregroundColor(.inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, 12)
                .frame(height: compact ? 30 : 34)
                .background(Color.inkBackground.opacity(0.45))
                .overlay(Capsule().stroke(Color.inkPurple.opacity(0.4), lineWidth: 1))
                .clipShape(Capsule())
            }
        }
    }

    private func footerMicroRow(match: FoolMatch) -> some View {
        let preview = game.foolMatchRewardPreview(match)
        let trumpText = match.noTrump == true ? "БЕЗ КОЗЫРЯ" : "КОЗЫРЬ \(match.trump.glyph)"
        return HStack(spacing: 8) {
            Text("РУКА \(match.playerHand.count) · \(trumpText)")
                .font(.pixel(6.5, weight: .heavy))
                .tracking(1.0)
                .foregroundColor(.inkBone.opacity(0.45))
                .lineLimit(1)
                .minimumScaleFactor(0.68)
            Spacer(minLength: 4)
            Text("НАГРАДА \(preview.text.uppercased())")
                .font(.pixel(6.5, weight: .heavy))
                .tracking(0.8)
                .foregroundColor(.inkAmber.opacity(0.55))
                .lineLimit(1)
                .minimumScaleFactor(0.64)
        }
        .padding(.horizontal, 14)
    }

    private func handFan(match: FoolMatch, validIDs: Set<String>, width: CGFloat, height: CGFloat, compact: Bool) -> some View {
        let cards = match.playerHand
        let count = cards.count
        let scale: CGFloat = compact ? 0.9 : 1
        let baseW: CGFloat = count <= 4 ? 66 : (count <= 6 ? 58 : (count <= 8 ? 51 : 44))
        let cardW = baseW * scale
        let cardH = cardW * 1.45
        let sidePad: CGFloat = 12
        let usable = max(1, width - sidePad * 2 - cardW)
        let step = count > 1 ? min(cardW * 0.78, usable / CGFloat(count - 1)) : 0
        return ZStack {
            if cards.isEmpty {
                Text("НЕТ КАРТ")
                    .font(.pixel(8, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(.inkDim.opacity(0.7))
            } else {
                ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                    let playable = match.turnIsPlayer && validIDs.contains(card.id)
                    let selected = selectedCardID == card.id
                    let dragging = dragCardID == card.id
                    let offsetIndex = CGFloat(index) - CGFloat(count - 1) / 2
                    let mid = max(1, CGFloat(count - 1) / 2)
                    let norm = count > 1 ? offsetIndex / mid : 0
                    let baseX = width / 2 + offsetIndex * step
                    let baseY = height - cardH / 2 - 4 + abs(norm) * abs(norm) * 10
                    let x = baseX + (dragging ? dragTranslation.width * 0.55 : 0)
                    let y = baseY
                        + (selected ? (dragging ? 0 : -15) : (playable ? -5 : 0))
                        + (dragging ? dragTranslation.height * 0.8 : 0)
                    let rotation = Double(norm) * 4.0 * (dragging ? 0.35 : 1)
                    let reveal = handDealt || reduceMotion
                    FoolCardView(card: card,
                                 faceUp: true,
                                 width: cardW,
                                 isPlayable: playable && !selected,
                                 isSelected: selected && !dragging,
                                 dimmed: match.turnIsPlayer && !playable)
                        .rotationEffect(.degrees(rotation))
                        .scaleEffect(dragging ? 1.06 : 1)
                        .position(x: x, y: y + (reveal ? 0 : 110))
                        .opacity(reveal ? 1 : 0)
                        .zIndex(selected || dragging ? 100 + Double(index) : Double(index))
                        .animation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.78), value: selectedCardID)
                        .animation(reduceMotion ? nil : .spring(response: 0.36, dampingFraction: 0.8), value: match.playerHand)
                        .animation(
                            reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.82).delay(Double(index) * 0.035),
                            value: handDealt
                        )
                        .contentShape(Rectangle())
                        .onTapGesture { handleCardTap(card, playable: playable) }
                        .gesture(
                            DragGesture(minimumDistance: 8)
                                .onChanged { value in
                                    guard playable, match.turnIsPlayer else { return }
                                    if dragCardID != card.id {
                                        dragCardID = card.id
                                        selectedCardID = card.id
                                        suggestedCardID = nil
                                        suggestedDockAction = nil
                                        hintMessage = nil
                                        dismissCoachHint()
                                        if game.hapticsOn { Haptics.tapBeat() }
                                    }
                                    dragTranslation = value.translation
                                    dragOverTable = value.translation.height < -40
                                }
                                .onEnded { value in
                                    let flickedUp = value.predictedEndTranslation.height < -118
                                    let shouldPlay = playable && (value.translation.height < -52 || flickedUp)
                                    dragCardID = nil
                                    dragTranslation = .zero
                                    dragOverTable = false
                                    if shouldPlay {
                                        playCard(card.id)
                                    }
                                }
                        )
                        .accessibilityLabel("\(card.rankLabel) \(card.suit.title)")
                        .accessibilityAddTraits(.isButton)
                        .accessibilityHint(playable
                            ? "Нажмите, чтобы выбрать, затем ещё раз, чтобы сыграть, или потяните карту вверх"
                            : "")
                        .accessibilityAction {
                            handleCardTap(card, playable: playable)
                        }
                }
            }
        }
        .frame(width: width, height: height)
    }

    // MARK: Действия

    private func handleCardTap(_ card: FoolCard, playable: Bool) {
        guard !match.finished, match.turnIsPlayer else { return }
        guard playable else {
            flashHint("Эта карта сейчас не ходит")
            if game.hapticsOn { Haptics.warning() }
            return
        }
        dismissCoachHint()
        hintMessage = nil
        suggestedCardID = nil
        suggestedDockAction = nil
        if selectedCardID == card.id {
            playCard(card.id)
        } else {
            selectedCardID = card.id
            if game.hapticsOn { Haptics.tapBeat() }
        }
    }

    private func flashHint(_ text: String) {
        let token = UUID()
        hintToken = token
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) {
            hintMessage = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            if hintToken == token {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) {
                    hintMessage = nil
                }
            }
        }
    }

    // MARK: Подсказка хода

    private func suggestMove() {
        guard match.turnIsPlayer, !match.finished else { return }
        dismissCoachHint()
        suggestedCardID = nil
        suggestedDockAction = nil
        selectedCardID = nil
        if game.hapticsOn { Haptics.tapBeat() }
        let trump = match.effectiveTrump
        if match.attackerIsPlayer {
            let legalAdds = match.playerHand.filter { game.foolCanAdd($0.id) }
            if let pick = legalAdds.min(by: { $0.strength(trump: trump) < $1.strength(trump: trump) }) {
                withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.8)) {
                    selectedCardID = pick.id
                    suggestedCardID = pick.id
                    suggestedDockAction = "add"
                }
                flashHint("Подсказка: \(pick.rankLabel)\(pick.suit.glyph) — можно \(match.table.isEmpty ? "выложить" : "подкинуть")")
            } else if game.foolCanPass {
                suggestedDockAction = "pass"
                flashHint("Подсказка: нажми «Бито»")
            } else if match.playerHand.isEmpty {
                flashHint("Карт на руке нет")
            } else {
                flashHint("Сейчас нечего подкинуть")
            }
            return
        }
        if let pending = match.table.first(where: { $0.defense == nil }) {
            let beaters = match.playerHand.filter { $0.canBeat(pending.attack, trump: trump) }
            if let pick = beaters.min(by: { $0.strength(trump: trump) < $1.strength(trump: trump) }) {
                withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.8)) {
                    selectedCardID = pick.id
                    suggestedCardID = pick.id
                    suggestedDockAction = "beat"
                }
                flashHint("Подсказка: бей \(pick.rankLabel)\(pick.suit.glyph)")
                return
            }
            if let transfer = match.playerHand.first(where: { game.foolCanTransfer($0.id) }) {
                withAnimation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.8)) {
                    selectedCardID = transfer.id
                    suggestedCardID = transfer.id
                    suggestedDockAction = "transfer"
                }
                flashHint("Подсказка: переведи атаку \(transfer.rankLabel)\(transfer.suit.glyph)")
                return
            }
        }
        suggestedDockAction = "take"
        flashHint("Подсказка: возьми карты")
    }

    private func playSelectedOnTable() {
        guard match.turnIsPlayer, let id = selectedCardID else { return }
        dismissCoachHint()
        playCard(id)
    }

    private func playCard(_ cardID: String) {
        guard match.turnIsPlayer, !match.finished else { return }
        var acted = false
        if match.attackerIsPlayer {
            if game.foolCanAdd(cardID) {
                acted = game.foolPlayerAdd(cardID, now: Date())
            }
        } else if game.foolCanBeat(cardID) {
            acted = game.foolPlayerBeat(cardID, now: Date())
        } else if game.foolCanTransfer(cardID) {
            acted = game.foolPlayerTransfer(cardID, now: Date())
        }
        if acted {
            resetAfterAction()
        } else if game.hapticsOn {
            Haptics.warning()
        }
    }

    private func resetAfterAction() {
        selectedCardID = nil
        dragCardID = nil
        dragTranslation = .zero
        dragOverTable = false
        suggestedCardID = nil
        suggestedDockAction = nil
        hintMessage = nil
        hintToken = UUID()
        dismissCoachHint()
    }
}

// MARK: - Вспомогательные элементы стола

private struct FoolTableEventCallout: Equatable {
    let id = UUID()
    let text: String
    let tint: Color
}

private struct FoolTableCalloutBanner: View {
    let callout: FoolTableEventCallout

    var body: some View {
        Text(callout.text)
            .font(.pixel(21, weight: .heavy))
            .tracking(2)
            .foregroundColor(callout.tint)
            .shadow(color: Color.black.opacity(0.8), radius: 0, x: 0, y: 2)
            .shadow(color: callout.tint.opacity(0.55), radius: 9)
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .background(Color.inkBackground.opacity(0.8))
            .overlay(Rectangle().stroke(callout.tint.opacity(0.8), lineWidth: 1.5))
            .overlay(Rectangle().stroke(Color.black.opacity(0.6), lineWidth: 1).padding(2))
            .rotationEffect(.degrees(-4))
            .allowsHitTesting(false)
    }
}

/// Фон на весь экран: тёмное пиксельное сукно с решёткой, световым пятном и виньеткой.
struct FoolTableBackdrop: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                Color(red: 0.035, green: 0.018, blue: 0.04)
                RadialGradient(
                    colors: [
                        Color(red: 0.23, green: 0.065, blue: 0.13).opacity(0.88),
                        Color(red: 0.085, green: 0.032, blue: 0.075),
                        Color(red: 0.02, green: 0.012, blue: 0.03),
                    ],
                    center: UnitPoint(x: 0.5, y: 0.44),
                    startRadius: 16,
                    endRadius: max(w, h) * 0.74
                )
                Canvas { context, size in
                    var dark = Path()
                    var light = Path()
                    let step: CGFloat = 8
                    var row = 0
                    var y: CGFloat = 0
                    while y < size.height {
                        let depth = Double(y / max(size.height, 1))
                        var x: CGFloat = row % 2 == 0 ? 0 : step / 2
                        while x < size.width {
                            let hash = (Int(x / step) * 7 + row * 13) % 9
                            if hash == 0 {
                                light.addRect(CGRect(x: x, y: y, width: 2, height: 2))
                            } else if hash == 4 && depth > 0.4 {
                                dark.addRect(CGRect(x: x + 2, y: y + 3, width: 2, height: 2))
                            }
                            x += step * 2
                        }
                        y += step
                        row += 1
                    }
                    context.fill(dark, with: .color(Color.black.opacity(0.22)))
                    context.fill(light, with: .color(Color.white.opacity(0.04)))
                }
                RadialGradient(colors: [.clear, Color.black.opacity(0.58)],
                               center: .center,
                               startRadius: min(w, h) * 0.34,
                               endRadius: max(w, h) * 0.78)
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// Уголки-скобки и боковые насечки HUD поверх стола.
struct FoolFrameMarks: View {
    var body: some View {
        GeometryReader { _ in
            Canvas { context, size in
                let inset: CGFloat = 7
                let len: CGFloat = 13
                let color = Color.inkBone.opacity(0.20)
                let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                    (inset, inset, 1, 1),
                    (size.width - inset, inset, -1, 1),
                    (inset, size.height - inset, 1, -1),
                    (size.width - inset, size.height - inset, -1, -1),
                ]
                for corner in corners {
                    var path = Path()
                    path.move(to: CGPoint(x: corner.0 + corner.2 * len, y: corner.1))
                    path.addLine(to: CGPoint(x: corner.0, y: corner.1))
                    path.addLine(to: CGPoint(x: corner.0, y: corner.1 + corner.3 * len))
                    context.stroke(path, with: .color(color), lineWidth: 1)
                }
                let ticks = 12
                for index in 0..<ticks {
                    let y = size.height * (CGFloat(index) + 0.5) / CGFloat(ticks)
                    let long = index % 4 == 0
                    let width: CGFloat = long ? 6 : 3
                    var tick = Path()
                    tick.move(to: CGPoint(x: 0, y: y))
                    tick.addLine(to: CGPoint(x: width, y: y))
                    tick.move(to: CGPoint(x: size.width - width, y: y))
                    tick.addLine(to: CGPoint(x: size.width, y: y))
                    context.stroke(tick, with: .color(Color.inkBone.opacity(long ? 0.16 : 0.08)), lineWidth: 0.8)
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

private struct FoolTableTimerBar: View {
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
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}

private struct FoolDockButton: View {
    let title: String
    let symbol: String
    let enabled: Bool
    var base: Color = .inkRed
    var height: CGFloat = 38
    var highlighted: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .bold))
                Text(title)
                    .font(.pixel(11, weight: .heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.68)
            }
            .foregroundColor(enabled ? .inkBone : .inkDim.opacity(0.6))
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 11)
                        .fill(enabled ? base : Color.inkPanelHi.opacity(0.85))
                    RoundedRectangle(cornerRadius: 11)
                        .fill(
                            LinearGradient(colors: [Color.white.opacity(enabled ? 0.18 : 0.05),
                                                    .clear,
                                                    Color.black.opacity(0.24)],
                                           startPoint: .top, endPoint: .bottom)
                        )
                }
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .shadow(color: Color.black.opacity(enabled ? 0.5 : 0.25), radius: 0, x: 0, y: 3)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 11)
                    .stroke(enabled ? Color.inkAmber.opacity(0.85) : Color.inkPurple.opacity(0.4), lineWidth: 1.5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11)
                    .stroke(Color.black.opacity(0.35), lineWidth: 1)
                    .padding(2.4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11)
                    .stroke(Color.inkAmberHi.opacity(highlighted ? 1 : 0), lineWidth: 2.2)
                    .shadow(color: Color.inkAmber.opacity(highlighted ? 0.8 : 0), radius: highlighted ? 7 : 0)
            )
            .scaleEffect(highlighted ? 1.04 : 1)
            .animation(.easeInOut(duration: 0.2), value: highlighted)
            .contentShape(Rectangle())
        }
        .buttonStyle(FoolDockPressStyle())
        .disabled(!enabled)
        .frame(maxWidth: 150)
    }
}

struct FoolDockPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.955 : 1)
            .offset(y: configuration.isPressed ? 2 : 0)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.26, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// Памятка по управлению столом.
private struct FoolHelpOverlay: View {
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.66)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 6) {
                    Image(systemName: "suit.spade.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.inkAmberHi)
                    Text("КАК ИГРАТЬ")
                        .font(.pixel(12, weight: .heavy))
                        .tracking(1.4)
                        .foregroundColor(.inkBone)
                    Spacer(minLength: 0)
                }
                helpRow(icon: "arrow.up.circle.fill",
                        text: "Потяни карту вверх на стол — сыграешь её сразу. Быстрый жест тоже работает.")
                helpRow(icon: "hand.tap.fill",
                        text: "Тап по карте — выбрать, ещё тап или тап по столу — сыграть.")
                helpRow(icon: "arrow.up.doc.fill",
                        text: "В атаке подкидывай карты в масть стола и жми «Бито», когда закончишь.")
                helpRow(icon: "shield.lefthalf.filled",
                        text: "В защите бей старшей картой той же масти или козырем, переводи равным достоинством или бери карты.")
                helpRow(icon: "lightbulb.fill",
                        text: "Лампочка сверху подскажет ход, а «?» откроет эту памятку.")
                Button(action: onClose) {
                    Text("ПОНЯТНО")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(Color.inkRed)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.inkAmber.opacity(0.85), lineWidth: 1.5))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(FoolDockPressStyle())
                .padding(.top, 2)
            }
            .padding(14)
            .background(Color.inkBackground.opacity(0.96))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: Color.black.opacity(0.55), radius: 14, x: 0, y: 6)
            .padding(.horizontal, 24)
        }
    }

    private func helpRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.inkAmberHi)
                .frame(width: 18)
            Text(text)
                .font(.pixel(9))
                .foregroundColor(.inkBone.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
