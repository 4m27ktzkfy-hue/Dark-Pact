import SwiftUI
import Combine

enum MainTab: Int, CaseIterable, Identifiable {
    case temple, disciples, rituals, world, raids, more

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .temple: return "Храм"
        case .disciples: return "Ученики"
        case .rituals: return "Обряды"
        case .world: return "Мир"
        case .raids: return "Рейды"
        case .more: return "Ещё"
        }
    }

    var symbol: String {
        switch self {
        case .temple: return "flame.fill"
        case .disciples: return "person.2.fill"
        case .rituals: return "moon.stars.fill"
        case .world: return "map.fill"
        case .raids: return "shield.fill"
        case .more: return "ellipsis.circle.fill"
        }
    }
}

struct PixelTabBar: View {
    @EnvironmentObject private var game: GameState
    @Binding var selection: MainTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in
                Button {
                    guard selection != tab else { return }
                    selection = tab
                    if game.hapticsOn { Haptics.tapBeat() }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 16, weight: .bold))
                        Text(tab.title)
                            .font(.pixel(8, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .foregroundColor(selection == tab ? .inkAmberHi : .inkDim)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 9)
                    .padding(.bottom, 5)
                    .background(alignment: .top) {
                        Rectangle()
                            .fill(selection == tab ? Color.inkRedBright : Color.clear)
                            .frame(height: 2)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
            }
        }
        .background(Color.inkPanel.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.inkPurple.opacity(0.8))
                .frame(height: 2)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab: MainTab = .temple
    private let tick = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            if UIStyle.isModern {
                ModernAmbientBackground()
            }
            VStack(spacing: 0) {
                ZStack {
                    Group {
                        switch selectedTab {
                        case .temple:
                            TempleView()
                        case .disciples:
                            DisciplesView()
                        case .rituals:
                            RitualsView()
                        case .world:
                            WorldView()
                        case .raids:
                            RaidsView()
                        case .more:
                            MoreView()
                        }
                    }
                    .transition(UIStyle.isModern
                                ? .asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.985)),
                                              removal: .opacity)
                                : .identity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(UIStyle.isModern ? .spring(response: 0.36, dampingFraction: 0.86) : nil,
                           value: selectedTab)
                if UIStyle.isModern {
                    ModernTabBar(selection: $selectedTab)
                } else {
                    PixelTabBar(selection: $selectedTab)
                }
            }
            .id("\(game.theme.rawValue)-\(game.designStyle.rawValue)")
            if let gains = game.offlineGains {
                OfflineGainsView(gains: gains) {
                    game.offlineGains = nil
                }
            }
            if let event = game.pendingEvent {
                EventModalView(event: event) { index in
                    game.resolveEvent(index)
                }
            }
            if let incident = game.faithIncident {
                FaithIncidentModal(incident: incident) {
                    game.faithIncident = nil
                }
            }
        }
        .onReceive(tick) { _ in
            game.tick(0.25)
        }
        .onAppear {
            SoundManager.shared.updateAmbient(
                on: selectedTab == .temple && game.ambientOn,
                volume: game.ambientVolume
            )
        }
        .onChange(of: selectedTab) { _, tab in
            SoundManager.shared.updateAmbient(
                on: tab == .temple && game.ambientOn,
                volume: game.ambientVolume
            )
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                SoundManager.shared.pauseAll()
            case .active:
                SoundManager.shared.updateAmbient(
                    on: selectedTab == .temple && game.ambientOn,
                    volume: game.ambientVolume
                )
            default:
                break
            }
        }
        .crtOverlay()
        .preferredColorScheme(.dark)
        .tint(.inkAmber)
    }
}
