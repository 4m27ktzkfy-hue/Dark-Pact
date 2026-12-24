import SwiftUI

// MARK: - Экран «Секта»: профиль, ранг, люди и вера

struct SectView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var editingProfile = false

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "СЕКТА",
                                  subtitle: "Профиль секты, её ранг и люди. Людей мало, но каждый приносит весомый дар — и может уйти, если вера иссякнет.")
                    profileCard
                    rankSection
                    peopleSection
                    faithTasksSection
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
        .sheet(isPresented: $editingProfile) {
            SectProfileEditorView(sectName: game.sectName,
                                  leaderName: game.leaderName,
                                  emblem: game.sectEmblem)
                .presentationBackground(Color.inkBackground)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: Карточка профиля

    private var profileCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.inkPanelHi)
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.8), lineWidth: 2)
                    Image(systemName: game.sectEmblem)
                        .font(.pixel(22))
                        .foregroundColor(.inkAmberHi)
                }
                .frame(width: 58, height: 58)
                VStack(alignment: .leading, spacing: 3) {
                    Text(game.sectName.uppercased())
                        .font(.pixel(16, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text("Предводитель: \(game.leaderName)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    HStack(spacing: 6) {
                        Image(systemName: game.sectRank.symbol)
                            .font(.pixel(9))
                            .foregroundColor(.inkAmberHi)
                        Text("Ранг: \(game.sectRank.title)")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                Spacer(minLength: 0)
            }
            Button {
                editingProfile = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "pencil")
                        .font(.pixel(11))
                        .foregroundColor(.inkAmber)
                    Text("ИЗМЕНИТЬ ПРОФИЛЬ")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkBone)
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
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    // MARK: Ранг секты

    private var rankSection: some View {
        let rank = game.sectRank
        let next = game.nextSectRank
        return VStack(spacing: 10) {
            SectionHeader(title: "РАНГ СЕКТЫ")
            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    PixelIconBox(symbol: rank.symbol, tint: .inkAmberHi, size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(rank.title.uppercased())
                            .font(.pixel(14, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Text(rank.desc)
                            .font(.pixel(10))
                            .foregroundColor(.inkDim)
                    }
                    Spacer(minLength: 0)
                }
                StatRow(label: "Бонус ранга", value: rank.bonusText, valueColor: .inkAmberHi)
                if let next {
                    StatRow(label: "Следующий ранг", value: next.title)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                            RoundedRectangle(cornerRadius: 2).fill(Color.inkAmberHi)
                                .frame(width: max(2, geo.size.width * CGFloat(game.sectRankProgress)))
                        }
                    }
                    .frame(height: 8)
                    Text("До ранга «\(next.title)»: \(Fmt.n(game.sectRankRemaining())) всего влияния")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmber)
                        .multilineTextAlignment(.center)
                } else {
                    Text("Высший ранг достигнут. Легенда о Пакте переживёт века.")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(12)
            .pixelPanel(border: .inkAmber.opacity(0.6))
        }
    }

    // MARK: Люди секты

    private var sortedPeople: [SectPerson] {
        game.sectPeople.sorted { $0.faith < $1.faith }
    }

    private var peopleSection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ЛЮДИ СЕКТЫ",
                          subtitle: "Людей мало — не больше \(SectPeopleInfo.maxPeople), но каждый даёт свой дар. Вера тает со временем; задания веры удерживают людей в секте.")
            peopleSummaryPanel
            if game.sectPeople.isEmpty {
                Text("Людей пока нет. Первый человек придёт, когда учеников станет \(Fmt.n(game.nextPersonFollowersNeeded)).")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                    .multilineTextAlignment(.center)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(sortedPeople) { person in
                        PersonCard(person: person)
                    }
                }
            }
        }
    }

    private var peopleSummaryPanel: some View {
        let kinds: [PersonBonusKind] = [.income, .tap, .country, .raid, .events]
        return VStack(spacing: 8) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: "person.3.fill", tint: .inkAmberHi, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Людей в секте: \(game.sectPeople.count) из \(SectPeopleInfo.maxPeople)")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(game.sectPeople.isEmpty
                         ? "Следующий человек — при \(Fmt.n(game.nextPersonFollowersNeeded)) учеников"
                         : "Средняя вера: \(Int(game.averagePeopleFaith.rounded()))% · следующий — при \(Fmt.n(game.nextPersonFollowersNeeded)) учеников")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            ForEach(kinds, id: \.self) { kind in
                HStack(spacing: 8) {
                    Image(systemName: kind.symbol)
                        .font(.pixel(10))
                        .foregroundColor(kind.tint)
                        .frame(width: 16)
                    Text("Дар: \(kind.title)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text("+\(Fmt.n(game.peopleBonus(kind) * 100, decimals: 1))%")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(game.peopleBonus(kind) > 0 ? .inkAmberHi : .inkDim)
                }
            }
        }
        .padding(12)
        .pixelPanel(border: .inkPurple.opacity(0.6))
    }

    // MARK: Задания веры

    private var faithTasksSection: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            VStack(spacing: 10) {
                SectionHeader(title: "ЗАДАНИЯ ВЕРЫ",
                              subtitle: "Проводи их, чтобы вера людей не иссякла. Задания стоят влияния и требуют времени на откат.")
                ForEach(FaithTaskDef.all) { def in
                    FaithTaskCard(def: def)
                }
            }
        }
    }
}

