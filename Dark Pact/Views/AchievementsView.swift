import SwiftUI

// MARK: - Экран достижений

private enum AchievementFilter: String, CaseIterable, Identifiable {
    case all, claimed, ready, inProgress, secret

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "Все"
        case .claimed: return "Получено"
        case .ready: return "Готово"
        case .inProgress: return "В процессе"
        case .secret: return "Секретное"
        }
    }
}

struct AchievementsView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategory: AchievementCategory?
    @State private var filter: AchievementFilter = .all
    @State private var query = ""

    private var totalCount: Int { AchievementCatalog.all.count }
    private var claimedCount: Int { game.claimedAchievements.count }
    private var readyCount: Int {
        AchievementCatalog.all.filter { !game.achievementClaimed($0.id) && $0.isMet(game) }.count
    }

    private var filtered: [AchievementDef] {
        let base = selectedCategory.map { AchievementCatalog.defs(in: $0) } ?? AchievementCatalog.all
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return base.filter { def in
            let claimed = game.achievementClaimed(def.id)
            let met = def.isMet(game)
            let hidden = def.secret && !claimed && !met
            switch filter {
            case .all: break
            case .claimed: if !claimed { return false }
            case .ready: if !(met && !claimed) { return false }
            case .inProgress: if claimed || met || def.secret { return false }
            case .secret: if !def.secret { return false }
            }
            if !q.isEmpty {
                if hidden {
                    return def.category.title.lowercased().contains(q) || "секретное".contains(q)
                }
                let haystack = "\(def.name) \(def.desc) \(def.category.title)".lowercased()
                if !haystack.contains(q) { return false }
            }
            return true
        }
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    header
                    overallPanel
                    searchField
                    categoryTabs
                    filterRow
                    if let category = selectedCategory {
                        categoryRewardPanel(category)
                    }
                    if filtered.isEmpty {
                        Text("Ничего не найдено. Смени категорию, фильтр или поиск.")
                            .font(.pixel(10))
                            .foregroundColor(.inkDim)
                            .multilineTextAlignment(.center)
                            .padding(.vertical, 20)
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(filtered) { def in
                                AchievementRow(def: def)
                            }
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
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("ДОСТИЖЕНИЯ")
                    .font(.pixel(17, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .tracking(2)
                Text("Взято \(claimedCount) из \(totalCount) · категорий пройдено \(game.claimedAchievementCategoryRewards.count) из \(AchievementCategory.allCases.count)")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
            }
            Spacer(minLength: 0)
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.pixel(12))
                    .foregroundColor(.inkAmberHi)
                    .frame(width: 34, height: 34)
                    .background(Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.65), lineWidth: 2))
            }
            .buttonStyle(PixelPressStyle())
            .accessibilityLabel("Закрыть достижения")
        }
    }

    private var overallPanel: some View {
        let fraction = totalCount > 0 ? Double(claimedCount) / Double(totalCount) : 0
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "trophy.fill")
                    .font(.pixel(11))
                    .foregroundColor(.inkAmberHi)
                Text("ОБЩИЙ ПРОГРЕСС")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkBone)
                Spacer(minLength: 0)
                Text("\(claimedCount) / \(totalCount)")
                    .font(.pixel(11, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
            }
            achievementBar(fraction: fraction, tint: .inkAmberHi, height: 10)
            HStack(spacing: 8) {
                Text("Готово к получению: \(readyCount)")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(readyCount > 0 ? .inkRedBright : .inkDim)
                Spacer(minLength: 0)
                Text("\(Int((fraction * 100).rounded()))%")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmber)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmber.opacity(0.55))
    }

    private var searchField: some View {
        HStack(spacing: 7) {
            Image(systemName: "magnifyingglass")
                .font(.pixel(11))
                .foregroundColor(.inkAmber)
            TextField("Поиск достижений…", text: $query)
                .font(.pixel(11))
                .foregroundColor(.inkBone)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.pixel(11))
                        .foregroundColor(.inkDim)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Очистить поиск")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.6), lineWidth: 1))
    }

    private var categoryTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                categoryTab(title: "Все", symbol: "square.grid.2x2.fill",
                            subtitle: "\(claimedCount)/\(totalCount)",
                            selected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(AchievementCategoryDef.all) { cdef in
                    let defs = AchievementCatalog.defs(in: cdef.id)
                    let claimed = defs.filter { game.achievementClaimed($0.id) }.count
                    let complete = game.achievementRewardClaimed(cdef.id)
                    categoryTab(title: cdef.title,
                                symbol: cdef.symbol,
                                subtitle: "\(claimed)/\(defs.count)",
                                selected: selectedCategory == cdef.id,
                                completed: complete) {
                        selectedCategory = cdef.id
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func categoryTab(title: String, symbol: String, subtitle: String,
                             selected: Bool, completed: Bool = false,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: completed ? "checkmark.seal.fill" : symbol)
                    .font(.pixel(11))
                    .foregroundColor(completed ? .inkAmberHi : (selected ? .inkAmberHi : .inkDim))
                Text(title.uppercased())
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(selected ? .inkBone : .inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(subtitle)
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(selected ? .inkAmberHi : .inkDim)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .frame(minWidth: 68)
            .background(selected ? Color.inkRed.opacity(0.30) : Color.inkPanelHi.opacity(0.55))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(selected ? Color.inkAmberHi : Color.inkPurple.opacity(0.35), lineWidth: selected ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(AchievementFilter.allCases) { option in
                    let selected = filter == option
                    Button {
                        filter = option
                    } label: {
                        Text(option.title.uppercased())
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(selected ? .inkBone : .inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(selected ? Color.inkRed.opacity(0.40) : Color.inkPanelHi.opacity(0.5))
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                .stroke(selected ? Color.inkAmberHi : Color.inkPurple.opacity(0.35), lineWidth: selected ? 2 : 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 1)
        }
    }

    private func categoryRewardPanel(_ category: AchievementCategory) -> some View {
        let cdef = AchievementCatalog.categoryDef(category)
        let defs = AchievementCatalog.defs(in: category)
        let claimed = defs.filter { game.achievementClaimed($0.id) }.count
        let fraction = defs.isEmpty ? 0 : Double(claimed) / Double(defs.count)
        let rewardClaimed = game.achievementRewardClaimed(category)
        let canClaim = game.canClaimAchievementCategoryReward(category)
        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                Image(systemName: cdef.symbol)
                    .font(.pixel(13))
                    .foregroundColor(.inkAmberHi)
                VStack(alignment: .leading, spacing: 1) {
                    Text("КАТЕГОРИЯ «\(cdef.title.uppercased())»")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("\(claimed) / \(defs.count) · \(Int((fraction * 100).rounded()))%")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                }
                Spacer(minLength: 0)
                if rewardClaimed {
                    PixelBadge(text: "ПРОЙДЕНО", color: .inkAmberHi)
                }
            }
            achievementBar(fraction: fraction, tint: .inkRedBright, height: 8)
            Text("Награда категории: \(cdef.rewardText)")
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
            if rewardClaimed {
                Text("Титул «\(cdef.rewardTitle)» и значок «\(cdef.rewardBadgeName)» уже в профиле секты.")
                    .font(.pixel(9))
                    .foregroundColor(.inkAmberHi)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Button {
                    game.claimAchievementCategoryReward(category)
                } label: {
                    Text(canClaim ? "ЗАБРАТЬ НАГРАДУ КАТЕГОРИИ" : "СОБЕРИ ВСЕ ДОСТИЖЕНИЯ КАТЕГОРИИ")
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(canClaim ? .inkBone : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PixelButtonStyle(base: canClaim ? .inkRed : .inkPanelHi,
                                              text: canClaim ? .inkBone : .inkDim))
                .disabled(!canClaim)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: rewardClaimed ? .inkAmberHi.opacity(0.8) : .inkPurple.opacity(0.55))
    }

    private func achievementBar(fraction: Double, tint: Color, height: CGFloat) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.inkPurple.opacity(0.35))
                RoundedRectangle(cornerRadius: 3)
                    .fill(tint)
                    .frame(width: max(0, geo.size.width * CGFloat(min(1, max(0, fraction)))))
            }
        }
        .frame(height: height)
    }
}

// MARK: - Карточка достижения

private struct AchievementRow: View {
    @EnvironmentObject private var game: GameState
    let def: AchievementDef

    @State private var flash = false

    private var claimed: Bool { game.achievementClaimed(def.id) }
    private var met: Bool { def.isMet(game) }
    private var hidden: Bool { def.secret && !claimed && !met }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            PixelIconBox(symbol: hidden ? "questionmark" : def.symbol,
                         tint: claimed ? .inkAmberHi : met ? .inkAmber : .inkDim,
                         size: 42)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    Text(hidden ? "?????" : def.name)
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(hidden ? .inkDim : .inkBone)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                    if def.isRare {
                        PixelBadge(text: "РЕДКОЕ", color: .inkAmberHi)
                    }
                    statusBadge
                }
                Text(hidden ? "Секретное достижение. Условие откроется, когда оно сбудется." : def.desc)
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
                if hidden {
                    Text("Прогресс: ???")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkDim.opacity(0.8))
                } else {
                    HStack(spacing: 6) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.inkPurple.opacity(0.35))
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(claimed ? Color.inkAmberHi : (met ? Color.inkRedBright : Color.inkAmber))
                                    .frame(width: max(2, geo.size.width * CGFloat(def.progressFraction(game))))
                            }
                        }
                        .frame(height: 7)
                        Text(def.progressText(game))
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(met || claimed ? .inkAmberHi : .inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                Text("Награда: \(def.rewardText)")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(claimed ? .inkAmberHi : .inkDim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            VStack(spacing: 4) {
                if claimed {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.pixel(16))
                        .foregroundColor(.inkAmberHi)
                } else if met {
                    Button {
                        if game.claimAchievement(def.id) {
                            withAnimation(.easeOut(duration: 0.25)) { flash = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                withAnimation(.easeOut(duration: 0.35)) { flash = false }
                            }
                        }
                    } label: {
                        Text("ЗАБРАТЬ")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(Color.inkRed)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.4), lineWidth: 1))
                    }
                    .buttonStyle(PixelPressStyle())
                } else {
                    Image(systemName: hidden ? "lock.fill" : "hourglass")
                        .font(.pixel(13))
                        .foregroundColor(.inkRedBright.opacity(0.6))
                }
            }
        }
        .padding(10)
        .background(Color.inkPanel.opacity(hidden ? 0.55 : 1))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(claimed ? Color.inkAmber.opacity(0.8) : met ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45),
                        lineWidth: claimed ? 2 : 1.5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
                .allowsHitTesting(false)
        )
        .animation(.easeInOut(duration: 0.3), value: flash)
        .accessibilityLabel(hidden ? "Секретное достижение" : "Достижение \(def.name)")
    }

    @ViewBuilder
    private var statusBadge: some View {
        if claimed {
            PixelBadge(text: "ВЗЯТО", color: .inkAmberHi)
        } else if met {
            PixelBadge(text: "ГОТОВО", color: .inkRedBright)
        } else if hidden {
            PixelBadge(text: "СЕКРЕТНО", color: .inkDim)
        } else {
            PixelBadge(text: "В ПРОЦЕССЕ", color: .inkDim)
        }
    }
}
