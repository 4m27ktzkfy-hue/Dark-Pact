import SwiftUI

/// Экран «Досье»: осведомители раскрывают слабости выбранной секты-цели.
struct DossierView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    let targetID: String

    @State private var flash = false
    @State private var revealedNote: String?

    private var def: RaidTargetDef? { RaidTargetDef.def(targetID) }
    private var isMainRival: Bool { targetID == RaidTargetDef.mainRivalID }
    private var displayName: String { isMainRival ? game.rivalName : (def?.name ?? "") }
    private var weaknesses: [DossierWeaknessDef] { DossierDef.def(for: targetID)?.weaknesses ?? [] }
    private var sent: Int { game.dossierAgentsSent(targetID) }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ДОСЬЕ",
                                  subtitle: "Осведомители раскрывают слабости чужой секты. Каждая раскрытая слабость усиливает свою операцию на 50%.")
                    folderCard
                    ForEach(Array(weaknesses.enumerated()), id: \.element.id) { index, weakness in
                        weaknessRow(weakness, revealed: index < sent)
                    }
                    agentSection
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
                .opacity(flash ? 0.20 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.3), value: flash)
        )
        .preferredColorScheme(.dark)
    }

    // MARK: Тёмная папка с силуэтом секты

    @ViewBuilder
    private var folderCard: some View {
        if let def {
            let palette = def.palette
            let state = game.raidState(def.id)
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 12) {
                    RaidTargetArt(def: def, size: 88)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 5) {
                            Image(systemName: "folder.fill")
                                .font(.pixel(10))
                                .foregroundColor(palette.primary)
                            Text(isMainRival ? "ДОСЬЕ НА СОПЕРНИКА" : "ДОСЬЕ НА СЕКТУ")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkDim)
                        }
                        Text(displayName)
                            .font(.pixel(16, weight: .heavy))
                            .foregroundColor(def.palette.primary)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                        if !isMainRival {
                            PixelBadge(text: def.character.title.uppercased(), color: palette.primary)
                            Text("Предводитель: \(def.leader)")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkDim)
                                .lineLimit(2)
                                .minimumScaleFactor(0.75)
                        }
                        Text("Осведомители: \(sent)/\(DossierDef.weaknessesPerTarget)")
                            .font(.pixel(12, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                    }
                    Spacer(minLength: 0)
                }
                Text(isMainRival ? def.flavor : def.story)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !isMainRival {
                    Text("Доктрина: «\(def.doctrine)»")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let quote = def.quote(forDefeatedCount: state.defeated) {
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "quote.opening")
                                .font(.pixel(9))
                                .foregroundColor(palette.primary)
                            Text(quote)
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkBone.opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.black.opacity(0.25))
                        .cornerRadius(3)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Любимые операции (секта к ним готова): \(def.favoriteOpNames)")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkRedBright)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("Слабые операции (секта уязвима): \(def.weakOpNames)")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.inkPanelHi.opacity(0.55))
                    .cornerRadius(3)
                    if let reward = def.uniqueReward {
                        let claimed = game.raidRewardClaimed(def.id)
                        HStack(spacing: 8) {
                            Image(systemName: reward.symbol)
                                .font(.pixel(12))
                                .foregroundColor(palette.primary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("УНИКАЛЬНАЯ НАГРАДА: «\(reward.name.uppercased())»")
                                    .font(.pixel(9, weight: .heavy))
                                    .foregroundColor(palette.primary)
                                Text(reward.desc)
                                    .font(.pixel(9))
                                    .foregroundColor(.inkBone.opacity(0.9))
                            }
                            Spacer(minLength: 0)
                            if claimed {
                                PixelBadge(text: "ПОЛУЧЕНО", color: .inkAmberHi)
                            }
                        }
                        .padding(8)
                        .background(palette.primary.opacity(0.10))
                        .cornerRadius(3)
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(palette.primary.opacity(0.45), lineWidth: 1))
                    }
                }
            }
            .padding(12)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(palette.primary.opacity(0.8), lineWidth: 2))
        }
    }

    // MARK: Строка слабости

    private func weaknessRow(_ weakness: DossierWeaknessDef, revealed: Bool) -> some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 3)
                    .fill(revealed ? Color.inkAmber.opacity(0.2) : Color.inkPanelHi)
                Image(systemName: revealed ? weakness.symbol : "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(revealed ? .inkAmberHi : .inkDim)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                if revealed {
                    Text(weakness.title)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .multilineTextAlignment(.leading)
                    Text(weakness.effectText)
                        .font(.pixel(10))
                        .foregroundColor(.inkBone)
                } else {
                    Text("Слабость скрыта")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkDim)
                    Text("Следующий осведомитель раскроет её")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.75))
                }
            }
            Spacer(minLength: 0)
            if revealed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkAmberHi)
            }
        }
        .padding(10)
        .background(revealed ? Color.inkAmber.opacity(0.08) : Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(revealed ? Color.inkAmber.opacity(0.85) : Color.inkPurple.opacity(0.4), lineWidth: 2)
        )
    }

    // MARK: Осведомители

    private var agentSection: some View {
        let maxAgents = DossierDef.weaknessesPerTarget
        let cost = game.dossierAgentCost(targetID)
        let affordable = game.influence >= cost
        return VStack(spacing: 8) {
            if sent >= maxAgents {
                VStack(spacing: 5) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.pixel(20))
                        .foregroundColor(.inkAmberHi)
                    Text("ВСЕ СЛАБОСТИ РАСКРЫТЫ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Досье на эту секту собрано полностью.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            } else {
                Text("Следующий осведомитель раскроет ещё одну слабость.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                    .multilineTextAlignment(.center)
                Text("Цена: \(Fmt.n(cost)) влияния")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(affordable ? .inkAmberHi : .inkRedBright)
                Button {
                    if game.sendDossierAgent(targetID) {
                        if let last = game.dossierRevealedWeaknesses(targetID).last {
                            revealedNote = "Раскрыта слабость: \(last.fullText)"
                        }
                        pulseFlash()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                            revealedNote = nil
                        }
                    }
                } label: {
                    Text("ЗАСЛАТЬ ОСВЕДОМИТЕЛЯ")
                        .font(.pixel(16, weight: .heavy))
                        .padding(.vertical, 4)
                }
                .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                              text: affordable ? .inkBone : .inkDim))
                .disabled(!affordable)
                if !affordable {
                    Text("Не хватает влияния.")
                        .font(.pixel(9))
                        .foregroundColor(.inkRed.opacity(0.95))
                }
                if let revealedNote {
                    Text(revealedNote)
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Color.inkAmber.opacity(0.12))
                        .cornerRadius(3)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .pixelPanel()
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}
