import SwiftUI
import Foundation

// MARK: - Пиксельная дуэль: столбы храма игрока и алтаря соперника

struct DuelBarArt: View {
    let playerShare: CGFloat

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            GeometryReader { geo in
                let share = max(0.04, min(0.96, playerShare))
                VStack(spacing: 5) {
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.inkPurple.opacity(0.3))
                        Capsule()
                            .fill(
                                LinearGradient(colors: [.inkAmberHi, .inkRedBright],
                                               startPoint: .leading,
                                               endPoint: .trailing)
                            )
                            .frame(width: max(14, geo.size.width * share))
                            .shadow(color: Color.inkRedBright.opacity(0.55), radius: 8, y: 2)
                    }
                    .frame(height: 14)
                    HStack {
                        Text("ТЫ")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Spacer()
                        Text("СОПЕРНИК")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkRedBright)
                    }
                }
            }
            .frame(height: 38)
        } else {
            Canvas { context, size in
                let cols: CGFloat = 20
                let rows: CGFloat = 14
                let cell = min(size.width / cols, size.height / rows)
                let ox = (size.width - cell * cols) / 2
                let oy = (size.height - cell * rows) / 2

                func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
                    context.fill(
                        Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                        with: .color(color)
                    )
                }

                let share = max(0.02, min(0.98, playerShare))
                let pHeight = max(1, Int((share * 10).rounded()))
                let rHeight = max(1, Int(((1 - share) * 10).rounded()))
                let playerLeads = pHeight >= rHeight

                px(0, 12, 20, 1, Color.inkPanelHi)
                px(0, 13, 20, 1, Color.inkPanel)

                func bar(_ x: Int, _ height: Int, _ isPlayer: Bool) {
                    let winner = isPlayer == playerLeads
                    for i in 0..<height {
                        px(CGFloat(x), CGFloat(11 - i), 4, 1, winner ? .inkRedBright : .inkPurple)
                    }
                    let topY = CGFloat(11 - height)
                    if isPlayer {
                        px(CGFloat(x + 1), topY - 1, 1, 1, .inkAmber)
                        px(CGFloat(x + 2), topY - 1, 2, 1, .inkAmber)
                    } else {
                        px(CGFloat(x + 1), topY - 1, 1, 1, .inkRedBright)
                        px(CGFloat(x + 2), topY - 1, 2, 1, .inkRed)
                    }
                }

                bar(2, pHeight, true)
                bar(14, rHeight, false)
            }
            .aspectRatio(20 / 14, contentMode: .fit)
        }
    }
}

// MARK: - Экран «Рейды»: отдельная игра атак на чужие секты

