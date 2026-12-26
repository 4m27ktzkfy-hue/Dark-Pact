import SwiftUI
import UIKit

// MARK: - Палитра (читается из активной темы)

extension Color {
    static var inkBackground: Color { ThemeManager.current.background }
    static var inkPanel: Color { ThemeManager.current.panel }
    static var inkPanelHi: Color { ThemeManager.current.panelHi }
    static var inkPurple: Color { ThemeManager.current.purple }
    static var inkRed: Color { ThemeManager.current.red }
    static var inkRedBright: Color { ThemeManager.current.redBright }
    static var inkAmber: Color { ThemeManager.current.amber }
    static var inkAmberHi: Color { ThemeManager.current.amberHi }
    static var inkBone: Color { ThemeManager.current.bone }
    static var inkDim: Color { ThemeManager.current.dim }
    static var inkGlow: Color { ThemeManager.current.glow }
    /// Фирменный цвет валюты USDT — мятно-изумрудный, чтобы отличать её от влияния.
    static var inkUsdt: Color { Color(red: 0.28, green: 0.86, blue: 0.60) }
}

// MARK: - Жирный пиксельный шрифт с кириллицей

private enum PixelFontFace {
    /// PostScript-имя подключённого шрифта; семейство — запасной вариант.
    static let name: String? = {
        if UIFont(name: EmbeddedFont.postScriptName, size: 12) != nil { return EmbeddedFont.postScriptName }
        if UIFont(name: "PixelifySans-Bold", size: 12) != nil { return "PixelifySans-Bold" }
        if UIFont(name: "Pixelify Sans", size: 12) != nil { return "Pixelify Sans" }
        return nil
    }()

    /// Небольшая поправка кегля: пиксельные глифы уже системных,
    /// поэтому мелкие подписи чуть поднимаются для читаемости.
    static func adjustedSize(_ size: CGFloat) -> CGFloat {
        switch size {
        case ..<8: return size + 1.0
        case ..<12: return size + 0.8
        case ..<18: return size + 0.5
        default: return size
        }
    }
}

extension Font {
    /// Единый жирный пиксельный шрифт для всех надписей, цифр, кнопок и заголовков.
    static func pixel(_ size: CGFloat, weight: Font.Weight = .heavy) -> Font {
        let scaled = size * UIStyle.compactFontMultiplier
        let adjusted = PixelFontFace.adjustedSize(scaled)
        if let name = PixelFontFace.name {
            return .custom(name, fixedSize: adjusted)
        }
        return .system(size: adjusted, weight: .heavy, design: .monospaced)
    }
}

// MARK: - Панели

struct PixelPanelModifier: ViewModifier {
    var border: Color = .inkPurple
    var fill: Color = .inkPanel
    var appear: Bool = true
    @EnvironmentObject private var game: GameState

