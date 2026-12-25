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
    /// Фирменный цвет валюты USDT — мятно-изумрудный, чтобы отличать её от влияния.
    static var inkUsdt: Color { Color(red: 0.28, green: 0.86, blue: 0.60) }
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
            let radius: CGFloat = 6
            content
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(fill)
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(Color.white.opacity(0.022))
                    }
                    .compositingGroup()
                    .shadow(color: Color.black.opacity(0.42), radius: 7, x: 0, y: 4)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(Color.black.opacity(0.8), lineWidth: 3)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(border.opacity(0.85), lineWidth: 1.2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius - 2, style: .continuous)
                        .stroke(Color.white.opacity(0.055), lineWidth: 1)
                        .padding(2)
                )
        }
    }
}

// MARK: - Атмосферный фон в пиксельном стиле

struct PixelAmbientBackground: View {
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
                TimelineView(.animation(minimumInterval: 1.0 / 8.0)) { timeline in
                    Canvas { context, size in
                        let t = timeline.date.timeIntervalSinceReferenceDate
                        for i in 0..<26 {
                            let baseX = Double((i * 53 + 17) % 100) / 100.0
                            let baseY = Double((i * 29 + 41) % 100) / 100.0
                            let phase = (t * 0.03 + Double(i) * 0.17).truncatingRemainder(dividingBy: 1)
                            let x = CGFloat(baseX) * size.width + CGFloat(sin(t * 0.2 + Double(i))) * 12
                            let y = CGFloat(baseY) * size.height - CGFloat(phase) * 46
                            let alpha = 0.09 + 0.13 * (1 - phase)
                            let sizePx: CGFloat = i % 5 == 0 ? 2.2 : 1.4
                            context.fill(
                                Path(ellipseIn: CGRect(x: x, y: y, width: sizePx, height: sizePx)),
                                with: .color((i % 3 == 0 ? Color.inkAmberHi : Color.inkRedBright).opacity(alpha))
                            )
                        }
                    }
                }
            }
            .frame(width: w, height: h)
            .onAppear {
                guard !drift else { return }
                withAnimation(.easeInOut(duration: 12).repeatForever(autoreverses: true)) {
                    drift = true
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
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
                                    with: .color(.black.opacity(0.06))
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
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(base)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.black.opacity(0.68), lineWidth: 2)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(Color.white.opacity(0.13), lineWidth: 1)
                                .padding(2)
                        )
                        .shadow(color: Color.black.opacity(0.45), radius: 0, x: 0, y: 4)
                )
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
