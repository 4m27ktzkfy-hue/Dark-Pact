import SwiftUI
import Combine

enum MainTab: Int, CaseIterable, Identifiable {
    case temple, disciples, sect, rituals, world, raids, more

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .temple: return "Храм"
        case .disciples: return "Ученики"
        case .sect: return "Секта"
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
        case .sect: return "person.3.fill"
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
        HStack(spacing: 4) {
            ForEach(MainTab.allCases) { tab in
                Button {
                    guard selection != tab else { return }
                    selection = tab
                    if game.hapticsOn { Haptics.tapBeat() }
                } label: {
                    VStack(spacing: 2) {
                        PixelGlyph(symbol: tab.symbol,
                                   tint: selection == tab ? .inkAmberHi : .inkDim,
                                   size: 17)
                        Text(tab.title)
                            .font(.pixel(7, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .foregroundColor(selection == tab ? .inkAmberHi : .inkDim)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background {
                        if selection == tab {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.inkRed.opacity(0.35))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(Color.inkAmber.opacity(0.55), lineWidth: 1)
                                )
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
            }
        }
        .padding(.horizontal, 6)
        .padding(.top, 6)
        .padding(.bottom, 3)
        .background(Color.inkPanel.opacity(0.97).ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.inkAmber.opacity(0.25))
                .frame(height: 1)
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
            } else {
                PixelAmbientBackground()
            }
            VStack(spacing: 0) {
                ZStack {
                    Group {
                        switch selectedTab {
                        case .temple:
                            TempleView()
                        case .disciples:
                            DisciplesView()
                        case .sect:
                            SectView()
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
