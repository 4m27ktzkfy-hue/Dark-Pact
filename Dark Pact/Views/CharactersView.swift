import SwiftUI

/// Галерея персонажей и их скинов: лидеры сект, люди секты и соперники Дурака.
struct CharactersView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var section: GallerySection = .leaders

    private enum GallerySection: String, CaseIterable, Identifiable {
        case leaders, sect, durak
        var id: String { rawValue }
        var title: String {
            switch self {
            case .leaders: return "ЛИДЕРЫ"
            case .sect: return "СЕКТА"
            case .durak: return "ДУРАК"
            }
        }
        var symbol: String {
            switch self {
            case .leaders: return "crown.fill"
            case .sect: return "person.3.fill"
            case .durak: return "suit.spade.fill"
            }
        }
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    SectionHeader(title: "ПЕРСОНАЖИ",
                                  subtitle: "Каждый персонаж прорисован в нескольких скинах. Выбирай облик — он сразу появится в игре.")
                    sectionTabs
                    switch section {
                    case .leaders: leadersGallery
                    case .sect: sectGallery
                    case .durak: durakGallery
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

    private var sectionTabs: some View {
        HStack(spacing: 6) {
            ForEach(GallerySection.allCases) { item in
                Button {
                    section = item
                    if game.hapticsOn { Haptics.tapBeat() }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: item.symbol)
                            .font(.pixel(10))
                        Text(item.title)
                            .font(.pixel(10, weight: .heavy))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .foregroundColor(section == item ? .inkBone : .inkDim)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(section == item ? Color.inkRed : Color.inkPanel)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(section == item ? Color.inkAmberHi : Color.inkPurple.opacity(0.5), lineWidth: 2))
                }
                .buttonStyle(PixelPressStyle())
            }
        }
    }

    // MARK: Лидеры сект

    private var leadersGallery: some View {
        let entry = game.selectedLeader
        let skin = game.selectedLeaderSkin
        return VStack(spacing: 12) {
            VStack(spacing: 10) {
                CharacterShowcase(kind: entry.spriteKind, accessory: nil, skin: skin, size: 156)
                Text(entry.name)
                    .font(.pixel(17, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .multilineTextAlignment(.center)
                Text(entry.title.uppercased())
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
                    .multilineTextAlignment(.center)
                Text(entry.bio)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Облик: \(skin.name) — \(skin.desc)")
                    .font(.pixel(9, weight: .heavy))
                    .foregroundColor(.inkAmber)
                    .multilineTextAlignment(.center)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .pixelPanel(border: .inkAmber.opacity(0.8))

            skinPicker(skins: entry.skins, selectedID: skin.id) { skinID in
                game.selectLeader(id: entry.id, skinID: skinID)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("ВЫБЕРИ ПОКРОВИТЕЛЯ СЕКТЫ")
                    .font(.pixel(10, weight: .heavy))
                    .tracking(1)
                    .foregroundColor(.inkDim)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(CharacterCatalog.leaders) { leader in
                        let previewSkin = CharacterCatalog.skin(
                            leader.id == entry.id ? game.selectedLeaderSkinID : nil,
                            in: leader.skins)
                        Button {
                            game.selectLeader(id: leader.id, skinID: nil)
                        } label: {
                            HStack(spacing: 8) {
                                CharacterShowcase(kind: leader.spriteKind, accessory: nil,
                                                  skin: previewSkin, size: 48)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(leader.name)
                                        .font(.pixel(10, weight: .heavy))
                                        .foregroundColor(.inkBone)
                                        .lineLimit(2)
                                        .minimumScaleFactor(0.7)
                                    Text(leader.title)
                                        .font(.pixel(8))
                                        .foregroundColor(.inkDim)
                                        .lineLimit(2)
                                        .minimumScaleFactor(0.7)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(8)
                            .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
                            .background(leader.id == entry.id ? Color.inkRed.opacity(0.42) : Color.inkPanel)
                            .cornerRadius(UIStyle.smallRadius)
                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                .stroke(leader.id == entry.id ? Color.inkAmberHi : Color.inkPurple.opacity(0.5),
                                        lineWidth: leader.id == entry.id ? 2 : 1.5))
                        }
                        .buttonStyle(PixelPressStyle())
                    }
                }
            }
        }
    }

    // MARK: Люди секты

    private var sectGallery: some View {
        VStack(spacing: 10) {
            if game.sectPeople.isEmpty {
                Text("В секте пока нет людей. Новые избранные появляются, когда паства и влияние достигают нужного порога.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                    .multilineTextAlignment(.center)
                    .padding(14)
                    .pixelPanel()
            } else {
                ForEach(game.sectPeople) { person in
                    sectPersonCard(person)
                }
            }
        }
    }

    private func sectPersonCard(_ person: SectPerson) -> some View {
        let skins = CharacterCatalog.sectSkins(for: person)
        let current = CharacterCatalog.sectSkin(person)
        return VStack(spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                CharacterShowcase(kind: CharacterSpriteArt.kind(for: person),
                                  accessory: person.kind, skin: current, size: 92)
                VStack(alignment: .leading, spacing: 3) {
                    Text(person.name)
                        .font(.pixel(12, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("\(PersonRoleDef.def(person.roleTier)?.name ?? "Послушник") · \(PersonStageDef.def(person.cardStage)?.name ?? "Послушник")")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Дар: +\(Fmt.n(game.personBonusValue(person) * 100, decimals: 1))% \(person.kind.bonusLabel)")
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                    Text(current.name)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmber)
                    Text(current.desc)
                        .font(.pixel(8))
                        .foregroundColor(.inkDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            skinPicker(skins: skins, selectedID: current.id) { skinID in
                game.setPersonSkin(person.id, skinID: skinID)
            }
        }
        .padding(10)
        .pixelPanel(border: .inkAmber.opacity(0.65))
    }

    // MARK: Соперники Дурака

    private var durakGallery: some View {
        VStack(spacing: 10) {
            ForEach(FoolCharacter.all) { character in
                let skins = CharacterCatalog.durakSkins(for: character.id)
                let current = game.durakSkin(for: character.id)
                VStack(spacing: 8) {
                    HStack(alignment: .top, spacing: 10) {
                        CharacterShowcase(kind: CharacterCatalog.durakSpriteKind(character.id),
                                          accessory: nil, skin: current, size: 92)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(character.name)
                                .font(.pixel(12, weight: .heavy))
                                .foregroundColor(.inkBone)
                            Text(character.title.uppercased())
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                            Text(character.bio)
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("Облик: \(current.name) — \(current.desc)")
                                .font(.pixel(8, weight: .heavy))
                                .foregroundColor(.inkAmber)
                        }
                        Spacer(minLength: 0)
                    }
                    skinPicker(skins: skins, selectedID: current.id) { skinID in
                        game.setDurakSkin(opponentID: character.id, skinID: skinID)
                    }
                }
                .padding(10)
                .pixelPanel(border: .inkAmber.opacity(0.65))
            }
        }
    }

    // MARK: Выбор скина

    private func skinPicker(skins: [CharacterSkinDef], selectedID: String,
                            onSelect: @escaping (String) -> Void) -> some View {
        HStack(spacing: 6) {
            ForEach(skins) { skin in
                let selected = skin.id == selectedID
                Button {
                    onSelect(skin.id)
                } label: {
                    VStack(spacing: 3) {
                        Text(skin.name)
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(selected ? .inkBone : .inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        Text("СКИН \(skin.variant + 1)")
                            .font(.pixel(7, weight: .heavy))
                            .foregroundColor(selected ? .inkAmberHi : .inkDim.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .padding(.horizontal, 4)
                    .background(selected ? Color.inkRed : Color.inkPanelHi)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(selected ? Color.inkAmberHi : Color.inkPurple.opacity(0.55), lineWidth: selected ? 2 : 1))
                }
                .buttonStyle(PixelPressStyle())
                .accessibilityLabel("Скин \(skin.name)")
            }
        }
    }
}

/// Крупный портрет персонажа в выбранном скине.
struct CharacterShowcase: View {
    let kind: CharacterSpriteKind
    let accessory: PersonBonusKind?
    let skin: CharacterSkinDef
    var size: CGFloat = 96

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(LinearGradient(colors: [Color.inkPanelHi, Color.inkBackground],
                                     startPoint: .top, endPoint: .bottom))
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(skin.variant == 1 ? Color.inkAmberHi.opacity(0.75)
                        : skin.variant == 2 ? Color.inkPurple.opacity(0.9)
                        : Color.inkAmber.opacity(0.55), lineWidth: 2)
            CharacterSpriteArt(kind: kind, accessory: accessory,
                               hueDegrees: skin.hueDegrees, overlay: skin.overlay)
                .padding(size * 0.07)
        }
        .frame(width: size, height: size * 1.12)
        .shadow(color: skin.variant == 2 ? Color.inkPurple.opacity(0.4) : Color.black.opacity(0.4),
                radius: 6, x: 0, y: 3)
    }
}

extension CharacterShowcase {
    init(kind: CharacterSpriteKind, accessory: PersonBonusKind?,
         hueDegrees: Double, overlay: Int, size: CGFloat) {
        self.init(kind: kind, accessory: accessory,
                  skin: CharacterSkinDef(id: "preview", name: "", desc: "",
                                         variant: overlay > 0 ? (hueDegrees > 90 ? 2 : 1) : 0,
                                         hueDegrees: hueDegrees, overlay: overlay),
                  size: size)
    }
}
