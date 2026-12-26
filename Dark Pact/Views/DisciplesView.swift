import SwiftUI

// MARK: - Строка улучшения

enum UpgradeStatusFilter: String, CaseIterable, Identifiable {
    case all, canBuy, unlocked, owned, locked

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "ВСЕ"
        case .canBuy: return "КУПИТЬ СЕЙЧАС"
        case .unlocked: return "ОТКРЫТЫ"
        case .owned: return "КУПЛЕНЫ"
        case .locked: return "ЗАПЕРТЫ"
        }
    }
}

struct UpgradeRow: View {
    @EnvironmentObject private var game: GameState
    let def: UpgradeDef
    let buyAmount: UpgradeBuyAmount
    var compact: Bool = false

    @State private var flash = false

    private var lvl: Int { game.level(def.id) }
    private var unlocked: Bool { game.isUpgradeUnlocked(def) }
    private var maxed: Bool { game.isUpgradeMaxed(def) }
    private var purchaseCount: Int { game.upgradePurchaseCount(def, amount: buyAmount) }
    private var purchaseCost: Double { game.upgradeBulkCost(def, count: purchaseCount) }
    private var nextCost: Double { game.upgradeCost(def) }
    private var affordable: Bool { purchaseCount > 0 }

    private var borderColor: Color {
        affordable ? Color.inkRed.opacity(0.9)
            : unlocked ? Color.inkPurple.opacity(0.5)
            : Color.inkPurple.opacity(0.28)
    }

