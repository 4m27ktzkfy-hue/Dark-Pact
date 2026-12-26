import SwiftUI

/// Масштабирует содержимое экрана целиком: шрифты, отступы, кнопки и нижнюю панель.
/// Раскладка считается в логическом размере, поэтому интерфейс не ломается.
struct InterfaceScaleRoot<Content: View>: View {
    @EnvironmentObject private var game: GameState
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = UIStyle.layoutScale(interfaceScale: game.interfaceScale,
                                            compact: game.compactInterface)
            content
                .frame(width: max(1, proxy.size.width / scale),
                       height: max(1, proxy.size.height / scale),
                       alignment: .topLeading)
                .scaleEffect(scale, anchor: .topLeading)
        }
    }
}

/// Тот же масштаб для содержимого отдельных листов (модальных экранов).
struct InterfaceScaleSheet<Content: View>: View {
    @EnvironmentObject private var game: GameState
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = UIStyle.layoutScale(interfaceScale: game.interfaceScale,
                                            compact: game.compactInterface)
            content
                .frame(width: max(1, proxy.size.width / scale),
                       height: max(1, proxy.size.height / scale),
                       alignment: .topLeading)
                .scaleEffect(scale, anchor: .topLeading)
        }
        .background(Color.inkBackground)
    }
}

extension View {
    /// Оборачивает содержимое листа в общий масштаб интерфейса.
    func uiScaleSheet() -> some View {
        InterfaceScaleSheet { self }
    }
}
