import SwiftUI

// MARK: - Вкладка «Секта»: штаб общины, люди и вера

private enum SectSection: String, CaseIterable, Identifiable {
    case people, affairs, relations, positions, events

    var id: String { rawValue }

    var title: String {
        switch self {
        case .people: return "Люди"
        case .affairs: return "Дела"
        case .relations: return "Связи"
        case .positions: return "Должности"
        case .events: return "События"
        }
    }

    var symbol: String {
        switch self {
        case .people: return "person.3.fill"
        case .affairs: return "doc.text.fill"
        case .relations: return "link"
        case .positions: return "crown.fill"
        case .events: return "bell.fill"
        }
    }

    var badgeKey: BadgeKey {
        switch self {
        case .people: return .sectPeople
        case .affairs: return .sectAffairs
        case .relations: return .sectRelations
        case .positions: return .sectPositions
        case .events: return .sectEvents
        }
    }
}

struct SectView: View {
    @EnvironmentObject private var game: GameState

    @State private var editingProfile = false
    @State private var section: SectSection = .people
    @State private var lastAffairResult: String?
    @State private var lastConflictResult: String?
    @State private var lastSectEventResult: String?
    @State private var positionPicker: SectPositionID?
    @State private var assignmentPerson: SectPerson?

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "СЕКТА",
                                  subtitle: "Штаб общины: настроение, вера и люди. Нажми на человека, чтобы открыть его карточку.")
                    hubPanel
                    sectionSwitcher
                    switch section {
                    case .people:
                        peopleSection
                    case .affairs:
                        affairsSection
                    case .relations:
                        relationsSection
                    case .positions:
                        positionsSection
                    case .events:
                        eventsSection
                    }
                    communityEventCard
                }
                .padding(14)
            }
        }
        .sheet(isPresented: $editingProfile) {
            SectProfileEditorView(sectName: game.sectName,
                                  leaderName: game.leaderName,
                                  emblem: game.sectEmblem)
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(item: $positionPicker) { position in
            PositionPickerView(position: position)
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(item: $assignmentPerson) { person in
            AssignmentPickerView(person: person)
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: Штаб общины

    @ViewBuilder
    private var achievementProfilePanel: some View {
        let titles = game.achievementTitles
        let badges = game.achievementBadges
        if !titles.isEmpty || !badges.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                if !titles.isEmpty {
                    HStack(alignment: .top, spacing: 5) {
                        Image(systemName: "crown.fill")
                            .font(.pixel(9))
                            .foregroundColor(.inkAmberHi)
                        Text("Титул: \(titles.joined(separator: " · "))")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !badges.isEmpty {
                    HStack(spacing: 5) {
                        ForEach(Array(badges.prefix(13))) { badge in
                            Image(systemName: badge.symbol)
                                .font(.pixel(9))
                                .foregroundColor(.inkAmberHi)
                                .accessibilityLabel(badge.rewardBadgeName)
                        }
                        Text("Значков достижений: \(badges.count)")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkDim)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkAmber.opacity(0.10))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.5), lineWidth: 1))
        }
    }

    private var hubPanel: some View {
        let rank = game.sectRank
        let nextRank = game.nextSectRank
        let hasPeople = !game.sectPeople.isEmpty
        let avgFaith = game.averagePeopleFaith
        let mood = game.communityMood
        let avgText = hasPeople ? "\(Int(avgFaith.rounded()))%" : "—"
        let moodText = hasPeople ? "\(Int(mood.rounded()))%" : "—"
        return VStack(spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                CharacterShowcase(kind: game.selectedLeader.spriteKind, accessory: nil,
                                  skin: game.selectedLeaderSkin, size: 54)
                VStack(alignment: .leading, spacing: 2) {
                    Text(game.sectName.uppercased())
                        .font(.pixel(15, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text("Предводитель: \(game.leaderName)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text("Покровитель: \(game.selectedLeader.name) · \(game.selectedLeaderSkin.name)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmber)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    HStack(spacing: 5) {
                        Image(systemName: rank.symbol)
                            .font(.pixel(9))
                            .foregroundColor(.inkAmberHi)
                        Text("Ранг: \(rank.title)")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                Spacer(minLength: 0)
                Button {
                    editingProfile = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.pixel(12))
                        .foregroundColor(.inkAmberHi)
                        .frame(width: 36, height: 36)
                        .background(Color.inkPanelHi)
                        .cornerRadius(UIStyle.smallRadius)
                        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.65), lineWidth: 2))
                        .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
                .accessibilityLabel("Изменить профиль секты")
            }

            achievementProfilePanel

            Divider().background(Color.inkPurple.opacity(0.5))

            HStack(spacing: 8) {
                metricTile(title: "НАСТРОЕНИЕ", value: moodText,
                           symbol: "sun.max.fill", tint: (hasPeople && mood < 50) ? .inkRedBright : .inkAmberHi)
                metricTile(title: "СРЕДНЯЯ ВЕРА", value: avgText,
                           symbol: "flame.fill", tint: (hasPeople && avgFaith < 50) ? .inkRedBright : .inkAmberHi)
                metricTile(title: "ЛЮДЕЙ", value: "\(game.sectPeople.count) из \(game.sectPeopleLimit)",
                           symbol: "person.3.fill", tint: .inkAmber)
            }

            HStack(spacing: 8) {
                metricTile(title: "ДОЛЖНОСТИ",
                           value: "\(game.occupiedSectPositions) из \(SectPositionID.allCases.count)",
                           symbol: "crown.fill", tint: .inkAmber)
                metricTile(title: "КОНФЛИКТЫ", value: "\(game.activeSectConflicts)",
                           symbol: "exclamationmark.triangle.fill",
                           tint: game.activeSectConflicts > 0 ? .inkRedBright : .inkDim)
                metricTile(title: "РЕПУТАЦИЯ", value: "\(Int(game.sectReputation.rounded()))%",
                           symbol: "star.fill",
                           tint: game.sectReputation < 35 ? .inkRedBright : .inkAmberHi)
            }

            VStack(spacing: 4) {
                HStack {
                    Image(systemName: "person.3.fill")
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi)
                    Text("Людей: \(game.sectPeople.count) из \(game.sectPeopleLimit)")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Spacer()
                }
                Text(nextBuildingLimitText)
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkDim)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Text("ВЕРА ОБЩИНЫ")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text(avgText)
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor((hasPeople && avgFaith < 50) ? .inkRedBright : .inkAmberHi)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                        RoundedRectangle(cornerRadius: 2)
                            .fill(avgFaith >= 50 ? Color.inkAmberHi : Color.inkRedBright)
                            .frame(width: max(2, geo.size.width * CGFloat(hasPeople ? min(1, max(0, avgFaith / 100)) : 0)))
                    }
                }
                .frame(height: 8)
            }

            VStack(spacing: 5) {
                HStack(spacing: 6) {
                    Image(systemName: rank.symbol)
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi)
                    Text("Бонус ранга: \(rank.bonusText)")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmber)
                    Spacer(minLength: 0)
                }
                if let nextRank {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                            RoundedRectangle(cornerRadius: 2).fill(Color.inkAmberHi)
                                .frame(width: max(2, geo.size.width * CGFloat(game.sectRankProgress)))
                        }
                    }
                    .frame(height: 6)
                    Text("До ранга «\(nextRank.title)»: \(Fmt.n(game.sectRankRemaining())) всего влияния")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmber)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Text("Высший ранг достигнут. Легенда о Пакте переживёт века.")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }

    private func metricTile(title: String, value: String, symbol: String, tint: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.pixel(11))
                .foregroundColor(tint)
            Text(value)
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(.inkBone)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            Text(title)
                .font(.pixel(7, weight: .heavy))
                .foregroundColor(.inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Color.inkPanelHi.opacity(0.7))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.45), lineWidth: 1))
    }

    // MARK: Переключатель разделов

    private var sectionSwitcher: some View {
        HStack(spacing: 4) {
            ForEach(SectSection.allCases) { item in
                let selected = section == item
                Button {
                    withAnimation(.easeOut(duration: 0.18)) { section = item }
                    if game.hapticsOn { Haptics.tapBeat() }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.symbol)
                            .font(.pixel(10))
                        Text(item.title.uppercased())
                            .font(.pixel(8, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.55)
                    }
                    .foregroundColor(selected ? .inkAmberHi : .inkDim)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(selected ? Color.inkRed.opacity(0.85) : Color.inkPanel)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(selected ? Color.inkAmber.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2))
                    .overlay(alignment: .topTrailing) {
                        NotificationBadge(count: game.badgeCount(item.badgeKey))
                            .offset(x: 4, y: -4)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
            }
        }
    }

    // MARK: Люди

    private var sortedPeople: [SectPerson] {
        game.sectPeople.sorted { $0.faith < $1.faith }
    }

    @ViewBuilder
    private var peopleSection: some View {
        VStack(spacing: 10) {
            peopleCapNotice
            SectAssignmentsPanel { person in
                assignmentPerson = person
            }
            if game.sectPeople.isEmpty {
                VStack(spacing: 8) {
                    PixelIconBox(symbol: "person.3.fill", tint: .inkAmber.opacity(0.7), size: 44)
                    Text("Людей пока нет")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(game.sectPeople.count >= game.sectPeopleLimit
                         ? "Секта заполнена — десять избранных уже с тобой."
                         : "Первый человек придёт, когда учеников станет \(Fmt.n(game.nextPersonFollowersNeeded)) или накопится \(Fmt.n(game.nextPersonInfluenceNeeded)) всего влияния.")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .pixelPanel(border: .inkPurple.opacity(0.5))
            } else {
                ActiveTrainingsPanel()
                let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(sortedPeople) { person in
                        PersonCard(person: person, hasAffair: game.personHasActiveAffair(person))
                    }
                }
                peopleSummaryPanel
            }
            faithTasksSection
        }
    }

    private var nextBuildingLimitText: String {
        "В секте может быть не больше \(game.sectPeopleLimit) избранных — люди уходят редко."
    }

    private var peopleCapNotice: some View {
        let count = game.sectPeople.count
        let limit = game.sectPeopleLimit
        let isFull = count >= limit
        return VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "person.3.fill")
                    .font(.pixel(10))
                    .foregroundColor(.inkAmberHi)
                Text("Людей: \(count) из \(limit)")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkBone)
                Spacer()
            }
            if isFull {
                Text("Секта заполнена — десять избранных уже с тобой.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text("Следующий человек придёт, когда учеников станет \(Fmt.n(game.nextPersonFollowersNeeded)) или накопится \(Fmt.n(game.nextPersonInfluenceNeeded)) всего влияния.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Text(nextBuildingLimitText)
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkAmber)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkPurple.opacity(0.5))
    }

    private var bonusKindsToShow: [PersonBonusKind] {
        var kinds = PersonBonusKind.sphereKinds
        for kind in PersonBonusKind.allCases where !kinds.contains(kind) && game.peopleBonus(kind) > 0 {
            kinds.append(kind)
        }
        return kinds
    }

    private var peopleSummaryPanel: some View {
        let kinds = bonusKindsToShow
        return VStack(spacing: 8) {
            Text("СУММАРНЫЕ ДАРЫ ЛЮДЕЙ")
                .font(.pixel(9, weight: .heavy))
                .tracking(1.5)
                .foregroundColor(.inkDim)
                .frame(maxWidth: .infinity, alignment: .leading)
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

    // MARK: Личные дела

    private var affairsSection: some View {
        let live = game.activeAffairs.filter { affair in
            game.sectPeople.contains { $0.id == affair.personID }
        }
        return VStack(spacing: 10) {
            SectionHeader(title: "ДЕЛА",
                          subtitle: "Личные просьбы и тайны людей общины. Выполни просьбу за влияние или откажи — решение изменит веру и лояльность человека.")
            if let result = lastAffairResult {
                VStack(alignment: .leading, spacing: 7) {
                    Text("ИТОГ ДЕЛА")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.5)
                        .foregroundColor(.inkDim)
                    Text(result)
                        .font(.pixel(10))
                        .foregroundColor(.inkBone.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        lastAffairResult = nil
                    } label: {
                        Text("ПОНЯТНО")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(Color.inkPanelHi)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.55), lineWidth: 1))
                    }
                    .buttonStyle(PixelPressStyle())
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .pixelPanel(border: .inkAmber.opacity(0.65))
            }
            if live.isEmpty {
                VStack(spacing: 8) {
                    PixelIconBox(symbol: "doc.text.fill", tint: .inkAmber.opacity(0.75), size: 42)
                    Text("Личных дел пока нет")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .multilineTextAlignment(.center)
                    Text("Когда кто-то из людей придёт с просьбой или тайной, дело появится здесь и в его карточке.")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .pixelPanel(border: .inkPurple.opacity(0.5))
            } else {
                ForEach(live) { affair in
                    AffairCard(affair: affair) { result in
                        lastAffairResult = result
                    }
                }
            }
        }
    }

    // MARK: Связи

    private var relationsSection: some View {
        let ids = Set(game.sectPeople.map(\.id))
        let liveRelations = game.relationships.filter { ids.contains($0.personA) && ids.contains($0.personB) }
        let conflicts = game.activeConflicts.filter { ids.contains($0.personA) && ids.contains($0.personB) }
        let friendships = liveRelations.filter { $0.kind == .friendship }
        let rivalries = liveRelations.filter { $0.kind == .rivalry }
        let mentorships = liveRelations.filter { $0.kind == .mentorship }
        return VStack(spacing: 10) {
            SectionHeader(title: "СВЯЗИ",
                          subtitle: "Дружба, вражда и наставничество внутри общины. Вражда может перерасти в открытый конфликт — выбери сторону.")
            if let result = lastConflictResult {
                VStack(alignment: .leading, spacing: 7) {
                    Text("ИТОГ КОНФЛИКТА")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.5)
                        .foregroundColor(.inkDim)
                    Text(result)
                        .font(.pixel(10))
                        .foregroundColor(.inkBone.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        lastConflictResult = nil
                    } label: {
                        Text("ПОНЯТНО")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(Color.inkPanelHi)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.55), lineWidth: 1))
                    }
                    .buttonStyle(PixelPressStyle())
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .pixelPanel(border: .inkAmber.opacity(0.65))
            }
            if let split = game.communitySplit {
                splitPanel(split)
            }
            if conflicts.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.pixel(11))
                        .foregroundColor(.inkDim)
                    Text("Активных конфликтов нет")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                    Spacer(minLength: 0)
                }
                .padding(10)
                .pixelPanel(border: .inkPurple.opacity(0.45))
            } else {
                ForEach(conflicts) { conflict in
                    ConflictCard(conflict: conflict) { result in
                        lastConflictResult = result
                    }
                }
            }
            relationGroup(title: "ДРУЖБА", symbol: "heart.fill", tint: .inkAmberHi,
                          relations: friendships, emptyText: "Крепкой дружбы пока нет.")
            relationGroup(title: "НАСТАВНИЧЕСТВО", symbol: "book.fill", tint: .inkAmber,
                          relations: mentorships, emptyText: "Наставников и учеников пока нет.")
            relationGroup(title: "ВРАЖДА", symbol: "bolt.fill", tint: .inkRedBright,
                          relations: rivalries, emptyText: "Вражды пока нет.")
        }
    }

    private func splitPanel(_ split: CommunitySplit) -> some View {
        let namesA = split.groupA.map { game.personName($0) }.joined(separator: ", ")
        let namesB = split.groupB.map { game.personName($0) }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "arrow.triangle.branch")
                    .font(.pixel(11))
                    .foregroundColor(.inkRedBright)
                Text("ОБЩИНА РАСКОЛОТА НА ДВЕ ГРУППЫ")
                    .font(.pixel(10, weight: .heavy))
                    .tracking(1.2)
                    .foregroundColor(.inkRedBright)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            Text("Группа 1: \(namesA.isEmpty ? "—" : namesA)")
                .font(.pixel(10))
                .foregroundColor(.inkBone.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
            Text("Группа 2: \(namesB.isEmpty ? "—" : namesB)")
                .font(.pixel(10))
                .foregroundColor(.inkBone.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
            Text("Пока община расколота, вера тает быстрее, а настроение падает.")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkRed.opacity(0.75))
    }

    private func relationGroup(title: String, symbol: String, tint: Color,
                               relations: [PersonRelationship], emptyText: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.pixel(10))
                    .foregroundColor(tint)
                Text("\(title) · \(relations.count)")
                    .font(.pixel(9, weight: .heavy))
                    .tracking(1.5)
                    .foregroundColor(.inkDim)
                Spacer(minLength: 0)
            }
            if relations.isEmpty {
                Text(emptyText)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
            } else {
                ForEach(relations) { relation in
                    relationRow(relation)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkPurple.opacity(0.5))
    }

    private func relationRow(_ relation: PersonRelationship) -> some View {
        let a = game.personName(relation.personA)
        let b = game.personName(relation.personB)
        let label: String
        let detail: String
        switch relation.kind {
        case .friendship:
            label = "\(a) — \(b)"
            detail = "Дружба: друг поддерживает веру рядом"
        case .rivalry:
            label = "\(a) — \(b)"
            detail = "Вражда: снижает веру и может перерасти в ссору"
        case .mentorship:
            label = "\(a) → \(b)"
            detail = "Наставник \(a) ускоряет обучение ученика \(b) (+25% к вере от заданий)"
        }
        let tint: Color = relation.kind == .rivalry ? .inkRedBright
            : relation.kind == .friendship ? .inkAmberHi : .inkAmber
        return HStack(alignment: .top, spacing: 8) {
            Image(systemName: relation.kind.symbol)
                .font(.pixel(10))
                .foregroundColor(tint)
                .frame(width: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(detail)
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanelHi.opacity(0.55))
        .cornerRadius(UIStyle.smallRadius)
    }

    // MARK: Должности

    private var positionsSection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "ДОЛЖНОСТИ",
                          subtitle: "Шесть ключевых постов общины. На каждый назначается один человек; сила эффекта зависит от его роли, черт характера и веры.")
            ForEach(SectPositionID.allCases) { position in
                PositionCard(position: position) {
                    positionPicker = position
                }
            }
        }
    }

    // MARK: События жизни секты

    private var eventsSection: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "СОБЫТИЯ",
                          subtitle: "Праздники, свадьбы, похороны, доносы и тайные собрания. Решения меняют настроение, веру, репутацию и влияние.")
            sectLifeSummaryPanel
            if let result = lastSectEventResult {
                VStack(alignment: .leading, spacing: 7) {
                    Text("ИТОГ СОБЫТИЯ")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.5)
                        .foregroundColor(.inkDim)
                    Text(result)
                        .font(.pixel(10))
                        .foregroundColor(.inkBone.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        lastSectEventResult = nil
                    } label: {
                        Text("ПОНЯТНО")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(Color.inkPanelHi)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.55), lineWidth: 1))
                    }
                    .buttonStyle(PixelPressStyle())
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .pixelPanel(border: .inkAmber.opacity(0.65))
            }
            if let pending = game.pendingSectEvent, let def = SectLifeEventDef.def(pending.defID) {
                SectEventCard(def: def, pending: pending) { result in
                    lastSectEventResult = result
                }
            } else {
                VStack(spacing: 8) {
                    PixelIconBox(symbol: "bell.fill", tint: .inkAmber.opacity(0.75), size: 42)
                    Text("В общине спокойно")
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .multilineTextAlignment(.center)
                    Text("Следующее событие случится через \(Fmt.clock(game.secondsUntilNextSectEvent()))")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmber)
                        .multilineTextAlignment(.center)
                    Text("Пока событий нет, настроение общины тянется к естественному уровню по вере людей.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .multilineTextAlignment(.center)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .pixelPanel(border: .inkPurple.opacity(0.5))
            }
        }
    }

    private var sectLifeSummaryPanel: some View {
        let hasPeople = !game.sectPeople.isEmpty
        let mood = game.communityMood
        let rep = game.sectReputation
        let moodTint: Color = hasPeople && mood < 40 ? .inkRedBright : .inkAmberHi
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("НАСТРОЕНИЕ ОБЩИНЫ")
                    .font(.pixel(9, weight: .heavy))
                    .tracking(1.5)
                    .foregroundColor(.inkDim)
                Spacer(minLength: 4)
                Text(hasPeople ? "\(Int(mood.rounded()))%" : "—")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(moodTint)
            }
            DevelopmentProgressBar(value: hasPeople ? mood / 100 : 0, tint: moodTint)
            Text("Доход ×\(Fmt.n(game.moodIncomeMultiplier, decimals: 2)) · Обучение ×\(Fmt.n(game.moodTrainingSpeedMultiplier, decimals: 2)) · Шанс ухода ×\(Fmt.n(game.moodLeaveChanceMultiplier, decimals: 2))")
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(.inkAmber.opacity(0.95))
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Text("РЕПУТАЦИЯ")
                    .font(.pixel(9, weight: .heavy))
                    .tracking(1.5)
                    .foregroundColor(.inkDim)
                Spacer(minLength: 4)
                Text("\(Int(rep.rounded()))%")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(rep < 35 ? .inkRedBright : .inkAmberHi)
            }
            DevelopmentProgressBar(value: rep / 100, tint: rep < 35 ? .inkRedBright : .inkAmber)
            if let boost = game.sectEventBoost, boost.isActive() {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: boost.symbol)
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("БОНУС ОБЩИНЫ: \(boost.title.uppercased())")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Text("Доход ×\(Fmt.n(boost.incomeMultiplier, decimals: 2)) · Обучение ×\(Fmt.n(boost.trainingMultiplier, decimals: 2)) · ещё \(Fmt.clock(game.sectEventBoostRemaining))")
                            .font(.pixel(8))
                            .foregroundColor(.inkDim)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.inkAmber.opacity(0.12))
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(Color.inkAmber.opacity(0.55), lineWidth: 1))
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmber.opacity(0.55))
    }

    private var communityEventCard: some View {
        let def = game.pendingSectEventDef
        let boost = game.sectEventBoost.flatMap { $0.isActive() ? $0 : nil }
        return Button {
            withAnimation(.easeOut(duration: 0.18)) { section = .events }
            if game.hapticsOn { Haptics.tapBeat() }
        } label: {
            HStack(spacing: 10) {
                PixelIconBox(symbol: def?.symbol ?? boost?.symbol ?? "moon.fill",
                             tint: def != nil ? .inkAmberHi : .inkAmber.opacity(0.75),
                             size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text("СОБЫТИЕ ОБЩИНЫ")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.5)
                        .foregroundColor(.inkDim)
                    if let def {
                        Text(def.title)
                            .font(.pixel(12, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text("Нажми, чтобы выбрать решение")
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                    } else if let boost {
                        Text(boost.title)
                            .font(.pixel(12, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text("Бонус общины · ещё \(Fmt.clock(game.sectEventBoostRemaining))")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmber)
                    } else {
                        Text("В общине спокойно")
                            .font(.pixel(12, weight: .heavy))
                            .foregroundColor(.inkBone)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(def != nil ? Color.inkAmber.opacity(0.75) : Color.inkPurple.opacity(0.45), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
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

// MARK: - Карточка события жизни секты

private struct SectEventCard: View {
    @EnvironmentObject private var game: GameState
    let def: SectLifeEventDef
    let pending: PendingSectEvent
    let onResolved: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: def.symbol, tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("СОБЫТИЕ ОБЩИНЫ")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.5)
                        .foregroundColor(.inkDim)
                    Text(def.title)
                        .font(.pixel(14, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 0)
            }
            Text(def.body)
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(Array(def.choices.enumerated()), id: \.element.id) { index, choice in
                if pending.influenceDeltas.indices.contains(index) {
                    choiceButton(index: index, choice: choice,
                                 influenceDelta: pending.influenceDeltas[index])
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmber.opacity(0.85))
    }

    private func choiceButton(index: Int, choice: SectEventChoiceDef, influenceDelta: Double) -> some View {
        let cost = influenceDelta < 0 ? -influenceDelta : 0
        let affordable = game.influence >= cost
        return Button {
            if let result = game.resolveSectEvent(index) {
                onResolved(result)
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(choice.label.uppercased())
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(affordable ? .inkBone : .inkDim)
                    .fixedSize(horizontal: false, vertical: true)
                Text(choice.detail)
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
                Text(previewText(choice, influenceDelta: influenceDelta, affordable: affordable, cost: cost))
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(affordable ? .inkAmber : .inkRedBright)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(affordable ? Color.inkPanelHi.opacity(0.85) : Color.inkPanelHi.opacity(0.4))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkAmber.opacity(0.6) : Color.inkPurple.opacity(0.35), lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!affordable)
    }

    private func previewText(_ choice: SectEventChoiceDef, influenceDelta: Double,
                             affordable: Bool, cost: Double) -> String {
        var parts: [String] = []
        if choice.moodDelta != 0 { parts.append("настроение \(signed(choice.moodDelta))") }
        if choice.faithDelta != 0 { parts.append("вера \(signed(choice.faithDelta))") }
        if influenceDelta != 0 {
            parts.append("\(influenceDelta > 0 ? "+" : "−")\(Fmt.n(abs(influenceDelta))) влияния")
        }
        if choice.reputationDelta != 0 { parts.append("репутация \(signed(choice.reputationDelta))") }
        if let boost = choice.boost {
            var boostParts: [String] = []
            if boost.incomeMultiplier > 1 {
                boostParts.append("доход ×\(Fmt.n(boost.incomeMultiplier, decimals: 2))")
            }
            if boost.trainingMultiplier > 1 {
                boostParts.append("обучение ×\(Fmt.n(boost.trainingMultiplier, decimals: 2))")
            }
            let effects = boostParts.isEmpty ? "" : " (\(boostParts.joined(separator: ", ")))"
            parts.append("бонус «\(boost.title)» на \(Fmt.duration(boost.duration))\(effects)")
        }
        if cost > 0 && !affordable {
            parts.append("нужно \(Fmt.n(cost)) влияния")
        }
        return parts.joined(separator: " · ")
    }

    private func signed(_ value: Double) -> String {
        "\(value > 0 ? "+" : "−")\(Int(abs(value).rounded()))"
    }
}

// MARK: - Карточка человека в списке

private struct PersonCard: View {
    @EnvironmentObject private var game: GameState
    let person: SectPerson
    var hasAffair: Bool = false

    @State private var showDetails = false

    var body: some View {
        let role = PersonRoleDef.def(person.roleTier)
        let bonus = game.personBonusValue(person) * 100
        let atRisk = person.faith < 30
        let stageDef = PersonStageDef.def(person.cardStage)
        let isTraining = game.activeTraining(for: person) != nil
        let isAway = game.assignment(for: person.id) != nil
        Button {
            showDetails = true
        } label: {
            VStack(spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    CultistPortrait(person: person, width: 50)
                    if hasAffair {
                        Image(systemName: "scroll.fill")
                            .font(.pixel(8))
                            .foregroundColor(.inkAmberHi)
                            .padding(4)
                            .background(Color.inkPanel)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.inkAmber.opacity(0.8), lineWidth: 1))
                            .offset(x: 7, y: -7)
                    }
                }
                Text(person.name)
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                PixelBadge(text: (role?.name ?? "Послушник").uppercased(),
                           color: person.roleTier >= 3 ? .inkAmberHi : .inkAmber)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                HStack(spacing: 3) {
                    PixelGlyph(symbol: stageDef?.symbol ?? "person.fill",
                               tint: person.cardStage > 0 ? .inkAmberHi : .inkDim,
                               size: 9)
                    Text((stageDef?.name ?? "Послушник").uppercased())
                        .font(.pixel(8, weight: .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }
                .foregroundColor(person.cardStage > 0 ? .inkAmberHi : .inkDim)
                if isTraining {
                    HStack(spacing: 3) {
                        PixelGlyph(symbol: "book.fill", tint: .inkAmberHi, size: 8)
                        Text("УЧИТСЯ")
                            .font(.pixel(7, weight: .heavy))
                    }
                    .foregroundColor(.inkAmberHi)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.inkAmber.opacity(0.18))
                    .cornerRadius(3)
                }
                if isAway {
                    HStack(spacing: 3) {
                        PixelGlyph(symbol: "scroll.fill", tint: .inkAmberHi, size: 8)
                        Text("В ПОРУЧЕНИИ")
                            .font(.pixel(7, weight: .heavy))
                    }
                    .foregroundColor(.inkAmberHi)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.inkAmber.opacity(0.18))
                    .cornerRadius(3)
                }
                Text(isAway ? "Дар не действует" : "+\(Fmt.n(bonus, decimals: 1))% \(person.kind.bonusLabel)")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
                VStack(spacing: 3) {
                    HStack {
                        Text("Вера")
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkDim)
                        Spacer(minLength: 0)
                        Text("\(Int(person.faith.rounded()))%")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(atRisk ? .inkRedBright : .inkAmberHi)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                            RoundedRectangle(cornerRadius: 2)
                                .fill(atRisk ? Color.inkRedBright : Color.inkAmberHi)
                                .frame(width: max(2, geo.size.width * CGFloat(min(1, max(0, person.faith / 100)))))
                        }
                    }
                    .frame(height: 5)
                }
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .top)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(hasAffair ? Color.inkAmberHi.opacity(0.95)
                            : atRisk ? Color.inkRed.opacity(0.8)
                            : Color.inkPurple.opacity(0.45),
                            lineWidth: hasAffair ? 2.5 : 2)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .sheet(isPresented: $showDetails) {
            PersonDetailView(personID: person.id)
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
    }
}

// MARK: - Панель «Сейчас учатся» и прогресс развития

private struct DevelopmentProgressBar: View {
    let value: Double
    var tint: Color = .inkAmberHi

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                RoundedRectangle(cornerRadius: 2)
                    .fill(tint)
                    .frame(width: max(2, geo.size.width * CGFloat(min(1, max(0, value)))))
            }
        }
        .frame(height: 6)
    }
}

private struct ActiveTrainingsPanel: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        if game.activeTrainings.isEmpty {
            EmptyView()
        } else {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let now = context.date
                let trainings = game.activeTrainings.filter { training in
                    game.sectPeople.contains { $0.id == training.personID }
                }
                if !trainings.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "book.fill")
                                .font(.pixel(10))
                                .foregroundColor(.inkAmberHi)
                            Text("СЕЙЧАС УЧАТСЯ")
                                .font(.pixel(9, weight: .heavy))
                                .tracking(1.5)
                                .foregroundColor(.inkAmberHi)
                            Spacer(minLength: 0)
                            Text("\(trainings.count)")
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                        }
                        ForEach(trainings) { training in
                            if let person = game.sectPeople.first(where: { $0.id == training.personID }) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 5) {
                                        Text(person.name)
                                            .font(.pixel(10, weight: .heavy))
                                            .foregroundColor(.inkBone)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                        Text("· \(training.kind == .stage ? "повышение ступени" : "навык «\(training.title)»")")
                                            .font(.pixel(9))
                                            .foregroundColor(.inkDim)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                        Spacer(minLength: 4)
                                        Text(Fmt.clock(training.remaining(now: now)))
                                            .font(.pixel(10, weight: .heavy))
                                            .foregroundColor(.inkAmber)
                                    }
                                    DevelopmentProgressBar(value: training.progress(now: now))
                                }
                                .padding(8)
                                .background(Color.inkPanelHi.opacity(0.55))
                                .cornerRadius(UIStyle.smallRadius)
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pixelPanel(border: .inkAmber.opacity(0.6))
                }
            }
        }
    }
}

