import SwiftUI

/// Лобби «Дурака» в стиле мобильных карточных игр: выбранный соперник по центру,
/// быстрый выбор портретами, вызов дня, статистика и большая кнопка старта.
struct FoolLobbyScreen: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let now: Date
    let onClose: () -> Void

    @State private var rulesExpanded = false

    private var selectedCharacter: FoolCharacter {
        FoolCharacter.def(game.foolProfile.selectedOpponentID) ?? FoolCharacter.all[0]
    }

    var body: some View {
        let character = selectedCharacter
        let preview = game.foolRewardPreview(character: character, streak: 0)
        GeometryReader { geo in
            let compact = geo.size.height < 720
            ZStack {
                FoolTableBackdrop()
                VStack(spacing: 0) {
                    topBar
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: compact ? 8 : 10) {
                            statsStrip(compact: compact)
                            opponentStage(character: character, preview: preview, compact: compact)
                            dailyCard(compact: compact)
                            rulesCard(compact: compact)
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 4)
                        .padding(.bottom, 8)
                    }
                    startFooter(character: character, preview: preview)
                }
                FoolFrameMarks()
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    // MARK: Верхняя строка

    private var topBar: some View {
        HStack(spacing: 8) {
            Text("ДУРАК")
                .font(.pixel(13, weight: .heavy))
                .tracking(2)
                .foregroundColor(.inkAmberHi)
            Text("· КАРТОЧНЫЙ СТОЛ")
                .font(.pixel(7, weight: .heavy))
                .tracking(1.4)
                .foregroundColor(.inkDim.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 4)
            Text("ПОБЕД \(game.foolProfile.wins)")
                .font(.pixel(7, weight: .heavy))
                .tracking(1.2)
                .foregroundColor(.inkDim)
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .frame(width: 28, height: 28)
                    .background(Color.inkBackground.opacity(0.65))
                    .overlay(
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(Color.inkAmber.opacity(0.55), lineWidth: 1.5)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 7))
            }
            .buttonStyle(FoolDockPressStyle())
            .accessibilityLabel("Закрыть")
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: Статистика

    private func statsStrip(compact: Bool) -> some View {
        HStack(spacing: 6) {
            lobbyStat(title: "ПОБЕД", value: "\(game.foolProfile.wins)", tint: .inkAmberHi)
            lobbyStat(title: "ПОРАЖЕНИЙ", value: "\(game.foolProfile.losses)", tint: .inkRedBright)
            lobbyStat(title: "СЕРИЯ", value: "\(game.foolProfile.streak)",
                      tint: game.foolProfile.streak > 0 ? .inkAmberHi : .inkDim)
            lobbyStat(title: "РЕКОРД", value: "\(game.foolProfile.bestStreak)", tint: .inkAmber)
        }
    }

    private func lobbyStat(title: String, value: String, tint: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.pixel(15, weight: .heavy))
                .foregroundColor(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.pixel(6, weight: .heavy))
                .tracking(0.6)
                .foregroundColor(.inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity)
        .background(Color.inkBackground.opacity(0.45))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.55), lineWidth: 1.5))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.inkAmber.opacity(0.25), lineWidth: 1).padding(2))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: Соперник

    private func opponentStage(character: FoolCharacter, preview: FoolReward, compact: Bool) -> some View {
        let wins = game.foolProfile.winsByOpponent[character.id] ?? 0
        let skins = CharacterCatalog.durakSkins(for: character.id)
        let currentSkin = game.durakSkin(for: character.id)
        return VStack(spacing: 8) {
            HStack(alignment: .center, spacing: 4) {
                cycleButton(systemName: "chevron.left", delta: -1)
                VStack(spacing: 5) {
                    FoolPortraitArt(character: character, size: compact ? 78 : 94)
                        .shadow(color: Color.inkAmber.opacity(0.28), radius: 10, x: 0, y: 4)
                    Text(character.name)
                        .font(.pixel(compact ? 14 : 15, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    HStack(spacing: 5) {
                        Text(character.title.uppercased())
                            .font(.pixel(7, weight: .heavy))
                            .tracking(1.1)
                            .foregroundColor(.inkAmberHi.opacity(0.95))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        PixelBadge(text: character.style.title.uppercased(), color: .inkAmber)
                    }
                    Text(character.bio)
                        .font(.pixel(8))
                        .foregroundColor(.inkDim.opacity(0.92))
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 4)
                    HStack(spacing: 8) {
                        HStack(spacing: 4) {
                            Image(systemName: "gift.fill")
                                .font(.system(size: 9, weight: .bold))
                            Text("Награда: \(preview.text)")
                                .font(.pixel(8, weight: .heavy))
                        }
                        .foregroundColor(.inkAmber)
                        if wins > 0 {
                            Text("Побед против: \(wins)")
                                .font(.pixel(7, weight: .heavy))
                                .foregroundColor(.inkDim)
                        }
                    }
                    HStack(spacing: 5) {
                        ForEach(skins) { skin in
                            let chosen = skin.id == currentSkin.id
                            Button {
                                game.setDurakSkin(opponentID: character.id, skinID: skin.id)
                                if game.hapticsOn { Haptics.tapBeat() }
                            } label: {
                                Text("СКИН \(skin.variant + 1)")
                                    .font(.pixel(7, weight: .heavy))
                                    .foregroundColor(chosen ? .inkBone : .inkDim)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(chosen ? Color.inkRed.opacity(0.75) : Color.inkBackground.opacity(0.45))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5)
                                            .stroke(chosen ? Color.inkAmberHi : Color.inkPurple.opacity(0.4),
                                                    lineWidth: chosen ? 1.5 : 1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 5))
                            }
                            .buttonStyle(FoolDockPressStyle())
                            .accessibilityLabel("Скин \(skin.name)")
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                cycleButton(systemName: "chevron.right", delta: 1)
            }
            HStack(spacing: 5) {
                ForEach(FoolCharacter.all) { opponent in
                    let chosen = opponent.id == character.id
                    Button {
                        selectOpponent(opponent.id)
                    } label: {
                        VStack(spacing: 2) {
                            FoolPortraitArt(character: opponent, size: 32)
                            Text(shortName(opponent))
                                .font(.pixel(6, weight: .heavy))
                                .foregroundColor(chosen ? .inkAmberHi : .inkDim)
                                .lineLimit(1)
                                .minimumScaleFactor(0.55)
                        }
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity)
                        .background(chosen ? Color.inkRed.opacity(0.35) : Color.inkBackground.opacity(0.35))
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .stroke(chosen ? Color.inkAmberHi : Color.inkPurple.opacity(0.35),
                                        lineWidth: chosen ? 1.5 : 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                    }
                    .buttonStyle(FoolDockPressStyle())
                }
            }
        }
        .padding(10)
        .background(Color.inkBackground.opacity(0.42))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.black.opacity(0.65), lineWidth: 2))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.inkAmber.opacity(0.35), lineWidth: 1)
                .padding(2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: Color.black.opacity(0.4), radius: 0, x: 0, y: 2)
    }

    private func shortName(_ character: FoolCharacter) -> String {
        let first = character.name.split(separator: " ").first.map(String.init) ?? character.name
        return first.uppercased()
    }

    private func cycleButton(systemName: String, delta: Int) -> some View {
        Button {
            let all = FoolCharacter.all
            guard !all.isEmpty,
                  let index = all.firstIndex(where: { $0.id == game.foolProfile.selectedOpponentID }) else { return }
            let next = (index + delta + all.count) % all.count
            selectOpponent(all[next].id)
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 12, weight: .heavy))
                .foregroundColor(.inkAmberHi)
                .frame(width: 28, height: 52)
                .background(Color.inkBackground.opacity(0.55))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.inkAmber.opacity(0.4), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(FoolDockPressStyle())
    }

    private func selectOpponent(_ id: String) {
        guard game.foolProfile.selectedOpponentID != id else { return }
        game.foolSetOpponent(id)
        if game.hapticsOn { Haptics.tapBeat() }
    }

    // MARK: Вызов дня

    @ViewBuilder
    private func dailyCard(compact: Bool) -> some View {
        if let daily = game.foolDaily {
            let character = FoolCharacter.def(daily.opponentID) ?? FoolCharacter.all[0]
            let rule = daily.ruleDef
            let countdown = foolCountdownText(game.foolDailySecondsRemaining(now: now))
            if daily.completed {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.inkAmberHi)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ВЫЗОВ ДНЯ ПРОЙДЕН")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Text("\(character.name) · \(rule.title.lowercased()) · новый через \(countdown)")
                            .font(.pixel(7.5, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                    }
                    Spacer(minLength: 0)
                }
                .padding(9)
                .background(Color.inkBackground.opacity(0.42))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.black.opacity(0.6), lineWidth: 2))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.inkAmber.opacity(0.3), lineWidth: 1).padding(2))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                VStack(spacing: 7) {
                    HStack(spacing: 5) {
                        Image(systemName: "calendar")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.inkAmberHi)
                        Text("ВЫЗОВ ДНЯ")
                            .font(.pixel(9, weight: .heavy))
                            .tracking(1.0)
                            .foregroundColor(.inkAmberHi)
                        Text("· \(rule.title)")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkAmber)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        Spacer(minLength: 2)
                        Text(countdown)
                            .font(.pixel(7.5, weight: .heavy))
                            .foregroundColor(.inkDim)
                    }
                    HStack(alignment: .center, spacing: 8) {
                        FoolPortraitArt(character: character, size: 42)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(character.name)
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text(rule.desc)
                                .font(.pixel(7.5))
                                .foregroundColor(.inkDim)
                                .lineLimit(2)
                                .minimumScaleFactor(0.75)
                            Text("Награда ×2: \(game.foolDailyRewardPreview(daily).text)")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        Spacer(minLength: 0)
                        Button {
                            if game.foolStartDailyChallenge(now: Date()) {
                                if game.hapticsOn { Haptics.tapBeat() }
                            }
                        } label: {
                            Text("ПРИНЯТЬ")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 11)
                                .background(Color.inkRed)
                                .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.inkAmber.opacity(0.8), lineWidth: 1.5))
                                .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                        .buttonStyle(FoolDockPressStyle())
                    }
                    if daily.result == "lose" {
                        Text("Прошлая попытка: поражение")
                            .font(.pixel(7, weight: .heavy))
                            .foregroundColor(.inkRedBright)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(9)
                .background(Color.inkBackground.opacity(0.42))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.black.opacity(0.6), lineWidth: 2))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.inkAmber.opacity(0.42), lineWidth: 1).padding(2))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    // MARK: Правила

    private func rulesCard(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.8)) {
                    rulesExpanded.toggle()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "suit.spade.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.inkAmberHi)
                    Text("ПРАВИЛА СТОЛА")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(0.8)
                        .foregroundColor(.inkBone)
                    Spacer(minLength: 0)
                    Image(systemName: rulesExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.inkDim)
                }
            }
            .buttonStyle(.plain)
            if rulesExpanded {
                Text("Козырь — нижняя карта колоды. Бей старшей картой той же масти или козырем. Подкидывай карты в масть стола — не больше шести на столе и не больше, чем карт у защищающегося. Переводи атаку картой того же достоинства, пока стол не побит. Кто первым остался без карт — победил. На каждый ход даётся 30 секунд.")
                    .font(.pixel(7.5))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity.combined(with: .offset(y: -4)))
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkBackground.opacity(0.35))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.inkPurple.opacity(0.4), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: Старт

    private func startFooter(character: FoolCharacter, preview: FoolReward) -> some View {
        VStack(spacing: 4) {
            Button {
                game.foolStartMatch(opponentID: character.id)
                if game.hapticsOn { Haptics.tapBeat() }
            } label: {
                HStack(spacing: 9) {
                    Image(systemName: "suit.spade.fill")
                        .font(.system(size: 15, weight: .bold))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("СЕСТЬ ЗА СТОЛ")
                            .font(.pixel(13, weight: .heavy))
                            .tracking(1.0)
                        Text(character.name.uppercased())
                            .font(.pixel(7.5, weight: .heavy))
                            .opacity(0.82)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    Spacer(minLength: 4)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text("НАГРАДА")
                            .font(.pixel(6.5, weight: .heavy))
                            .tracking(0.8)
                            .opacity(0.72)
                        Text(preview.text)
                            .font(.pixel(8.5, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .foregroundColor(.inkBone)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13)
                            .fill(Color.inkRed)
                        RoundedRectangle(cornerRadius: 13)
                            .fill(
                                LinearGradient(colors: [Color.white.opacity(0.18), .clear, Color.black.opacity(0.25)],
                                               startPoint: .top, endPoint: .bottom)
                            )
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 13))
                    .shadow(color: Color.black.opacity(0.5), radius: 0, x: 0, y: 3)
                }
                .overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.inkAmber.opacity(0.85), lineWidth: 2))
                .overlay(
                    RoundedRectangle(cornerRadius: 13)
                        .stroke(Color.black.opacity(0.35), lineWidth: 1)
                        .padding(3)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(FoolDockPressStyle())
            Text("Серия побед повышает ставку\(game.foolProfile.streak > 0 ? " · сейчас серия \(game.foolProfile.streak)" : "")")
                .font(.pixel(7, weight: .heavy))
                .foregroundColor(.inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background(
            LinearGradient(colors: [Color.black.opacity(0.0), Color.black.opacity(0.55)],
                           startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea(edges: .bottom)
        )
    }
}
