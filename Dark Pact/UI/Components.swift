import SwiftUI
import Combine

// MARK: - Верхняя панель: влияние, ученики, доход в секунду (на каждом экране)

struct TopBar: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.pixel(13))
                        .foregroundColor(.inkAmber)
                    Text(Fmt.n(game.influence))
                        .font(.pixel(21, weight: .heavy))
                        .foregroundColor(.inkBone)
                }
                HStack(spacing: 5) {
                    Image(systemName: "person.2.fill")
                        .font(.pixel(9))
                        .foregroundColor(.inkRedBright)
                    Text("\(Fmt.n(game.followers)) учеников  ·  +\(Fmt.rate(game.incomePerSecond)) /с")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.inkPanel.opacity(0.9))
    }
}

// MARK: - Всплывающие числа над алтарём

struct FloatLabel: View {
    let text: String
    @State private var risen = false

    var body: some View {
        Text(text)
            .font(.pixel(15, weight: .heavy))
            .foregroundColor(.inkAmberHi)
            .shadow(color: .black.opacity(0.9), radius: 0, x: 1, y: 1)
            .offset(y: risen ? -80 : 0)
            .opacity(risen ? 0 : 1)
            .onAppear {
                withAnimation(.easeOut(duration: 1.1)) { risen = true }
            }
    }
}

// MARK: - Модал оффлайн-дохода

struct OfflineGainsView: View {
    let gains: OfflineGains
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "moon.zzz.fill")
                    .font(.pixel(30))
                    .foregroundColor(.inkAmber)
                Text("ПОКА ВАС НЕ БЫЛО")
                    .font(.pixel(17, weight: .heavy))
                    .foregroundColor(.inkBone)
                Text("Тьма работала \(Fmt.duration(gains.seconds))")
                    .font(.pixel(11))
                    .foregroundColor(.inkDim)
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "flame.fill")
                            .font(.pixel(12))
                            .foregroundColor(.inkAmber)
                        Text("Влияние").font(.pixel(12)).foregroundColor(.inkDim)
                        Spacer()
                        Text("+\(Fmt.n(gains.influence))")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                    }
                    if gains.followers > 0.5 {
                        HStack {
                            Image(systemName: "person.2.fill")
                                .font(.pixel(12))
                                .foregroundColor(.inkRedBright)
                            Text("Ученики").font(.pixel(12)).foregroundColor(.inkDim)
                            Spacer()
                            Text("+\(Fmt.n(gains.followers, decimals: 1))")
                                .font(.pixel(13, weight: .heavy))
                                .foregroundColor(.inkRedBright)
                        }
                    }
                }
                .padding(12)
                .background(Color.inkBackground.opacity(0.6))
                .cornerRadius(4)
                Button("ПРИНЯТЬ ДАР") { onDismiss() }
                    .buttonStyle(PixelButtonStyle(base: .inkRed))
            }
            .padding(16)
            .background(Color.inkPanel)
            .cornerRadius(4)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.inkAmber.opacity(0.7), lineWidth: 2))
            .padding(.horizontal, 36)
        }
    }
}