// MARK: - Карточка развития человека

private struct PersonDevelopmentPanel: View {
    @EnvironmentObject private var game: GameState
    let person: SectPerson

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            panel(now: context.date)
        }
    }

    @ViewBuilder
    private func panel(now: Date) -> some View {
        let stage = person.cardStage
        let training = game.activeTraining(for: person)
        VStack(alignment: .leading, spacing: 10) {
            Text("РАЗВИТИЕ")
                .font(.pixel(10, weight: .heavy))
                .tracking(2)
                .foregroundColor(.inkDim)
            stageTrack(current: stage)
            if let def = PersonStageDef.def(stage) {
                Text("\(def.name): \(def.desc) Дар ×\(Fmt.rate(def.bonusMultiplier)).")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let training {
                trainingProgress(training, now: now)
            } else if stage < PersonStageDef.maxTier, let next = PersonStageDef.def(stage + 1) {
                stageButton(next: next)
            } else {
                Text("Достигнута высшая ступень.")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
            }
            Divider().background(Color.inkPurple.opacity(0.4))
            Text("НАВЫКИ")
                .font(.pixel(9, weight: .heavy))
                .tracking(2)
                .foregroundColor(.inkDim)
            ForEach(person.cardSkillIDs, id: \.self) { skillID in
                skillRow(skillID: skillID, busy: training != nil)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmber.opacity(0.45))
    }

    private func stageTrack(current: Int) -> some View {
        HStack(spacing: 5) {
            ForEach(PersonStageDef.all) { def in
                let reached = current >= def.tier
                let isCurrent = current == def.tier
                VStack(spacing: 3) {
                    Image(systemName: def.symbol)
                        .font(.pixel(12))
                        .foregroundColor(isCurrent ? .inkAmberHi : reached ? .inkAmber : .inkDim.opacity(0.65))
                    Text(def.name)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(isCurrent ? .inkBone : reached ? .inkAmber : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                }
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(Color.inkPanelHi.opacity(isCurrent ? 1 : 0.45))
                .cornerRadius(UIStyle.smallRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(isCurrent ? Color.inkAmberHi : Color.inkPurple.opacity(0.4),
                                lineWidth: isCurrent ? 2 : 1)
                )
                if def.tier < PersonStageDef.maxTier {
                    Image(systemName: "chevron.right")
                        .font(.pixel(7))
                        .foregroundColor(.inkDim)
                }
            }
        }
    }

    private func stageButton(next: PersonStageDef) -> some View {
        let cost = game.stageTrainingCost(for: person)
        let duration = game.stageTrainingDuration(for: person)
        let affordable = game.influence >= cost
        return VStack(alignment: .leading, spacing: 5) {
            Text("Следующая ступень — «\(next.name)»: дар ×\(Fmt.rate(next.bonusMultiplier)), вера +12, новая черта характера.")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                game.startStageTraining(person.id)
            } label: {
                VStack(spacing: 2) {
                    Text("ПОВЫСИТЬ СТУПЕНЬ")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(affordable ? .inkBone : .inkDim)
                    Text("\(Fmt.n(cost)) влияния · \(Fmt.duration(duration))")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(affordable ? .inkAmberHi : .inkDim)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(affordable ? Color.inkRed : Color.inkPanelHi)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(affordable ? Color.inkRedBright : Color.inkPurple.opacity(0.45), lineWidth: 1))
            }
            .buttonStyle(PixelPressStyle())
            .disabled(!affordable)
        }
    }

    private func trainingProgress(_ training: PersonTraining, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "book.fill")
                    .font(.pixel(10))
                    .foregroundColor(.inkAmberHi)
                Text("Учится: \(training.kind == .stage ? "повышение ступени" : "навык «\(training.title)»")")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 4)
                Text(Fmt.clock(training.remaining(now: now)))
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmber)
            }
            DevelopmentProgressBar(value: training.progress(now: now))
            Text("По окончании: вера +\(training.kind == .stage ? 12 : 6), личный дар вырастет, откроется новая черта характера.")
                .font(.pixel(8))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanelHi.opacity(0.6))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
            .stroke(Color.inkAmber.opacity(0.55), lineWidth: 1))
    }

    private func skillRow(skillID: String, busy: Bool) -> some View {
        let def = PersonSkillDef.def(skillID)
        let level = person.cardSkillLevel(skillID)
        let maxLevel = PersonSkillDef.maxLevel
        let cost = game.skillTrainingCost(for: person, skillID: skillID)
        let duration = game.skillTrainingDuration(for: person, skillID: skillID)
        let affordable = game.influence >= cost
        let canStart = !busy && affordable && level < maxLevel
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: def?.symbol ?? "book.fill")
                    .font(.pixel(11))
                    .foregroundColor(level > 0 ? .inkAmberHi : .inkAmber)
                    .frame(width: 16)
                VStack(alignment: .leading, spacing: 1) {
                    HStack {
                        Text(def?.name ?? "Навык")
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                        Spacer(minLength: 4)
                        Text("ур. \(level)/\(maxLevel)")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(level >= maxLevel ? .inkAmberHi : .inkDim)
                    }
                    Text(def?.desc ?? "")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: 4) {
                ForEach(0..<maxLevel, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(index < level ? Color.inkAmberHi : Color.inkPurple.opacity(0.35))
                        .frame(height: 5)
                }
            }
            if level < maxLevel {
                HStack(spacing: 6) {
                    Button {
                        game.startSkillTraining(person.id, skillID: skillID)
                    } label: {
                        HStack(spacing: 4) {
                            Text("ОБУЧИТЬ")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(canStart ? .inkBone : .inkDim)
                            Text("\(Fmt.n(cost)) · \(Fmt.duration(duration))")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(canStart ? .inkAmberHi : .inkDim)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(canStart ? Color.inkRed : Color.inkPanelHi)
                        .cornerRadius(UIStyle.smallRadius)
                        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                            .stroke(canStart ? Color.inkRedBright : Color.inkPurple.opacity(0.45), lineWidth: 1))
                    }
                    .buttonStyle(PixelPressStyle())
                    .disabled(!canStart)
                    if busy {
                        Text("Идёт другое обучение")
                            .font(.pixel(8))
                            .foregroundColor(.inkDim)
                    } else if !affordable {
                        Text("Недостаточно влияния")
                            .font(.pixel(8))
                            .foregroundColor(.inkRedBright)
                    }
                }
            } else {
                Text("Навык освоен полностью · +\(Int(PersonSkillDef.bonusPerLevel * Double(maxLevel) * 100))% к личному дару")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.9))
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanelHi.opacity(0.5))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkPurple.opacity(0.4), lineWidth: 1)
        )
    }
}

