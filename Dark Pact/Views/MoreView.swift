import SwiftUI

struct MoreView: View {
    @EnvironmentObject private var game: GameState
    @State private var confirmReset = false

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 14) {
                    ledgerSection
                    settingsSection
                    dangerSection
                    footer
                }
                .padding(14)
            }
        }
        .confirmationDialog("Сжечь всё?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Сжечь всё и начать заново", role: .destructive) {
                game.reset()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Прогресс будет потерян навсегда. Тьма не прощает.")
        }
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

    private var ledgerSection: some View {
        VStack(spacing: 10) {
            Text("ЛЕТОПИСЬ СЕКТЫ")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            VStack(spacing: 9) {
                statRow("Всего влияния собрано", Fmt.n(game.totalInfluence))
                statRow("Всего проповедей", Fmt.n(Double(game.totalTaps)))
                statRow("Учеников сейчас", Fmt.n(game.followers))
                statRow("Доход в секунду", "+\(Fmt.rate(game.incomePerSecond))")
                statRow("Множитель артефактов", "×\(Fmt.rate(game.multiplier))")
                statRow("В секте уже", Fmt.duration(Date().timeIntervalSince(game.startedAt)))
            }
            .padding(12)
            .pixelPanel()
        }
    }

    private var settingsSection: some View {
        VStack(spacing: 12) {
            Text("НАСТРОЙКИ")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            VStack(spacing: 10) {
                Toggle(isOn: $game.hapticsOn) {
                    Text("Тактильный отклик")
                        .font(.pixel(12))
                        .foregroundColor(.inkBone)
                }
                .tint(.inkRed)
                .onChange(of: game.hapticsOn) { _, _ in game.save() }
                Divider().background(Color.inkPurple.opacity(0.5))
                statRow("Оффлайн-доход", "60% · до 4 ч")
                statRow("Автосохранение", "каждые 5 с")
            }
            .padding(12)
            .pixelPanel()
        }
    }

    private var dangerSection: some View {
        VStack(spacing: 8) {
            Button {
                confirmReset = true
            } label: {
                Text("СЖЕЧЬ ВСЁ И НАЧАТЬ ЗАНОВО")
            }
            .buttonStyle(PixelButtonStyle(base: .inkRed))
        }
    }

    private var footer: some View {
        Text("Dark Pact · Тёмный Пакт · v1.0\nТапни алтарь. Вербуй. Распространяйся.")
            .font(.pixel(9))
            .foregroundColor(.inkDim.opacity(0.7))
            .multilineTextAlignment(.center)
    }
}
