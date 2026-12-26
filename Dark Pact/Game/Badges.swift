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

// MARK: - Счётчики уведомлений: только происшествия

/// Счётчики показывают только нерешённые происшествия: события и дела секты,
/// захваты стран и завершённые миссии, готовые к получению достижения и дела
/// инквизиции. Они не пропадают от простого захода на вкладку — только когда
/// игрок разобрался с самим происшествием.
extension GameState {
    func badgeCount(_ key: BadgeKey) -> Int { badgeCounts[key.rawValue] ?? 0 }
    func badgeCount(_ key: String) -> Int { badgeCounts[key] ?? 0 }

    var disciplesUpgradeBadgeCount: Int {
        UpgradeCategory.allCases.reduce(0) { $0 + badgeCount(BadgeKey.disciplesCategory($1)) }
    }

    func acknowledgeBadge(_ key: BadgeKey) { acknowledgeBadge(key.rawValue) }

    func acknowledgeBadge(_ key: String) {
        refreshBadges()
        let current = badgeSignalsCache[key] ?? []
        guard !current.isEmpty else { return }
        var seen = Set(badgeSeen[key] ?? [])
        let before = seen.count
        seen.formUnion(current)
        guard seen.count != before else { return }
        badgeSeen[key] = seen.sorted()
        if let parent = parentBadgeKey(for: key) {
            var parentSeen = Set(badgeSeen[parent] ?? [])
            parentSeen.formUnion(current)
            badgeSeen[parent] = parentSeen.sorted()
        }
        needsSave = true
        refreshBadges()
        save()
    }

    /// Отмечает один сигнал (например, захват страны или завершённую миссию),
    /// не затрагивая остальные уведомления этого раздела.
    private func acknowledgeSignal(_ key: String, _ signal: String) {
        var seen = Set(badgeSeen[key] ?? [])
        guard !seen.contains(signal) else { return }
        seen.insert(signal)
        badgeSeen[key] = seen.sorted()
        if let parent = parentBadgeKey(for: key) {
            var parentSeen = Set(badgeSeen[parent] ?? [])
            parentSeen.insert(signal)
            badgeSeen[parent] = parentSeen.sorted()
        }
        needsSave = true
        refreshBadges()
        save()
    }

    /// Игрок открыл карточку захваченной страны — уведомление о захвате снято.
    func acknowledgeCapture(_ countryID: String) {
        acknowledgeSignal(BadgeKey.worldCaptures.rawValue, "capture:\(countryID)")
    }

    /// Игрок открыл список миссий — уведомления о завершённых миссиях сняты.
    func acknowledgeCompletedMissions() {
        for countryID in missionCompletedCountries {
            acknowledgeSignal(BadgeKey.worldMissions.rawValue, "mission:\(countryID)")
        }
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

        // Секта: нерешённые дела и события общины.
        if let pending = pendingSectEvent {
            add(BadgeKey.sectEvents.rawValue, "event:\(pending.id.uuidString)")
        }
        for affair in activeAffairs {
            add(BadgeKey.sectAffairs.rawValue, "affair:\(affair.id.uuidString)")
        }
        for conflict in activeConflicts {
            add(BadgeKey.sectRelations.rawValue, "conflict:\(conflict.id.uuidString)")
        }

        // Мир: захваты стран и завершённые миссии. Снятые уведомления хранятся
        // в badgeSeen и вычитаются при подсчёте, пока сигнал ещё актуален.
        for countryID in ownedCountries where isCountryCaptured(countryID) {
            add(BadgeKey.worldCaptures.rawValue, "capture:\(countryID)")
        }
        for countryID in missionCompletedCountries {
            add(BadgeKey.worldMissions.rawValue, "mission:\(countryID)")
        }

        // Ещё: награды достижений и дела инквизиции.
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

        // Вкладка объединяет счётчики своих разделов.
        let tabChildren: [String: [String]] = [
            BadgeKey.sect.rawValue: [
                BadgeKey.sectAffairs.rawValue, BadgeKey.sectRelations.rawValue,
                BadgeKey.sectEvents.rawValue,
            ],
            BadgeKey.world.rawValue: [
                BadgeKey.worldCaptures.rawValue, BadgeKey.worldMissions.rawValue,
            ],
            BadgeKey.more.rawValue: [
                BadgeKey.moreAchievements.rawValue, BadgeKey.moreInquisition.rawValue,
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