// MARK: - Карточка личного дела

private struct AffairCard: View {
    @EnvironmentObject private var game: GameState
    let affair: PersonalAffair
    let onResolved: (String) -> Void

    private var person: SectPerson? {
        game.sectPeople.first(where: { $0.id == affair.personID })
    }

    var body: some View {
        if let person {
            let content = affair.kind.content(for: person, cost: affair.cost)
            let affordable = game.influence >= affair.cost
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    CultistPortrait(person: person, width: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(person.name)
                            .font(.pixel(12, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text(content.title)
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "scroll.fill")
                        .font(.pixel(14))
                        .foregroundColor(.inkAmber)
                }
                Text(content.text)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    Button {
                        if let result = game.resolvePersonalAffair(affair.id, fulfill: true) {
                            onResolved(result)
                        }
                    } label: {
                        VStack(spacing: 2) {
                            Text(content.fulfillLabel.uppercased())
                                .font(.pixel(10, weight: .heavy))
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                            Text("\(Fmt.n(affair.cost)) влияния")
                                .font(.pixel(9, weight: .heavy))
                                .opacity(0.9)
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                                  text: affordable ? .inkBone : .inkDim))
                    .disabled(!affordable)
                    Button {
                        if let result = game.resolvePersonalAffair(affair.id, fulfill: false) {
                            onResolved(result)
                        }
                    } label: {
                        Text(content.refuseLabel.uppercased())
                            .font(.pixel(10, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
                }
                if !affordable {
                    Text("Не хватает влияния на просьбу.")
                        .font(.pixel(9))
                        .foregroundColor(.inkRed.opacity(0.95))
                }
            }
            .padding(12)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(Color.inkAmberHi.opacity(0.85), lineWidth: 2.5)
            )
        }
    }
}

// MARK: - Карточка открытого конфликта

private struct ConflictCard: View {
    @EnvironmentObject private var game: GameState
    let conflict: PersonConflict
    let onResolved: (String) -> Void