    var body: some View {
        Group {
            if compact {
                compactContent
            } else {
                detailedContent
            }
        }
        .padding(compact ? 7 : 10)
        .pixelPanel(border: borderColor, appear: false)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private var compactContent: some View {
        HStack(spacing: 8) {
            PixelIconBox(symbol: unlocked ? def.symbol : "lock.fill",
                         tint: unlocked ? (lvl > 0 ? .inkAmberHi : def.tint) : .inkDim.opacity(0.7),
                         size: 32)
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 4) {
                    Text(def.name)
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(unlocked ? .inkBone : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.68)
                    if lvl > 0 {
                        PixelBadge(text: "ур. \(lvl)", color: .inkAmber)
                    }
                    if maxed {
                        PixelBadge(text: "МАКС", color: .inkAmberHi)
                    }
                }
                if unlocked {
                    Text("За ур.: \(def.perLevelText)")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkAmberHi.opacity(0.85))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                } else {
                    Text(game.upgradeRequirementText(def))
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkRed.opacity(0.95))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            Spacer(minLength: 4)
            if maxed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(13))
                    .foregroundColor(.inkAmberHi)
            } else if unlocked {
                compactBuyButton
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(12))
                    .foregroundColor(.inkRed.opacity(0.6))
            }
        }
    }

    private var detailedContent: some View {
        HStack(spacing: 10) {
            PixelIconBox(symbol: unlocked ? def.symbol : "lock.fill",
                         tint: unlocked ? (lvl > 0 ? .inkAmberHi : def.tint) : .inkDim.opacity(0.7),
                         size: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(def.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(unlocked ? .inkBone : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    if lvl > 0 {
                        PixelBadge(text: "ур. \(lvl)", color: .inkAmber)
                    }
                    if maxed {
                        PixelBadge(text: "МАКС", color: .inkAmberHi)
                    }
                }
                if unlocked {
                    Text("За уровень: \(def.perLevelText)")
                        .font(.pixel(10))
                        .foregroundColor(.inkAmberHi.opacity(0.85))
                    Text(def.flavor)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.8))
                } else {
                    Text(game.upgradeRequirementText(def))
                        .font(.pixel(10))
                        .foregroundColor(.inkRed.opacity(0.95))
                    Text(def.flavor)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim.opacity(0.6))
                }
            }
            Spacer(minLength: 4)
            if maxed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(16))
                    .foregroundColor(.inkAmberHi)
            } else if unlocked {
                PixelBuyButton(title: lvl == 0 ? "КУПИТЬ" : "УЛУЧШИТЬ",
                               caption: purchaseCount > 1 ? "×\(purchaseCount) · \(Fmt.n(purchaseCost))" : "\(Fmt.n(affordable ? purchaseCost : nextCost))",
                               affordable: affordable,
                               currency: def.currency.shortTitle) {
                    if game.buyUpgrade(def, amount: buyAmount) > 0 { pulseFlash() }
                }
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRed.opacity(0.6))
            }
        }
    }

    private var compactBuyButton: some View {
        Button {
            if game.buyUpgrade(def, amount: buyAmount) > 0 { pulseFlash() }
        } label: {
            VStack(spacing: 1) {
                Text(purchaseCount > 1 ? "×\(purchaseCount)" : (lvl == 0 ? "КУПИТЬ" : "+1"))
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(affordable ? .inkBone : .inkDim)
                    .lineLimit(1)
                HStack(spacing: 2) {
                    Text("\(Fmt.n(affordable ? purchaseCost : nextCost))")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(affordable ? .inkAmberHi : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                    Text(def.currency.compactTitle)
                        .font(.pixel(7, weight: .heavy))
                        .foregroundColor(.inkUsdt)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                }
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 5)
            .frame(minWidth: 76)
            .background(affordable ? Color.inkRed : Color.inkPanelHi)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(Color.black.opacity(0.4), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!affordable)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Экран «Ученики»: гигантское дерево улучшений

private enum UpgradeListEntry: Identifiable {
    case header(UpgradeCategory)
    case def(UpgradeDef)

    var id: String {
        switch self {
        case .header(let category): return "h-\(category.rawValue)"
        case .def(let def): return "d-\(def.id)"
        }
    }
}

struct DisciplesView: View {
    @EnvironmentObject private var game: GameState
    @State private var selectedCategory: UpgradeCategory?
    @State private var buyAmount: UpgradeBuyAmount = .one
    @State private var searchText: String = ""
    @State private var statusFilter: UpgradeStatusFilter = .all
    @State private var compactMode: Bool = true
    @State private var showOrders = false
    @State private var showFamiliars = false

    private var availableCount: Int {
        UpgradeDef.all.filter { game.canBuyUpgrade($0) }.count
    }

    private var unlockedCount: Int {
        UpgradeDef.all.filter { game.isUpgradeUnlocked($0) }.count
    }

    private var normalizedSearch: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var isFiltering: Bool {
        !normalizedSearch.isEmpty || statusFilter != .all
    }

    private func matchesFilter(_ def: UpgradeDef) -> Bool {
        switch statusFilter {
        case .all: return true
        case .canBuy: return game.canBuyUpgrade(def)
        case .unlocked: return game.isUpgradeUnlocked(def) && !game.isUpgradeMaxed(def)
        case .owned: return game.level(def.id) > 0
        case .locked: return !game.isUpgradeUnlocked(def)
        }
    }

    private func matchesSearch(_ def: UpgradeDef) -> Bool {
        guard !normalizedSearch.isEmpty else { return true }
        let haystack = [
            def.name,
            def.flavor,
            def.perLevelText,
            def.category.title,
            def.category.shortTitle,
            def.id,
            game.upgradeRequirementText(def)
        ].joined(separator: " ").lowercased()
        return normalizedSearch.split(separator: " ").allSatisfy { haystack.contains(String($0)) }
    }

    private func filteredDefs(in category: UpgradeCategory) -> [UpgradeDef] {
        UpgradeDef.defs(in: category)
            .filter { matchesFilter($0) && matchesSearch($0) }
            .sorted { $0.unlockAt < $1.unlockAt }
    }

    private var categoryList: [UpgradeCategory] {
        if let selectedCategory { return [selectedCategory] }
        return UpgradeCategory.allCases
    }

    private var upgradeEntries: [UpgradeListEntry] {
        var entries: [UpgradeListEntry] = []
        for category in categoryList {
            let defs = filteredDefs(in: category)
            guard !defs.isEmpty || selectedCategory == category else { continue }
            entries.append(.header(category))
            for def in defs {
                entries.append(.def(def))
            }
        }
        return entries
    }

    private var filteredTotalForDisplay: Int {
        categoryList.reduce(0) { $0 + filteredDefs(in: $1).count }
    }

    private var baseCountForDisplay: Int {
        if let selectedCategory {
            return UpgradeDef.defs(in: selectedCategory).count
        }
        return UpgradeDef.all.count
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                LazyVStack(spacing: 8) {
                    SectionHeader(title: "УЧЕНИКИ И УЧЕНИЕ",
                                  subtitle: "Улучшений: \(UpgradeDef.all.count) · открыто \(unlockedCount) · доступно сейчас \(availableCount)")
                    ordersButton
                    familiarsButton
                    upgradesToolbar
                    if isFiltering || selectedCategory != nil {
                        listSummary
                    }
                    ForEach(upgradeEntries) { entry in
                        switch entry {
                        case .header(let category):
                            upgradeCategoryHeader(category)
                        case .def(let def):
                            UpgradeRow(def: def, buyAmount: buyAmount, compact: compactMode)
                        }
                    }
                    if filteredTotalForDisplay == 0 {
                        Text("Ничего не найдено. Измени запрос или фильтр.")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                    }
                    if selectedCategory == nil && !isFiltering {
                        AcolytesSection()
                        ChannelsSection()
                        RelicsSection()
                        footerNote
                    }
                }
                .padding(14)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(isPresented: $showOrders) {
            OrdersView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showFamiliars) {
            FamiliarsView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
    }

    private var footerNote: some View {
        Text("Каждый ученик, страна, СМИ и служка приносят USDT каждую секунду. Влияние дают проповедь, действия и пассивный доход. Улучшения, реликвии, звёзды и сферы умножают доход. Защита храма и лимит людей растут от отдельных ветвей дерева.")
            .font(.pixel(10))
            .foregroundColor(.inkDim.opacity(0.85))
            .multilineTextAlignment(.center)
            .padding(.top, 6)
    }

    private var upgradesToolbar: some View {
        VStack(spacing: 8) {
            searchField
            statusFilterChips
            categoryChips
            HStack(spacing: 6) {
                buyAmountSelector
                compactToggle
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 7) {
            Image(systemName: "magnifyingglass")
                .font(.pixel(11))
                .foregroundColor(.inkDim)
            TextField("Поиск: название, эффект, категория…", text: $searchText)
                .font(.pixel(11, weight: .heavy))
                .foregroundColor(.inkBone)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.pixel(12))
                        .foregroundColor(.inkDim)
                }
                .buttonStyle(PixelPressStyle())
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
            .stroke(Color.inkAmber.opacity(searchText.isEmpty ? 0.35 : 0.8), lineWidth: 1.5))
    }

    private var statusFilterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(UpgradeStatusFilter.allCases) { filter in
                    Button {
                        statusFilter = filter
                    } label: {
                        Text(filter.title)
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(statusFilter == filter ? .inkBone : .inkDim)
                            .lineLimit(1)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 7)
                            .background(statusFilter == filter ? Color.inkRed : Color.inkPanelHi)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                .stroke(statusFilter == filter ? Color.inkAmber.opacity(0.75) : Color.inkPurple.opacity(0.5), lineWidth: 1))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PixelPressStyle())
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var listSummary: some View {
        HStack(spacing: 6) {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.pixel(10))
                .foregroundColor(.inkAmber)
            Text("Показано: \(filteredTotalForDisplay) из \(baseCountForDisplay)")
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkAmberHi)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 4)
            Button {
                searchText = ""
                statusFilter = .all
                selectedCategory = nil
            } label: {
                Text("СБРОСИТЬ")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.inkPanelHi)
                    .cornerRadius(4)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.inkPurple.opacity(0.5), lineWidth: 1))
            }
            .buttonStyle(PixelPressStyle())
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(Color.inkPanel.opacity(0.8))
        .cornerRadius(UIStyle.smallRadius)
    }

    private var compactToggle: some View {
        Button {
            compactMode.toggle()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: compactMode ? "list.bullet" : "rectangle.grid.1x2.fill")
                    .font(.pixel(10))
                Text(compactMode ? "КРАТКО" : "ПОДРОБНО")
                    .font(.pixel(9, weight: .heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundColor(compactMode ? .inkAmberHi : .inkDim)
            .padding(.horizontal, 9)
            .padding(.vertical, 8)
            .background(compactMode ? Color.inkPurple.opacity(0.65) : Color.inkPanelHi)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(compactMode ? Color.inkAmber.opacity(0.65) : Color.inkPurple.opacity(0.5), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var ordersButton: some View {
        Button {
            game.acknowledgeBadge(.disciplesOrders)
            showOrders = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "shield.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ОРДЕНА")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Инквизиторы · Миссионеры · Проповедники · численность \(game.totalOrderMembers)")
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
            .pixelPanel(border: .inkAmber.opacity(0.6))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.disciplesOrders))
    }

    private var familiarsButton: some View {
        Button {
            game.acknowledgeBadge(.disciplesFamiliars)
            showFamiliars = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "pawprint.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ФАМИЛЬЯРЫ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Бес · Ворон · Гончая · Змей · Кот · Сова · уровней \(game.familiarTotalLevels) из 30")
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
            .pixelPanel(border: .inkAmber.opacity(0.6))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.disciplesFamiliars))
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                categoryChip(title: "ВСЕ", selected: selectedCategory == nil,
                             badge: game.disciplesUpgradeBadgeCount) {
                    for category in UpgradeCategory.allCases {
                        game.acknowledgeBadge(BadgeKey.disciplesCategory(category))
                    }
                    selectedCategory = nil
                }
                ForEach(UpgradeCategory.allCases) { category in
                    categoryChip(title: category.shortTitle.uppercased(),
                                 selected: selectedCategory == category,
                                 badge: game.badgeCount(BadgeKey.disciplesCategory(category))) {
                        game.acknowledgeBadge(BadgeKey.disciplesCategory(category))
                        selectedCategory = selectedCategory == category ? nil : category
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    /// Количество уровней улучшения, покупаемых за один тап.
    private var buyAmountSelector: some View {
        HStack(spacing: 6) {
            ForEach(UpgradeBuyAmount.allCases) { amount in
                Button {
                    buyAmount = amount
                } label: {
                    Text(amount.title)
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(buyAmount == amount ? .inkBone : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(buyAmount == amount ? Color.inkRed : Color.inkPanelHi)
                        .cornerRadius(UIStyle.smallRadius)
                        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                            .stroke(buyAmount == amount ? Color.inkAmber.opacity(0.75) : Color.inkPurple.opacity(0.5), lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(PixelPressStyle())
            }
        }
    }

    private func categoryChip(title: String, selected: Bool, badge: Int, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(selected ? .inkBone : .inkDim)
                NotificationBadge(count: badge)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(selected ? Color.inkRed : Color.inkPanelHi)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(selected ? Color.inkAmber.opacity(0.7) : Color.inkPurple.opacity(0.5), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private func upgradeCategoryHeader(_ category: UpgradeCategory) -> some View {
        let all = UpgradeDef.defs(in: category)
        let shown = filteredDefs(in: category)
        let unlocked = all.filter { game.isUpgradeUnlocked($0) }.count
        let bought = all.reduce(0) { $0 + game.level($1.id) }
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: category.symbol)
                    .font(.pixel(10))
                    .foregroundColor(category.tint)
                Text(category.title)
                    .font(.pixel(11, weight: .heavy))
                    .tracking(2)
                    .foregroundColor(.inkDim)
                Spacer(minLength: 4)
                Text("\(shown.count)/\(all.count) · откр. \(unlocked) · ур. \(Fmt.n(Double(bought)))")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
            .padding(.top, 6)
            if category == .passive {
                VStack(alignment: .leading, spacing: 4) {
                    Text(game.passiveInfluencePerSecond > 0
                         ? "Сейчас: +\(Fmt.rate(game.passiveInfluencePerSecond)) влияния/с"
                         : "Пассивного притока пока нет — купи первое улучшение категории.")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(game.passiveInfluencePerSecond > 0 ? .inkAmberHi : .inkDim)
                    Text("Приток растёт только от уровней этих улучшений и не зависит от тапов, учеников, стран и временных эффектов.")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .pixelPanel(border: .inkAmber.opacity(0.5))
            }
        }
    }
}

// MARK: - Служки

struct AcolytesSection: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "СЛУЖКИ", subtitle: "Каждый служка сам проводит проповедь: +20% силы твоей проповеди в секунду. Доход приходит в USDT.")
            AcolyteRow()
        }
    }
}

struct AcolyteRow: View {
    @EnvironmentObject private var game: GameState
    @State private var flash = false

    private var cost: Double { game.acolyteCost() }
    private var affordable: Bool { game.usdt >= cost }

    var body: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: "person.wave.2.fill",
                         tint: game.acolytes > 0 ? .inkAmberHi : .inkAmber.opacity(0.7),
                         size: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("Служки")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    PixelBadge(text: "нанято: \(game.acolytes)", color: .inkAmberHi)
                }
                Text(game.acolytes > 0
                     ? "Авто-доход: +\(Fmt.rate(game.acolyteIncomePerSecond)) USDT/с · множитель ×\(Fmt.rate(game.acolyteMultTotal))"
                     : "Пока никто не нанят")
                    .font(.pixel(10))
                    .foregroundColor(game.acolytes > 0 ? .inkAmberHi : .inkDim)
            }
            Spacer()
            PixelBuyButton(title: "НАНЯТЬ", caption: "\(Fmt.n(cost))", affordable: affordable, currency: "USDT") {
                if game.hireAcolyte() { pulseFlash() }
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Каналы

struct ChannelsSection: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "КАНАЛЫ", subtitle: "Уровни каналов ускоряют виральные всплески и повышают их фиксированную награду.")
            if game.level("internet") == 0 {
                Text("Каналы откроются, когда проповедь уйдёт в интернет.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            } else {
                ForEach(ChannelDef.all) { def in
                    ChannelRow(def: def)
                }
            }
        }
    }
}

