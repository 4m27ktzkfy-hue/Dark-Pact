import SwiftUI
import Combine

enum MainTab: Int, CaseIterable, Identifiable {
    case temple, disciples, sect, buildings, rituals, world, more

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .temple: return "Храм"
        case .disciples: return "Ученики"
        case .sect: return "Секта"
        case .buildings: return "Строения"
        case .rituals: return "Обряды"
        case .world: return "Мир"
        case .more: return "Ещё"
        }
    }

    var symbol: String {
        switch self {
        case .temple: return "flame.fill"
        case .disciples: return "person.2.fill"
        case .sect: return "person.3.fill"
        case .buildings: return "hammer.fill"
        case .rituals: return "moon.stars.fill"
        case .world: return "map.fill"
        case .more: return "ellipsis.circle.fill"
        }
    }
}

struct PixelTabBar: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var selection: MainTab
    @Namespace private var pill

    var body: some View {
        let theme = ThemeManager.currentTheme
        let tabShape = ThemePanelShape(style: theme.cornerStyle)
        HStack(spacing: 4) {
            ForEach(MainTab.allCases) { tab in
                Button {
                    guard selection != tab else { return }
                    if reduceMotion || game.reduceMotionEnabled {
                        selection = tab
                    } else {
                        withAnimation(.easeInOut(duration: 0.22)) { selection = tab }
                    }
                    if game.hapticsOn { Haptics.tapBeat() }
                } label: {
                    VStack(spacing: 2) {
                        PixelGlyph(symbol: tab.symbol,
                                   tint: selection == tab ? .inkAmberHi : .inkDim,
                                   size: 17)
                            .shadow(color: selection == tab ? Color.inkAmber.opacity(0.7) : .clear, radius: 3)
                        Text(tab.title)
                            .font(.pixel(7, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .notifBadge(game.badgeCount(tab.badgeKey))
                    .foregroundColor(selection == tab ? .inkAmberHi : .inkDim)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background {
                        if selection == tab {
                            tabShape.fill(Color.inkRed.opacity(0.42))
                                .overlay(
                                    LinearGradient(colors: [Color.white.opacity(0.12), .clear, Color.black.opacity(0.18)],
                                                   startPoint: .top, endPoint: .bottom)
                                    .clipShape(tabShape)
                                )
                                .overlay(
                                    tabShape.stroke(Color.inkAmber.opacity(0.7), lineWidth: 1)
                                )
                                .overlay(
                                    ThemePanelShape(style: theme.cornerStyle, inset: 3)
                                        .stroke(Color.black.opacity(0.4), lineWidth: 1)
                                )
                                .shadow(color: Color.inkAmber.opacity(0.2), radius: 4, x: 0, y: 1)
                                .matchedGeometryEffect(id: "pixelTabPill", in: pill)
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
        .background {
            ZStack {
                tabShape.fill(Color.inkPanel.opacity(0.97))
                tabShape.fill(
                    LinearGradient(colors: [Color.white.opacity(0.07), .clear, Color.black.opacity(0.30)],
                                   startPoint: .top, endPoint: .bottom)
                )
            }
            .clipShape(tabShape)
            .ignoresSafeArea(edges: .bottom)
        }
        .overlay(alignment: .top) {
            VStack(spacing: 2) {
                Rectangle()
                    .fill(
                        LinearGradient(colors: [Color.inkAmber.opacity(0.0), Color.inkAmber.opacity(0.5), Color.inkAmber.opacity(0.0)],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(height: 1)
                HStack(spacing: 8) {
                    ForEach(0..<7, id: \.self) { _ in
                        Rectangle()
                            .fill(Color.inkAmber.opacity(0.20))
                            .frame(width: 3, height: 1)
                    }
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, 22)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedTab: MainTab = .temple
    private let tick = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        let effectiveReduceMotion = reduceMotion || game.reduceMotionEnabled
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            if !UIStyle.isModern {
                PixelBackdrop(patternIntensity: 0.12 + 0.08 * min(1, max(0, game.backgroundAnimationIntensity)))
            }
            if game.backgroundAnimationIntensity > 0.001 {
                Group {
                    if UIStyle.isModern {
                        ModernAmbientBackground(animated: !effectiveReduceMotion)
                    } else {
                        PixelAmbientBackground(animated: !effectiveReduceMotion)
                    }
                }
                .opacity(game.backgroundAnimationIntensity)
                .allowsHitTesting(false)
                .ignoresSafeArea()
                .id("ambient-\(effectiveReduceMotion)")
            }
            if game.particleIntensity > 0.001
                || (game.beyondDistortionActive && game.beyondDistortionKind == .eye) {
                ThemeParticleLayer()
            }
            InterfaceScaleRoot {
                ZStack {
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
                                case .buildings:
                                    BuildingsView()
                                case .rituals:
                                    RitualsView()
                                case .world:
                                    WorldView()
                                case .more:
                                    MoreView()
                                }
                            }
                            .id(selectedTab)
                            .transition(effectiveReduceMotion ? .identity : .opacity)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .animation(effectiveReduceMotion
                                   ? nil
                                   : (UIStyle.isModern
                                      ? .spring(response: 0.36, dampingFraction: 0.86)
                                      : .easeInOut(duration: 0.24)),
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
                    if game.beyondDistortionActive, let kind = game.beyondDistortionKind, kind != .eye {
                        BeyondDistortionOverlay(kind: kind)
                    }
                    if let visit = game.beyondVisit {
                        BeyondVisitOverlay(visit: visit)
                    }
                }
            }
            if let offer = game.rewardOffers.first {
                VStack {
                    RewardOfferView(offer: offer, queuedCount: game.rewardOffers.count)
                        .padding(.horizontal, 12)
                        .padding(.top, 54)
                    Spacer(minLength: 0)
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(response: 0.38, dampingFraction: 0.82), value: offer.id)
                .zIndex(20)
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
        .preferredColorScheme(.dark)
        .tint(.inkAmber)
        .crtOverlay()
    }
}