    var body: some View {
        let aExists = game.sectPeople.contains { $0.id == conflict.personA }
        let bExists = game.sectPeople.contains { $0.id == conflict.personB }
        if aExists && bExists {
            let aName = game.personName(conflict.personA)
            let bName = game.personName(conflict.personB)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .font(.pixel(12))
                        .foregroundColor(.inkRedBright)
                    Text("ОТКРЫТЫЙ КОНФЛИКТ")
                        .font(.pixel(10, weight: .heavy))
                        .tracking(1.5)
                        .foregroundColor(.inkRedBright)
                    Spacer(minLength: 0)
                }
                Text("\(aName) и \(bName) поссорились. Кого поддержать?")
                    .font(.pixel(10))
                    .foregroundColor(.inkBone.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    Button {
                        if let result = game.resolveConflict(conflict.id, supporting: conflict.personA) {
                            onResolved(result)
                        }
                    } label: {
                        VStack(spacing: 2) {
                            Text("ПОДДЕРЖАТЬ")
                                .font(.pixel(8, weight: .heavy))
                                .opacity(0.85)
                            Text(aName.uppercased())
                                .font(.pixel(10, weight: .heavy))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkRed, text: .inkBone))
                    Button {
                        if let result = game.resolveConflict(conflict.id, supporting: conflict.personB) {
                            onResolved(result)
                        }
                    } label: {
                        VStack(spacing: 2) {
                            Text("ПОДДЕРЖАТЬ")
                                .font(.pixel(8, weight: .heavy))
                                .opacity(0.85)
                            Text(bName.uppercased())
                                .font(.pixel(10, weight: .heavy))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkPanelHi, text: .inkBone))
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.inkRedBright.opacity(0.9), lineWidth: 2))
        }
    }
}