struct ChannelRow: View {
    @EnvironmentObject private var game: GameState
    let def: ChannelDef

    @State private var flash = false

    private var lvl: Int { game.channelLevel(def.id) }
    private var cost: Double { def.cost(lvl) }
    private var maxed: Bool { lvl >= def.maxLevel }
    private var affordable: Bool { !maxed && game.usdt >= cost }

    var body: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: def.symbol, tint: lvl > 0 ? .inkAmberHi : .inkAmber.opacity(0.7), size: 44)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(def.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    PixelBadge(text: "ур. \(lvl)/\(def.maxLevel)", color: .inkAmberHi)
                }
                Text(def.flavor)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                Text("За уровень: всплески чаще · награда всплесков растёт")
                    .font(.pixel(9))
                    .foregroundColor(.inkAmberHi.opacity(0.85))
            }
            Spacer()
            if maxed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(15))
                    .foregroundColor(.inkAmberHi)
            } else {
                PixelBuyButton(title: lvl == 0 ? "ОТКРЫТЬ" : "УЛУЧШИТЬ",
                               caption: "\(Fmt.n(cost))", affordable: affordable, currency: "USDT") {
                    if game.buyChannel(def.id) { pulseFlash() }
                }
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(affordable ? Color.inkRed.opacity(0.9) : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Реликвии

struct RelicsSection: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "РЕЛИКВИИ",
                          subtitle: "Собрано \(game.collectedRelics.count) из \(RelicDef.all.count) · множитель ×\(Fmt.rate(game.relicMultiplier))")
            ForEach(RelicDef.all) { def in
                RelicRow(def: def)
            }
            Text("Артефакты выпадают при достижении вех. Каждый собранный — постоянный множитель ко всему доходу.")
                .font(.pixel(10))
                .foregroundColor(.inkDim.opacity(0.85))
                .multilineTextAlignment(.center)
        }
    }
}