// MARK: - Карточка человека

private struct PersonCard: View {
    @EnvironmentObject private var game: GameState
    let person: SectPerson

    var body: some View {
        let role = PersonRoleDef.def(person.roleTier)
        let bonus = game.personBonusValue(person) * 100
        let atRisk = person.faith < 30
        VStack(spacing: 6) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: role?.symbol ?? "person.fill",
                             tint: atRisk ? .inkRedBright : .inkAmber,
                             size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text(person.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    HStack(spacing: 5) {
                        PixelBadge(text: (role?.name ?? "Послушник").uppercased(),
                                   color: person.roleTier >= 3 ? .inkAmberHi : .inkAmber)
                        Text("+\(Fmt.n(bonus, decimals: 1))% \(person.kind.bonusLabel)")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi.opacity(0.9))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                }
                Spacer(minLength: 0)
                Text("\(Int(person.faith.rounded()))%")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(atRisk ? .inkRedBright : .inkAmberHi)
            }
            if let trait = PersonTraitDef.def(person.traitID) {
                HStack(spacing: 5) {
                    Image(systemName: trait.symbol)
                        .font(.pixel(8))
                        .foregroundColor(.inkAmber)
                    Text("Черта: \(trait.name) — \(trait.desc)")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkAmber.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(atRisk ? Color.inkRedBright : Color.inkAmberHi)
                        .frame(width: max(2, geo.size.width * CGFloat(min(1, max(0, person.faith / 100)))))
                }
            }
            .frame(height: 6)
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(atRisk ? Color.inkRed.opacity(0.8) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
    }
}

// MARK: - Карточка задания веры

private struct FaithTaskCard: View {
    @EnvironmentObject private var game: GameState
    let def: FaithTaskDef

    @State private var flash = false

    var body: some View {
        let cooldown = game.faithTaskCooldownRemaining(def)
        let cost = game.faithTaskCost(def)
        let affordable = game.canPerformFaithTask(def)
        let noPeople = game.sectPeople.isEmpty
        HStack(spacing: 10) {
            PixelIconBox(symbol: def.symbol,
                         tint: affordable ? .inkAmber : .inkDim.opacity(0.8),
                         size: 42)
            VStack(alignment: .leading, spacing: 3) {
                Text(def.name)
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkBone)
                Text(def.mode == .lowest
                     ? "+\(Int(def.faithGain)) веры \(SectPeopleInfo.lowestFaithTaskCount) самым сомневающимся"
                     : "+\(Int(def.faithGain)) веры всем людям секты")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.9))
                Text(def.desc)
                    .font(.pixel(9))
                    .foregroundColor(.inkDim.opacity(0.85))
                Text("Цена: \(Fmt.n(cost)) влияния")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(affordable ? .inkAmberHi : .inkRedBright)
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
                .frame(minWidth: 70)
            } else {
                PixelBuyButton(title: "ПРОВЕСТИ",
                               caption: noPeople ? "нет людей" : Fmt.n(cost),
                               affordable: affordable,
                               enabled: !noPeople) {
                    if game.performFaithTask(def.id) { pulseFlash() }
                }
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkRed.opacity(0.85) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.26 : 0))
                .allowsHitTesting(false)
        )
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Редактор профиля секты