// MARK: - Карточка должности

private struct PositionCard: View {
    @EnvironmentObject private var game: GameState
    let position: SectPositionID
    let onPick: () -> Void

    @State private var flash = false

    var body: some View {
        let person = game.assignedPerson(for: position)
        let effect = game.positionEffect(position)
        let role = person.flatMap { PersonRoleDef.def($0.roleTier) }
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: position.symbol,
                             tint: person == nil ? .inkAmber.opacity(0.7) : .inkAmberHi,
                             size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(position.title.uppercased())
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(person == nil ? position.desc : "Сейчас: \(position.effectText(effect))")
                        .font(.pixel(9))
                        .foregroundColor(person == nil ? .inkDim : .inkAmberHi)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                if person != nil {
                    PixelBadge(text: "НАЗНАЧЕН", color: .inkAmberHi)
                }
            }
            if let person {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        PixelGlyph(symbol: role?.symbol ?? "person.fill", tint: .inkAmber, size: 11)
                        Text(person.name)
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Spacer(minLength: 0)
                        Text("\(Int(person.faith.rounded()))% веры")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(person.faith < 30 ? .inkRedBright : .inkAmberHi)
                    }
                    Text("\(role?.name ?? "Послушник") · \(position.effectText(effect))")
                        .font(.pixel(9))
                        .foregroundColor(.inkAmber.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(8)
                .background(Color.inkPanelHi.opacity(0.55))
                .cornerRadius(UIStyle.smallRadius)
                HStack(spacing: 8) {
                    Button {
                        onPick()
                    } label: {
                        Text("ЗАМЕНИТЬ")
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
                    Button {
                        if game.unassignPosition(position) { pulseFlash() }
                    } label: {
                        Text("СНЯТЬ")
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkRed))
                }
            } else {
                Button {
                    onPick()
                } label: {
                    Text("НАЗНАЧИТЬ")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(PixelButtonStyle(base: .inkRed))
            }
        }
        .padding(12)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(person == nil ? Color.inkPurple.opacity(0.45) : Color.inkAmber.opacity(0.85), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.25 : 0))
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

