import SwiftUI
import Combine

// MARK: - Комнаты обители

/// Помещения «Живого храма». Комнаты открываются по мере роста секты,
/// а коридор и двор есть с самого начала.
enum TempleRoom: String, CaseIterable, Identifiable {
    case courtyard, corridor, chapel, dorm, refectory, library, laboratory, crypt

    var id: String { rawValue }

    /// Настоящие комнаты со стенами и мебелью.
    static let chamberRooms: [TempleRoom] = [.chapel, .dorm, .refectory, .library, .laboratory, .crypt]

    var title: String {
        switch self {
        case .courtyard: return "Внутренний двор"
        case .corridor: return "Коридор"
        case .chapel: return "Молительная"
        case .dorm: return "Дортуар"
        case .refectory: return "Трапезная"
        case .library: return "Библиотека"
        case .laboratory: return "Лаборатория"
        case .crypt: return "Крипта"
        }
    }

    var symbol: String {
        switch self {
        case .courtyard: return "leaf.fill"
        case .corridor: return "arrow.left.and.right"
        case .chapel: return "flame.fill"
        case .dorm: return "bed.double.fill"
        case .refectory: return "fork.knife"
        case .library: return "book.fill"
        case .laboratory: return "testtube.2"
        case .crypt: return "skull.fill"
        }
    }

    var desc: String {
        switch self {
        case .courtyard: return "У ворот ждут послы из обращённых стран, а те, кто потерял веру, собирают узел в дорогу."
        case .corridor: return "Узкий проход, где пересекаются все пути. Здесь подолгу стоят те, кто друг друга не выносит."
        case .chapel: return "Сердце храма: здесь молятся у алтаря и ищут знаки Пакта."
        case .dorm: return "Койки, сундуки и тишина. Сюда уходят те, кому больше не с кем говорить."
        case .refectory: return "Общий стол и жаркий очаг: здесь община держится вместе."
        case .library: return "Запретные книги и переписчики: тут учатся те, кто хочет услышать волю Пакта."
        case .laboratory: return "Котлы, склянки и дым. Здесь варятся твои настоящие эликсиры."
        case .crypt: return "Саркофаги основателей и тайники, куда уходят тёмные дела."
        }
    }

    /// Что нужно, чтобы комната открылась. nil — открыта всегда.
    var unlockHint: String? {
        switch self {
        case .library: return "Откроется со Скрипторием, Семинарией или рангом «Дом молитвы»."
        case .crypt: return "Откроется с первой реликвией, Сокровищницей или рангом «Культ»."
        default: return nil
        }
    }
}

// MARK: - Что открыто в храме

struct LivingTempleUnlocks: Equatable {
    let rooms: Set<TempleRoom>

    @MainActor
    static func current(for game: GameState) -> LivingTempleUnlocks {
        var rooms: Set<TempleRoom> = [.courtyard, .corridor, .chapel, .dorm, .refectory, .laboratory]
        if game.sectRankIndex >= 2 || game.completedBuildings.contains("scriptorium")
            || game.completedBuildings.contains("seminary") {
            rooms.insert(.library)
        }
        if !game.collectedRelics.isEmpty || game.completedBuildings.contains("dungeons")
            || game.sectRankIndex >= 3 {
            rooms.insert(.crypt)
        }
        return LivingTempleUnlocks(rooms: rooms)
    }

    func isUnlocked(_ room: TempleRoom) -> Bool { rooms.contains(room) }
}

// MARK: - Раскладка сцены

/// Логическая сетка сцены 180×236: двор сверху, под ним разрез храма
/// с центральным коридором и шестью комнатами по сторонам.
enum LivingTempleLayout {
    static let width: CGFloat = 180
    static let height: CGFloat = 236
    static let courtyard = CGRect(x: 5, y: 3, width: 170, height: 28)
    static let building = CGRect(x: 5, y: 34, width: 170, height: 199)
    static let corridor = CGRect(x: 83, y: 39, width: 14, height: 190)
    static let corridorX: CGFloat = 90

    static let roomRects: [TempleRoom: CGRect] = [
        .chapel: CGRect(x: 9, y: 39, width: 70, height: 58),
        .dorm: CGRect(x: 101, y: 39, width: 70, height: 58),
        .refectory: CGRect(x: 9, y: 105, width: 70, height: 56),
        .library: CGRect(x: 101, y: 105, width: 70, height: 56),
        .laboratory: CGRect(x: 9, y: 169, width: 70, height: 56),
        .crypt: CGRect(x: 101, y: 169, width: 70, height: 56),
    ]

    static func rect(_ room: TempleRoom) -> CGRect {
        switch room {
        case .courtyard: return courtyard
        case .corridor: return corridor
        default: return roomRects[room] ?? courtyard
        }
    }

    /// Места, где стоят обитатели: свободная полоса пола внизу комнаты.
    static func spots(_ room: TempleRoom) -> [CGPoint] {
        switch room {
        case .courtyard:
            return [CGPoint(x: 34, y: 24), CGPoint(x: 54, y: 22), CGPoint(x: 126, y: 22), CGPoint(x: 146, y: 24)]
        case .corridor:
            return [CGPoint(x: 90, y: 50), CGPoint(x: 90, y: 102), CGPoint(x: 90, y: 152), CGPoint(x: 90, y: 212)]
        case .chapel:
            return [CGPoint(x: 22, y: 90), CGPoint(x: 37, y: 92), CGPoint(x: 51, y: 92), CGPoint(x: 66, y: 90)]
        case .dorm:
            return [CGPoint(x: 114, y: 90), CGPoint(x: 129, y: 92), CGPoint(x: 143, y: 92), CGPoint(x: 158, y: 90)]
        case .refectory:
            return [CGPoint(x: 22, y: 152), CGPoint(x: 37, y: 154), CGPoint(x: 51, y: 154), CGPoint(x: 66, y: 152)]
        case .library:
            return [CGPoint(x: 114, y: 152), CGPoint(x: 129, y: 154), CGPoint(x: 143, y: 154), CGPoint(x: 158, y: 152)]
        case .laboratory:
            return [CGPoint(x: 22, y: 216), CGPoint(x: 37, y: 218), CGPoint(x: 51, y: 216)]
        case .crypt:
            return [CGPoint(x: 114, y: 216), CGPoint(x: 129, y: 218), CGPoint(x: 143, y: 218), CGPoint(x: 158, y: 216)]
        }
    }

