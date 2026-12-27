import SwiftUI

/// Всплывающее уведомление на игровом экране с кнопкой «ЗАБРАТЬ».
struct RewardOfferView: View {
    @EnvironmentObject private var game: GameState
    let offer: RewardOffer
    let queuedCount: Int

    @State private var pulse = false

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .fill(offer.kind.tint.opacity(0.18))
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(offer.kind.tint.opacity(0.85), lineWidth: 2)
                    Image(systemName: offer.symbol)
                        .font(.pixel(18))
                        .foregroundColor(offer.kind.tint)
                        .scaleEffect(pulse ? 1.08 : 1.0)
                }
                .frame(width: 46, height: 46)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(offer.title.uppercased())
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        if queuedCount > 1 {
                            Text("+\(queuedCount - 1)")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Color.inkAmber.opacity(0.18))
                                .cornerRadius(3)
                        }
                    }
                    Text(offer.detail)
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(offer.kind.tint)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            Button {
                withAnimation(.easeOut(duration: 0.2)) {
                    _ = game.claimRewardOffer(offer.id)
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "hand.raised.fill")
                        .font(.pixel(11))
                    Text("ЗАБРАТЬ")
                        .font(.pixel(12, weight: .heavy))
                        .tracking(1)
                }
                .foregroundColor(.inkBone)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Color.inkRed)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(Color.inkAmberHi.opacity(0.8), lineWidth: 2))
            }
            .buttonStyle(PixelPressStyle())
            .accessibilityLabel("Забрать награду: \(offer.detail)")
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
            .stroke(offer.kind.tint.opacity(0.85), lineWidth: 2))
        .shadow(color: offer.kind.tint.opacity(0.35), radius: 10, x: 0, y: 4)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}