// MARK: - Выбор человека на должность

private struct PositionPickerView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    let position: SectPositionID

    private var sortedPeople: [SectPerson] {
        game.sectPeople.sorted { a, b in
            if a.roleTier != b.roleTier { return a.roleTier > b.roleTier }
            return a.faith > b.faith
        }
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 10) {
                    SectionHeader(title: position.title.uppercased(),
                                  subtitle: "Выбери, кого назначить. Один человек занимает только одну должность; сила эффекта зависит от роли, черт характера и веры.")
                    if game.sectPeople.isEmpty {
                        VStack(spacing: 8) {
                            PixelIconBox(symbol: "person.3.fill", tint: .inkAmber.opacity(0.7), size: 42)
                            Text("В секте пока нет людей")
                                .font(.pixel(12, weight: .heavy))
                                .foregroundColor(.inkBone)
                            Text("Когда в общину придёт первый человек, его можно будет назначить на должность.")
                                .font(.pixel(10))
                                .foregroundColor(.inkDim)
                                .multilineTextAlignment(.center)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity)
                        .pixelPanel(border: .inkPurple.opacity(0.5))
                    } else {
                        ForEach(sortedPeople) { person in
                            Button {
                                if game.assignPerson(person.id, to: position) { dismiss() }
                            } label: {
                                personRow(person)
                            }
                            .buttonStyle(PixelPressStyle())
                        }
                    }
                    Button {
                        dismiss()
                    } label: {
                        Text("ОТМЕНА")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                    }
                    .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
                    .padding(.top, 4)
                }
                .padding(14)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func personRow(_ person: SectPerson) -> some View {
        let role = PersonRoleDef.def(person.roleTier)
        let current = game.position(of: person.id)
        let previewEffect = position.baseEffect * game.positionFactor(for: person)
        let bonus = game.personBonusValue(person) * 100
        return HStack(spacing: 10) {
            CultistPortrait(person: person, width: 42)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(person.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    if let current {
                        PixelBadge(text: current.title.uppercased(), color: .inkAmber)
                    }
                }
                Text("\(role?.name ?? "Послушник") · \(Int(person.faith.rounded()))% веры · +\(Fmt.n(bonus, decimals: 1))% \(person.kind.bonusLabel)")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text("На посту: \(position.effectText(previewEffect))")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.pixel(10))
                .foregroundColor(.inkDim)
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(current != nil ? Color.inkAmber.opacity(0.7) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .contentShape(Rectangle())
    }
}

