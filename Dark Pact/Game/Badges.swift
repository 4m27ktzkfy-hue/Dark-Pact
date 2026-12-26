import Foundation

// MARK: - Ключи счётчиков уведомлений

enum BadgeKey: String, CaseIterable {
    case temple, disciples, sect, buildings, rituals, world, raids, more

    case templeOmen = "temple.omen"
    case templeCalendar = "temple.calendar"
    case templeBroadcast = "temple.broadcast"
    case templeSacrifice = "temple.sacrifice"

    case disciplesOrders = "disciples.orders"
    case disciplesFamiliars = "disciples.familiars"

    case sectPeople = "sect.people"
    case sectAffairs = "sect.affairs"
    case sectRelations = "sect.relations"
    case sectPositions = "sect.positions"
    case sectEvents = "sect.events"

    case worldPactPowers = "world.pactPowers"
    case worldMissions = "world.missions"
    case worldMediaStars = "world.mediaStars"
    case worldCathedrals = "world.cathedrals"
    case worldPilgrimage = "world.pilgrimage"
    case worldCaptures = "world.captures"

    case raidsAbyss = "raids.abyss"
    case raidsTrials = "raids.trials"
    case raidsVatican = "raids.vatican"

    case moreAchievements = "more.achievements"
    case moreInquisition = "more.inquisition"
    case moreCrypt = "more.crypt"
    case moreMarket = "more.market"

    static let tabRawValues: Set<String> = ["temple", "disciples", "sect", "buildings", "rituals", "world", "raids", "more"]

    static func disciplesCategory(_ category: UpgradeCategory) -> String {
        "disciples.cat.\(category.rawValue)"
    }

    static func raidsOps(_ targetID: String) -> String {
        "raids.ops.\(targetID)"
    }
}

extension MainTab {
    var badgeKey: BadgeKey {
        switch self {
        case .temple: return .temple
        case .disciples: return .disciples
        case .sect: return .sect
        case .buildings: return .buildings
        case .rituals: return .rituals
        case .world: return .world
        case .raids: return .raids
        case .more: return .more
        }
    }
}

// MARK: - Счётчики уведомлений: подсчёт и сохранение просмотренного

extension GameState {
    func badgeCount(_ key: BadgeKey) -> Int { badgeCounts[key.rawValue] ?? 0 }
    func badgeCount(_ key: String) -> Int { badgeCounts[key] ?? 0 }

    var disciplesUpgradeBadgeCount: Int {
        UpgradeCategory.allCases.reduce(0) { $0 + badgeCount(BadgeKey.disciplesCategory($1)) }
    }

    func acknowledgeBadge(_ key: BadgeKey) { acknowledgeBadge(key.rawValue) }

    func acknowledgeTab(_ tab: MainTab) { acknowledgeBadge(tab.badgeKey) }

    func acknowledgeBadge(_ key: String) {
        refreshBadges()
        let current = badgeSignalsCache[key] ?? []
        guard !current.isEmpty else { return }
        var changed = false
        var seen = Set(badgeSeen[key] ?? [])
        let before = seen.count
        seen.formUnion(current)
        if seen.count != before {
            badgeSeen[key] = seen.sorted()
            changed = true
        }
        if let parent = parentBadgeKey(for: key) {
            var parentSeen = Set(badgeSeen[parent] ?? [])
            let parentBefore = parentSeen.count
            parentSeen.formUnion(current)
            if parentSeen.count != parentBefore {
                badgeSeen[parent] = parentSeen.sorted()
                changed = true
            }
        }
        if changed { needsSave = true }
        refreshBadges()
        if changed { save() }
    }

    private func parentBadgeKey(for key: String) -> String? {
        guard let dot = key.firstIndex(of: ".") else { return nil }
        let prefix = String(key[..<dot])
        return BadgeKey.tabRawValues.contains(prefix) ? prefix : nil
    }

    func refreshBadges(now: Date = Date()) {
        let signals = computeBadgeSignals(now: now)
        badgeSignalsCache = signals
        var keys = Set(signals.keys)
        keys.formUnion(badgeSeen.keys)
        var newSeen: [String: [String]] = [:]
        var seenChanged = false
        var counts: [String: Int] = [:]
        for key in keys {
            let current = signals[key] ?? []
            let old = Set(badgeSeen[key] ?? [])
            let retained = old.intersection(current)
            if retained != old { seenChanged = true }
            if !retained.isEmpty { newSeen[key] = retained.sorted() }
            let unseen = current.subtracting(retained).count
            if unseen > 0 { counts[key] = unseen }
        }
        if seenChanged {
            badgeSeen = newSeen
            needsSave = true
        }
        if badgeCounts != counts { badgeCounts = counts }
    }