    /// Координата внутри комнаты у двери, ведущей в коридор.
    static func innerX(_ room: TempleRoom) -> CGFloat {
        switch room {
        case .chapel, .refectory, .laboratory: return 75
        case .dorm, .library, .crypt: return 105
        default: return corridorX
        }
    }

    static func doorY(_ room: TempleRoom) -> CGFloat {
        switch room {
        case .courtyard, .corridor: return 34
        default: return rect(room).midY
        }
    }

    /// Маршрут по коридорам и комнатам: выйти из своей комнаты, пройти
    /// по коридору и войти в нужную. Отрезки только вертикальные и горизонтальные.
    static func route(from roomA: TempleRoom, _ a: CGPoint, to roomB: TempleRoom, _ b: CGPoint) -> [CGPoint] {
        var pts: [CGPoint] = [a]
        if roomA == roomB {
            pts.append(b)
            return pts
        }
        if roomA == .courtyard && roomB == .courtyard {
            pts.append(CGPoint(x: corridorX, y: a.y))
            pts.append(CGPoint(x: corridorX, y: b.y))
            pts.append(b)
            return pts
        }
        switch roomA {
        case .courtyard:
            pts.append(CGPoint(x: corridorX, y: a.y))
            pts.append(CGPoint(x: corridorX, y: 36))
        case .corridor:
            pts.append(CGPoint(x: corridorX, y: a.y))
        default:
            let ix = innerX(roomA), dy = doorY(roomA)
            pts.append(CGPoint(x: ix, y: a.y))
            pts.append(CGPoint(x: ix, y: dy))
            pts.append(CGPoint(x: corridorX, y: dy))
        }
        switch roomB {
        case .courtyard:
            pts.append(CGPoint(x: corridorX, y: 36))
            pts.append(CGPoint(x: corridorX, y: b.y))
            pts.append(CGPoint(x: b.x, y: b.y))
        case .corridor:
            pts.append(CGPoint(x: corridorX, y: b.y))
        default:
            let ix = innerX(roomB), dy = doorY(roomB)
            pts.append(CGPoint(x: corridorX, y: dy))
            pts.append(CGPoint(x: ix, y: dy))
            pts.append(CGPoint(x: ix, y: b.y))
            pts.append(CGPoint(x: b.x, y: b.y))
        }
        return pts
    }
}

// MARK: - Занятия обитателей

/// Значок в облачке мысли над головой.
enum LivingTempleThought {
    case heart, bolt, book, eye, coin, question, dagger, candle, drop
}

/// Чем человек занят в храме. Выводится из настоящего состояния секты.
enum LivingTempleDuty: Equatable {
    case praying, feasting, brewing, studying, guarding, travelling
    case scheming(PersonalAffairKind)
    case mentoring, learning, socializing, arguing, doubting, resenting, idling
}

struct LivingTempleAssignment {
    let room: TempleRoom
    let duty: LivingTempleDuty
    let thought: LivingTempleThought?
    let praying: Bool
}

// MARK: - Маршрут и движение по нему

/// Ломаная по осим координатам: по ней детерминированно движется спрайт.
struct LivingTempleRoute {
    let points: [CGPoint]
    private let cumulative: [CGFloat]
    private let facings: [CGFloat]
    let total: CGFloat

    init(_ raw: [CGPoint]) {
        var pts: [CGPoint] = []
        for p in raw {
            if let last = pts.last, abs(last.x - p.x) < 0.01, abs(last.y - p.y) < 0.01 { continue }
            pts.append(p)
        }
        if pts.isEmpty { pts = [.zero] }
        points = pts
        var sums: [CGFloat] = [0]
        var faces: [CGFloat] = []
        var lastFacing: CGFloat = 1
        for i in 1..<pts.count {
            let dx = pts[i].x - pts[i - 1].x
            let dy = pts[i].y - pts[i - 1].y
            sums.append(sums[i - 1] + abs(dx) + abs(dy))
            if abs(dx) > 0.01 { lastFacing = dx > 0 ? 1 : -1 }
            faces.append(lastFacing)
        }
        cumulative = sums
        facings = faces.isEmpty ? [lastFacing] : faces
        total = sums.last ?? 0
    }

    func sample(distance: CGFloat, fallbackFacing: CGFloat) -> (point: CGPoint, facing: CGFloat) {
        guard points.count > 1, total > 0 else {
            return (points.first ?? .zero, fallbackFacing)
        }
        let d = max(0, min(total, distance))
        for i in 1..<points.count {
            if d <= cumulative[i] {
                let segLen = cumulative[i] - cumulative[i - 1]
                let k = segLen > 0 ? (d - cumulative[i - 1]) / segLen : 0
                let a = points[i - 1], b = points[i]
                let pt = CGPoint(x: a.x + (b.x - a.x) * k, y: a.y + (b.y - a.y) * k)
                let f = (i - 1) < facings.count ? facings[i - 1] : fallbackFacing
                return (pt, f)
            }
        }
        return (points.last ?? .zero, facings.last ?? fallbackFacing)
    }
}

struct LivingTempleMotionState {
    let point: CGPoint
    let facing: CGFloat
    let walking: Bool
    let step: Int
}

/// Детерминированное расписание одного обитателя: постоять, сходить
/// по делам в другую комнату, вернуться. Не хранится — считается из времени.
enum LivingTempleMotion {
    static func state(for actor: LivingTempleActor, time t: Double) -> LivingTempleMotionState {
        let offset = Double(actor.seed % 997) * 0.31
        let cycle = max(4, actor.cycle)
        let tt = (t + offset).truncatingRemainder(dividingBy: cycle)
        let f = max(0, min(0.999999, tt / cycle))
        if f < 0.16 {
            return LivingTempleMotionState(point: actor.homePoint, facing: actor.idleFacing, walking: false, step: 0)
        } else if f < 0.42 {
            let k = CGFloat((f - 0.16) / 0.26)
            let dist = actor.outbound.total * k
            let s = actor.outbound.sample(distance: dist, fallbackFacing: actor.idleFacing)
            return LivingTempleMotionState(point: s.point, facing: s.facing, walking: true, step: Int(dist / 2.2))
        } else if f < 0.62 {
            return LivingTempleMotionState(point: actor.destinationPoint, facing: actor.destinationFacing, walking: false, step: 0)
        } else if f < 0.86 {
            let k = CGFloat((f - 0.62) / 0.24)
            let dist = actor.inbound.total * k
            let s = actor.inbound.sample(distance: dist, fallbackFacing: actor.destinationFacing)
            return LivingTempleMotionState(point: s.point, facing: s.facing, walking: true, step: Int(dist / 2.2))
        } else {
            return LivingTempleMotionState(point: actor.homePoint, facing: actor.idleFacing, walking: false, step: 0)
        }
    }
}

