import SwiftUI
import Combine

// MARK: - Верхняя панель: влияние, USDT, ученики (на каждом экране)

struct TopBar: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        let theme = ThemeManager.currentTheme
        let emblemShape = ThemePanelShape(style: theme.cornerStyle)
        VStack(spacing: 7) {
            HStack(spacing: 8) {
                ZStack {
                    emblemShape.fill(Color.inkPanelHi)
                    emblemShape.stroke(Color.inkAmber.opacity(0.75), lineWidth: 1.5)
                    PixelGlyph(symbol: game.sectEmblem, tint: .inkAmberHi, size: 18)
                }
                .frame(width: 34, height: 34)

                VStack(alignment: .leading, spacing: 1) {
                    Text(game.beyondDistortedHeading(game.sectName.uppercased()))
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.1)
                        .foregroundColor(.inkBone.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.pixel(8))
                            .foregroundColor(.inkRedBright)
                        Text("\(Fmt.n(game.followers)) учеников")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                }
                Spacer(minLength: 4)
            }

            HStack(spacing: 7) {
                currencyTile(symbol: "flame.fill",
                             tint: .inkAmberHi,
                             value: Fmt.n(game.influence),
                             title: "ВЛИЯНИЕ",
                             subtitle: nil)
                currencyTile(symbol: "dollarsign.circle.fill",
                             tint: .inkUsdt,
                             value: Fmt.n(game.usdt),
                             title: "USDT",
                             subtitle: "+\(Fmt.rate(game.incomePerSecond)) /с")
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 7)
        .padding(.bottom, 8)
        .background(topBarBackground)
        .padding(.horizontal, UIStyle.isModern ? 12 : 8)
        .padding(.top, UIStyle.isModern ? 6 : 4)
        .padding(.bottom, 4)
    }

    private func currencyTile(symbol: String, tint: Color, value: String,
                              title: String, subtitle: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 5) {
                PixelGlyph(symbol: symbol, tint: tint, size: 14)
                Text(value)
                    .font(.pixel(18, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                    .contentTransition(.numericText())
                    .animation(.easeOut(duration: 0.18), value: value)
            }
            HStack(spacing: 4) {
                Text(title)
                    .font(.pixel(7, weight: .heavy))
                    .tracking(1.2)
                    .foregroundColor(.inkDim)
                Spacer(minLength: 2)
                if let subtitle {
                    Text(subtitle)
                        .font(.pixel(7, weight: .heavy))
                        .foregroundColor(tint.opacity(0.95))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ThemePanelShape(style: ThemeManager.currentTheme.cornerStyle)
                .fill(Color.inkBackground.opacity(UIStyle.isModern ? 0.35 : 0.55))
        )
        .overlay(
            ThemePanelShape(style: ThemeManager.currentTheme.cornerStyle)
                .stroke(tint.opacity(0.35), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var topBarBackground: some View {
        let theme = ThemeManager.currentTheme
        let shape = ThemePanelShape(style: theme.cornerStyle)
        if UIStyle.isModern {
            ZStack {
                shape.fill(.ultraThinMaterial)
                shape.fill(Color.inkPanel.opacity(0.35))
            }
            .compositingGroup()
            .shadow(color: Color.black.opacity(0.38), radius: 14, x: 0, y: 6)
            .overlay(ThemePanelBorder(border: .white.opacity(0.5), style: theme.cornerStyle, modern: true))
        } else {
            ZStack {
                shape.fill(Color.inkPanel.opacity(0.96))
                    .compositingGroup()
                    .shadow(color: Color.black.opacity(0.45), radius: 8, x: 0, y: 4)
                ThemePanelBorder(border: .inkPurple.opacity(0.7), style: theme.cornerStyle, modern: false)
                VStack {
                    Spacer()
                    ThemeDividerLine(style: theme.dividerStyle, tint: .inkAmber.opacity(0.35))
                        .frame(height: 6)
                        .padding(.horizontal, 14)
                        .padding(.bottom, 1)
                }
            }
        }
    }
}

// MARK: - Заголовок раздела

struct SectionHeader: View {
    @EnvironmentObject private var game: GameState
    let title: String
    var subtitle: String? = nil

    var body: some View {
        let theme = ThemeManager.currentTheme
        let displayTitle = game.beyondDistortedHeading(title)
        VStack(spacing: 5) {
            if UIStyle.isModern {
                Text(displayTitle)
                    .font(.pixel(12, weight: .heavy))
                    .tracking(1.6)
                    .foregroundColor(.inkBone.opacity(0.92))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background {
                        let shape = ThemePanelShape(style: theme.cornerStyle)
                        ZStack {
                            shape.fill(.ultraThinMaterial)
                            shape.fill(Color.inkPanel.opacity(0.3))
                        }
                    }
                    .overlay(
                        ThemePanelShape(style: theme.cornerStyle)
                            .stroke(Color.inkAmber.opacity(0.35), lineWidth: 1)
                    )
            } else {
                HStack(spacing: 7) {
                    ThemeDividerLine(style: theme.dividerStyle, tint: .inkAmber.opacity(0.4))
                        .frame(height: 8)
                        .frame(maxWidth: .infinity)
                    ThemeMotifMark(tint: .inkAmber, opacity: 0.85)
                        .frame(width: 11, height: 11)
                    Text(displayTitle)
                        .font(.pixel(11, weight: .heavy))
                        .tracking(theme.headerTracking)
                        .foregroundColor(.inkBone.opacity(0.92))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .layoutPriority(1)
                    ThemeMotifMark(tint: .inkAmber, opacity: 0.85)
                        .frame(width: 11, height: 11)
                    ThemeDividerLine(style: theme.dividerStyle, tint: .inkAmber.opacity(0.4))
                        .frame(height: 8)
                        .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 4)
            }
            if let subtitle {
                Text(subtitle)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Бейдж

struct PixelBadge: View {
    let text: String
    var color: Color = .inkAmberHi

    var body: some View {
        let shape = ThemePanelShape(style: ThemeManager.currentTheme.cornerStyle)
        if UIStyle.isModern {
            Text(text)
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(shape.fill(color.opacity(0.15)))
                .overlay(shape.stroke(color.opacity(0.45), lineWidth: 1))
                .lineLimit(1)
        } else {
            Text(text)
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(color)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(shape.fill(Color.inkBackground.opacity(0.55)))
                .overlay(shape.stroke(color.opacity(0.45), lineWidth: 1))
                .lineLimit(1)
        }
    }
}

// MARK: - Счётчик уведомлений

struct NotificationBadge: View {
    let count: Int

    var body: some View {
        if count > 0 {
            Text(count > 99 ? "99+" : "\(count)")
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, count > 9 ? 4 : 0)
                .frame(minWidth: 17, minHeight: 17)
                .background(Capsule().fill(Color.inkRedBright))
                .overlay(Capsule().stroke(Color.black.opacity(0.65), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.45), radius: 2, x: 0, y: 1)
        }
    }
}

extension View {
    func notifBadge(_ count: Int) -> some View {
        overlay(alignment: .topTrailing) {
            NotificationBadge(count: count)
                .offset(x: 6, y: -6)
        }
    }
}

// MARK: - Иконка в квадрате

struct PixelIconBox: View {
    let symbol: String
    var tint: Color = .inkAmber
    var size: CGFloat = 46

    var body: some View {
        let style = ThemeManager.currentTheme.cornerStyle
        let shape = ThemePanelShape(style: style)
        ZStack {
            if UIStyle.isModern {
                shape.fill(tint.opacity(0.14))
                shape.stroke(tint.opacity(0.35), lineWidth: 1)
            } else {
                shape.fill(Color.inkPanelHi)
                shape.stroke(Color.black.opacity(0.55), lineWidth: 2)
                ThemePanelShape(style: style, inset: 2)
                    .stroke(tint.opacity(0.55), lineWidth: 1)
            }
            PixelGlyph(symbol: symbol, tint: tint, size: size * 0.46)
                .shadow(color: tint.opacity(UIStyle.isModern ? 0.45 : 0.3), radius: 3)
        }
        .frame(width: size, height: size)
        .overlay(alignment: .bottomTrailing) {
            ThemeMotifMark(tint: tint.opacity(0.85), opacity: UIStyle.isModern ? 0.22 : 0.32)
                .frame(width: size * 0.34, height: size * 0.34)
                .padding(size * 0.07)
        }
    }
}

// MARK: - Строка статистики

struct StatRow: View {
    let label: String
    let value: String
    var valueColor: Color = .inkBone

    var body: some View {
        HStack {
            Text(label)
                .font(.pixel(11))
                .foregroundColor(.inkDim)
            Spacer()
            Text(value)
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(valueColor)
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
    }
}

// MARK: - Сегментная шкала прогресса

struct SegmentBar: View {
    let total: Int
    let filled: Int
    var color: Color = .inkRedBright
    var height: CGFloat = 10

    var body: some View {
        let spacing: CGFloat = total > 30 ? 1 : (total > 12 ? 2 : 4)
        let radius: CGFloat = total > 30 ? 1 : (UIStyle.isModern ? height / 2 : 2)
        HStack(spacing: spacing) {
            ForEach(0..<total, id: \.self) { index in
                RoundedRectangle(cornerRadius: radius)
                    .fill(index < filled ? color : Color.inkPurple.opacity(0.35))
                    .frame(height: height)
            }
        }
        .animation(UIStyle.isModern ? .spring(response: 0.4, dampingFraction: 0.8) : .default, value: filled)
    }
}

// MARK: - Кнопка покупки (компактная)

struct PixelBuyButton: View {
    let title: String
    let caption: String
    let affordable: Bool
    var enabled: Bool = true
    let action: () -> Void

    @ViewBuilder
    var body: some View {
        let style = ThemeManager.currentTheme.cornerStyle
        let shape = ThemePanelShape(style: style)
        if UIStyle.isModern {
            Button(action: action) {
                VStack(spacing: 2) {
                    Text(title)
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(affordable && enabled ? .inkBone : .inkDim)
                    if !caption.isEmpty {
                        Text(caption)
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(affordable && enabled ? .inkAmberHi : .inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .frame(minWidth: 86)
                .background(
                    shape.fill(affordable && enabled ? Color.inkRed : Color.inkPanelHi.opacity(0.85))
                )
                .overlay(ThemeButtonBorder(style: style, modern: true))
                .overlay {
                    if affordable && enabled {
                        ThemeButtonGlow(color: .inkAmberHi)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(PixelPressStyle())
            .disabled(!affordable || !enabled)
        } else {
            Button(action: action) {
                VStack(spacing: 2) {
                    Text(title)
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(affordable && enabled ? .inkBone : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    if !caption.isEmpty {
                        Text(caption)
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(affordable && enabled ? .inkAmberHi : .inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.55)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(minWidth: 84)
                .background(
                    shape.fill(affordable && enabled ? Color.inkRed : Color.inkPanelHi)
                )
                .overlay(ThemeButtonBorder(style: style, modern: false))
                .overlay {
                    if affordable && enabled {
                        ThemeButtonGlow(color: .inkAmberHi)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(PixelPressStyle())
            .disabled(!affordable || !enabled)
        }
    }
}

// MARK: - Всплывающие числа над алтарём

struct FloatLabel: View {
    let text: String
    @State private var risen = false

    var body: some View {
        if UIStyle.isModern {
            Text(text)
                .font(.pixel(15, weight: .heavy))
                .foregroundColor(.inkAmberHi)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(Capsule().fill(Color.black.opacity(0.35)))
                .shadow(color: Color.inkAmber.opacity(0.5), radius: 6)
                .offset(y: risen ? -95 : 0)
                .scaleEffect(risen ? 1.12 : 1)
                .opacity(risen ? 0 : 1)
                .onAppear {
                    withAnimation(.spring(response: 0.9, dampingFraction: 0.8)) { risen = true }
                }
        } else {
            Text(text)
                .font(.pixel(15, weight: .heavy))
                .foregroundColor(.inkAmberHi)
                .shadow(color: .black.opacity(0.9), radius: 0, x: 1, y: 1)
                .offset(y: risen ? -80 : 0)
                .opacity(risen ? 0 : 1)
                .onAppear {
                    withAnimation(.easeOut(duration: 1.1)) { risen = true }
                }
        }
    }
}

// MARK: - Модал вирального всплеска

struct EventModalView: View {
    let event: PendingEvent
    let onChoose: (Int) -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: event.symbol)
                    .font(.pixel(28))
                    .foregroundColor(.inkAmber)
                Text("ВИРАЛЬНЫЙ ВСПЛЕСК")
                    .font(.pixel(10))
                    .tracking(3)
                    .foregroundColor(.inkDim)
                Text(event.title)
                    .font(.pixel(17, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .multilineTextAlignment(.center)
                Text(event.body)
                    .font(.pixel(11))
                    .foregroundColor(.inkDim)
                    .multilineTextAlignment(.center)
                ForEach(event.choices.indices, id: \.self) { index in
                    Button {
                        onChoose(index)
                    } label: {
                        VStack(spacing: 4) {
                            Text(event.choices[index].label)
                                .font(.pixel(13, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .multilineTextAlignment(.center)
                            HStack(spacing: 8) {
                                effectChips(event.choices[index])
                            }
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(Color.inkRed)
                        .cornerRadius(4)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.55), lineWidth: 2))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PixelPressStyle())
                }
            }
            .padding(16)
            .pixelPanel(border: .inkAmber.opacity(0.55))
            .padding(.horizontal, 32)
        }
    }

    @ViewBuilder
    private func effectChips(_ choice: EventChoice) -> some View {
        if choice.influence != 0 {
            Text("\(choice.influence > 0 ? "+" : "−")\(Fmt.n(abs(choice.influence))) влияния")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(choice.influence > 0 ? .inkAmberHi : .inkBone.opacity(0.7))
        }
        if choice.followersDelta != 0 {
            Text("\(choice.followersDelta > 0 ? "+" : "−")\(Fmt.n(abs(choice.followersDelta), decimals: 1)) учеников")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(choice.followersDelta > 0 ? .inkAmberHi : .inkBone.opacity(0.7))
        }
    }
}

// MARK: - Модал оффлайн-дохода

struct OfflineGainsView: View {
    let gains: OfflineGains
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "moon.zzz.fill")
                    .font(.pixel(30))
                    .foregroundColor(.inkAmber)
                Text("ПОКА ВАС НЕ БЫЛО")
                    .font(.pixel(17, weight: .heavy))
                    .foregroundColor(.inkBone)
                Text("Тьма работала \(Fmt.duration(gains.seconds))")
                    .font(.pixel(11))
                    .foregroundColor(.inkDim)
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.pixel(12))
                            .foregroundColor(.inkUsdt)
                        Text("USDT").font(.pixel(12)).foregroundColor(.inkDim)
                        Spacer()
                        Text("+\(Fmt.n(gains.usdt))")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkUsdt)
                    }
                    if gains.followers > 0.5 {
                        HStack {
                            Image(systemName: "person.2.fill")
                                .font(.pixel(12))
                                .foregroundColor(.inkRedBright)
                            Text("Ученики").font(.pixel(12)).foregroundColor(.inkDim)
                            Spacer()
                            Text("+\(Fmt.n(gains.followers, decimals: 1))")
                                .font(.pixel(13, weight: .heavy))
                                .foregroundColor(.inkRedBright)
                        }
                    }
                }
                .padding(12)
                .background(Color.inkBackground.opacity(0.6))
                .cornerRadius(UIStyle.smallRadius)
                Button("ПРИНЯТЬ ДАР") { onDismiss() }
                    .buttonStyle(PixelButtonStyle(base: .inkRed))
            }
            .padding(16)
            .pixelPanel(border: .inkAmber.opacity(0.55))
            .padding(.horizontal, 36)
        }
    }
}
