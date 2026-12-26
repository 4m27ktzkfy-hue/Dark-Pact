import SwiftUI

// MARK: - Искажение интерфейса «Тем, кто за пределами»

/// Короткое атмосферное искажение экрана: мерцание, чужой глаз или
/// переставленные буквы в заголовках (заголовки обрабатываются отдельно).
struct BeyondDistortionOverlay: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let kind: BeyondDistortionKind

    var body: some View {
        Group {
            if kind == .flicker {
                TimelineView(.periodic(from: .now, by: 0.12)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let pulse = 0.5 + 0.5 * sin(t * 17.0)
                    ZStack {
                        Color.inkBackground.opacity(0.10 + 0.16 * pulse)
                        LinearGradient(colors: [Color.inkAmberHi.opacity(0.16), Color.clear, Color.inkRedBright.opacity(0.14)],
                                       startPoint: .top, endPoint: .bottom)
                            .opacity(0.45 + 0.4 * pulse)
                        VStack(spacing: 0) {
                            ForEach(0..<24, id: \.self) { index in
                                Rectangle()
                                    .fill(index % 2 == 0 ? Color.inkAmberHi.opacity(0.06) : Color.clear)
                                    .frame(height: 3)
                            }
                        }
                    }
                    .ignoresSafeArea()
                }
            } else if kind == .scramble {
                TimelineView(.periodic(from: .now, by: 0.1)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let blink = 0.5 + 0.5 * sin(t * 11.0)
                    ZStack {
                        Color.inkBackground.opacity(0.05 + 0.08 * blink)
                        VStack(spacing: 8) {
                            Text(game.beyondDistortedHeading("ТОТ, КТО ЗА ПРЕДЕЛАМИ"))
                                .font(.pixel(16, weight: .heavy))
                                .tracking(2)
                                .foregroundColor(.inkAmberHi.opacity(0.55))
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, 90)
                    }
                    .ignoresSafeArea()
                }
            }
        }
        .allowsHitTesting(false)
        .transition(.opacity)
    }
}

// MARK: - Визит сущности

struct BeyondVisitOverlay: View {
    @EnvironmentObject private var game: GameState
    let visit: BeyondVisit

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()
            VStack(spacing: 14) {
                PixelGlyph(symbol: "eye.fill", tint: .inkAmberHi, size: 34)
                Text("ТОТ, КТО ЗА ПРЕДЕЛАМИ")
                    .font(.pixel(15, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .tracking(2)
                    .multilineTextAlignment(.center)
                Text(visit.text)
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkBone.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 10) {
                    Button {
                        game.resolveBeyondVisit(accept: true)
                    } label: {
                        Text("ПРИНЯТЬ ЗНАК")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkRed))
                    Button {
                        game.resolveBeyondVisit(accept: false)
                    } label: {
                        Text("ОТВЕРНУТЬСЯ")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
                }
            }
            .padding(18)
            .frame(maxWidth: 360)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkAmberHi.opacity(0.75), lineWidth: 2))
            .padding(.horizontal, 24)
        }
    }
}
