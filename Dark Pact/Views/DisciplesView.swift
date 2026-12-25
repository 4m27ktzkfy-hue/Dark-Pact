import SwiftUI

// MARK: - Строка улучшения

struct UpgradeRow: View {
    @EnvironmentObject private var game: GameState
    let def: UpgradeDef
    let buyAmount: UpgradeBuyAmount

    @State private var flash = false

    private var lvl: Int { game.level(def.id) }
    private var unlocked: Bool { game.isUpgradeUnlocked(def) }
    private var maxed: Bool { game.isUpgradeMaxed(def) }
    private var purchaseCount: Int { game.upgradePurchaseCount(def, amount: buyAmount) }
    private var purchaseCost: Double { game.upgradeBulkCost(def, count: purchaseCount) }
    private var nextCost: Double { game.upgradeCost(def) }
    private var affordable: Bool { purchaseCount > 0 }

    var body: some View {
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
                               caption: purchaseCount > 1 ? "×\(purchaseCount) · \(Fmt.n(purchaseCost)) USDT" : "\(Fmt.n(affordable ? purchaseCost : nextCost)) USDT",
                               affordable: affordable) {
                    if game.buyUpgrade(def, amount: buyAmount) > 0 { pulseFlash() }
                }
            } else {
                Image(systemName: "lock.fill")
                    .font(.pixel(14))
                    .foregroundColor(.inkRed.opacity(0.6))
            }
        }
        .padding(10)
        .pixelPanel(border: affordable ? Color.inkRed.opacity(0.9)
                    : unlocked ? Color.inkPurple.opacity(0.5)
                    : Color.inkPurple.opacity(0.28))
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

// MARK: - Экран «Ученики»: гигантское дерево улучшений

struct DisciplesView: View {
    @EnvironmentObject private var game: GameState
    @State private var selectedCategory: UpgradeCategory?
    @State private var buyAmount: UpgradeBuyAmount = .one
    @State private var showOrders = false
    @State private var showFamiliars = false

    private var availableCount: Int {
        UpgradeDef.all.filter { game.canBuyUpgrade($0) }.count
    }

    private var unlockedCount: Int {
        UpgradeDef.all.filter { game.isUpgradeUnlocked($0) }.count
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 10) {
                    SectionHeader(title: "УЧЕНИКИ И УЧЕНИЕ",
                                  subtitle: "Открыто улучшений: \(unlockedCount) из \(UpgradeDef.all.count) · доступно сейчас: \(availableCount)")
                    ordersButton
                    familiarsButton
                    categoryChips
                    buyAmountSelector
                    if let category = selectedCategory {
                        upgradeSection(category)
                    } else {
                        ForEach(UpgradeCategory.allCases) { category in
                            upgradeSection(category)
                        }
                    }
                    AcolytesSection()
                    ChannelsSection()
                    RelicsSection()
                    Text("Каждый ученик, страна, СМИ и служка приносят USDT каждую секунду. Влияние даёт только проповедь и действия. Улучшения, реликвии, звёзды и сферы умножают доход.")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)
                }
                .padding(14)
            }
        }
        .sheet(isPresented: $showOrders) {
            OrdersView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showFamiliars) {
            FamiliarsView()
                .presentationBackground(Color.inkBackground)
        }
    }

    private var ordersButton: some View {
        Button {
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
    }

    private var familiarsButton: some View {
        Button {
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
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                categoryChip(title: "ВСЕ", selected: selectedCategory == nil, hasAvailable: availableCount > 0) {
                    selectedCategory = nil
                }
                ForEach(UpgradeCategory.allCases) { category in
                    let hasAvailable = UpgradeDef.defs(in: category).contains { game.canBuyUpgrade($0) }
                    categoryChip(title: category.shortTitle.uppercased(),
                                 selected: selectedCategory == category,
                                 hasAvailable: hasAvailable) {
                        selectedCategory = category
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

    private func categoryChip(title: String, selected: Bool, hasAvailable: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(selected ? .inkBone : .inkDim)
                if hasAvailable {
                    Circle()
                        .fill(selected ? Color.inkAmberHi : Color.inkAmber)
                        .frame(width: 5, height: 5)
                }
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

    @ViewBuilder
    private func upgradeSection(_ category: UpgradeCategory) -> some View {
        let defs = UpgradeDef.defs(in: category)
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: category.symbol)
                    .font(.pixel(10))
                    .foregroundColor(category.tint)
                Text(category.title)
                    .font(.pixel(11, weight: .heavy))
                    .tracking(2)
                    .foregroundColor(.inkDim)
                Spacer()
                let bought = defs.reduce(0) { $0 + game.level($1.id) }
                Text("ур. \(Fmt.n(Double(bought)))")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim.opacity(0.8))
            }
            .padding(.top, 6)
            ForEach(defs) { def in
                UpgradeRow(def: def, buyAmount: buyAmount)
            }
        }
    }
}

// MARK: - Служки

struct AcolytesSection: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 10) {
            SectionHeader(title: "СЛУЖКИ", subtitle: "Служки сами проводят проповедь раз в секунду — с твоей текущей силой тапа. Их доход приходит в USDT.")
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
            PixelBuyButton(title: "НАНЯТЬ", caption: "\(Fmt.n(cost)) USDT", affordable: affordable) {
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
                               caption: "\(Fmt.n(cost)) USDT", affordable: affordable) {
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