struct RaidsView: View {
    @EnvironmentObject private var game: GameState
    @State private var selectedTarget: String = RaidTargetDef.all.first?.id ?? ""
    @State private var outcome: RaidOutcome?
    @State private var flash = false
    @State private var showDossier = false
    @State private var dossierTargetID: String = RaidTargetDef.all.first?.id ?? ""
    @State private var showAbyss = false
    @State private var showTrials = false
    @State private var showVatican = false

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ВОЙНА СЕКТ",
                                  subtitle: "Отдельная игра: налёты на убежища, истребление, сжигание архивов, пропаганда и крестовые походы против чужих культов.")
                    raidSummary
                    abyssButton
                    trialsButton
                    if game.vaticanUnlocked {
                        vaticanButton
                    }
                    mainRivalSection
                    otherSectsSection
                    operationsSection
                    feedPanel
                }
                .padding(14)
            }
        }
        .sheet(isPresented: $showDossier) {
            DossierView(targetID: dossierTargetID)
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showAbyss) {
            AbyssTreeView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showTrials) {
            AbyssTrialsView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showVatican) {
            VaticanSiegeView()
                .presentationBackground(Color.inkBackground)
        }
        .overlay(flashOverlay)
        .overlay(resultOverlay)
    }

    // MARK: Сводка силы рейдов

    private var raidSummary: some View {
        VStack(spacing: 9) {
            StatRow(label: "Сила рейдов", value: Fmt.n(game.raidPower), valueColor: .inkAmberHi)
            StatRow(label: "Военные трофеи", value: "\(game.raidTrophies) · +\(Int(game.raidTrophyMultiplier * 100 - 100))% дохода")
            StatRow(label: "Побед / поражений", value: "\(game.totalRaidsWon) / \(game.totalRaidsLost)")
            StatRow(label: "Разгромлено сект", value: "\(game.totalRaidsDefeated)")
            if game.raidRitualBoost > 1 {
                StatRow(label: "Железный поход", value: "×\(Fmt.rate(game.raidRitualBoost)) к силе рейдов", valueColor: .inkAmberHi)
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.6))
    }

    // MARK: Древо бездны

    private var abyssButton: some View {
        Button {
            showAbyss = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "sparkles", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ДРЕВО БЕЗДНЫ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Эссенции: \(game.abyssEssence) · благословений: \(game.abyssBlessings.count) из \(AbyssBlessingDef.all.count)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.pixel(12))
                    .foregroundColor(.inkDim)
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.7), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    // MARK: Испытания бездны

    private var trialsButton: some View {
        Button {
            showTrials = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "door.left.hand.open", tint: .inkRedBright, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ИСПЫТАНИЯ БЕЗДНЫ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Этаж \(game.abyssTrialFloor + 1) из \(AbyssFloorDef.all.count) · эссенции: \(game.abyssEssence) · цикл №\(game.abyssTrialCycle + 1)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.pixel(12))
                    .foregroundColor(.inkDim)
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkRed.opacity(0.75), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    // MARK: Осада Ватикана

    private var vaticanButton: some View {
        let completed = game.vaticanCompleted
        let subtitle: String
        if completed {
            subtitle = "Осада завершена · новая через \(vaticanRaidsCooldownText(game.vaticanCooldownRemaining))"
        } else {
            subtitle = "Сломлено фаз: \(min(game.vaticanPhase, VaticanPhaseDef.all.count)) из \(VaticanPhaseDef.all.count) · сила рейда: \(Fmt.n(game.raidPower))"
        }
        return Button {
            showVatican = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "building.columns.fill", tint: .inkRedBright, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ОСАДА ВАТИКАНА")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(subtitle)
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.pixel(12))
                    .foregroundColor(.inkDim)
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkRed.opacity(0.8), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    // MARK: Главный соперник (дуэль за мир)

    private var mainRivalSection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ГЛАВНЫЙ СОПЕРНИК",
                          subtitle: "\(game.rivalName) растут даже офлайн и могут захватить твою страну.")
            duelPanel
            threatPanel
            rivalTargetCard
            rivalOperationsSection
            attackSection
            crusadeSection
            personaSection
        }
    }

    private var duelPanel: some View {
        VStack(spacing: 8) {
            DuelBarArt(playerShare: playerShare)
                .frame(maxWidth: .infinity)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("ТЫ")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text(Fmt.n(game.runInfluence))
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(game.rivalName.uppercased())
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkRedBright)
                    Text(Fmt.n(game.rivalInfluence))
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                }
            }
        }
        .padding(12)
        .pixelPanel(border: .inkRed.opacity(0.7))
    }

    private var playerShare: CGFloat {
        let total = game.runInfluence + game.rivalInfluence
        guard total > 0 else { return 0.5 }
        return CGFloat(game.runInfluence / total)
    }

    private var threatPanel: some View {
        VStack(spacing: 8) {
            if game.rivalStunned {
                let stunLeft = (game.rivalStunnedUntil ?? .distantPast).timeIntervalSinceNow
                Text("\(game.rivalName) подавлены крестовым походом")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .multilineTextAlignment(.center)
                Text("Их влияние медленно сгорает: ещё \(Fmt.duration(max(0, stunLeft)))")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            } else if let protected = game.protectedTargetInfo() {
                Text("Страна \(protected.country.name) под защитой стражей границ")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .multilineTextAlignment(.center)
                Text("Захват заблокирован: ещё \(Fmt.duration(protected.remaining))")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkAmber)
            } else if let threat = game.captureCountdown() {
                if threat.seconds <= 0.5 {
                    Text("\(game.rivalName) готовы захватить страну \(threat.country.name)!")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkRedBright)
                        .multilineTextAlignment(.center)
                } else {
                    Text("До захвата страны \(threat.country.name):")
                        .font(.pixel(11))
                        .foregroundColor(.inkDim)
                    Text(Fmt.duration(threat.seconds))
                        .font(.pixel(17, weight: .heavy))
                        .foregroundColor(.inkRedBright)
                }
            } else {
                Text("Твои страны в безопасности — пока у тебя нет ни одной.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .pixelPanel()
    }

    // MARK: Карточка главного соперника и операции против него

    private var rivalTargetCard: some View {
        let targetID = RaidTargetDef.mainRivalID
        let state = game.raidState(targetID)
        let maxPower = game.raidTargetMaxPower(targetID)
        let persona = game.rivalPersona
        return VStack(spacing: 9) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: persona.symbol, tint: .inkRedBright, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(game.rivalName)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(persona.flavor)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                }
                Spacer()
            }
            SegmentBar(total: 10,
                       filled: maxPower > 0 ? Int((state.power / maxPower * 10).rounded()) : 0,
                       color: .inkRedBright, height: 8)
            StatRow(label: "Сила", value: "\(Fmt.n(state.power)) / \(Fmt.n(maxPower))", valueColor: .inkRedBright)
            StatRow(label: "Паства", value: Fmt.n(state.followers))
            StatRow(label: "Архивы", value: "\(state.archives)")
            StatRow(label: "Вера паствы", value: "\(Int(state.morale.rounded()))%")
            StatRow(label: "Репутация", value: "\(Int(state.reputation.rounded()))%")
            if state.defeated > 0 {
                StatRow(label: "Разгромлен раз",
                        value: "\(state.defeated) · волна сильнее в \(Fmt.n(pow(3, Double(state.defeated))))×",
                        valueColor: .inkAmberHi)
            }
            ForEach(game.dossierRevealedWeaknesses(targetID)) { weakness in
                HStack(spacing: 6) {
                    Image(systemName: weakness.symbol)
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi)
                    Text(weakness.fullText)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Color.inkAmber.opacity(0.10))
                .cornerRadius(3)
                .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.inkAmber.opacity(0.5), lineWidth: 1))
            }
            Button {
                dossierTargetID = targetID
                showDossier = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "folder.fill")
                        .font(.pixel(11))
                        .foregroundColor(.inkAmber)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("ДОСЬЕ")
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                        Text("Осведомители: \(game.dossierAgentsSent(targetID))/\(DossierDef.weaknessesPerTarget)")
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Color.inkPanelHi.opacity(0.7))
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 1))
                .contentShape(Rectangle())
            }
            .buttonStyle(PixelPressStyle())
        }
        .padding(12)
        .pixelPanel(border: .inkRed.opacity(0.7))
    }

    private var rivalOperationsSection: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
            VStack(spacing: 10) {
                SectionHeader(title: "ОПЕРАЦИИ ПРОТИВ «\(game.rivalName.uppercased())»",
                              subtitle: "Та же система операций, что и против чужих сект: цена, шанс успеха, откат и последствия для силы, паствы и архивов.")
                ForEach(RaidOperationDef.all) { op in
                    RaidOperationRow(op: op, targetID: RaidTargetDef.mainRivalID) { result in
                        outcome = result
                        pulseFlash()
                    }
                }
            }
        }
    }

    private var attackSection: some View {
        let cost = game.attackCost()
        let affordable = game.influence >= cost
        let boostLeft = (game.attackBoostEnds ?? .distantPast).timeIntervalSinceNow
        return VStack(spacing: 8) {
            Button {
                if game.attackRival() { pulseFlash() }
            } label: {
                Text("АТАКОВАТЬ  ЗА \(Fmt.n(cost)) ВЛИЯНИЯ")
            }
            .buttonStyle(PixelButtonStyle(base: .inkRed))
            .disabled(!affordable)
            Text(affordable
                 ? "Соперник потеряет 40% влияния, а твой доход удвоится на час."
                 : "Не хватает влияния для атаки.")
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
            if boostLeft > 0 {
                Text("Буст дохода ×2: ещё \(Fmt.duration(boostLeft))")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
            }
        }
    }

    private var crusadeSection: some View {
        let cost = game.crusadeCost()
        let affordable = game.influence >= cost
        let step = game.crusadeStep
        let nextBoost = step < GameState.crusadeBoosts.count ? GameState.crusadeBoosts[step] : 0
        let crusadeLeft = (game.crusadeBoostEnds ?? .distantPast).timeIntervalSinceNow
        return VStack(spacing: 10) {
            Text("КРЕСТОВЫЙ ПОХОД")
                .font(.pixel(11))
                .tracking(3)
                .foregroundColor(.inkDim)
            SegmentBar(total: 5, filled: step, color: .inkRedBright, height: 10)
            Text(step == 0
                 ? "Пять атак крестом. Первая даст ×2 дохода на час, пятая — ×5 и выбьет соперника в минус на 6 часов."
                 : "Атака \(step + 1) из 5 · цена \(Fmt.n(cost)) · буст ×\(Fmt.rate(nextBoost)) на час")
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
            Button {
                if game.launchCrusadeStep() { pulseFlash() }
            } label: {
                Text(step == 0 ? "ОБЪЯВИТЬ КРЕСТОВЫЙ ПОХОД" : "АТАКА \(step + 1) ИЗ 5  ЗА \(Fmt.n(cost))")
            }
            .buttonStyle(PixelButtonStyle(base: .inkRed))
            .disabled(!affordable)
            if crusadeLeft > 0, let value = game.crusadeBoostValue {
                Text("Крестовый буст ×\(Fmt.rate(value)): ещё \(Fmt.duration(crusadeLeft))")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
            }
        }
        .padding(12)
        .pixelPanel(border: .inkRed.opacity(0.7))
    }

    private var personaSection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ЛИК СОПЕРНИКА",
                          subtitle: "Смена лика перерождает соперника: его влияние упадёт до четверти.")
            ForEach(RivalArchetype.allCases) { archetype in
                PersonaRow(archetype: archetype)
            }
        }
    }

    // MARK: Другие секты и операции

    private var selectedDef: RaidTargetDef {
        RaidTargetDef.def(selectedTarget) ?? RaidTargetDef.all[0]
    }

    private var otherSectsSection: some View {
        let def = selectedDef
        let state = game.raidState(def.id)
        let maxPower = def.maxPower(defeated: state.defeated)
        return VStack(spacing: 10) {
            SectionHeader(title: "ДРУГИЕ СЕКТЫ",
                          subtitle: "Выбери цель. У каждой секты своя сила, архивы и вера паствы — и свои способы её сломать.")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(RaidTargetDef.all) { target in
                        TargetChip(target: target, selected: target.id == selectedTarget) {
                            selectedTarget = target.id
                        }
                    }
                }
                .padding(.vertical, 2)
            }
            VStack(spacing: 9) {
                HStack(spacing: 10) {
                    PixelIconBox(symbol: def.symbol, tint: .inkRedBright, size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(def.name)
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text(def.flavor)
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                    }
                    Spacer()
                }
                SegmentBar(total: 10,
                           filled: maxPower > 0 ? Int((state.power / maxPower * 10).rounded()) : 0,
                           color: .inkRedBright, height: 8)
                StatRow(label: "Сила", value: "\(Fmt.n(state.power)) / \(Fmt.n(maxPower))", valueColor: .inkRedBright)
                StatRow(label: "Паства", value: Fmt.n(state.followers))
                StatRow(label: "Архивы", value: "\(state.archives)")
                StatRow(label: "Вера паствы", value: "\(Int(state.morale.rounded()))%")
                StatRow(label: "Репутация", value: "\(Int(state.reputation.rounded()))%")
                if state.defeated > 0 {
                    StatRow(label: "Разгромлена раз", value: "\(state.defeated) · волна сильнее в \(Fmt.n(pow(3, Double(state.defeated))))×",
                            valueColor: .inkAmberHi)
                }
                ForEach(game.dossierRevealedWeaknesses(def.id)) { weakness in
                    HStack(spacing: 6) {
                        Image(systemName: weakness.symbol)
                            .font(.pixel(9))
                            .foregroundColor(.inkAmberHi)
                        Text(weakness.fullText)
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.inkAmber.opacity(0.10))
                    .cornerRadius(3)
                    .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.inkAmber.opacity(0.5), lineWidth: 1))
                }
                Button {
                    dossierTargetID = def.id
                    showDossier = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "folder.fill")
                            .font(.pixel(11))
                            .foregroundColor(.inkAmber)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("ДОСЬЕ")
                                .font(.pixel(11, weight: .heavy))
                                .foregroundColor(.inkBone)
                            Text("Осведомители: \(game.dossierAgentsSent(def.id))/\(DossierDef.weaknessesPerTarget)")
                                .font(.pixel(9))
                                .foregroundColor(.inkDim)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.pixel(10))
                            .foregroundColor(.inkDim)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.inkPanelHi.opacity(0.7))
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
            }
            .padding(12)
            .pixelPanel(border: .inkRed.opacity(0.7))
        }
    }

    private var operationsSection: some View {
        let def = selectedDef
        return TimelineView(.periodic(from: .now, by: 0.5)) { _ in
            VStack(spacing: 10) {
                SectionHeader(title: "ОПЕРАЦИИ ПРОТИВ «\(def.name.uppercased())»",
                              subtitle: "У каждой операции своя цена, сложность, откат и эффект. Шанс зависит от твоей силы рейдов и силы цели.")
                ForEach(RaidOperationDef.all) { op in
                    RaidOperationRow(op: op, targetID: def.id) { result in
                        outcome = result
                        pulseFlash()
                    }
                }
            }
        }
    }

    // MARK: Лента

    private var feedPanel: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ЛЕТА СОПЕРНИКА")
            if game.rivalFeed.isEmpty {
                Text("\(game.rivalName) пока тихо точат свои свечи.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(game.rivalFeed.prefix(10))) { entry in
                        HStack(alignment: .top, spacing: 8) {
                            Text(Fmt.logDate(entry.date))
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                                .frame(width: 62, alignment: .leading)
                            Text(entry.text)
                                .font(.pixel(10))
                                .foregroundColor(.inkBone.opacity(0.9))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .padding(12)
                .pixelPanel()
            }
        }
    }

    // MARK: Оверлеи

    private var flashOverlay: some View {
        Color.inkRedBright
            .opacity(flash ? 0.18 : 0)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(.easeInOut(duration: 0.3), value: flash)
    }

    @ViewBuilder
    private var resultOverlay: some View {
        if let outcome {
            ZStack {
                Color.black.opacity(0.78).ignoresSafeArea()
                VStack(spacing: 12) {
                    Image(systemName: outcome.defeated ? "crown.fill" : outcome.success ? "shield.fill" : "xmark.shield.fill")
                        .font(.pixel(28))
                        .foregroundColor(outcome.success ? .inkAmberHi : .inkRedBright)
                    Text(outcome.defeated
                         ? (outcome.isMainRival ? "СОПЕРНИК РАЗГРОМЛЕН" : "СЕКТА РАЗГРОМЛЕНА")
                         : outcome.success ? "УСПЕХ" : "ПРОВАЛ")
                        .font(.pixel(15, weight: .heavy))
                        .foregroundColor(outcome.success ? .inkAmberHi : .inkRedBright)
                        .tracking(2)
                    Text("\(outcome.operationName) · \(outcome.targetName)")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .multilineTextAlignment(.center)
                    Text(outcome.text)
                        .font(.pixel(11))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                    Button("ПОНЯТНО") {
                        self.outcome = nil
                    }
                    .buttonStyle(PixelButtonStyle(base: outcome.success ? .inkRed : .inkPanelHi))
                }
                .padding(16)
                .background(Color.inkPanel)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke((outcome.success ? Color.inkAmber : Color.inkRed).opacity(0.8), lineWidth: 2))
                .padding(.horizontal, 30)
            }
        }
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Карточка цели

