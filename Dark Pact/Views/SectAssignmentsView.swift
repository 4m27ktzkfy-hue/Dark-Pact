import SwiftUI

// MARK: - Панель поручений в разделе «Секта»

/// Показывает активные поручения (до трёх) и свободных людей, которых можно отправить.
struct SectAssignmentsPanel: View {
    @EnvironmentObject private var game: GameState
    let onPickPerson: (SectPerson) -> Void

    var body: some View {
        let now = Date()
        let active = game.sectAssignments
        let slotsLeft = max(0, SectAssignmentRule.maxActive - active.count)
        let free = game.freePeopleForAssignment()

        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                Image(systemName: "scroll.fill")
                    .font(.pixel(11))
                    .foregroundColor(.inkAmberHi)
                Text("ПОРУЧЕНИЯ")
                    .font(.pixel(12, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(.inkBone)
                Spacer(minLength: 4)
                PixelBadge(text: "\(active.count)/\(SectAssignmentRule.maxActive)",
                           color: active.isEmpty ? .inkAmber : .inkAmberHi)
            }
            Text("Поручения длятся от 1 до 8 часов. Пока человек в поручении, его дар не действует, а награда зависит от его ступени и навыков и приходит уведомлением с кнопкой «ЗАБРАТЬ».")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)

            if !active.isEmpty {
                VStack(spacing: 7) {
                    ForEach(active) { assignment in
                        assignmentRow(assignment, now: now)
                    }
                }
            }

            if free.isEmpty && slotsLeft > 0 {
                Text(game.sectPeople.isEmpty
                     ? "В секте пока нет людей — поручения появятся, когда придут первые последователи."
                     : "Все люди секты уже заняты поручениями.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            } else if slotsLeft > 0 {
                Text("Свободных мест: \(slotsLeft). Выбери человека, чтобы отправить его на поручение.")
                    .font(.pixel(9))
                    .foregroundColor(.inkAmber.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 6) {
                    ForEach(free) { person in
                        freePersonRow(person)
                    }
                }
            } else {
                Text("Все три поручения заняты. Дождись возвращения людей.")
                    .font(.pixel(9))
                    .foregroundColor(.inkDim)
            }
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmber.opacity(0.65))
    }

    private func assignmentRow(_ assignment: SectAssignment, now: Date) -> some View {
        let remaining = assignment.remaining(now: now)
        let progress = assignment.progress(now: now)
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: assignment.symbol)
                    .font(.pixel(10))
                    .foregroundColor(.inkAmberHi)
                    .frame(width: 16)
                VStack(alignment: .leading, spacing: 1) {
                    Text(assignment.personName)
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                    Text(assignment.title.uppercased())
                        .font(.pixel(8, weight: .heavy))
                        .foregroundColor(.inkAmber)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 4)
                Text(Fmt.clock(remaining))
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.inkAmberHi)
                        .frame(width: max(2, geo.size.width * CGFloat(min(1, max(0, progress)))))
                }
            }
            .frame(height: 6)
        }
        .padding(8)
        .background(Color.inkPanelHi.opacity(0.6))
        .cornerRadius(UIStyle.smallRadius)
        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
            .stroke(Color.inkAmber.opacity(0.45), lineWidth: 1))
    }

    private func freePersonRow(_ person: SectPerson) -> some View {
        let role = PersonRoleDef.def(person.roleTier)
        return HStack(spacing: 7) {
            Image(systemName: role?.symbol ?? "person.fill")
                .font(.pixel(10))
                .foregroundColor(.inkAmber)
                .frame(width: 16)
            VStack(alignment: .leading, spacing: 1) {
                Text(person.name)
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .lineLimit(1)
                Text("\(PersonStageDef.def(person.cardStage)?.name ?? "Послушник") · навыки \(game.personTotalSkillLevels(person))")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkDim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 4)
            Button {
                onPickPerson(person)
            } label: {
                Text("ОТПРАВИТЬ")
                    .font(.pixel(8, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.inkRed)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(Color.inkAmber.opacity(0.8), lineWidth: 1))
            }
            .buttonStyle(PixelPressStyle())
        }
        .padding(7)
        .background(Color.inkPanelHi.opacity(0.45))
        .cornerRadius(UIStyle.smallRadius)
    }
}

// MARK: - Выбор поручения для человека