struct LivingTempleActor: Identifiable {
    let id: UUID
    let name: String
    let seed: UInt64
    let robeTier: Int
    let praying: Bool
    let thought: LivingTempleThought?
    let idleFacing: CGFloat
    let homePoint: CGPoint
    let destinationPoint: CGPoint
    let destinationFacing: CGFloat
    let outbound: LivingTempleRoute
    let inbound: LivingTempleRoute
    let cycle: Double
}

struct LivingTempleSnapshot {
    let unlocks: LivingTempleUnlocks
    let actors: [LivingTempleActor]
    let travelers: Int
    let visitors: Int

    var unlockedRooms: Set<TempleRoom> { unlocks.rooms }
}

// MARK: - Сборка сцены из настоящего состояния игры

@MainActor
enum LivingTempleScene {
    static func seed(for id: UUID) -> UInt64 {
        var h: UInt64 = 1469598103934665603
        for b in id.uuidString.utf8 { h = (h ^ UInt64(b)) &* 1099511628211 }
        return h
    }

    /// Кто с кем связан: друзья, враги, наставник с учеником.
    static func linkedPerson(for person: SectPerson, kind: PersonRelationKind, in game: GameState,
                             asMentor: Bool? = nil) -> SectPerson? {
        for rel in game.relationships where rel.kind == kind {
            if let asMentor {
                if asMentor {
                    guard rel.personA == person.id else { continue }
                    if let other = game.sectPeople.first(where: { $0.id == rel.personB }) { return other }
                } else {
                    guard rel.personB == person.id else { continue }
                    if let other = game.sectPeople.first(where: { $0.id == rel.personA }) { return other }
                }
            } else {
                guard rel.personA == person.id || rel.personB == person.id else { continue }
                let otherID = rel.personA == person.id ? rel.personB : rel.personA
                if let other = game.sectPeople.first(where: { $0.id == otherID }) { return other }
            }
        }
        return nil
    }

    /// Где человек находится и что делает — по вере, преданности, делам и связям.
    static func preferred(for person: SectPerson, in game: GameState,
                          unlocks: LivingTempleUnlocks) -> LivingTempleAssignment {
        if let affair = game.activeAffair(for: person) {
            let room: TempleRoom = unlocks.isUnlocked(.crypt) ? .crypt : .courtyard
            let thought: LivingTempleThought
            switch affair.kind {
            case .villageCandles: thought = .candle
            case .secretTemple: thought = .eye
            case .oldDebt: thought = .coin
            case .hiddenFear: thought = .drop
            case .communityFeast: thought = .heart
            case .secretPast: thought = .eye
            }
            return LivingTempleAssignment(room: room, duty: .scheming(affair.kind), thought: thought, praying: false)
        }
        if game.activeTraining(for: person) != nil {
            let room: TempleRoom = unlocks.isUnlocked(.library) ? .library : .chapel
            return LivingTempleAssignment(room: room, duty: .studying, thought: .book, praying: false)
        }
        if linkedPerson(for: person, kind: .mentorship, in: game, asMentor: false) != nil {
            let room: TempleRoom = unlocks.isUnlocked(.library) ? .library : .chapel
            return LivingTempleAssignment(room: room, duty: .learning, thought: .book, praying: false)
        }
        if linkedPerson(for: person, kind: .mentorship, in: game, asMentor: true) != nil {
            let room: TempleRoom = unlocks.isUnlocked(.library) ? .library : .chapel
            return LivingTempleAssignment(room: room, duty: .mentoring, thought: .book, praying: false)
        }
        // В коридоре стоят только те, чья вражда уже переросла в открытый конфликт.
        if game.activeConflicts.contains(where: { $0.personA == person.id || $0.personB == person.id }) {
            return LivingTempleAssignment(room: .corridor, duty: .arguing, thought: .bolt, praying: false)
        }
        if linkedPerson(for: person, kind: .friendship, in: game) != nil {
            return LivingTempleAssignment(room: .refectory, duty: .socializing, thought: .heart, praying: false)
        }
        if person.faith < 30 {
            return LivingTempleAssignment(room: .courtyard, duty: .doubting, thought: .question, praying: false)
        }
        if person.cardLoyalty < 35 {
            return LivingTempleAssignment(room: .dorm, duty: .resenting, thought: .dagger, praying: false)
        }
        switch person.kind {
        case .tap:
            return LivingTempleAssignment(room: .chapel, duty: .praying, thought: nil, praying: true)
        case .income, .events, .country:
            return LivingTempleAssignment(room: .refectory, duty: .feasting, thought: nil, praying: false)
        case .raid:
            return LivingTempleAssignment(room: .laboratory, duty: .brewing, thought: nil, praying: false)
        case .inquisition:
            let room: TempleRoom = unlocks.isUnlocked(.library) ? .library : .chapel
            return LivingTempleAssignment(room: room, duty: .studying, thought: nil, praying: false)
        case .missions:
            return LivingTempleAssignment(room: .courtyard, duty: .travelling, thought: nil, praying: false)
        case .templeDefense:
            return LivingTempleAssignment(room: .courtyard, duty: .guarding, thought: .eye, praying: false)
        }
    }

    /// Строка «что человек делает прямо сейчас» для карточки наблюдения.
    static func statusLine(for person: SectPerson, game: GameState,
                           unlocks: LivingTempleUnlocks, now: Date) -> String {
        if let assignment = game.assignment(for: person.id) {
            return "В поручении «\(assignment.title)» — вернётся через \(Fmt.duration(assignment.remaining(now: now)))"
        }
        let pref = preferred(for: person, in: game, unlocks: unlocks)
        switch pref.duty {
        case .praying: return "Молится у алтаря в «\(pref.room.title)»"
        case .feasting: return "Держится ближе к очагу в «\(pref.room.title)»"
        case .brewing: return "Возле котла в «\(pref.room.title)»: готовит снадобья"
        case .studying: return "Тихо учится в «\(pref.room.title)»"
        case .guarding: return "Сторожит ворота во внутреннем дворе"
        case .travelling: return "Собирается в дорогу: ждёт поручения"
        case .scheming(let kind):
            let title = kind.content(for: person, cost: 0).title
            return "Укрылся в «\(pref.room.title)»: личное дело «\(title)» ждёт решения"
        case .mentoring: return "Наставляет ученика в «\(pref.room.title)»"
        case .learning: return "Перенимает науку у наставника в «\(pref.room.title)»"
        case .socializing: return "В «\(pref.room.title)» рядом с другом"
        case .arguing: return "Стоит в коридоре, ни с кем не говоря: вражда"
        case .doubting: return "У ворот, с узлом в руках: вера почти иссякла"
        case .resenting: return "Один в «\(pref.room.title)»: преданность на исходе"
        case .idling: return "Бродит по храму"
        }
    }