// MARK: - Подробная карточка человека

private struct PersonDetailView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    let personID: UUID
    @State private var showAssignment = false

    private var person: SectPerson? {
        game.sectPeople.first(where: { $0.id == personID })
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                if let person {
                    VStack(spacing: 12) {
                        header(person)
                        infoPanel(person)
                        assignmentSection(person)
                        PersonDevelopmentPanel(person: person)
                        if let affair = game.activeAffair(for: person) {
                            activeAffairPanel(affair, person: person)
                        }
                        relationshipsPanel(person)
                        traitsPanel(person)
                        weaknessPanel(person)
                        storyPanel(person)
                        historyPanel(person)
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
                } else {
                    VStack(spacing: 12) {
                        Text("Этот человек уже покинул секту.")
                            .font(.pixel(12))
                            .foregroundColor(.inkDim)
                            .multilineTextAlignment(.center)
                        Button {
                            dismiss()
                        } label: {
                            Text("ЗАКРЫТЬ")
                                .font(.pixel(13, weight: .heavy))
                                .foregroundColor(.inkBone)
                        }
                        .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
                    }
                    .padding(14)
                }
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showAssignment) {
            if let person {
                AssignmentPickerView(person: person)
                    .uiScaleSheet()
                    .presentationBackground(Color.inkBackground)
            }
        }
    }

    @ViewBuilder
    private func assignmentSection(_ person: SectPerson) -> some View {
        if let assignment = game.assignment(for: person.id) {
            ActiveAssignmentCard(assignment: assignment)
        } else if game.canStartAssignment(personID: person.id) {
            Button {
                showAssignment = true
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "scroll.fill")
                        .font(.pixel(11))
                    Text("ОТПРАВИТЬ НА ПОРУЧЕНИЕ")
                        .font(.pixel(12, weight: .heavy))
                        .tracking(0.8)
                }
                .foregroundColor(.inkBone)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.inkRed)
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(Color.inkAmber.opacity(0.85), lineWidth: 2))
            }
            .buttonStyle(PixelPressStyle())
        } else if game.activeAssignmentCount >= SectAssignmentRule.maxActive {
            Text("Все три поручения уже заняты — дождись возвращения людей.")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
                .padding(11)
                .frame(maxWidth: .infinity)
                .pixelPanel(border: .inkPurple.opacity(0.5))
        }
    }

    private func header(_ person: SectPerson) -> some View {
        let role = PersonRoleDef.def(person.roleTier)
        let bonus = game.personBonusValue(person) * 100
        let atRisk = person.faith < 30
        return VStack(spacing: 8) {
            CultistPortrait(person: person, width: 78)
            let skins = CharacterCatalog.sectSkins(for: person)
            let currentSkin = CharacterCatalog.sectSkin(person)
            VStack(spacing: 4) {
                Text("СКИН: \(currentSkin.name.uppercased())")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                HStack(spacing: 5) {
                    ForEach(skins) { skin in
                        let selected = skin.id == currentSkin.id
                        Button {
                            game.setPersonSkin(person.id, skinID: skin.id)
                        } label: {
                            Text(skin.name)
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(selected ? .inkBone : .inkDim)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .background(selected ? Color.inkRed : Color.inkPanelHi)
                                .cornerRadius(UIStyle.smallRadius)
                                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                    .stroke(selected ? Color.inkAmberHi : Color.inkPurple.opacity(0.5),
                                            lineWidth: selected ? 2 : 1))
                        }
                        .buttonStyle(PixelPressStyle())
                    }
                }
            }
            Text(person.name)
                .font(.pixel(17, weight: .heavy))
                .foregroundColor(.inkBone)
                .multilineTextAlignment(.center)
            HStack(spacing: 6) {
                PixelBadge(text: (role?.name ?? "Послушник").uppercased(),
                           color: person.roleTier >= 3 ? .inkAmberHi : .inkAmber)
                PixelBadge(text: "\(person.kind.title.uppercased())", color: person.kind.tint)
            }
            Text("Личный бонус: +\(Fmt.n(bonus, decimals: 1))% \(person.kind.bonusLabel)")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkAmberHi)
                .multilineTextAlignment(.center)
            VStack(spacing: 4) {
                HStack {
                    Text("Вера")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkDim)
                    Spacer()
                    Text("\(Int(person.faith.rounded()))%")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(atRisk ? .inkRedBright : .inkAmberHi)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                        RoundedRectangle(cornerRadius: 2)
                            .fill(atRisk ? Color.inkRedBright : Color.inkAmberHi)
                            .frame(width: max(2, geo.size.width * CGFloat(min(1, max(0, person.faith / 100)))))
                    }
                }
                .frame(height: 8)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: atRisk ? .inkRed.opacity(0.75) : .inkAmber.opacity(0.7))
    }

    private func infoPanel(_ person: SectPerson) -> some View {
        let role = PersonRoleDef.def(person.roleTier)
        return VStack(spacing: 9) {
            StatRow(label: "Возраст", value: ageText(person.cardAge))
            StatRow(label: "Город", value: person.cardCity)
            StatRow(label: "Ремесло", value: person.cardCraft)
            StatRow(label: "Роль", value: role?.name ?? "Послушник")
            StatRow(label: "Ступень",
                    value: PersonStageDef.def(person.cardStage)?.name ?? "Послушник",
                    valueColor: .inkAmberHi)
            StatRow(label: "Должность", value: game.position(of: person.id)?.title ?? "Не назначена")
            StatRow(label: "Личный бонус",
                    value: "+\(Fmt.n(game.personBonusValue(person) * 100, decimals: 1))% \(person.kind.bonusLabel)",
                    valueColor: .inkAmberHi)
            StatRow(label: "Вера", value: "\(Int(person.faith.rounded()))%")
            StatRow(label: "Лояльность",
                    value: "\(Int(person.cardLoyalty.rounded()))%",
                    valueColor: person.cardLoyalty < 35 ? .inkRedBright : .inkAmberHi)
        }
        .padding(12)
        .pixelPanel()
    }

    private func relationshipsPanel(_ person: SectPerson) -> some View {
        let rels = game.relations(for: person)
        return VStack(alignment: .leading, spacing: 8) {
            panelTitle("СВЯЗИ")
            if rels.isEmpty {
                Text("Связей пока нет.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            } else {
                ForEach(rels) { relation in
                    relationLine(relation, person: person)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel()
    }

    private func relationLine(_ relation: PersonRelationship, person: SectPerson) -> some View {
        let otherID = game.relationPartner(for: relation, of: person.id)
        let otherName = otherID.map { game.personName($0) } ?? "Неизвестный"
        let text: String
        let tint: Color
        switch relation.kind {
        case .friendship:
            text = "Дружба с \(otherName) — поддерживает веру рядом"
            tint = .inkAmberHi
        case .rivalry:
            text = "Вражда с \(otherName) — снижает веру и может перерасти в ссору"
            tint = .inkRedBright
        case .mentorship:
            if relation.personB == person.id {
                text = "Наставник \(otherName) — ускоряет обучение (+25% к вере от заданий)"
                tint = .inkAmber
            } else {
                text = "Ученик \(otherName) — обучение ускоряется наставничеством"
                tint = .inkAmber
            }
        }
        return HStack(alignment: .top, spacing: 8) {
            Image(systemName: relation.kind.symbol)
                .font(.pixel(10))
                .foregroundColor(tint)
                .frame(width: 16)
            Text(text)
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    private func activeAffairPanel(_ affair: PersonalAffair, person: SectPerson) -> some View {
        let content = affair.kind.content(for: person, cost: affair.cost)
        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Image(systemName: "scroll.fill")
                    .font(.pixel(10))
                    .foregroundColor(.inkAmberHi)
                Text("АКТИВНОЕ ДЕЛО")
                    .font(.pixel(10, weight: .heavy))
                    .tracking(1.5)
                    .foregroundColor(.inkAmberHi)
                Spacer(minLength: 0)
                Text("\(Fmt.n(affair.cost)) влияния")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmber)
            }
            Text(content.title)
                .font(.pixel(12, weight: .heavy))
                .foregroundColor(.inkBone)
            Text(content.text)
                .font(.pixel(10))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
            Text("Решение ждёт в разделе «Дела».")
                .font(.pixel(9))
                .foregroundColor(.inkAmber.opacity(0.9))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmberHi.opacity(0.85))
    }

    private func historyPanel(_ person: SectPerson) -> some View {
        let records = person.affairHistory ?? []
        return VStack(alignment: .leading, spacing: 8) {
            panelTitle("ИСТОРИЯ РЕШЕНИЙ")
            if records.isEmpty {
                Text("Решений пока не было.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
            } else {
                ForEach(records) { record in
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(record.title)
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkBone)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Spacer(minLength: 4)
                            Text(Fmt.logDate(record.date))
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                        }
                        Text(record.decision.uppercased())
                            .font(.pixel(8, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                        Text(record.result)
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.inkPanelHi.opacity(0.55))
                    .cornerRadius(UIStyle.smallRadius)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel()
    }

    private func traitsPanel(_ person: SectPerson) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            panelTitle("ЧЕРТЫ ХАРАКТЕРА")
            ForEach(person.cardTraits) { trait in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: trait.symbol)
                        .font(.pixel(10))
                        .foregroundColor(.inkAmberHi)
                        .frame(width: 16)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(trait.name)
                            .font(.pixel(11, weight: .heavy))
                            .foregroundColor(.inkBone)
                        Text(trait.desc)
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(12)
        .pixelPanel()
    }

    private func weaknessPanel(_ person: SectPerson) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            panelTitle("ТАЙНАЯ СЛАБОСТЬ")
            Text(person.cardWeakness)
                .font(.pixel(11, weight: .heavy))
                .foregroundColor(.inkRedBright)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkRed.opacity(0.5))
    }

    private func storyPanel(_ person: SectPerson) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            panelTitle("ИСТОРИЯ")
            Text(person.cardStory)
                .font(.pixel(10))
                .foregroundColor(.inkBone.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel()
    }

    private func panelTitle(_ title: String) -> some View {
        Text(title)
            .font(.pixel(10, weight: .heavy))
            .tracking(2)
            .foregroundColor(.inkDim)
    }

    private func ageText(_ age: Int) -> String {
        let mod100 = age % 100
        if mod100 >= 12 && mod100 <= 14 { return "\(age) лет" }
        switch age % 10 {
        case 1: return "\(age) год"
        case 2, 3, 4: return "\(age) года"
        default: return "\(age) лет"
        }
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
                               caption: noPeople ? "нет людей" : "\(Fmt.n(cost)) влияния",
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
                                  subtitle: "Название секты, имя предводителя и эмблема. Эмблема видна на верхней панели, профиль — на вкладке «Секта».")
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
                            PixelGlyph(symbol: symbol,
                                       tint: emblem == symbol ? .inkAmberHi : .inkBone.opacity(0.8),
                                       size: 24)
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
