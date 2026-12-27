import Foundation
import SwiftUI

// MARK: - Скины и каталог персонажей

/// Один скин персонажа: имя, описание и вариант отрисовки.
struct CharacterSkinDef: Identifiable, Equatable {
    let id: String
    let name: String
    let desc: String
    /// 0 — базовый, 1–2 — праздничные и ритуальные варианты.
    let variant: Int
    /// Поворот оттенка базового спрайта (градусы).
    let hueDegrees: Double
    /// Номер декоративного слоя: нимб, корона, маска, руны и т. п.
    let overlay: Int

    var displayName: String { name }
}

enum CharacterFaction: String {
    case sect, durak, leader

    var title: String {
        switch self {
        case .sect: return "Люди секты"
        case .durak: return "Соперники Дурака"
        case .leader: return "Лидеры сект"
        }
    }
}

/// Персонаж с набором скинов для галереи и выбора.
struct CharacterRosterEntry: Identifiable, Equatable {
    let id: String
    let name: String
    let title: String
    let bio: String
    let faction: CharacterFaction
    let spriteKind: CharacterSpriteKind
    let skins: [CharacterSkinDef]
}

enum CharacterCatalog {
    /// Три универсальных скина для любого персонажа.
    static func skins(_ prefix: String, palette: [String]? = nil) -> [CharacterSkinDef] {
        let names: [(String, String, Int, Double, Int)] = [
            ("Повседневный", "Сдержанное облачение и привычные краски.", 0, 0, 0),
            ("Праздничный", "Золотая отделка и тёплый отблеск свечей.", 1, 18, 1),
            ("Ритуальный", "Тёмный обряд, холодное свечение и знаки Пакта.", 2, 205, 2),
        ]
        return names.enumerated().map { index, item in
            let customName = palette.flatMap { $0.indices.contains(index) ? $0[index] : nil } ?? item.0
            return CharacterSkinDef(id: "\(prefix)_s\(index)",
                                    name: customName,
                                    desc: item.1,
                                    variant: item.2,
                                    hueDegrees: item.3,
                                    overlay: item.4)
        }
    }

    /// Скины для человека из секты.
    static func sectSkins(for person: SectPerson) -> [CharacterSkinDef] {
        skins("person_\(person.id.uuidString)", palette: ["Послушание", "Проповедь", "Тайный обряд"])
    }

    static func skin(_ id: String?, in skins: [CharacterSkinDef]) -> CharacterSkinDef {
        if let id, let found = skins.first(where: { $0.id == id }) { return found }
        return skins.first ?? CharacterSkinDef(id: "default_s0", name: "Обычный", desc: "", variant: 0, hueDegrees: 0, overlay: 0)
    }

    static func sectSkin(_ person: SectPerson) -> CharacterSkinDef {
        skin(person.skinID, in: sectSkins(for: person))
    }

    static func durakSkins(for characterID: String) -> [CharacterSkinDef] {
        let custom: [String: [String]] = [
            "widow": ["Пепельная вдова", "Вдова в трауре", "Королева пепла"],
            "prov": ["Купец из притона", "Богатый лавочник", "Хозяин рынка"],
            "jester": ["Шут без колоды", "Придворный шут", "Пиковый владыка"],
            "luka": ["Нищий гадальщик", "Странствующий старец", "Слепой оракул"],
            "mora": ["Ведьма с моноклем", "Госпожа в шёлке", "Тёмная ведьма"],
            "kuzya": ["Пьяный странник", "Бродяга в лохмотьях", "Ночной гуляка"],
        ]
        return skins("durak_\(characterID)", palette: custom[characterID])
    }

    static var durakEntries: [CharacterRosterEntry] {
        FoolCharacter.all.map { character in
            CharacterRosterEntry(
                id: "durak_\(character.id)",
                name: character.name,
                title: character.title,
                bio: character.bio,
                faction: .durak,
                spriteKind: durakSpriteKind(character.id),
                skins: durakSkins(for: character.id)
            )
        }
    }

    static func durakSpriteKind(_ id: String) -> CharacterSpriteKind {
        switch id {
        case "widow": return .vampire
        case "prov": return .bishop
        case "jester": return .skullCultist
        case "luka": return .cultist
        case "mora": return .snakeWoman
        case "kuzya": return .zombie
        default: return .cultist
        }
    }

