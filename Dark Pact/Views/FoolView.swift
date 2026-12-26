import SwiftUI
import Combine

// MARK: - Пиксельный портрет чудака

struct FoolPortraitArt: View {
    let character: FoolCharacter
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.black.opacity(0.45))
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkAmber.opacity(0.75), lineWidth: 2)
            Canvas { context, canvasSize in
                let rows = character.portrait.count
                let cols = character.portrait.map(\.count).max() ?? 9
                guard rows > 0, cols > 0 else { return }
                let cell = min(canvasSize.width / CGFloat(cols), canvasSize.height / CGFloat(rows))
                let ox = (canvasSize.width - cell * CGFloat(cols)) / 2
                let oy = (canvasSize.height - cell * CGFloat(rows)) / 2
                for (y, row) in character.portrait.enumerated() {
                    for (x, ch) in row.enumerated() {
                        let color: Color?
                        switch ch {
                        case "s": color = Color.inkBone
                        case "h": color = Color.inkPurple
                        case "c": color = Color.inkRed
                        case "a": color = Color.inkAmberHi
                        case "e": color = Color.inkBackground
                        case "w": color = Color.white
                        default: color = nil
                        }
                        guard let color else { continue }
                        context.fill(
                            Path(CGRect(x: ox + CGFloat(x) * cell,
                                        y: oy + CGFloat(y) * cell,
                                        width: cell + 0.4,
                                        height: cell + 0.4)),
                            with: .color(color)
                        )
                    }
                }
            }
            .padding(size * 0.13)
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.45), radius: 4, x: 0, y: 2)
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

    private let paper = Color(red: 0.94, green: 0.90, blue: 0.80)
    private let redInk = Color(red: 0.72, green: 0.09, blue: 0.11)
    private let darkInk = Color(red: 0.12, green: 0.09, blue: 0.13)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5)
                .fill(faceUp ? paper : Color.inkRed)
            RoundedRectangle(cornerRadius: 5)
                .stroke(Color.black.opacity(0.85), lineWidth: 2)
            if faceUp {
                let suitColor = card.suit.isRed ? redInk : darkInk
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        VStack(spacing: 0) {
                            Text(card.rankLabel)
                                .font(.pixel(width * 0.27, weight: .heavy))
                                .foregroundColor(suitColor)
                            Image(systemName: card.suit.symbolName)
                                .font(.system(size: width * 0.16, weight: .bold))
                                .foregroundColor(suitColor)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.leading, width * 0.08)
                    .padding(.top, width * 0.07)
                    Spacer(minLength: 0)
                    Image(systemName: card.suit.symbolName)
                        .font(.system(size: width * 0.44, weight: .bold))
                        .foregroundColor(suitColor)
                    Spacer(minLength: 0)
                    HStack(spacing: 0) {
                        Spacer(minLength: 0)
                        VStack(spacing: 0) {
                            Text(card.rankLabel)
                                .font(.pixel(width * 0.27, weight: .heavy))
                                .foregroundColor(suitColor)
                            Image(systemName: card.suit.symbolName)
                                .font(.system(size: width * 0.16, weight: .bold))
                                .foregroundColor(suitColor)
                        }
                        .rotationEffect(.degrees(180))
                    }
                    .padding(.trailing, width * 0.08)
                    .padding(.bottom, width * 0.07)
                }
            } else {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.inkAmber.opacity(0.85), lineWidth: 1.5)
                    .padding(width * 0.12)
                Canvas { context, size in
                    let step = max(4, size.width / 5)
                    var y = step / 2
                    var row = 0
                    while y < size.height {
                        var x = row % 2 == 0 ? step / 2 : step
                        while x < size.width {
                            let rect = CGRect(x: x - 1, y: y - 1, width: 2.2, height: 2.2)
                            context.fill(Path(rect), with: .color(Color.inkAmberHi.opacity(0.75)))
                            x += step
                        }
                        y += step
                        row += 1
                    }
                }
                .padding(width * 0.16)
                Image(systemName: "suit.spade.fill")
                    .font(.system(size: width * 0.34, weight: .bold))
                    .foregroundColor(Color.inkBone.opacity(0.9))
                    .shadow(color: Color.black.opacity(0.6), radius: 2, x: 0, y: 1)
            }
        }
        .frame(width: width, height: width * 1.45)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(
                    isSelected ? Color.inkAmberHi : (isPlayable ? Color.inkAmber.opacity(0.9) : Color.clear),
                    lineWidth: isSelected ? 2.5 : 2
                )
                .padding(-1)
        )
        .shadow(color: isSelected ? Color.inkAmber.opacity(0.65) : Color.black.opacity(0.45),
                radius: isSelected ? 7 : 3, x: 0, y: isSelected ? 3 : 2)
        .scaleEffect(isSelected ? 1.07 : 1)
        .offset(y: isSelected ? -10 : (isPlayable ? -3 : 0))
        .opacity(dimmed ? 0.45 : 1)
        .animation(.easeOut(duration: 0.16), value: isSelected)
        .animation(.easeOut(duration: 0.16), value: isPlayable)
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
                .background(enabled ? base : Color.inkPanelHi)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(enabled ? Color.inkAmber.opacity(0.75) : Color.inkPurple.opacity(0.4), lineWidth: 1.5)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!enabled)
    }
}