struct RelicRow: View {
    @EnvironmentObject private var game: GameState
    let def: RelicDef

    @State private var flash = false
    @State private var gainedText: String?

    private var collected: Bool { game.relicCollected(def.id) }
    private var available: Bool { !collected && game.relicMet(def) }
    private var revealed: Bool { collected || available }

    var body: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: revealed ? def.symbol : "questionmark",
                         tint: collected ? .inkAmberHi : available ? .inkAmber : .inkDim,
                         size: 46)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(revealed ? def.name : "?????")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(revealed ? .inkBone : .inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    statusBadge
                }
                Text(revealed ? "+\(Fmt.rate(def.bonus * 100))% ко всему доходу" : "Множитель скрыт тьмой")
                    .font(.pixel(10))
                    .foregroundColor(revealed ? .inkAmberHi : .inkDim)
                Text(def.flavor)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.8))
                Text(revealed
                     ? def.milestoneText()
                     : "\(def.milestoneText()) · \(game.relicProgressText(def))")
                    .font(.pixel(9))
                    .foregroundColor(available ? .inkRedBright : .inkDim)
            }
            Spacer()
            if collected {
                Image(systemName: "checkmark.seal.fill")
                    .font(.pixel(16))
                    .foregroundColor(.inkAmberHi)
            } else if available {
                Image(systemName: "hand.tap.fill")
                    .font(.pixel(16))
                    .foregroundColor(.inkRedBright)
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRedBright.opacity(0.6))
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(collected ? Color.inkAmber.opacity(0.8)
                        : available ? Color.inkRed.opacity(0.9)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkAmberHi.opacity(flash ? 0.28 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
        .onTapGesture {
            guard available else { return }
            if game.collectRelic(def.id) {
                withAnimation(.easeOut(duration: 0.25)) { flash = true }
                gainedText = "+\(Fmt.rate(def.bonus * 100))% ко всему доходу"
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeOut(duration: 0.35)) { flash = false }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    gainedText = nil
                }
            }
        }
        .overlay(alignment: .bottom) {
            if let text = gainedText {
                FloatLabel(text: text)
                    .offset(y: -4)
            }
        }
        .accessibilityLabel(revealed ? "Реликвия \(def.name)" : "Запечатанная реликвия")
    }

    @ViewBuilder
    private var statusBadge: some View {
        if collected {
            PixelBadge(text: "СОБРАНО", color: .inkAmberHi)
        } else if available {
            PixelBadge(text: "ВЫПАЛА", color: .inkRedBright)
        } else {
            PixelBadge(text: "ЗАПЕЧАТАНО", color: .inkDim)
        }
    }
}
