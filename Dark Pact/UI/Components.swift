import SwiftUI
import Combine

// MARK: - Верхняя панель: влияние, ученики, доход в секунду (на каждом экране)

struct TopBar: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        if UIStyle.isModern {
            modernBody
        } else {
            pixelBody
        }
    }

    private var modernBody: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.pixel(14))
                        .foregroundColor(.inkAmber)
                        .shadow(color: .inkAmber.opacity(0.6), radius: 6)
                    Text(Fmt.n(game.influence))
                        .font(.pixel(24, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .contentTransition(.numericText())
                        .animation(.easeOut(duration: 0.2), value: game.influence)
                }
                HStack(spacing: 5) {
                    Image(systemName: "person.2.fill")
                        .font(.pixel(8))
                        .foregroundColor(.inkRedBright)
                    Text("\(Fmt.n(game.followers)) учеников")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Text("·")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim.opacity(0.6))
                    Image(systemName: "bolt.fill")
                        .font(.pixel(8))
                        .foregroundColor(.inkAmberHi)
                    Text("+\(Fmt.rate(game.incomePerSecond)) /с")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.9))
                        .contentTransition(.numericText())
                        .animation(.easeOut(duration: 0.2), value: game.incomePerSecond)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            }
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(Color.inkAmber.opacity(0.12))
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(Color.inkAmber.opacity(0.35), lineWidth: 1)
                Image(systemName: game.sectEmblem)
                    .font(.pixel(15))
                    .foregroundColor(.inkAmberHi)
            }
            .frame(width: 38, height: 38)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.inkPanel.opacity(0.35))
            }
            .compositingGroup()
            .shadow(color: Color.black.opacity(0.38), radius: 14, x: 0, y: 6)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(colors: [Color.white.opacity(0.26), Color.white.opacity(0.04)],
                                   startPoint: .topLeading,
                                   endPoint: .bottomTrailing),
                    lineWidth: 1
                )
        )
        .padding(.horizontal, 12)
        .padding(.top, 6)
        .padding(.bottom, 4)
    }

    private var pixelBody: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.pixel(13))
                        .foregroundColor(.inkAmber)
                    Text(Fmt.n(game.influence))
                        .font(.pixel(22, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                HStack(spacing: 5) {
                    Image(systemName: "person.2.fill")
                        .font(.pixel(8))
                        .foregroundColor(.inkRedBright)
                    Text("\(Fmt.n(game.followers)) учеников")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Text("·")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim.opacity(0.6))
                    Image(systemName: "bolt.fill")
                        .font(.pixel(8))
                        .foregroundColor(.inkAmberHi)
                    Text("+\(Fmt.rate(game.incomePerSecond)) /с")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.9))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            }
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                Image(systemName: game.sectEmblem)
                    .font(.pixel(14))
                    .foregroundColor(.inkAmber.opacity(0.85))
            }
            .frame(width: 34, height: 34)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Color.inkPanel.opacity(0.92))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.inkPurple.opacity(0.7))
                .frame(height: 2)
        }
    }
}

// MARK: - Заголовок раздела

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(spacing: 5) {
            if UIStyle.isModern {
                Text(title)
                    .font(.pixel(12, weight: .heavy))
                    .tracking(1.6)
                    .foregroundColor(.inkBone.opacity(0.92))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background {
                        Capsule().fill(.ultraThinMaterial)
                        Capsule().fill(Color.inkPanel.opacity(0.3))
                    }
                    .overlay(Capsule().stroke(Color.inkAmber.opacity(0.35), lineWidth: 1))
            } else {
                HStack(spacing: 8) {
                    Rectangle()
                        .fill(Color.inkPurple.opacity(0.65))
                        .frame(width: 26, height: 2)
                    Text(title)
                        .font(.pixel(11, weight: .heavy))
                        .tracking(3)
                        .foregroundColor(.inkDim)
                    Rectangle()
                        .fill(Color.inkPurple.opacity(0.65))
                        .frame(width: 26, height: 2)
                }
            }
            if let subtitle {
                Text(subtitle)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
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
        if UIStyle.isModern {
            Text(text)
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Capsule().fill(color.opacity(0.15)))
                .overlay(Capsule().stroke(color.opacity(0.45), lineWidth: 1))
                .lineLimit(1)
        } else {
            Text(text)
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(color)
                .padding(.horizontal, 5)
                .padding(.vertical, 1)
                .background(Color.inkPurple.opacity(0.6))
                .cornerRadius(2)
                .lineLimit(1)
        }
    }
}

// MARK: - Иконка в квадрате

struct PixelIconBox: View {
    let symbol: String
    var tint: Color = .inkAmber
    var size: CGFloat = 46

    var body: some View {
        if UIStyle.isModern {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(tint.opacity(0.14))
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(tint.opacity(0.35), lineWidth: 1)
                Image(systemName: symbol)
                    .font(.pixel(size * 0.4))
                    .foregroundColor(tint)
                    .shadow(color: tint.opacity(0.45), radius: 6)
            }
            .frame(width: size, height: size)
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: 4).fill(Color.inkPanelHi)
                RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.4), lineWidth: 1)
                Image(systemName: symbol)
                    .font(.pixel(size * 0.4))
                    .foregroundColor(tint)
            }
            .frame(width: size, height: size)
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
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(affordable && enabled ? Color.inkRed : Color.inkPanelHi.opacity(0.85))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(PixelPressStyle())
            .disabled(!affordable || !enabled)
        } else {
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
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(minWidth: 82)
                .background(affordable && enabled ? Color.inkRed : Color.inkPanelHi)
                .cornerRadius(4)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.5), lineWidth: 1))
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
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.inkPanel.opacity(0.55))
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(
                        LinearGradient(colors: [Color.white.opacity(0.24), Color.inkAmber.opacity(0.4)],
                                       startPoint: .topLeading,
                                       endPoint: .bottomTrailing),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.45), radius: 24, y: 12)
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
                        Image(systemName: "flame.fill")
                            .font(.pixel(12))
                            .foregroundColor(.inkAmber)
                        Text("Влияние").font(.pixel(12)).foregroundColor(.inkDim)
                        Spacer()
                        Text("+\(Fmt.n(gains.influence))")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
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
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.inkPanel.opacity(0.55))
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(
                        LinearGradient(colors: [Color.white.opacity(0.24), Color.inkAmber.opacity(0.4)],
                                       startPoint: .topLeading,
                                       endPoint: .bottomTrailing),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.45), radius: 24, y: 12)
            .padding(.horizontal, 36)
        }
    }
}
