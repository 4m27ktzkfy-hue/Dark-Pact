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
        DossierDef(targetID: "crimsonCross", weaknesses: [
            w("cc1", "Боится публичности", "+50% к чёрному пиару", "megaphone.fill", .blackPR),
            w("cc2", "Держит всё в архивах", "+50% к сжиганию архивов", "archivebox.fill", .archives),
            w("cc3", "Жрецы продажны", "+50% к подкупу жрецов", "banknote.fill", .bribe),
        ]),
        DossierDef(targetID: "voidBrethren", weaknesses: [
            w("vb1", "Проповедует на публике", "+50% к публичному разоблачению", "star.fill", .exposure),
            w("vb2", "Сомневается в вере", "+50% к пропаганде вглубь секты", "person.2.fill", .indoctrinate),
            w("vb3", "Убежища из дерева", "+50% к поджогу убежища", "flame.fill", .arson),
        ]),
        DossierDef(targetID: "glassEye", weaknesses: [
            w("ge1", "Следит за всеми, кроме себя", "+50% к шпионажу", "eye.fill", .espionage),
            w("ge2", "Держит реликвии на виду", "+50% к похищению реликвии", "diamond.fill", .relicTheft),
            w("ge3", "Зависит от слухов", "+50% к чёрному пиару", "megaphone.fill", .blackPR),
        ]),
        DossierDef(targetID: "lastDay", weaknesses: [
            w("ld1", "Держит паству в казармах", "+50% к истреблению", "skull.fill", .purge),
            w("ld2", "Слабая охрана убежищ", "+50% к налёту на убежище", "figure.run", .raid),
            w("ld3", "Пророк боится сцены", "+50% к публичному разоблачению", "star.fill", .exposure),
        ]),
        DossierDef(targetID: "silenceLegion", weaknesses: [
            w("sl1", "Молчание легко нарушить", "+50% к пропаганде вглубь секты", "person.2.fill", .indoctrinate),
            w("sl2", "Не выдерживает открытого боя", "+50% к крестовому походу", "shield.fill", .crusade),
            w("sl3", "Старейшины любят золото", "+50% к подкупу жрецов", "banknote.fill", .bribe),
        ]),
        DossierDef(targetID: "blackStar", weaknesses: [
            w("bs1", "Вся сила в древних свитках", "+50% к сжиганию архивов", "archivebox.fill", .archives),
            w("bs2", "Прячет реликвии в одном месте", "+50% к похищению реликвии", "diamond.fill", .relicTheft),
            w("bs3", "Армия разрознена", "+50% к крестовому походу", "shield.fill", .crusade),
        ]),
    ]
}