    private func computeBadgeSignals(now: Date) -> [String: Set<String>] {
        var raw: [String: Set<String>] = [:]
        func add(_ key: String, _ signal: String) {
            raw[key, default: []].insert(signal)
        }

        // Храм
        if omenAvailable { add(BadgeKey.templeOmen.rawValue, "omen") }
        if canCelebrateFestival() { add(BadgeKey.templeCalendar.rawValue, "festival") }
        if broadcastReady { add(BadgeKey.templeBroadcast.rawValue, "broadcast") }
        if sacrificeOfferedToday == nil,
           SacrificeOfferingDef.all.contains(where: { canAffordSacrifice($0) }) {
            add(BadgeKey.templeSacrifice.rawValue, "sacrifice")
        }

        // Ученики
        for def in UpgradeDef.all where canBuyUpgrade(def) {
            add(BadgeKey.disciplesCategory(def.category), "upgrade:\(def.id)")
        }
        for def in OrderDef.all where canBuyOrder(def) {
            add(BadgeKey.disciplesOrders.rawValue, "order:\(def.id.rawValue)")
        }
        for def in FamiliarDef.all where canUpgradeFamiliar(def) {
            add(BadgeKey.disciplesFamiliars.rawValue, "familiar:\(def.id.rawValue)")
        }

        // Секта
        for person in sectPeople {
            add(BadgeKey.sectPeople.rawValue, "person:\(person.id.uuidString)")
        }
        for affair in activeAffairs {
            add(BadgeKey.sectAffairs.rawValue, "affair:\(affair.id.uuidString)")
        }
        for conflict in activeConflicts {
            add(BadgeKey.sectRelations.rawValue, "conflict:\(conflict.id.uuidString)")
        }
        if !sectPeople.isEmpty {
            for position in SectPositionID.allCases where positionAssignments[position] == nil {
                add(BadgeKey.sectPositions.rawValue, "position:\(position.rawValue)")
            }
        }
        if let pending = pendingSectEvent {
            add(BadgeKey.sectEvents.rawValue, "event:\(pending.id.uuidString)")
        }

        // Строения: завершённые фазы
        for def in BuildingDef.all {
            let completed: Int
            if completedBuildings.contains(def.id) {
                completed = def.phases
            } else if let started = buildingStartDates[def.id] {
                completed = def.progressState(startedAt: started, now: now).completedPhases
            } else {
                completed = 0
            }
            if completed > 0 {
                for phase in 1...completed {
                    add(BadgeKey.buildings.rawValue, "building:\(def.id):p\(phase)")
                }
            }
        }

        // Обряды
        for def in RitualDef.all {
            let id = def.id
            if ritualUnlocked(id),
               !ritualActive(id),
               (cooldownEnds[id] ?? .distantPast) <= now,
               influence >= def.cost {
                add(BadgeKey.rituals.rawValue, "ritual:\(id.rawValue)")
            }
        }

        // Мир
        for def in PactPowerDef.all where canCastPactPower(def) {
            add(BadgeKey.worldPactPowers.rawValue, "pact:\(def.id.rawValue)")
        }
        for countryID in missionCompletedCountries {
            add(BadgeKey.worldMissions.rawValue, "mission:\(countryID)")
        }
        for def in MediaOutletDef.all where isMediaOutletUnlocked(def) {
            let level = mediaOutletLevel(def.id)
            if level < def.maxLevel, usdt >= def.cost(level) {
                add(BadgeKey.worldMediaStars.rawValue, "media:\(def.id)")
            }
        }
        for def in StarDef.all where isStarUnlocked(def) {
            let level = starLevel(def.id)
            if level < def.maxLevel, usdt >= def.cost(level) {
                add(BadgeKey.worldMediaStars.rawValue, "star:\(def.id)")
            }
        }
        for def in CathedralDef.all where canBuildCathedral(def) {
            add(BadgeKey.worldCathedrals.rawValue, "cathedral:\(def.countryID)")
        }
        if pilgrimageUnlocked {
            for route in pilgrimageRoutes() where canStartPilgrimage(route) {
                add(BadgeKey.worldPilgrimage.rawValue, "pilgrimage:\(route.id)")
            }
        }
        for id in ownedCountries where isCountryCaptured(id) {
            add(BadgeKey.worldCaptures.rawValue, "capture:\(id)")
        }

        // Рейды
        for def in AbyssBlessingDef.all where canBuyBlessing(def) {
            add(BadgeKey.raidsAbyss.rawValue, "blessing:\(def.id)")
        }
        if let floor = AbyssFloorDef.def(abyssTrialFloor), canAttemptAbyssTrial(floor) {
            add(BadgeKey.raidsTrials.rawValue, "trial:\(abyssTrialCycle):\(abyssTrialFloor)")
        }
        if canStormVatican() {
            add(BadgeKey.raidsVatican.rawValue, "vatican:\(vaticanPhase)")
        }
        let raidTargetsList: [RaidTargetDef] = [RaidTargetDef.mainRival] + RaidTargetDef.all
        for target in raidTargetsList {
            let state = raidState(target.id)
            guard target.id == RaidTargetDef.mainRivalID || state.power > 0 else { continue }
            for op in raidOperationDefs(for: target.id) {
                guard isRaidOperationUnlocked(op, targetID: target.id),
                      raidRequirementText(op.baseDef) == nil,
                      raidCooldownRemaining(targetID: target.id, op: op.op) <= 0,
                      influence >= raidOperationCost(op, targetID: target.id)
                else { continue }
                add(BadgeKey.raidsOps(target.id), "op:\(op.op.rawValue)")
            }
        }

        // Ещё
        var statCache: [String: Double] = [:]
        for def in AchievementCatalog.all where !claimedAchievements.contains(def.id) {
            let cacheKey = "\(def.stat.rawValue)|\(def.param ?? "")"
            let value: Double
            if let cached = statCache[cacheKey] {
                value = cached
            } else {
                let computed = achievementStatValue(def.stat, param: def.param)
                statCache[cacheKey] = computed
                value = computed
            }
            if value >= def.target {
                add(BadgeKey.moreAchievements.rawValue, "ach:\(def.id)")
            }
        }
        for category in AchievementCategory.allCases where canClaimAchievementCategoryReward(category) {
            add(BadgeKey.moreAchievements.rawValue, "cat:\(category.rawValue)")
        }
        for heresy in heresyCases {
            add(BadgeKey.moreInquisition.rawValue, "heresy:\(heresy.id.uuidString)")
        }
        for def in CryptRecipeDef.all where canForgeCrypt(def) {
            add(BadgeKey.moreCrypt.rawValue, "crypt:\(def.id.rawValue)")
        }
        for def in BlackMarketLotDef.all where canBuyBlackMarketLot(def) {
            add(BadgeKey.moreMarket.rawValue, "market:\(def.id.rawValue)")
        }

        // Вкладка объединяет счётчики своих разделов.
        let categoryKeys = UpgradeCategory.allCases.map { BadgeKey.disciplesCategory($0) }
        let raidOpKeys = raidTargetsList.map { BadgeKey.raidsOps($0.id) }
        let tabChildren: [String: [String]] = [
            BadgeKey.temple.rawValue: [
                BadgeKey.templeOmen.rawValue, BadgeKey.templeCalendar.rawValue,
                BadgeKey.templeBroadcast.rawValue, BadgeKey.templeSacrifice.rawValue,
            ],
            BadgeKey.disciples.rawValue: [
                BadgeKey.disciplesOrders.rawValue, BadgeKey.disciplesFamiliars.rawValue,
            ] + categoryKeys,
            BadgeKey.sect.rawValue: [
                BadgeKey.sectPeople.rawValue, BadgeKey.sectAffairs.rawValue,
                BadgeKey.sectRelations.rawValue, BadgeKey.sectPositions.rawValue,
                BadgeKey.sectEvents.rawValue,
            ],
            BadgeKey.world.rawValue: [
                BadgeKey.worldPactPowers.rawValue, BadgeKey.worldMissions.rawValue,
                BadgeKey.worldMediaStars.rawValue, BadgeKey.worldCathedrals.rawValue,
                BadgeKey.worldPilgrimage.rawValue, BadgeKey.worldCaptures.rawValue,
            ],
            BadgeKey.raids.rawValue: [
                BadgeKey.raidsAbyss.rawValue, BadgeKey.raidsTrials.rawValue,
                BadgeKey.raidsVatican.rawValue,
            ] + raidOpKeys,
            BadgeKey.more.rawValue: [
                BadgeKey.moreAchievements.rawValue, BadgeKey.moreInquisition.rawValue,
                BadgeKey.moreCrypt.rawValue, BadgeKey.moreMarket.rawValue,
            ],
        ]
        var signals = raw
        for (tab, children) in tabChildren {
            var union = raw[tab] ?? []
            for child in children {
                if let childSignals = raw[child] { union.formUnion(childSignals) }
            }
            signals[tab] = union
        }
        return signals
    }
}