struct TargetChip: View {
    @EnvironmentObject private var game: GameState
    let target: RaidTargetDef
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let state = game.raidState(target.id)
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: target.symbol)
                    .font(.pixel(16))
                    .foregroundColor(selected ? .inkAmberHi : .inkAmber.opacity(0.7))
                Text(target.name)
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(selected ? .inkBone : .inkDim)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(Fmt.n(state.power))
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(selected ? .inkAmberHi : .inkDim)
                if state.defeated > 0 {
                    PixelBadge(text: "×\(state.defeated)", color: .inkAmber)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 9)
            .frame(width: 118, height: 106)
            .background(selected ? Color.inkPurple.opacity(0.5) : Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(selected ? Color.inkAmber.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }
}

// MARK: - Строка операции

struct RaidOperationRow: View {
    @EnvironmentObject private var game: GameState
    let op: RaidOperationDef
    let targetID: String
    let onPerform: (RaidOutcome) -> Void

    @State private var flash = false

    var body: some View {
        let requirement = game.raidRequirementText(op)
        let cooldown = game.raidCooldownRemaining(op)
        let cost = game.raidOperationCost(op, targetID: targetID)
        let chance = game.raidSuccessChance(op, targetID: targetID)
        let weaknessBonus = game.dossierWeaknessBonus(targetID, op: op.id)
        let affordable = requirement == nil && cooldown <= 0 && game.influence >= cost

        HStack(spacing: 10) {
            PixelIconBox(symbol: op.symbol,
                         tint: requirement == nil ? .inkAmber : .inkDim.opacity(0.7),
                         size: 42)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(op.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    if requirement == nil && cooldown <= 0 {
                        PixelBadge(text: "\(Int((chance * 100).rounded()))%", color: chance >= 0.5 ? .inkAmberHi : .inkRedBright)
                    }
                }
                Text(op.effectText)
                    .font(.pixel(9))
                    .foregroundColor(.inkAmberHi.opacity(0.85))
                if weaknessBonus > 1 {
                    Text("Слабость раскрыта: +50% к эффекту")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                }
                if let requirement {
                    Text("ЗАПЕРТО · \(requirement)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkRed.opacity(0.95))
                } else {
                    Text(op.desc)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.75))
                }
            }
            Spacer(minLength: 4)
            if requirement != nil {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRed.opacity(0.6))
            } else if cooldown > 0 {
                VStack(spacing: 2) {
                    Text("ОТКАТ")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                    Text(Fmt.clock(cooldown))
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkAmber)
                }
                .frame(minWidth: 74)
            } else {
                PixelBuyButton(title: "ПРОВЕСТИ", caption: Fmt.n(cost), affordable: affordable) {
                    if let result = game.performRaidOperation(op.id, targetID: targetID) {
                        onPerform(result)
                        withAnimation(.easeOut(duration: 0.25)) { flash = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            withAnimation(.easeOut(duration: 0.35)) { flash = false }
                        }
                    }
                }
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkRed.opacity(0.9)
                        : requirement == nil ? Color.inkPurple.opacity(0.5)
                        : Color.inkPurple.opacity(0.28), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }
}

