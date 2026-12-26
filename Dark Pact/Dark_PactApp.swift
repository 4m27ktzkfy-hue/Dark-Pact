import SwiftUI
import UIKit

@main
struct Dark_PactApp: App {
    @StateObject private var game = GameState()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        EmbeddedFont.registerIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(game)
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                game.applyOffline()
            case .background:
                game.autosave()
            default:
                break
            }
        }
    }
}