struct SectProfileEditorView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var leader: String
    @State private var emblem: String

    init(sectName: String, leaderName: String, emblem: String) {
        _name = State(initialValue: sectName)
        _leader = State(initialValue: leaderName)
        _emblem = State(initialValue: emblem)
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ПРОФИЛЬ СЕКТЫ",
                                  subtitle: "Название секты, имя предводителя и эмблема. Эмблема видна на верхней панели, профиль — на вкладке «Ещё».")
                    previewCard
                    nameFields
                    emblemSection
                    Button {
                        game.updateSectProfile(sectName: name, leaderName: leader, emblem: emblem)
                        dismiss()
                    } label: {
                        Text("СОХРАНИТЬ")
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkRed))
                    Button {
                        dismiss()
                    } label: {
                        Text("ОТМЕНА")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
                }
                .padding(14)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var previewCard: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: UIStyle.smallRadius).fill(Color.inkPanelHi)
                RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.8), lineWidth: 2)
                Image(systemName: emblem)
                    .font(.pixel(22))
                    .foregroundColor(.inkAmberHi)
            }
            .frame(width: 58, height: 58)
            VStack(alignment: .leading, spacing: 3) {
                Text((name.isEmpty ? GameState.defaultSectName : name).uppercased())
                    .font(.pixel(15, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text("Предводитель: \(leader.isEmpty ? GameState.defaultLeaderName : leader)")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    private var nameFields: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("НАЗВАНИЕ СЕКТЫ")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkDim)
            TextField("Тёмный Пакт", text: $name)
                .font(.pixel(13, weight: .heavy))
                .foregroundColor(.inkBone)
                .padding(10)
                .background(Color.inkPanelHi)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
                .onChange(of: name) { _, newValue in
                    if newValue.count > 24 { name = String(newValue.prefix(24)) }
                }
            Text("ИМЯ ПРЕДВОДИТЕЛЯ")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkDim)
                .padding(.top, 6)
            TextField("Безымянный жрец", text: $leader)
                .font(.pixel(13, weight: .heavy))
                .foregroundColor(.inkBone)
                .padding(10)
                .background(Color.inkPanelHi)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.6), lineWidth: 2))
                .onChange(of: leader) { _, newValue in
                    if newValue.count > 24 { leader = String(newValue.prefix(24)) }
                }
        }
        .padding(12)
        .pixelPanel()
    }

    private var emblemSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ЭМБЛЕМА")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkDim)
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8),
            ], spacing: 8) {
                ForEach(SectEmblemOptions.all, id: \.self) { symbol in
                    Button {
                        emblem = symbol
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                .fill(emblem == symbol ? Color.inkPurple.opacity(0.6) : Color.inkPanelHi)
                            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                .stroke(emblem == symbol ? Color.inkAmberHi : Color.inkPurple.opacity(0.5), lineWidth: 2)
                            Image(systemName: symbol)
                                .font(.pixel(18))
                                .foregroundColor(emblem == symbol ? .inkAmberHi : .inkBone.opacity(0.8))
                        }
                        .frame(height: 54)
                    }
                    .buttonStyle(PixelPressStyle())
                }
            }
        }
        .padding(12)
        .pixelPanel()
    }
}

// MARK: - Модалка редкого происшествия

struct FaithIncidentModal: View {
    let incident: FaithIncidentNotice
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: incident.symbol)
                    .font(.pixel(28))
                    .foregroundColor(.inkRedBright)
                Text("ПРОИСШЕСТВИЕ В СЕКТЕ")
                    .font(.pixel(10))
                    .tracking(3)
                    .foregroundColor(.inkDim)
                Text(incident.title)
                    .font(.pixel(17, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .multilineTextAlignment(.center)
                Text(incident.desc)
                    .font(.pixel(11))
                    .foregroundColor(.inkDim)
                    .multilineTextAlignment(.center)
                if incident.leftCount > 0 {
                    Text("Секту покинули \(incident.leftCount) \(SectPeopleInfo.peopleWord(incident.leftCount)): \(incident.leftNames.prefix(3).joined(separator: ", "))\(incident.leftNames.count > 3 ? " и ещё \(incident.leftNames.count - 3)" : "")")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkRedBright)
                        .multilineTextAlignment(.center)
                } else {
                    Text("Никто не ушёл — вера выдержала удар.")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .multilineTextAlignment(.center)
                }
                Button("ПОНЯТНО") {
                    onClose()
                }
                .buttonStyle(PixelButtonStyle(base: .inkRed))
            }
            .padding(16)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkRed.opacity(0.8), lineWidth: 2))
            .padding(.horizontal, 30)
        }
    }
}