    /// Шесть лидеров сект — покровители, которых можно выбрать для своей секты.
    static let leaders: [CharacterRosterEntry] = [
        CharacterRosterEntry(
            id: "leader_matryona", name: "Матрёна Пепельная", title: "Настоятельница Собора Пепла",
            bio: "Пережила три раскола и двух соперников. Её молитвы слышны даже в закрытых храмах.",
            faction: .leader, spriteKind: .goatBishop,
            skins: [
                CharacterSkinDef(id: "leader_matryona_s0", name: "Настоятельница", desc: "Строгое облачение настоятельницы.", variant: 0, hueDegrees: 0, overlay: 0),
                CharacterSkinDef(id: "leader_matryona_s1", name: "Невеста Пепла", desc: "Белый саван и венец из свечей.", variant: 1, hueDegrees: 20, overlay: 1),
                CharacterSkinDef(id: "leader_matryona_s2", name: "Пепельная королева", desc: "Тёмная мантия и корона из углей.", variant: 2, hueDegrees: 210, overlay: 2),
            ]),
        CharacterRosterEntry(
            id: "leader_veres", name: "Инквизитор Верес", title: "Молот Тайного Суда",
            bio: "Слепой судья, который слышит ложь по дыханию. Никогда не повышает голоса.",
            faction: .leader, spriteKind: .armoredDemon,
            skins: [
                CharacterSkinDef(id: "leader_veres_s0", name: "Инквизитор", desc: "Походный доспех судьи.", variant: 0, hueDegrees: 0, overlay: 0),
                CharacterSkinDef(id: "leader_veres_s1", name: "Верховный судья", desc: "Золотые латы и алый плюмаж.", variant: 1, hueDegrees: 15, overlay: 1),
                CharacterSkinDef(id: "leader_veres_s2", name: "Тёмный палач", desc: "Чёрный доспех и багровое пламя.", variant: 2, hueDegrees: 230, overlay: 2),
            ]),
        CharacterRosterEntry(
            id: "leader_oniks", name: "Брат Оникс", title: "Хранитель Крипты",
            bio: "Тихий монах, знающий имена всех мёртвых основателей Пакта.",
            faction: .leader, spriteKind: .skullCultist,
            skins: [
                CharacterSkinDef(id: "leader_oniks_s0", name: "Хранитель", desc: "Простая тёмная ряса.", variant: 0, hueDegrees: 0, overlay: 0),
                CharacterSkinDef(id: "leader_oniks_s1", name: "Магистр реликвий", desc: "Золотые печати и посох.", variant: 1, hueDegrees: 25, overlay: 1),
                CharacterSkinDef(id: "leader_oniks_s2", name: "Костяной жрец", desc: "Ритуальные руны и зелёное пламя.", variant: 2, hueDegrees: 110, overlay: 2),
            ]),
        CharacterRosterEntry(
            id: "leader_mor", name: "Сестра Мор", title: "Повелительница Шёпота",
            bio: "Говорит с бездной и записывает её ответы на стенах храма.",
            faction: .leader, spriteKind: .cthulhu,
            skins: [
                CharacterSkinDef(id: "leader_mor_s0", name: "Сестра бездны", desc: "Мокрый шёлк и тёмные глаза.", variant: 0, hueDegrees: 0, overlay: 0),
                CharacterSkinDef(id: "leader_mor_s1", name: "Голос глубины", desc: "Сияющие спирали и жемчуг.", variant: 1, hueDegrees: 170, overlay: 1),
                CharacterSkinDef(id: "leader_mor_s2", name: "Невеста бездны", desc: "Чёрная корона и багровый свет.", variant: 2, hueDegrees: 250, overlay: 2),
            ]),
        CharacterRosterEntry(
            id: "leader_glukh", name: "Старец Глух", title: "Первый Проповедник",
            bio: "Его проповеди длились по три дня. Никто не помнит, о чём они были.",
            faction: .leader, spriteKind: .bishop,
            skins: [
                CharacterSkinDef(id: "leader_glukh_s0", name: "Старец", desc: "Выцветшая митра и посох.", variant: 0, hueDegrees: 0, overlay: 0),
                CharacterSkinDef(id: "leader_glukh_s1", name: "Святой Пакта", desc: "Золотое облачение и нимб.", variant: 1, hueDegrees: 30, overlay: 1),
                CharacterSkinDef(id: "leader_glukh_s2", name: "Первый голос", desc: "Пепельная ряса и руны.", variant: 2, hueDegrees: 190, overlay: 2),
            ]),
        CharacterRosterEntry(
            id: "leader_demon", name: "Князь Тьмы", title: "Тот, Кто Смотрит",
            bio: "Не человек и не дух. Его тень появляется раньше его самого.",
            faction: .leader, spriteKind: .demon,
            skins: [
                CharacterSkinDef(id: "leader_demon_s0", name: "Князь", desc: "Алый демон с костяными рогами.", variant: 0, hueDegrees: 0, overlay: 0),
                CharacterSkinDef(id: "leader_demon_s1", name: "Владыка пламени", desc: "Золотые рога и огненный ореол.", variant: 1, hueDegrees: 35, overlay: 1),
                CharacterSkinDef(id: "leader_demon_s2", name: "Бездонный", desc: "Фиолетовое пламя и корона из глаз.", variant: 2, hueDegrees: 225, overlay: 2),
            ]),
    ]

    static var allEntries: [CharacterRosterEntry] {
        leaders + durakEntries
    }

    static func leaderEntry(_ id: String) -> CharacterRosterEntry {
        leaders.first(where: { $0.id == id }) ?? leaders[0]
    }

    static func leaderSkin(leaderID: String, skinID: String?) -> CharacterSkinDef {
        let entry = leaderEntry(leaderID)
        return skin(skinID, in: entry.skins)
    }
}
