import SwiftUI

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
}

// MARK: - Пиксельный шрифт

extension Font {
    static func pixel(_ size: CGFloat, weight: Font.Weight = .heavy) -> Font {
        if ThemeManager.style == .modern {
            let modernWeight: Font.Weight = (weight == .heavy || weight == .bold) ? .semibold : weight
            return .system(size: size, weight: modernWeight, design: .rounded)
        }
        return .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - Панели

struct PixelPanelModifier: ViewModifier {
    var border: Color = .inkPurple
    var fill: Color = .inkPanel
    @ViewBuilder
    func body(content: Content) -> some View {
        if UIStyle.isModern {
            content
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: UIStyle.cardRadius, style: .continuous)
                            .fill(.ultraThinMaterial)
                        RoundedRectangle(cornerRadius: UIStyle.cardRadius, style: .continuous)
                            .fill(fill.opacity(0.55))
                    }
                    .compositingGroup()
                    .shadow(color: Color.black.opacity(0.38), radius: 16, x: 0, y: 8)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: UIStyle.cardRadius, style: .continuous)
                        .stroke(
                            LinearGradient(colors: [Color.white.opacity(0.22),
                                                    Color.white.opacity(0.04),
                                                    border.opacity(0.35)],
                                           startPoint: .topLeading,
                                           endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                )
        } else {
            content
                .background(fill)
                .cornerRadius(4)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.6), lineWidth: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(border, lineWidth: 2))
        }
    }
}

extension View {
    func pixelPanel(border: Color = .inkPurple, fill: Color = .inkPanel) -> some View {
        modifier(PixelPanelModifier(border: border, fill: fill))
    }
}

// MARK: - CRT-вайб: строки развёртки + лёгкая виньетка

struct CRTOverlay: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if UIStyle.isModern {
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
                                    with: .color(.black.opacity(0.13))
                                )
                                y += 3
                            }
                        }
                        RadialGradient(
                            colors: [.clear, .black.opacity(0.32)],
                            center: .center,
                            startRadius: geo.size.height * 0.35,
                            endRadius: geo.size.height * 0.95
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

struct PixelButtonStyle: ButtonStyle {
    var base: Color = .inkRed
    var text: Color = .inkBone

    @ViewBuilder
    func makeBody(configuration: Configuration) -> some View {
        if UIStyle.isModern {
            configuration.label
                .font(.pixel(16, weight: .heavy))
                .foregroundColor(text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    RoundedRectangle(cornerRadius: UIStyle.buttonRadius, style: .continuous)
                        .fill(base)
                        .shadow(color: base.opacity(configuration.isPressed ? 0.15 : 0.4),
                                radius: 10, x: 0, y: 5)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: UIStyle.buttonRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
        } else {
            configuration.label
                .font(.pixel(16, weight: .heavy))
                .foregroundColor(text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(base)
                .cornerRadius(4)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.55), lineWidth: 2))
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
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