    @ViewBuilder
    private var glowOverlay: some View {
        if game.borderGlowEnabled {
            ThemePanelShape(style: ThemeManager.currentTheme.cornerStyle)
                .stroke(border.opacity(0.7), lineWidth: 2.5)
                .shadow(color: border.opacity(0.8), radius: 6)
                .opacity(game.reduceMotionEnabled ? 0.55 : 0.9)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        let theme = ThemeManager.currentTheme
        let shape = ThemePanelShape(style: theme.cornerStyle)
        if UIStyle.isModern {
            content
                .background {
                    ZStack {
                        shape.fill(.ultraThinMaterial)
                        shape.fill(fill.opacity(0.55))
                    }
                    .compositingGroup()
                    .shadow(color: Color.black.opacity(0.38), radius: 16, x: 0, y: 8)
                }
                .overlay(ThemePanelBorder(border: border, style: theme.cornerStyle, modern: true))
                .overlay(glowOverlay)
                .themeAppear(active: appear)
        } else {
            content
                .background(
                    shape.fill(fill)
                        .shadow(color: Color.black.opacity(0.35), radius: 0, x: 0, y: 2)
                )
                .overlay(ThemePanelBorder(border: border, style: theme.cornerStyle, modern: false))
                .overlay(glowOverlay)
                .themeAppear(active: appear)
        }
    }
}

// MARK: - Атмосферный фон в пиксельном стиле

struct PixelAmbientBackground: View {
    var animated: Bool = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drift = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                RadialGradient(colors: [Color.inkRed.opacity(0.16), .clear],
                               center: UnitPoint(x: drift ? 0.2 : 0.8, y: 0.12),
                               startRadius: 12,
                               endRadius: w * 0.9)
                RadialGradient(colors: [Color.inkAmber.opacity(0.09), .clear],
                               center: UnitPoint(x: drift ? 0.82 : 0.18, y: 0.72),
                               startRadius: 12,
                               endRadius: w * 0.8)
            }
            .frame(width: w, height: h)
            .onAppear {
                guard !drift else { return }
                if !animated || reduceMotion {
                    drift = true
                } else {
                    withAnimation(.easeInOut(duration: 12).repeatForever(autoreverses: true)) {
                        drift = true
                    }
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

extension View {
    func pixelPanel(border: Color = .inkPurple, fill: Color = .inkPanel, appear: Bool = true) -> some View {
        modifier(PixelPanelModifier(border: border, fill: fill, appear: appear))
    }
}

// MARK: - CRT-вайб: строки развёртки + лёгкая виньетка

struct CRTOverlay: ViewModifier {
    @EnvironmentObject private var game: GameState

    @ViewBuilder
    func body(content: Content) -> some View {
        if !game.crtEffectEnabled {
            content
        } else {
            content.overlay(
                GeometryReader { geo in
                    ZStack {
                        Canvas { ctx, size in
                            var y: CGFloat = 0
                            while y < size.height {
                                ctx.fill(
                                    Path(CGRect(x: 0, y: y, width: size.width, height: 1)),
                                    with: .color(.black.opacity(0.08))
                                )
                                y += 4
                            }
                        }
                        RadialGradient(
                            colors: [.clear, .black.opacity(0.30)],
                            center: .center,
                            startRadius: geo.size.height * 0.42,
                            endRadius: geo.size.height * 0.98
                        )
                    }
                }
                .allowsHitTesting(false)
            )
        }
    }
}

extension View {
    func crtOverlay() -> some View {
        modifier(CRTOverlay())
    }
}

// MARK: - Кнопки

private struct PixelButtonGlowOverlay: View {
    @EnvironmentObject private var game: GameState
    let color: Color

    var body: some View {
        if game.buttonGlowEnabled {
            let shape = ThemePanelShape(style: ThemeManager.currentTheme.cornerStyle)
            shape.stroke(color.opacity(0.75), lineWidth: 2.5)
                .shadow(color: color.opacity(0.85), radius: 7)
                .opacity(game.reduceMotionEnabled ? 0.55 : 0.95)
                .allowsHitTesting(false)
        }
    }
}

struct PixelButtonStyle: ButtonStyle {
    var base: Color = .inkRed
    var text: Color = .inkBone

    @ViewBuilder
    func makeBody(configuration: Configuration) -> some View {
        let theme = ThemeManager.currentTheme
        let shape = ThemePanelShape(style: theme.cornerStyle)
        if UIStyle.isModern {
            configuration.label
                .font(.pixel(16, weight: .heavy))
                .foregroundColor(text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    shape.fill(base)
                        .shadow(color: base.opacity(configuration.isPressed ? 0.15 : 0.4),
                                radius: 10, x: 0, y: 5)
                )
                .overlay(ThemeButtonBorder(style: theme.cornerStyle, modern: true))
                .overlay(PixelButtonGlowOverlay(color: base))
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
        } else {
            configuration.label
                .font(.pixel(16, weight: .heavy))
                .foregroundColor(text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    shape.fill(base)
                        .shadow(color: Color.black.opacity(0.45), radius: 0, x: 0, y: 3)
                )
                .overlay(ThemeButtonBorder(style: theme.cornerStyle, modern: false))
                .overlay(PixelButtonGlowOverlay(color: base))
                .offset(y: configuration.isPressed ? 2 : 0)
                .scaleEffect(configuration.isPressed ? 0.985 : 1)
                .animation(.easeOut(duration: 0.06), value: configuration.isPressed)
        }
    }
}

struct PixelPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? (UIStyle.isModern ? 0.955 : 0.97) : 1)
            .opacity(UIStyle.isModern && configuration.isPressed ? 0.88 : 1)
            .animation(UIStyle.isModern
                       ? .spring(response: 0.3, dampingFraction: 0.65)
                       : .easeOut(duration: 0.06),
                       value: configuration.isPressed)
    }
}
