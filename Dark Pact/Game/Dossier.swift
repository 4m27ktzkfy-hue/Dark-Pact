import SwiftUI

// MARK: - Досье: слабости чужих сект

struct DossierWeaknessDef: Identifiable {
    let id: String
    let title: String
    let effectText: String
    let symbol: String
    let opID: RaidOpID

    var fullText: String { "\(title): \(effectText)" }
}

struct DossierDef: Identifiable {
    let targetID: String
    let weaknesses: [DossierWeaknessDef]

    var id: String { targetID }

    static let weaknessesPerTarget = 3

    static func def(for targetID: String) -> DossierDef? {
        all.first(where: { $0.targetID == targetID })
    }

    private static func w(_ id: String, _ title: String, _ effect: String, _ symbol: String, _ op: RaidOpID) -> DossierWeaknessDef {
        DossierWeaknessDef(id: id, title: title, effectText: effect, symbol: symbol, opID: op)
    }

    static let all: [DossierDef] = [
        DossierDef(targetID: RaidTargetDef.mainRivalID, weaknesses: [
            w("mr1", "Проповедует на площадях", "+50% к пропаганде вглубь секты", "person.2.fill", .indoctrinate),
            w("mr2", "Держит летописи в скитах", "+50% к сжиганию архивов", "archivebox.fill", .archives),
            w("mr3", "Вожди падки на золото", "+50% к подкупу жрецов", "banknote.fill", .bribe),
        ]),
        DossierDef(targetID: "ashChoir", weaknesses: [
            w("ac1", "Проповедуют за медяк", "+50% к подкупу жрецов", "banknote.fill", .bribe),
            w("ac2", "Боятся чужой молвы", "+50% к пропаганде о вреде в СМИ", "megaphone.fill", .blackPR),
            w("ac3", "Пепел хранит их тайны", "+50% к сжиганию архивов", "archivebox.fill", .archives),
        ]),
        DossierDef(targetID: "goldenCandle", weaknesses: [
            w("gc1", "Жрецы любят роскошь", "+50% к истреблению", "skull.fill", .purge),
            w("gc2", "Свечные лавки из дерева", "+50% к поджогу убежища", "flame.fill", .arson),
            w("gc3", "Всё записано в приходные книги", "+50% к сжиганию архивов", "archivebox.fill", .archives),
        ]),
        DossierDef(targetID: "hollowFaces", weaknesses: [
            w("hf1", "Старые роли хранятся в архивах", "+50% к сжиганию архивов", "archivebox.fill", .archives),
            w("hf2", "Не выдерживают прямого штурма", "+50% к крестовому походу", "shield.fill", .crusade),
            w("hf3", "Труппа зависит от слухов", "+50% к чёрному пиару", "megaphone.fill", .blackPR),
        ]),
        DossierDef(targetID: "ironHeel", weaknesses: [
            w("ih1", "Воеводы скрывают планы в шатрах", "+50% к шпионажу", "eye.fill", .espionage),
            w("ih2", "Боятся дурной славы", "+50% к чёрному пиару", "megaphone.fill", .blackPR),
            w("ih3", "Летописи походов хранятся в шатрах", "+50% к сжиганию архивов", "archivebox.fill", .archives),
        ]),
        DossierDef(targetID: "quietOffice", weaknesses: [
            w("qo1", "Писцы не умеют держать оружие", "+50% к истреблению", "skull.fill", .purge),
            w("qo2", "Боятся публичного разоблачения", "+50% к публичному разоблачению", "star.fill", .exposure),
            w("qo3", "Вся бухгалтерия в архивах", "+50% к сжиганию архивов", "archivebox.fill", .archives),
        ]),
        DossierDef(targetID: "lastBreath", weaknesses: [
            w("lb1", "Реликвии лежат на виду", "+50% к похищению реликвии", "diamond.fill", .relicTheft),
            w("lb2", "Летописи часовни не защищены", "+50% к сжиганию архивов", "archivebox.fill", .archives),
            w("lb3", "Вера держится на страхе смерти", "+50% к пропаганде вглубь секты", "person.2.fill", .indoctrinate),
        ]),
        DossierDef(targetID: "wellOfEyes", weaknesses: [
            w("we1", "Колодец боится огня", "+50% к поджогу убежища", "flame.fill", .arson),
            w("we2", "Слепые служители без охраны", "+50% к истреблению", "skull.fill", .purge),
            w("we3", "Питаются чужими слухами", "+50% к чёрному пиару", "megaphone.fill", .blackPR),
        ]),
        DossierDef(targetID: "northHammer", weaknesses: [
            w("nh1", "Вожди падки на золото", "+50% к подкупу жрецов", "banknote.fill", .bribe),
            w("nh2", "Дружинники сомневаются в стуже", "+50% к пропаганде вглубь секты", "person.2.fill", .indoctrinate),
            w("nh3", "Хроники походов вырезаны на досках", "+50% к сжиганию архивов", "archivebox.fill", .archives),
        ]),
        DossierDef(targetID: "blackSun", weaknesses: [
            w("bs1", "Реликвии собраны в одном месте", "+50% к похищению реликвии", "diamond.fill", .relicTheft),
            w("bs2", "Шпионы уже внутри храма", "+50% к шпионажу", "eye.fill", .espionage),
            w("bs3", "Пророчества записаны в свитках", "+50% к сжиганию архивов", "archivebox.fill", .archives),
        ]),
    ]
}