struct AssignmentPickerView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss
    let person: SectPerson

    @State private var duration: TimeInterval = SectAssignmentRule.durations[0]
    @State private var started = false

    private var currentPerson: SectPerson {
        game.sectPeople.first(where: { $0.id == person.id }) ?? person
    }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    VStack(spacing: 6) {
                        CultistPortrait(person: currentPerson, width: 62)
                        Text("ПОРУЧЕНИЕ ДЛЯ: \(currentPerson.name.uppercased())")
                            .font(.pixel(13, weight: .heavy))
                            .foregroundColor(.inkBone)
                            .multilineTextAlignment(.center)
                        Text("\(PersonStageDef.def(currentPerson.cardStage)?.name ?? "Послушник") · навыки \(game.personTotalSkillLevels(currentPerson))")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkAmber)
                        Text("Чем выше ступень и навыки, тем больше награда. Пока человек в поручении, его дар не действует.")
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .pixelPanel(border: .inkAmber.opacity(0.7))

                    if let existing = game.assignment(for: currentPerson.id) {
                        VStack(spacing: 6) {
                            Text("Человек уже в поручении")
                                .font(.pixel(11, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                            Text("«\(existing.title)» · осталось \(Fmt.clock(existing.remaining()))")
                                .font(.pixel(10))
                                .foregroundColor(.inkDim)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .pixelPanel(border: .inkAmber.opacity(0.6))
                    } else if game.activeAssignmentCount >= SectAssignmentRule.maxActive {
                        Text("Все три поручения уже заняты — дождись возвращения людей.")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(.inkAmberHi)
                            .padding(12)
                            .frame(maxWidth: .infinity)
                            .pixelPanel(border: .inkAmber.opacity(0.6))
                    } else {
                        VStack(spacing: 8) {
                            Text("ДЛИТЕЛЬНОСТЬ")
                                .font(.pixel(9, weight: .heavy))
                                .tracking(1.4)
                                .foregroundColor(.inkDim)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            HStack(spacing: 6) {
                                ForEach(SectAssignmentRule.durations, id: \.self) { value in
                                    let selected = abs(value - duration) < 1
                                    Button {
                                        duration = value
                                    } label: {
                                        Text(SectAssignmentRule.durationTitle(value))
                                            .font(.pixel(11, weight: .heavy))
                                            .foregroundColor(selected ? .inkBone : .inkDim)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .background(selected ? Color.inkRed : Color.inkPanelHi)
                                            .cornerRadius(UIStyle.smallRadius)
                                            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                                                .stroke(selected ? Color.inkAmberHi : Color.inkPurple.opacity(0.5),
                                                        lineWidth: selected ? 2 : 1))
                                    }
                                    .buttonStyle(PixelPressStyle())
                                }
                            }
                        }
                        .padding(12)
                        .pixelPanel()

                        ForEach(SectAssignmentKind.allCases) { kind in
                            assignmentKindCard(kind)
                        }
                    }

                    Button {
                        dismiss()
                    } label: {
                        Text(started ? "ЗАКРЫТЬ" : "ОТМЕНА")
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

    private func assignmentKindCard(_ kind: SectAssignmentKind) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                Image(systemName: kind.symbol)
                    .font(.pixel(12))
                    .foregroundColor(.inkAmberHi)
                    .frame(width: 20)
                VStack(alignment: .leading, spacing: 2) {
                    Text(kind.title.uppercased())
                        .font(.pixel(11, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text(kind.desc)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(kind.rewardText)
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmber)
                }
            }
            Button {
                if game.startAssignment(kind: kind, personID: currentPerson.id, duration: duration) {
                    started = true
                    dismiss()
                }
            } label: {
                Text("ОТПРАВИТЬ · \(SectAssignmentRule.durationTitle(duration).uppercased())")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(Color.inkRed)
                    .cornerRadius(UIStyle.smallRadius)
                    .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                        .stroke(Color.inkAmber.opacity(0.8), lineWidth: 1.5))
            }
            .buttonStyle(PixelPressStyle())
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkPurple.opacity(0.55))
    }
}

// MARK: - Строка активного поручения в карточке человека

struct ActiveAssignmentCard: View {
    let assignment: SectAssignment

    var body: some View {
        let now = Date()
        let remaining = assignment.remaining(now: now)
        let progress = assignment.progress(now: now)
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: assignment.symbol)
                    .font(.pixel(11))
                    .foregroundColor(.inkAmberHi)
                Text("В ПОРУЧЕНИИ: \(assignment.title.uppercased())")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 4)
                Text(Fmt.clock(remaining))
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(.inkAmberHi)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.inkAmberHi)
                        .frame(width: max(2, geo.size.width * CGFloat(min(1, max(0, progress)))))
                }
            }
            .frame(height: 7)
            Text("Пока человек в поручении, его дар не действует. Награда придёт уведомлением с кнопкой «ЗАБРАТЬ».")
                .font(.pixel(9))
                .foregroundColor(.inkDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: .inkAmber.opacity(0.75))
    }
}