    /// Тайные мысли и черты: по ним видно, что человек скрывает.
    static func insightLine(for person: SectPerson, game: GameState, now: Date) -> String? {
        var lines: [String] = []
        // Личное дело показывается отдельным блоком с кнопками решения.
        if game.activeAffair(for: person) == nil, let training = game.activeTraining(for: person) {
            lines.append("Учится: \(training.title) — осталось \(Fmt.duration(training.remaining(now: now))).")
        }
        if let relation = game.relationships.first(where: { $0.personA == person.id || $0.personB == person.id }) {
            let otherID = relation.personA == person.id ? relation.personB : relation.personA
            if let other = game.sectPeople.first(where: { $0.id == otherID }) {
                switch relation.kind {
                case .friendship:
                    lines.append("Дружит с \(other.name): рядом с ним вера крепче.")
                case .rivalry:
                    lines.append("Враждует с \(other.name): того и гляди вспыхнет открытый конфликт.")
                case .mentorship:
                    if relation.personB == person.id {
                        lines.append("Учится у \(other.name): наставник ускоряет обучение.")
                    } else {
                        lines.append("Наставляет \(other.name): ученик схватывает быстрее.")
                    }
                }
            }
        }
        if person.faith < 30 {
            lines.append("Вера на исходе (\(Int(person.faith.rounded()))%): ещё немного — и уйдёт из секты.")
        }
        if person.cardLoyalty < 35 {
            lines.append("Преданность тает (\(Int(person.cardLoyalty.rounded()))%): держится на одном упрямстве.")
        }
        let traits = person.cardTraits.map(\.name)
        if !traits.isEmpty {
            lines.append("Черты: \(traits.joined(separator: ", ")) · Слабость: \(person.cardWeakness)")
        }
        return lines.isEmpty ? nil : lines.joined(separator: "\n")
    }

    static func make(for game: GameState, now: Date) -> LivingTempleSnapshot {
        let unlocks = LivingTempleUnlocks.current(for: game)
        let chambers = TempleRoom.chamberRooms.filter { unlocks.isUnlocked($0) }
        let fallbackOrder: [TempleRoom] = [.refectory, .chapel, .dorm, .laboratory] + chambers + [.courtyard, .corridor]

        struct Draft {
            let person: SectPerson
            let assignment: LivingTempleAssignment
            let seed: UInt64
            var homeRoom: TempleRoom
            var homeSpot: Int
        }

        let people = game.sectPeople.sorted { $0.id.uuidString < $1.id.uuidString }
        var drafts: [Draft] = []
        for person in people {
            // Люди в поручениях сейчас вне храма.
            if game.assignment(for: person.id) != nil { continue }
            let pref = preferred(for: person, in: game, unlocks: unlocks)
            drafts.append(Draft(person: person, assignment: pref, seed: seed(for: person.id),
                                homeRoom: pref.room, homeSpot: 0))
        }

        var roomUsed: [TempleRoom: Int] = [:]
        for i in drafts.indices {
            var room = drafts[i].homeRoom
            let valid = room == .courtyard || room == .corridor || chambers.contains(room)
            if !valid { room = .refectory }
            if (roomUsed[room] ?? 0) >= LivingTempleLayout.spots(room).count {
                if let alt = fallbackOrder.first(where: { (roomUsed[$0] ?? 0) < LivingTempleLayout.spots($0).count }) {
                    room = alt
                }
            }
            let spot = roomUsed[room] ?? 0
            roomUsed[room] = spot + 1
            drafts[i].homeRoom = room
            drafts[i].homeSpot = min(spot, max(0, LivingTempleLayout.spots(room).count - 1))
        }

        var visitUsed: [TempleRoom: Int] = [:]
        var actors: [LivingTempleActor] = []
        for draft in drafts {
            let homeSpots = LivingTempleLayout.spots(draft.homeRoom)
            let homePoint = homeSpots[min(draft.homeSpot, homeSpots.count - 1)]
            let seed = draft.seed
            let idleFacing: CGFloat = seed % 2 == 0 ? 1 : -1

            let canRoam: Bool
            switch draft.assignment.duty {
            case .scheming, .doubting, .arguing, .resenting: canRoam = false
            default: canRoam = true
            }

            var destinationRoom: TempleRoom?
            var destinationPoint: CGPoint?
            if canRoam, seed % 100 < 55 {
                let candidates = ([.courtyard, .corridor] + chambers).filter { $0 != draft.homeRoom }
                if !candidates.isEmpty {
                    let start = Int((seed / 7) % UInt64(candidates.count))
                    for step in 0..<candidates.count {
                        let room = candidates[(start + step) % candidates.count]
                        let cap = LivingTempleLayout.spots(room).count
                        let used = visitUsed[room] ?? 0
                        if used < cap {
                            visitUsed[room] = used + 1
                            destinationRoom = room
                            destinationPoint = LivingTempleLayout.spots(room)[used]
                            break
                        }
                    }
                }
            }

            let outbound: LivingTempleRoute
            let inbound: LivingTempleRoute
            let destPoint: CGPoint
            let destFacing: CGFloat
            if let room = destinationRoom, let dp = destinationPoint {
                outbound = LivingTempleRoute(LivingTempleLayout.route(from: draft.homeRoom, homePoint, to: room, dp))
                inbound = LivingTempleRoute(LivingTempleLayout.route(from: room, dp, to: draft.homeRoom, homePoint))
                destPoint = dp
                destFacing = -idleFacing
            } else {
                let rect = LivingTempleLayout.rect(draft.homeRoom)
                var patrol: CGPoint
                let horizontal = draft.homeRoom != .corridor
                if horizontal {
                    let dx: CGFloat = (seed % 2 == 0) ? 8 : -8
                    patrol = CGPoint(x: min(rect.maxX - 10, max(rect.minX + 10, homePoint.x + dx)), y: homePoint.y)
                } else {
                    let dy: CGFloat = (seed % 4 < 2) ? 9 : -9
                    patrol = CGPoint(x: homePoint.x, y: min(rect.maxY - 8, max(rect.minY + 8, homePoint.y + dy)))
                }
                outbound = LivingTempleRoute([homePoint, patrol])
                inbound = LivingTempleRoute([patrol, homePoint])
                destPoint = patrol
                destFacing = horizontal ? (patrol.x >= homePoint.x ? 1 : -1) : idleFacing
            }

            let robeTier: Int
            if draft.person.roleTier >= 3 || draft.person.cardStage >= 5 {
                robeTier = 2
            } else if draft.person.roleTier >= 2 || draft.person.cardStage >= 2 {
                robeTier = 1
            } else {
                robeTier = 0
            }
            let cycle = destinationRoom != nil ? 46 + Double(seed % 5) * 4 : 18 + Double(seed % 4) * 3
            actors.append(LivingTempleActor(id: draft.person.id, name: draft.person.name, seed: seed,
                                            robeTier: robeTier, praying: draft.assignment.praying,
                                            thought: draft.assignment.thought, idleFacing: idleFacing,
                                            homePoint: homePoint, destinationPoint: destPoint,
                                            destinationFacing: destFacing, outbound: outbound,
                                            inbound: inbound, cycle: cycle))
        }

        return LivingTempleSnapshot(unlocks: unlocks, actors: actors,
                                    travelers: min(3, game.activeAssignmentCount),
                                    visitors: min(3, game.ownedCountries.count))
    }
}

