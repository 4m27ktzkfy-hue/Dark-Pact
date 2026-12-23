import SwiftUI
import Combine

struct ContentView: View {
    @EnvironmentObject private var game: GameState
    private let tick = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            TabView {
                TempleView()
                    .tabItem { Label("Храм", systemImage: "flame.fill") }
                DisciplesView()
                    .tabItem { Label("Ученики", systemImage: "person.2.fill") }
                RitualsView()
                    .tabItem { Label("Обряды", systemImage: "moon.stars.fill") }
                WorldView()
                    .tabItem { Label("Мир", systemImage: "map.fill") }
                MoreView()
                    .tabItem { Label("Ещё", systemImage: "ellipsis.circle.fill") }
            }
            if let gains = game.offlineGains {
                OfflineGainsView(gains: gains) {
                    game.offlineGains = nil
                }
            }
        }
        .onReceive(tick) { _ in
            game.tick(0.25)
        }
        .crtOverlay()
        .preferredColorScheme(.dark)
        .tint(.inkAmber)
    }
}
