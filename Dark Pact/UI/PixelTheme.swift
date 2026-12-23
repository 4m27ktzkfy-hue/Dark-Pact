import SwiftUI

// MARK: - Палитра (глубокий чёрный, тёмно-пурпурный, кроваво-красный, янтарь)

extension Color {
    static let inkBackground = Color(red: 0.043, green: 0.027, blue: 0.075)
    static let inkPanel = Color(red: 0.11, green: 0.06, blue: 0.17)
    static let inkPanelHi = Color(red: 0.16, green: 0.09, blue: 0.24)
    static let inkPurple = Color(red: 0.29, green: 0.10, blue: 0.40)
    static let inkRed = Color(red: 0.70, green: 0.07, blue: 0.12)
    static let inkRedBright = Color(red: 0.90, green: 0.21, blue: 0.17)
    static let inkAmber = Color(red: 0.96, green: 0.65, blue: 0.14)
    static let inkAmberHi = Color(red: 1.0, green: 0.82, blue: 0.40)
    static let inkBone = Color(red: 0.91, green: 0.86, blue: 0.78)
    static let inkDim = Color(red: 0.55, green: 0.48, blue: 0.60)
}

// MARK: - Пиксельный шрифт

extension Font {
    static func pixel(_ size: CGFloat, weight: Font.Weight = .heavy) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - Панели

struct PixelPanelModifier: ViewModifier {
    var border: Color = .inkPurple
    func body(content: Content) -> some View {
        content
            .background(Color.inkPanel)
            .cornerRadius(4)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(border, lineWidth: 2))
    }
}

extension View {
    func pixelPanel(border: Color = .inkPurple) -> some View {
        modifier(PixelPanelModifier(border: border))
    }
}

// MARK: - CRT-вайб: строки развёртки + лёгкая виньетка

struct CRTOverlay: ViewModifier {
    func body(content: Content) -> some View {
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

extension View {
    func crtOverlay() -> some View {
        modifier(CRTOverlay())
    }
}

// MARK: - Кнопки

struct PixelButtonStyle: ButtonStyle {
    var base: Color = .inkRed
    var text: Color = .inkBone

    func makeBody(configuration: Configuration) -> some View {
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

struct PixelPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.06), value: configuration.isPressed)
    }
}