// MARK: - Живой диорама-виджет

private struct LivingTempleTapModifier: ViewModifier {
    let enabled: Bool
    let action: (CGPoint) -> Void

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content.gesture(
                SpatialTapGesture(coordinateSpace: .local).onEnded { value in
                    action(value.location)
                }
            )
        } else {
            content
        }
    }
}

/// Пиксельный разрез обители: статичный фон рисуется один раз, спрайты
/// и огни оживают в отдельном слое. В компактном виде работает как окошко-превью.
struct LivingTempleDiorama: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let snapshot: LivingTempleSnapshot
    let selectedID: UUID?
    var compact: Bool = false
    var candleBoost: Bool = false
    var onSelectActor: ((UUID?) -> Void)? = nil
    var onTapRoom: ((TempleRoom) -> Void)? = nil

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                LivingTempleBackdropView(unlocked: snapshot.unlockedRooms, theme: game.theme)
                    .equatable()
                animatedLayer
            }
            .frame(width: size.width, height: size.height)
            .background(Color.black)
            .clipped()
            .contentShape(Rectangle())
            .modifier(LivingTempleTapModifier(enabled: !compact && onSelectActor != nil) { location in
                handleTap(at: location, size: size)
            })
        }
        .aspectRatio(LivingTempleLayout.width / LivingTempleLayout.height, contentMode: .fit)
    }

    @ViewBuilder
    private var animatedLayer: some View {
        let pal = game.theme.palette
        let snap = snapshot
        let sel = selectedID
        let boost = candleBoost
        if reduceMotion || game.reduceMotionEnabled {
            Canvas { context, size in
                LivingTempleArt.drawLiving(context: &context, metrics: LivingTempleMetrics(size),
                                           snapshot: snap, palette: pal, time: 0,
                                           selectedID: sel, candleBoost: boost)
            }
            .allowsHitTesting(false)
        } else {
            let interval: TimeInterval = compact ? 1.0 / 8.0 : 1.0 / 20.0
            TimelineView(.animation(minimumInterval: interval)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { context, size in
                    LivingTempleArt.drawLiving(context: &context, metrics: LivingTempleMetrics(size),
                                               snapshot: snap, palette: pal, time: t,
                                               selectedID: sel, candleBoost: boost)
                }
                .allowsHitTesting(false)
            }
        }
    }

    private func handleTap(at location: CGPoint, size: CGSize) {
        let m = LivingTempleMetrics(size)
        guard m.scale > 0 else { return }
        let lx = (location.x - m.ox) / m.scale
        let ly = (location.y - m.oy) / m.scale
        let t: Double = (reduceMotion || game.reduceMotionEnabled) ? 0 : Date().timeIntervalSinceReferenceDate
        var bestID: UUID?
        var bestDX = CGFloat.greatestFiniteMagnitude
        for actor in snapshot.actors {
            let state = LivingTempleMotion.state(for: actor, time: t)
            let dx = abs(lx - state.point.x)
            let dy = ly - state.point.y
            if dx <= 6, dy >= -18, dy <= 3, dx < bestDX {
                bestDX = dx
                bestID = actor.id
            }
        }
        if let bestID {
            onSelectActor?(bestID)
            return
        }
        let point = CGPoint(x: lx, y: ly)
        if LivingTempleLayout.courtyard.contains(point) {
            onTapRoom?(.courtyard)
            return
        }
        for room in TempleRoom.chamberRooms where LivingTempleLayout.rect(room).contains(point) {
            onTapRoom?(room)
            return
        }
        if LivingTempleLayout.corridor.contains(point) {
            onTapRoom?(.corridor)
            return
        }
        onSelectActor?(nil)
    }
}

// MARK: - Полноэкранный «Живой храм»

