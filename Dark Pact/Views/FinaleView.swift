import SwiftUI
import Foundation

/// Финальная сцена: корона над глобусом, под ней залитые красным контуры всех регионов.
struct CrownGlobeArt: View {
    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let pulse = 0.5 + 0.5 * sin(t * 1.6)
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [Color.inkPurple.opacity(0.55), Color.inkBackground],
                                             center: .center,
                                             startRadius: 10,
                                             endRadius: 120))
                        .frame(width: 200, height: 200)
                        .overlay(Circle().stroke(Color.inkAmber.opacity(0.3 + 0.25 * pulse), lineWidth: 1.5))
                        .overlay(
                            Circle()
                                .trim(from: 0, to: 0.32)
                                .stroke(Color.inkAmberHi.opacity(0.75),
                                        style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                                .rotationEffect(.degrees(t * 26))
                                .padding(8)
                        )
                        .shadow(color: Color.inkAmber.opacity(0.22 + 0.2 * pulse), radius: 24)
                    Image(systemName: "globe.europe.africa.fill")
                        .font(.system(size: 86, weight: .semibold))
                        .foregroundColor(.inkPurple.opacity(0.92))
                    Image(systemName: "crown.fill")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(.inkAmberHi)
                        .shadow(color: Color.inkAmber.opacity(0.85), radius: 12)
                        .offset(y: -66)
                        .scaleEffect(1 + 0.04 * pulse)
                }
            }
            .frame(height: 220)
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                Canvas(rendersAsynchronously: true) { context, size in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let pulse = 0.5 + 0.5 * sin(t * 1.6)
                    let cols: CGFloat = 24
                    let rows: CGFloat = 20
                    let cell = min(size.width / cols, size.height / rows)
                    let ox = (size.width - cell * cols) / 2
                    let oy = (size.height - cell * rows) / 2

                    func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
                        context.fill(
                            Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                            with: .color(color)
                        )
                    }

                    let bone = Color.inkBone
                    let globe = Color.inkPurple
                    let globeLite = Color.inkPurple.opacity(0.7)

                    // Корона
                    let crownGlow = 0.12 + 0.10 * pulse
                    px(6, 0, 12, 7, .inkAmber.opacity(crownGlow))
                    px(8, 4, 8, 2, .inkAmber)
                    px(7, 5, 10, 2, .inkAmber)
                    for spike in [8, 10, 12, 14] {
                        let height: CGFloat = spike == 12 ? 3 : 2
                        px(CGFloat(spike), 5 - height, 1, height + 1, .inkAmberHi)
                    }
                    px(10, 3, 1, 1, .inkRedBright)
                    px(14, 3, 1, 1, .inkRedBright)

                    // Глобус
                    let gcx = 12.0, gcy = 12.0, gr = 4.4
                    for y in 7..<18 {
                        for x in 7..<17 {
                            let pxd = Double(x) + 0.5
                            let pyd = Double(y) + 0.5
                            let d = hypot(pxd - gcx, pyd - gcy)
                            if abs(d - gr) < 0.45 {
                                px(CGFloat(x), CGFloat(y), 1, 1, bone)
                            } else if d < gr {
                                let shade = (x * 5 + y * 11) % 13
                                px(CGFloat(x), CGFloat(y), 1, 1, shade == 0 ? globeLite : globe)
                                if (x * 3 + y * 7) % 17 == 0 {
                                    px(CGFloat(x), CGFloat(y), 1, 1, globeLite)
                                }
                            }
                        }
                    }

                    // Все страны мира — залитые красным контуры
                    let regionRed = Color.inkRedBright
                    let regionFill = Color(red: 0.35, green: 0.05, blue: 0.08)
                    for i in 0..<13 {
                        let rx = CGFloat(i) * 1.8 + 0.2
                        px(rx, 18, 1.4, 1, regionRed)
                        px(rx, 19, 1.4, 1, regionFill)
                    }
                    px(0, 19, 24, 1, .black.opacity(0.4))
                }
            }
            .aspectRatio(24 / 20, contentMode: .fit)
        }
    }
}

/// Финальный экран «Земля под Пактом».
struct FinaleView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var flash = false

    private var crownAccepted: Bool { game.relicCollected(.worldCrown) }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 14) {
                    Text("ЗЕМЛЯ ПОД ПАКТОМ")
                        .font(.pixel(20, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(.inkAmberHi)
                        .multilineTextAlignment(.center)
                    CrownGlobeArt()
                        .frame(maxWidth: .infinity)
                    statsPanel
                    rewardSection
                    Button {
                        dismiss()
                    } label: {
                        Text("ЗАКРЫТЬ")
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PixelPressStyle())
                }
                .padding(16)
            }
        }
        .overlay(
            Color.inkAmberHi.opacity(flash ? 0.25 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        )
        .animation(.easeInOut(duration: 0.35), value: flash)
        .preferredColorScheme(.dark)
    }

    private var statsPanel: some View {
        VStack(spacing: 9) {
            statRow("Всего влияния собрано", Fmt.n(game.totalInfluence))
            statRow("Перерождения", "\(game.rebirths)")
            statRow("Время в секте", Fmt.duration(Date().timeIntervalSince(game.startedAt)))
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.pixel(11))
                .foregroundColor(.inkDim)
            Spacer()
            Text(value)
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(.inkBone)
        }
    }

    @ViewBuilder
    private var rewardSection: some View {
        if crownAccepted {
            VStack(spacing: 6) {
                Image(systemName: "crown.fill")
                    .font(.pixel(22))
                    .foregroundColor(.inkAmberHi)
                Text("Корона Мира открыта в галерее реликвий")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                Text("+100% ко всему доходу. Земля под Пактом — навсегда.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .pixelPanel(border: .inkAmber)
        } else {
            VStack(spacing: 10) {
                Button {
                    if game.acceptCrownRelic() {
                        withAnimation(.easeOut(duration: 0.3)) { flash = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            withAnimation(.easeOut(duration: 0.4)) { flash = false }
                        }
                    }
                } label: {
                    Text("ПРИНЯТЬ КОРОНУ")
                        .font(.pixel(16, weight: .heavy))
                        .foregroundColor(.inkBackground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color.inkAmber)
                        .cornerRadius(UIStyle.smallRadius)
                        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.55), lineWidth: 2))
                        .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
                Text("Уникальная реликвия: +100% ко всему доходу навсегда.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            }
        }
    }
}
