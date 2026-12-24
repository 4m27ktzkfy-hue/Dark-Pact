import SwiftUI

// MARK: - Экран «Силы Пакта»

struct PactPowersView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var message: String?
    @State private var flash = false

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "СИЛЫ ПАКТА",
                                  subtitle: "Как божество, Пакт вершит чудеса над миром. Силы бесплатны, но после каждой нужно переждать откат.")
                    if let message {
                        Text(message)
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(Color.inkAmber.opacity(0.12))
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 1))
                    }
                    TimelineView(.periodic(from: .now, by: 1)) { _ in
                        VStack(spacing: 10) {
                            ForEach(PactPowerDef.all) { power in
                                PactPowerRow(power: power) { text in
                                    message = text
                                    pulseFlash()
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
                                        if message == text { message = nil }
                                    }
                                }
                            }
                        }
                    }
                    if game.pactBlessingActive {
                        TimelineView(.periodic(from: .now, by: 1)) { _ in
                            Text("Благословение Пакта: доход стран ×1,5, ещё \(Fmt.duration(game.pactBlessingRemaining))")
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                                .multilineTextAlignment(.center)
                                .padding(10)
                                .frame(maxWidth: .infinity)
                                .pixelPanel(border: .inkAmber.opacity(0.6))
                        }
                    }
                    Button {
                        dismiss()
                    } label: {
                        Text("ЗАКРЫТЬ")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
                    .padding(.top, 4)
                }
                .padding(14)
            }
        }
        .overlay(
            Color.inkAmberHi
                .opacity(flash ? 0.16 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.3), value: flash)
        )
        .preferredColorScheme(.dark)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Строка силы

private struct PactPowerRow: View {
    @EnvironmentObject private var game: GameState
    let power: PactPowerDef
    let onCast: (String) -> Void

    var body: some View {
        let cooldown = game.pactPowerCooldownRemaining(power)
        let canCast = game.canCastPactPower(power)
        HStack(spacing: 10) {
            PixelIconBox(symbol: power.symbol,
                         tint: cooldown > 0 ? .inkDim : power.tint,
                         size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(power.name)
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkBone)
                Text(power.desc)
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Откат: \(Fmt.duration(power.cooldown))")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim.opacity(0.7))
            }
            Spacer(minLength: 4)
            if cooldown > 0 {
                VStack(spacing: 2) {
                    Text("ОТКАТ")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                    Text(Fmt.clock(cooldown))
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkAmber)
                }
                .frame(minWidth: 68)
            } else {
                PixelBuyButton(title: "НАСЛАТЬ", caption: "", affordable: canCast) {
                    if let text = game.castPactPower(power.id) {
                        onCast(text)
                    }
                }
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(canCast ? Color.inkRed.opacity(0.85) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
    }
}