/// Экран наблюдения за обителью: живая сцена, карточка выбранного человека
/// с реальными вмешательствами и сводка того, что происходит в секте.
struct LivingTempleView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    @State private var now = Date()
    @State private var selectedPersonID: UUID?
    @State private var roomHint: TempleRoom?
    @State private var digest: [ChronicleEntry] = []
    @State private var feedback: String?
    @State private var feedbackToken = UUID()
    @State private var candleBoostUntil: Date?

    private let tickTimer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        let snapshot = LivingTempleScene.make(for: game, now: now)
        ZStack {
            FoolTableBackdrop()
            VStack(spacing: 0) {
                hud
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            digestCard
                            if game.sectPeople.isEmpty { emptyCard }
                            dioramaCard(snapshot: snapshot)
                            inspectorSection(proxy: proxy)
                            candlesCard
                            notesCard(proxy: proxy)
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 6)
                        .padding(.bottom, 30)
                    }
                }
            }
            FoolFrameMarks()
            if let feedback {
                feedbackToast(feedback)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 18)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            let start = Date()
            now = start
            if let last = game.livingTempleLastVisit,
               start.timeIntervalSince(last) > 120 {
                digest = game.livingTempleDigest(since: last)
            }
            game.observeLivingTemple(now: start)
            game.markLivingTempleVisited(now: start)
        }
        .onReceive(tickTimer) { date in
            now = date
            game.observeLivingTemple(now: date)
            if let id = selectedPersonID, !game.sectPeople.contains(where: { $0.id == id }) {
                selectedPersonID = nil
            }
            if let until = candleBoostUntil, until <= date { candleBoostUntil = nil }
        }
    }

    // MARK: HUD

    private var hud: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text("ЖИВОЙ ХРАМ")
                    .font(.pixel(10, weight: .heavy))
                    .tracking(1.6)
                    .foregroundColor(.inkAmber)
                Text("\(game.sectName) · \(game.sectPeople.count) \(SectPeopleInfo.peopleWord(game.sectPeople.count)) · дух общины \(Int(game.communityMood.rounded()))")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkBone.opacity(0.7))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            Spacer(minLength: 4)
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .frame(width: 32, height: 32)
                    .background(Color.inkBackground.opacity(0.7))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.inkAmber.opacity(0.55), lineWidth: 1.5))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .contentShape(Rectangle())
            }
            .buttonStyle(FoolDockPressStyle())
            .accessibilityLabel("Закрыть")
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: Сводка «Пока тебя не было»

    @ViewBuilder
    private var digestCard: some View {
        if !digest.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "moon.zzz.fill")
                        .font(.pixel(10))
                        .foregroundColor(.inkAmberHi)
                    Text("ПОКА ТЕБЯ НЕ БЫЛО")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.2)
                        .foregroundColor(.inkAmberHi)
                    Spacer(minLength: 4)
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { digest = [] }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                            .frame(width: 24, height: 24)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PixelPressStyle())
                    .accessibilityLabel("Скрыть сводку")
                }
                ForEach(digest) { entry in
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: entry.icon ?? "circle.fill")
                            .font(.pixel(8))
                            .foregroundColor(.inkDim)
                            .frame(width: 14)
                        Text(entry.text)
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkBone.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .pixelPanel(border: .inkAmber.opacity(0.55))
        }
    }

    private var emptyCard: some View {
        VStack(spacing: 6) {
            Text("В ХРАМЕ ПОКА ТИХО")
                .font(.pixel(11, weight: .heavy))
                .tracking(1.2)
                .foregroundColor(.inkBone)
            Text("Как только в секте появятся первые люди, они поселятся в этих комнатах: будет видно, кто молится, кто сомневается, а кто замышляет своё.")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkPurple.opacity(0.6))
    }

    // MARK: Диорама

    private func dioramaCard(snapshot: LivingTempleSnapshot) -> some View {
        VStack(spacing: 6) {
            LivingTempleDiorama(snapshot: snapshot, selectedID: selectedPersonID, compact: false,
                                candleBoost: candleBoostUntil != nil,
                                onSelectActor: { id in selectPerson(id) },
                                onTapRoom: { room in selectRoom(room) })
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 3))
                .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.black.opacity(0.75), lineWidth: 2))
            sceneCaption
        }
        .padding(8)
        .pixelPanel(border: .inkAmber.opacity(0.55))
    }

    @ViewBuilder
    private var sceneCaption: some View {
        if let room = roomHint {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Image(systemName: room.symbol)
                        .font(.pixel(9))
                        .foregroundColor(.inkAmberHi)
                    Text(room.title.uppercased())
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1)
                        .foregroundColor(.inkAmberHi)
                    if !LivingTempleUnlocks.current(for: game).isUnlocked(room) {
                        PixelBadge(text: "ЗАКРЫТО", color: .inkDim)
                    }
                    Spacer(minLength: 2)
                    Button {
                        roomHint = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.pixel(8))
                            .foregroundColor(.inkDim)
                            .frame(width: 22, height: 22)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PixelPressStyle())
                    .accessibilityLabel("Скрыть описание комнаты")
                }
                Text(captionText(for: room))
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkBone.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
        } else {
            Text("Нажми на обитателя, чтобы узнать его мысли и вмешаться. Нажми на комнату, чтобы узнать, что в ней происходит.")
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(.inkDim)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 4)
        }
    }

    private func captionText(for room: TempleRoom) -> String {
        let unlocks = LivingTempleUnlocks.current(for: game)
        if !unlocks.isUnlocked(room), let hint = room.unlockHint {
            return "\(room.desc) \(hint)"
        }
        var extra: [String] = []
        let inRoom = snapshotActors(in: room).count
        if inRoom > 0 {
            extra.append("Сейчас здесь: \(inRoom).")
        }
        if room == .courtyard, !game.ownedCountries.isEmpty {
            extra.append("Послов из обращённых стран: \(min(3, game.ownedCountries.count)).")
        }
        if room == .laboratory, !game.alchemyBrews.isEmpty {
            extra.append("Идёт варок: \(game.alchemyBrews.count).")
        }
        if room == .crypt, !game.collectedRelics.isEmpty {
            extra.append("Реликвий в обители: \(game.collectedRelics.count).")
        }
        if room == .library, !game.activeTrainings.isEmpty {
            extra.append("Учится людей: \(game.activeTrainings.count).")
        }
        return ([room.desc] + extra).joined(separator: " ")
    }

    private func snapshotActors(in room: TempleRoom) -> [LivingTempleActor] {
        LivingTempleScene.make(for: game, now: now).actors.filter { actor in
            LivingTempleLayout.rect(room).contains(actor.homePoint)
        }
    }

    // MARK: Обратная связь

    /// Всплывающая плашка с исходом решения: показывается поверх экрана и гаснет сама.
    private func feedbackToast(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: "checkmark.seal.fill")
                .font(.pixel(11))
                .foregroundColor(.inkAmberHi)
            Text(message)
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkBone)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity)
        .background(Color.inkBackground.opacity(0.94))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.8), lineWidth: 2))
        .shadow(color: Color.black.opacity(0.55), radius: 8, x: 0, y: 4)
        .allowsHitTesting(false)
    }

    private func showFeedback(_ message: String) {
        let token = UUID()
        feedbackToken = token
        withAnimation(.easeOut(duration: 0.2)) { feedback = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.5) {
            if feedbackToken == token {
                withAnimation(.easeOut(duration: 0.3)) { feedback = nil }
            }
        }
    }

    // MARK: Карточка выбранного человека

    @ViewBuilder
    private func inspectorSection(proxy: ScrollViewProxy) -> some View {
        if let id = selectedPersonID, let person = game.sectPeople.first(where: { $0.id == id }) {
            inspectorCard(person: person)
                .id("inspector")
        }
    }

    private func inspectorCard(person: SectPerson) -> some View {
        let unlocks = LivingTempleUnlocks.current(for: game)
        let stageName = PersonStageDef.def(person.cardStage)?.name ?? "Послушник"
        let roleName = PersonRoleDef.def(person.roleTier)?.name ?? "Послушник"
        let status = LivingTempleScene.statusLine(for: person, game: game, unlocks: unlocks, now: now)
        let insight = LivingTempleScene.insightLine(for: person, game: game, now: now)
        let away = game.livingTemplePersonIsAway(person.id)
        let talkReady = game.canLivingTempleTalk(person.id, now: now)
        let teachReady = game.canLivingTempleTeach(person.id, now: now)
        let talkLeft = game.livingTempleCooldownRemaining(LivingTempleRule.talkKey(person.id), now: now)
        let teachLeft = game.livingTempleCooldownRemaining(LivingTempleRule.teachKey(person.id), now: now)

        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                CultistPortrait(person: person, width: 56)
                VStack(alignment: .leading, spacing: 3) {
                    Text(person.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                    Text("\(stageName) · \(roleName)")
                        .font(.pixel(8, weight: .heavy))
                        .tracking(0.4)
                        .foregroundColor(.inkAmberHi)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    HStack(alignment: .top, spacing: 4) {
                        Image(systemName: away ? "figure.walk" : "eye.fill")
                            .font(.pixel(8))
                            .foregroundColor(away ? .inkDim : .inkAmber)
                            .frame(width: 12)
                        Text(status)
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkBone.opacity(0.88))
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.leading)
                    }
                    meterRow(title: "ВЕРА", value: person.faith,
                             tint: person.faith < 30 ? .inkRedBright : .inkAmber)
                    meterRow(title: "ПРЕДАННОСТЬ", value: person.cardLoyalty,
                             tint: person.cardLoyalty < 35 ? .inkRedBright : .inkRedBright)
                }
            }
            if let insight {
                HStack(alignment: .top, spacing: 5) {
                    Image(systemName: "sparkles")
                        .font(.pixel(8))
                        .foregroundColor(.inkAmberHi)
                        .frame(width: 12)
                    Text(insight)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkBone.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.inkBackground.opacity(0.5))
                .cornerRadius(UIStyle.smallRadius)
                .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.3), lineWidth: 1))
            }
            if let affair = game.activeAffair(for: person) {
                affairBlock(person: person, affair: affair)
            }
            let conflicts = game.activeConflicts.filter { $0.personA == person.id || $0.personB == person.id }
            ForEach(conflicts) { conflict in
                conflictBlock(conflict)
            }
            HStack(spacing: 8) {
                actionButton(title: "ПОГОВОРИТЬ",
                             caption: away ? "Человека нет в храме"
                                 : (talkReady ? "+4 преданность · +3 вера" : "Через \(Fmt.clock(talkLeft))"),
                             enabled: talkReady, tint: .inkRed) {
                    if let message = game.livingTempleTalk(person.id, now: Date()) {
                        showFeedback(message)
                    }
                }
                actionButton(title: "НАСТАВИТЬ",
                             caption: away ? "Человека нет в храме"
                                 : (teachReady ? "+7 веры" : "Через \(Fmt.clock(teachLeft))"),
                             enabled: teachReady, tint: .inkPurple) {
                    if let message = game.livingTempleTeach(person.id, now: Date()) {
                        showFeedback(message)
                    }
                }
            }
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmber.opacity(0.7))
    }

    private func meterRow(title: String, value: Double, tint: Color) -> some View {
        let clamped = max(0, min(100, value))
        return HStack(spacing: 6) {
            Text(title)
                .font(.pixel(7, weight: .heavy))
                .tracking(0.8)
                .foregroundColor(.inkDim)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 70, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2).fill(Color.inkBackground.opacity(0.75))
                    RoundedRectangle(cornerRadius: 2).fill(tint).frame(width: max(2, geo.size.width * clamped / 100))
                }
            }
            .frame(height: 7)
            Text("\(Int(clamped.rounded()))")
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(tint)
                .frame(width: 22, alignment: .trailing)
        }
    }

    private func actionButton(title: String, caption: String, enabled: Bool, tint: Color,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(title)
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(enabled ? .inkBone : .inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                Text(caption)
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(enabled ? .inkAmberHi : .inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(enabled ? tint : Color.inkPanelHi)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.black.opacity(0.55), lineWidth: 2))
            .overlay(
                RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                    .stroke(enabled ? Color.inkAmberHi.opacity(0.35) : Color.clear, lineWidth: 1)
                    .padding(2)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!enabled)
    }

    // MARK: Решение дел на месте

    private func affairBlock(person: SectPerson, affair: PersonalAffair) -> some View {
        let content = affair.kind.content(for: person, cost: affair.cost)
        let affordable = game.influence >= affair.cost
        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Image(systemName: "scroll.fill")
                    .font(.pixel(9))
                    .foregroundColor(.inkAmberHi)
                Text("ЛИЧНОЕ ДЕЛО")
                    .font(.pixel(9, weight: .heavy))
                    .tracking(1.1)
                    .foregroundColor(.inkAmberHi)
                Spacer(minLength: 4)
            }
            Text(content.title)
                .font(.pixel(11, weight: .heavy))
                .foregroundColor(.inkBone)
                .fixedSize(horizontal: false, vertical: true)
            Text(content.text)
                .font(.pixel(9, weight: .heavy))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
            HStack(spacing: 8) {
                Button {
                    decideAffair(affair, fulfill: true)
                } label: {
                    Text("ДАТЬ \(Fmt.n(affair.cost)) ВЛИЯНИЯ")
                        .font(.pixel(10, weight: .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                        .padding(.vertical, 6)
                }
                .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                              text: affordable ? .inkBone : .inkDim))
                .disabled(!affordable)
                Button {
                    decideAffair(affair, fulfill: false)
                } label: {
                    Text("ОТКАЗАТЬ")
                        .font(.pixel(10, weight: .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.vertical, 6)
                }
                .buttonStyle(PixelButtonStyle(base: .inkPanelHi))
            }
            if !affordable {
                Text("Не хватает влияния на просьбу.")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkRedBright.opacity(0.95))
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkBackground.opacity(0.5))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmberHi.opacity(0.6), lineWidth: 1.5))
    }

    @ViewBuilder
    private func conflictBlock(_ conflict: PersonConflict) -> some View {
        if let a = game.sectPeople.first(where: { $0.id == conflict.personA }),
           let b = game.sectPeople.first(where: { $0.id == conflict.personB }) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.pixel(9))
                        .foregroundColor(.inkRedBright)
                    Text("ОТКРЫТЫЙ КОНФЛИКТ В КОРИДОРЕ")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(0.9)
                        .foregroundColor(.inkRedBright)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Spacer(minLength: 2)
                }
                Text("\(a.name) и \(b.name) поссорились и не уступают друг другу дороги. Кого поддержать?")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkBone.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                HStack(spacing: 8) {
                    supportButton(name: a.name) {
                        decideConflict(conflict, supporting: conflict.personA)
                    }
                    supportButton(name: b.name) {
                        decideConflict(conflict, supporting: conflict.personB)
                    }
                }
            }
            .padding(9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkBackground.opacity(0.5))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkRedBright.opacity(0.65), lineWidth: 1.5))
        }
    }

    private func supportButton(name: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text("ПОДДЕРЖАТЬ")
                    .font(.pixel(7, weight: .heavy))
                    .opacity(0.82)
                Text(name.uppercased())
                    .font(.pixel(10, weight: .heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(PixelButtonStyle(base: .inkRed, text: .inkBone))
    }

    /// Личное дело решается теми же правилами и ценой, что и в карточке человека.
    private func decideAffair(_ affair: PersonalAffair, fulfill: Bool) {
        guard let result = game.resolvePersonalAffair(affair.id, fulfill: fulfill) else { return }
        if let id = selectedPersonID, !game.sectPeople.contains(where: { $0.id == id }) {
            selectedPersonID = nil
        }
        showFeedback(result)
    }

    /// Выбор стороны сразу закрывает конфликт: поддержанный остаётся с верой и преданностью,
    /// другой затаивает обиду, а оба тут же покидают коридор.
    private func decideConflict(_ conflict: PersonConflict, supporting personID: UUID) {
        guard let result = game.resolveConflict(conflict.id, supporting: personID) else { return }
        showFeedback(result)
    }

    // MARK: Культ свечей

    private var candlesCard: some View {
        let ready = game.canLivingTempleLightCandles(now: now)
        let left = game.livingTempleCooldownRemaining(LivingTempleRule.candlesKey, now: now)
        return VStack(spacing: 8) {
            HStack(spacing: 8) {
                PixelIconBox(symbol: "flame.fill", tint: ready ? .inkAmberHi : .inkDim, size: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text("КУЛЬТ СВЕЧЕЙ")
                        .font(.pixel(9, weight: .heavy))
                        .tracking(1.1)
                        .foregroundColor(.inkBone)
                    Text("Зажги свечи перед алтарём: +\(Int(LivingTempleRule.candlesMoodGain)) к настроению общины и +\(Int(LivingTempleRule.candlesFaithGain)) веры каждому. Огни храма разгорятся ярче.")
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            Button {
                if let message = game.livingTempleLightCandles(now: Date()) {
                    showFeedback(message)
                    candleBoostUntil = Date().addingTimeInterval(3)
                }
            } label: {
                Text(ready ? "ЗАЖЕЧЬ СВЕЧИ" : "СВЕЧИ ГОРЯТ · \(Fmt.clock(left))")
            }
            .buttonStyle(PixelButtonStyle(base: ready ? .inkRed : .inkPanelHi,
                                          text: ready ? .inkBone : .inkDim))
            .disabled(!ready)
        }
        .padding(11)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkAmber.opacity(ready ? 0.55 : 0.3))
    }

    // MARK: Сводка наблюдений

    private func notesCard(proxy: ScrollViewProxy) -> some View {
        let notes = game.livingTempleNotes
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "eye.fill")
                    .font(.pixel(9))
                    .foregroundColor(.inkAmber)
                Text("СВОДКА ХРАМА")
                    .font(.pixel(9, weight: .heavy))
                    .tracking(1.2)
                    .foregroundColor(.inkBone)
                Spacer(minLength: 4)
                PixelBadge(text: "\(notes.count)", color: notes.isEmpty ? .inkDim : .inkAmberHi)
            }
            if notes.isEmpty {
                Text("Пока ничего тревожного: люди живут своими делами. Заглядывай позже — храм сам подскажет, кому нужна твоя рука.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(notes) { note in
                    noteRow(note, proxy: proxy)
                }
            }
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkPurple.opacity(0.65))
    }

    private func noteRow(_ note: LivingTempleNote, proxy: ScrollViewProxy) -> some View {
        let canOpen = note.personID != nil && game.sectPeople.contains(where: { $0.id == note.personID })
        return Button {
            guard let id = note.personID else { return }
            selectPerson(id)
            // Карточка появляется только после перерисовки — прокручиваем на следующем шаге.
            DispatchQueue.main.async {
                withAnimation(.easeInOut(duration: 0.25)) {
                    proxy.scrollTo("inspector", anchor: .top)
                }
            }
        } label: {
            HStack(alignment: .top, spacing: 7) {
                Image(systemName: note.icon)
                    .font(.pixel(9))
                    .foregroundColor(canOpen ? .inkAmberHi : .inkDim)
                    .frame(width: 16)
                Text(note.text)
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkBone.opacity(canOpen ? 0.92 : 0.7))
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 2)
                if canOpen {
                    Image(systemName: "chevron.right")
                        .font(.pixel(8))
                        .foregroundColor(.inkDim)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.inkBackground.opacity(0.45))
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkPurple.opacity(0.35), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .disabled(!canOpen)
    }

    // MARK: Выбор

    private func selectPerson(_ id: UUID?, room: TempleRoom? = nil) {
        selectedPersonID = id
        roomHint = id == nil ? room : nil
        if id != nil, game.hapticsOn { Haptics.tapBeat() }
    }

    private func selectRoom(_ room: TempleRoom) {
        selectedPersonID = nil
        roomHint = room
        if game.hapticsOn { Haptics.tapBeat() }
    }
}
