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
                .fill(Color(red: 0.07, green: 0.055, blue: 0.095))
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(skin.variant == 1 ? Color.inkAmberHi.opacity(0.9)
                        : skin.variant == 2 ? Color.inkPurple.opacity(0.95)
                        : Color.inkAmber.opacity(0.75), lineWidth: 2)
            CharacterSpriteArt(kind: CharacterCatalog.durakSpriteKind(character.id),
                               hueDegrees: skin.hueDegrees, overlay: skin.overlay)
                .padding(size * 0.08)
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

// MARK: - Полоса времени хода

private struct FoolTurnBar: View {
    let remaining: Int
    let total: Int

    var body: some View {
        let fraction = max(0, min(1, Double(remaining) / Double(max(1, total))))
        let color: Color = remaining <= 5 ? .inkRedBright : .inkAmber
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.inkPanelHi)
                Capsule()
                    .fill(color)
                    .frame(width: max(2, geo.size.width * CGFloat(fraction)))
                    .animation(.linear(duration: 0.25), value: remaining)
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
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
                    HStack(spacing: -7) {
                        ForEach(0..<min(5, max(1, match.aiHand.count)), id: \.self) { index in
                            FoolCardView(card: FoolCard(suit: .spades, rank: 6), faceUp: false, width: 17)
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
            }
        }
        .padding(8)
        .background(Color.inkPanel.opacity(0.82))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.55), lineWidth: 1.5))
        .padding(.horizontal, 12)
        .padding(.bottom, 2)
    }

    private func tableArea(_ match: FoolMatch) -> some View {
        VStack(spacing: 6) {
            HStack(alignment: .center, spacing: 8) {
                deckView(match)
                trumpView(match)
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 3) {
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
            .frame(maxWidth: .infinity, minHeight: 124)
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
            .padding(.vertical, 4)
            .background(Color.inkPanelHi)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke((urgent ? Color.inkRedBright : Color.inkAmber).opacity(0.65), lineWidth: 1))
            .accessibilityLabel("Осталось \(remaining) секунд на ход")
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
                    Text(game.foolRoleText(match))
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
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
        VStack(spacing: 2) {
            HStack(spacing: 5) {
                Text("ТВОЯ РУКА")
                    .font(.pixel(7, weight: .heavy))
                    .foregroundColor(.inkDim)
                Text("\(match.playerHand.count)")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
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
                                width: 49,
                                isPlayable: playable,
                                isSelected: selectedCardID == card.id,
                                dimmed: match.turnIsPlayer && !playable
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(!match.turnIsPlayer)
                        .accessibilityLabel("\(card.rankLabel) \(card.suit.title)")
                        .accessibilityHint(playable ? "Нажмите, чтобы выбрать, затем ещё раз, чтобы сыграть" : "")
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 5)
                .padding(.bottom, 3)
                .frame(maxWidth: .infinity, alignment: match.playerHand.count <= 6 ? .center : .leading)
            }
            .frame(height: 88)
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
