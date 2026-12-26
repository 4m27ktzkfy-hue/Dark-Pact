import SwiftUI

// MARK: - Версия оформления: пиксель или модерн

enum AppDesignStyle: String, CaseIterable, Identifiable {
    case pixel, modern

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pixel: return "Пиксель"
        case .modern: return "Модерн"
        }
    }

    var symbol: String {
        switch self {
        case .pixel: return "square.grid.2x2.fill"
        case .modern: return "sparkles"
        }
    }
}

enum UIStyle {
    static var isModern: Bool { ThemeManager.style == .modern }
    static var cardRadius: CGFloat { isModern ? 18 : 8 }
    static var smallRadius: CGFloat { isModern ? 12 : 8 }
    static var buttonRadius: CGFloat { isModern ? 16 : 8 }
    /// Доля сжатия отступов в компактном режиме.
    static let compactDensity: CGFloat = 0.90
    static var compactFontMultiplier: CGFloat {
        ThemeManager.compactInterface ? 1 / compactDensity : 1
    }
    /// Итоговый масштаб отрисовки интерфейса: ползунок × компактный режим.
    static func layoutScale(interfaceScale: Double, compact: Bool) -> CGFloat {
        let slider = CGFloat(min(1.30, max(0.85, interfaceScale)))
        return slider * (compact ? compactDensity : 1)
    }
    static var layoutScale: CGFloat {
        layoutScale(interfaceScale: ThemeManager.interfaceScale,
                    compact: ThemeManager.compactInterface)
    }
}

// MARK: - Живой фон для модерн-версии

struct ModernAmbientBackground: View {
    var animated: Bool = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drift = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                glow(.inkRed, diameter: w * 1.25)
                    .offset(x: drift ? w * 0.22 : -w * 0.24,
                            y: drift ? -h * 0.12 : -h * 0.02)
                glow(.inkAmber, diameter: w * 1.0)
                    .offset(x: drift ? -w * 0.28 : w * 0.2,
                            y: drift ? h * 0.06 : -h * 0.12)
                glow(.inkPurple, diameter: w * 1.35)
                    .offset(x: drift ? w * 0.12 : -w * 0.16,
                            y: drift ? h * 0.2 : h * 0.06)
            }
            .frame(width: w, height: h)
            .onAppear {
                guard !drift else { return }
                if !animated || reduceMotion {
                    drift = true
                } else {
                    withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
                        drift = true
                    }
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func glow(_ color: Color, diameter: CGFloat) -> some View {
        Circle()
            .fill(RadialGradient(colors: [color.opacity(0.26), color.opacity(0.0)],
                                 center: .center,
                                 startRadius: 0,
                                 endRadius: diameter / 2))
            .frame(width: diameter, height: diameter)
            .blur(radius: 26)
    }
}

// MARK: - Плавающая панель вкладок для модерн-версии

struct ModernTabBar: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var selection: MainTab
    @Namespace private var pill

    var body: some View {
        let theme = ThemeManager.currentTheme
        let shape = ThemePanelShape(style: theme.cornerStyle)
        HStack(spacing: 4) {
            ForEach(MainTab.allCases) { tab in
                Button {
                    guard selection != tab else { return }
                    if reduceMotion || game.reduceMotionEnabled {
                        selection = tab
                    } else {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
                            selection = tab
                        }
                    }
                    if game.hapticsOn { Haptics.tapBeat() }
                } label: {
                    VStack(spacing: 3) {
                        PixelGlyph(symbol: tab.symbol,
                                   tint: selection == tab ? .inkAmberHi : .inkDim,
                                   size: 18)
                        Text(tab.title)
                            .font(.pixel(8, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .notifBadge(game.badgeCount(tab.badgeKey))
                    .foregroundColor(selection == tab ? .inkAmberHi : .inkDim)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background {
                        if selection == tab {
                            shape.fill(Color.inkAmber.opacity(0.14))
                                .overlay(
                                    shape.stroke(Color.inkAmber.opacity(0.35), lineWidth: 1)
                                )
                                .matchedGeometryEffect(id: "modernTabPill", in: pill)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background {
            ZStack {
                shape.fill(.ultraThinMaterial)
                shape.fill(Color.inkPanel.opacity(0.35))
            }
            .compositingGroup()
            .shadow(color: Color.black.opacity(0.45), radius: 18, x: 0, y: 6)
        }
        .overlay(
            shape.stroke(
                LinearGradient(colors: [Color.white.opacity(0.28), Color.white.opacity(0.04)],
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing),
                lineWidth: 1
            )
        )
        .padding(.horizontal, 12)
        .padding(.top, 4)
        .padding(.bottom, 2)
    }
}

// MARK: - Переключатель стиля

struct DesignStyleSwitcher: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("ВЕРСИЯ ОФОРМЛЕНИЯ")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkDim)
            HStack(spacing: 8) {
                ForEach(AppDesignStyle.allCases) { style in
                    let selected = game.designStyle == style
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            game.setDesignStyle(style)
                        }
                    } label: {
                        let shape = ThemePanelShape(style: ThemeManager.currentTheme.cornerStyle)
                        HStack(spacing: 6) {
                            Image(systemName: style.symbol)
                                .font(.pixel(11))
                                .foregroundColor(selected ? .inkAmberHi : .inkDim)
                            Text(style.title.uppercased())
                                .font(.pixel(11, weight: .heavy))
                                .foregroundColor(selected ? .inkBone : .inkDim)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .background(
                            shape.fill(selected ? Color.inkRed.opacity(0.9) : Color.inkPanelHi)
                        )
                        .overlay(
                            shape.stroke(selected ? Color.inkAmber.opacity(0.7) : Color.inkPurple.opacity(0.4),
                                         lineWidth: UIStyle.isModern ? 1 : 2)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PixelPressStyle())
                }
            }
            Text(UIStyle.isModern
                 ? "Модерн: плавные округлые формы, живые переходы и мягкие анимации."
                 : "Пиксель: классический ретро-стиль с жёсткими рамками и CRT-эффектом.")
                .font(.pixel(9))
                .foregroundColor(.inkDim.opacity(0.85))
        }
    }
}