// MARK: - Лик соперника

struct PersonaRow: View {
    @EnvironmentObject private var game: GameState
    let archetype: RivalArchetype

    @State private var flash = false

    private var persona: RivalPersona { RivalPersona.forArchetype(archetype) }
    private var current: Bool { game.rivalArchetype == archetype }

    private var statsText: String {
        let loMinutes = max(1, Int(persona.actionInterval.lowerBound / 60))
        let hiMinutes = max(1, Int(persona.actionInterval.upperBound / 60))
        return "Рост ×\(Fmt.rate(persona.rateFactor)) · действия каждые ~\(loMinutes)–\(hiMinutes) мин · захват при ×\(Fmt.rate(persona.captureNeedFactor)) влияния"
    }

    var body: some View {
        Button {
            guard !current else { return }
            if game.chooseArchetype(archetype) { pulseFlash() }
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: persona.symbol,
                             tint: current ? .inkAmberHi : .inkAmber.opacity(0.7),
                             size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(persona.name)
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                        if current {
                            PixelBadge(text: "ТЕКУЩИЙ ЛИК", color: .inkAmberHi)
                        }
                    }
                    Text(persona.flavor)
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Text(statsText)
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi.opacity(0.85))
                }
                Spacer()
                if !current {
                    Image(systemName: "chevron.right")
                        .font(.pixel(12))
                        .foregroundColor(.inkDim)
                }
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(current ? Color.inkAmber.opacity(0.8) : Color.inkPurple.opacity(0.45), lineWidth: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
                    .allowsHitTesting(false)
            )
            .contentShape(Rectangle())
            .animation(.easeInOut(duration: 0.3), value: flash)
        }
        .buttonStyle(PixelPressStyle())
        .disabled(current)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

private func vaticanRaidsCooldownText(_ seconds: TimeInterval) -> String {
    let total = Int(max(0, seconds))
    if total >= 86400 {
        return "\(total / 86400) д \((total % 86400) / 3600) ч"
    }
    return Fmt.duration(seconds)
}