// MARK: - Экран «Дурак»

struct FoolView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var selectedCardID: String?
    @State private var now = Date()
    private let timer = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ThemeBackgroundPattern(intensity: 0.10)
                .equatable()
                .ignoresSafeArea()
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
        .onChange(of: game.foolMatch?.id) { _, _ in selectedCardID = nil }
        .onChange(of: game.foolMatch?.lastEventSeq) { _, _ in selectedCardID = nil }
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
            Text("Козырь — нижняя карта колоды. Бей старшей картой той же масти или козырем. Подкидывай карты в масть стола. Переводи атаку картой того же достоинства. Кто первым остался без карт — победил. На каждый ход даётся 30 секунд.")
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
        let character = FoolCharacter.def(match.opponentID) ?? FoolCharacter.all[0]
        let validIDs = game.foolValidCardIDs()
        let canBeat = game.foolCanBeat(selectedCardID)
        let canAdd = game.foolCanAdd(selectedCardID)
        let canTransfer = game.foolCanTransfer(selectedCardID)
        let dailyRule = match.dailyRule.flatMap(FoolDailyRule.init(rawValue:))
        let isDaily = match.isDailyChallenge == true
        let title = isDaily
            ? "ДУРАК · ВЫЗОВ ДНЯ · \(character.name.uppercased())"
            : "ДУРАК · СОПЕРНИК: \(character.name.uppercased())"
        let trumpLine = match.effectiveTrump == nil ? "без козырей" : "козырь \(match.trump.glyph)"
        let subtitle = isDaily
            ? "\(dailyRule?.title ?? "ОСОБЫЙ ВЫЗОВ") · ×2 · \(trumpLine) · колода \(match.deck.count)"
            : "Подкидной · \(trumpLine) · колода \(match.deck.count)"
        return VStack(spacing: 0) {
            header(title: title, subtitle: subtitle)
            opponentPanel(match, character: character)
            HStack(alignment: .top, spacing: 8) {
                tableArea(match)
                actionColumn(match, canBeat: canBeat, canAdd: canAdd, canTransfer: canTransfer)
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)
            statusStrip(match)
                .padding(.horizontal, 12)
                .padding(.top, 6)
            Spacer(minLength: 4)
            handArea(match, validIDs: validIDs)
            footerBar(match, character: character)
        }
        .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: match.lastEventSeq)
        .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: match.playerHand)
        .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: match.table)
    }

    private func opponentPanel(_ match: FoolMatch, character: FoolCharacter) -> some View {
        VStack(spacing: 6) {
            HStack(alignment: .top, spacing: 10) {
                FoolPortraitArt(character: character, size: 62)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        Text(character.name)
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        PixelBadge(text: character.style.title.uppercased(), color: .inkAmber)
                    }
                    Text(match.opponentLine.isEmpty ? character.greetings.randomElement() ?? "" : match.opponentLine)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.95))
                        .lineLimit(3)
                        .minimumScaleFactor(0.75)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.inkBackground.opacity(0.55))
                        .cornerRadius(UIStyle.smallRadius)
                        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.35), lineWidth: 1))
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 6) {
                Text("КАРТЫ СОПЕРНИКА")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkDim)
                HStack(spacing: -9) {
                    ForEach(Array(match.aiHand.prefix(8).enumerated()), id: \.offset) { index, _ in
                        FoolCardView(card: FoolCard(suit: .spades, rank: 6), faceUp: false, width: 23)
                            .zIndex(Double(index))
                    }
                }
                Text("\(match.aiHand.count)")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Spacer(minLength: 0)
            }
        }
        .padding(10)
        .background(Color.inkPanel.opacity(0.82))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.55), lineWidth: 1.5))
        .padding(.horizontal, 12)
        .padding(.bottom, 4)
    }

    private func tableArea(_ match: FoolMatch) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                deckView(match)
                trumpView(match)
                Spacer(minLength: 0)
                turnIndicator(match)
            }
            ZStack {
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .fill(Color.black.opacity(0.30))
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(Color.inkPurple.opacity(0.45), lineWidth: 1.5)
                if match.table.isEmpty {
                    VStack(spacing: 4) {
                        Image(systemName: "rectangle.stack.fill")
                            .font(.pixel(16))
                            .foregroundColor(.inkDim.opacity(0.55))
                        Text("ОТБОЙНАЯ ЗОНА")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkDim.opacity(0.7))
                    }
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 58), spacing: 4)], spacing: 4) {
                        ForEach(match.table) { slot in
                            tableSlotView(slot, trump: match.trump)
                                .transition(.scale(scale: 0.65).combined(with: .opacity))
                        }
                    }
                    .padding(6)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 142)
        }
        .frame(maxWidth: .infinity)
    }

    private func deckView(_ match: FoolMatch) -> some View {
        VStack(spacing: 2) {
            ZStack {
                if match.deck.isEmpty {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.inkDim.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .frame(width: 34, height: 48)
                } else {
                    ForEach(0..<min(3, max(1, match.deck.count / 8 + 1)), id: \.self) { index in
                        FoolCardView(card: FoolCard(suit: .spades, rank: 6), faceUp: false, width: 34)
                            .offset(x: CGFloat(index) * 3, y: CGFloat(-index) * 2)
                    }
                }
            }
            .frame(width: 44, height: 54)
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
                FoolCardView(card: trumpCard, faceUp: true, width: 34)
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
            .padding(.vertical, 5)
            .background(Color.inkPanelHi)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke((urgent ? Color.inkRedBright : Color.inkAmber).opacity(0.65), lineWidth: 1))
            .accessibilityLabel("Осталось \(remaining) секунд на ход")
        } else if !match.finished {
            HStack(spacing: 4) {
                Image(systemName: "hourglass")
                    .font(.pixel(9))
                Text("Ходит соперник…")
                    .font(.pixel(8, weight: .heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundColor(.inkDim)
        }
    }

    private func tableSlotView(_ slot: FoolTableSlot, trump: FoolSuit) -> some View {
        ZStack(alignment: .topLeading) {
            FoolCardView(card: slot.attack, faceUp: true, width: 42)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            if let defense = slot.defense {
                FoolCardView(card: defense, faceUp: true, width: 42)
                    .rotationEffect(.degrees(4))
                    .offset(x: 14, y: 9)
                    .transition(.scale(scale: 0.65).combined(with: .opacity))
            }
        }
        .frame(width: 58, height: 68, alignment: .topLeading)
    }

    private func actionColumn(_ match: FoolMatch, canBeat: Bool, canAdd: Bool, canTransfer: Bool) -> some View {
        VStack(spacing: 6) {
            FoolActionButton(title: "БИТЬ", enabled: canBeat, base: .inkRed) {
                guard let id = selectedCardID else { return }
                if game.foolPlayerBeat(id, now: Date()) {
                    selectedCardID = nil
                    now = Date()
                }
            }
            if canTransfer {
                FoolActionButton(title: "ПЕРЕВЕСТИ", enabled: true, base: .inkAmber.opacity(0.88)) {
                    guard let id = selectedCardID else { return }
                    if game.foolPlayerTransfer(id, now: Date()) {
                        selectedCardID = nil
                        now = Date()
                    }
                }
            }
            FoolActionButton(title: "ПОДКИНУТЬ", enabled: canAdd, base: .inkRed) {
                guard let id = selectedCardID else { return }
                if game.foolPlayerAdd(id, now: Date()) {
                    selectedCardID = nil
                    now = Date()
                }
            }
            FoolActionButton(title: "ВЗЯТЬ", enabled: game.foolCanTake, base: .inkPurple.opacity(0.9)) {
                if game.foolPlayerTake(now: Date()) {
                    selectedCardID = nil
                    now = Date()
                }
            }
            FoolActionButton(title: "ПАС", enabled: game.foolCanPass, base: .inkPurple.opacity(0.9)) {
                if game.foolPlayerPass(now: Date()) {
                    selectedCardID = nil
                    now = Date()
                }
            }
        }
        .frame(width: 88)
    }

    private func statusText(_ match: FoolMatch) -> String {
        if match.turnIsPlayer {
            if match.attackerIsPlayer {
                if match.table.isEmpty {
                    return "Твой ход: выбери карту и нажми «Подкинуть»"
                }
                return match.playerHand.isEmpty ? "Карт нет — нажми «Пас»" : "Соперник отбился. Подкинь карту или нажми «Пас»"
            }
            let pending = match.table.filter { $0.defense == nil }.count
            if pending > 1 { return "Побей обе карты, переведи или возьми" }
            return "Твой ход: побей карту, переведи или возьми"
        }
        return match.attackerIsPlayer ? "Соперник отбивается…" : "Соперник атакует…"
    }

    private func statusStrip(_ match: FoolMatch) -> some View {
        HStack(spacing: 6) {
            Image(systemName: match.turnIsPlayer ? "hand.tap.fill" : "ellipsis.bubble.fill")
                .font(.pixel(9))
                .foregroundColor(match.turnIsPlayer ? .inkAmberHi : .inkDim)
            Text(statusText(match))
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(match.turnIsPlayer ? .inkBone : .inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(Color.inkPanel.opacity(0.75))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.4), lineWidth: 1))
    }

    private func handArea(_ match: FoolMatch, validIDs: Set<String>) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(match.playerHand) { card in
                    Button {
                        guard match.turnIsPlayer, !match.finished else { return }
                        selectedCardID = selectedCardID == card.id ? nil : card.id
                    } label: {
                        FoolCardView(
                            card: card,
                            faceUp: true,
                            width: 47,
                            isPlayable: match.turnIsPlayer && validIDs.contains(card.id),
                            isSelected: selectedCardID == card.id,
                            dimmed: match.turnIsPlayer && !validIDs.contains(card.id)
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(!match.turnIsPlayer)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity, alignment: match.playerHand.count <= 6 ? .center : .leading)
        }
        .frame(height: 92)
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
        return VStack(spacing: 0) {
            header(title: won ? "ДУРАК · ПОБЕДА" : "ДУРАК · ПОРАЖЕНИЕ",
                   subtitle: "СОПЕРНИК: \(character.name.uppercased())")
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    Text(won ? "ПОБЕДА" : "ПОРАЖЕНИЕ")
                        .font(.pixel(24, weight: .heavy))
                        .foregroundColor(won ? .inkAmberHi : .inkRedBright)
                        .shadow(color: (won ? Color.inkAmber : Color.inkRedBright).opacity(0.45), radius: 8)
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
    }
}
