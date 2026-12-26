import SwiftUI

/// Карточка проклятия побеждённой секты: таймер, описание и снятие
/// за 1 военный трофей или 1 эссенцию бездны.
struct SectCurseCard: View {
    @EnvironmentObject private var game: GameState
    let curse: SectCurse
    var showSource: Bool = true

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let remaining = curse.remaining(now: timeline.date)
            let active = remaining > 0
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: curse.kind.symbol)
                        .font(.pixel(12))
                        .foregroundColor(.inkRedBright)
                        .frame(width: 22)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(curse.kind.name.uppercased())
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            if curse.tier > 1 {
                                PixelBadge(text: "×\(curse.tier)", color: .inkRedBright)
                            }
                        }
                        Text(curse.kind.effectText(percent: curse.penaltyPercent))
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkRedBright)
                            .fixedSize(horizontal: false, vertical: true)
                        if showSource {
                            Text("Проклятие секты «\(curse.targetName)»")
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(active ? "Осталось: \(Fmt.clock(remaining))" : "Рассеялось")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(active ? .inkAmberHi : .inkDim)
                    }
                    Spacer(minLength: 0)
                }
                if active {
                    HStack(spacing: 8) {
                        curseButton(title: "СНЯТЬ · 1 ТРОФЕЙ",
                                    can: game.canRemoveSectCurse(curse.targetID, withTrophies: true)) {
                            game.removeSectCurse(curse.targetID, withTrophies: true)
                        }
                        curseButton(title: "СНЯТЬ · 1 ЭССЕНЦИЯ",
                                    can: game.canRemoveSectCurse(curse.targetID, withTrophies: false)) {
                            game.removeSectCurse(curse.targetID, withTrophies: false)
                        }
                    }
                }
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkRed.opacity(0.10))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkRed.opacity(0.55), lineWidth: 1))
        }
    }

    private func curseButton(title: String, can: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(can ? .inkBone : .inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(can ? Color.inkRed : Color.inkPanelHi)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.45), lineWidth: 1))
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!can)
    }
}
