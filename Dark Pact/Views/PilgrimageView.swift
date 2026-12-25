import SwiftUI

// MARK: - Схема маршрутов между соборами

struct PilgrimageSchemeArt: View {
    let nodes: [String]
    let activeRoutes: Set<String>

    @ViewBuilder
    var body: some View {
        if UIStyle.isModern {
            Canvas { context, size in
                let count = nodes.count
                guard count > 0 else { return }
                let cols = max(1, min(4, count))
                let colW = size.width / CGFloat(cols)

                func center(_ index: Int) -> CGPoint {
                    let row = index / cols
                    let colInRow = index % cols
                    let col = row % 2 == 0 ? colInRow : (cols - 1 - colInRow)
                    return CGPoint(x: colW * (CGFloat(col) + 0.5), y: 26 + CGFloat(row) * 76)
                }

                for i in 0..<(count - 1) {
                    let a = center(i)
                    let b = center(i + 1)
                    let active = activeRoutes.contains("\(nodes[i])|\(nodes[i + 1])")
                    let ctrl = CGPoint(x: (a.x + b.x) / 2, y: min(a.y, b.y) - 16)
                    var path = Path()
                    path.move(to: a)
                    path.addQuadCurve(to: b, control: ctrl)
                    context.stroke(path,
                                   with: .color(active ? Color.inkAmberHi.opacity(0.9) : Color.inkPurple.opacity(0.55)),
                                   style: StrokeStyle(lineWidth: active ? 2.2 : 1.4,
                                                      lineCap: .round,
                                                      dash: active ? [] : [4, 5]))
                    if active {
                        let u: CGFloat = CGFloat(i) * 0.33
                        let oneMinus: CGFloat = 1 - u
                        let w0: CGFloat = oneMinus * oneMinus
                        let w1: CGFloat = 2 * oneMinus * u
                        let w2: CGFloat = u * u
                        let ptX: CGFloat = w0 * a.x + w1 * ctrl.x + w2 * b.x
                        let ptY: CGFloat = w0 * a.y + w1 * ctrl.y + w2 * b.y
                        context.fill(Path(ellipseIn: CGRect(x: ptX - 4, y: ptY - 4, width: 8, height: 8)),
                                     with: .color(Color.inkAmberHi.opacity(0.85)))
                    }
                }

                for index in 0..<count {
                    let c = center(index)
                    let circle = CGRect(x: c.x - 20, y: c.y - 20, width: 40, height: 40)
                    context.fill(Path(ellipseIn: circle.insetBy(dx: -6, dy: -6)),
                                 with: .radialGradient(Gradient(colors: [Color.inkAmber.opacity(0.28), .clear]),
                                                       center: c, startRadius: 6, endRadius: 34))
                    context.fill(Path(ellipseIn: circle), with: .linearGradient(
                        Gradient(colors: [Color.inkPanelHi.opacity(0.95), Color.inkPanel.opacity(0.85)]),
                        startPoint: CGPoint(x: circle.minX, y: circle.minY),
                        endPoint: CGPoint(x: circle.maxX, y: circle.maxY)))
                    context.stroke(Path(ellipseIn: circle),
                                   with: .color(Color.inkAmber.opacity(0.7)), lineWidth: 1.4)
                    let dome = Path { p in
                        p.move(to: CGPoint(x: c.x - 10, y: c.y + 8))
                        p.addLine(to: CGPoint(x: c.x - 10, y: c.y + 1))
                        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y - 10), control: CGPoint(x: c.x - 8, y: c.y - 8))
                        p.addQuadCurve(to: CGPoint(x: c.x + 10, y: c.y + 1), control: CGPoint(x: c.x + 8, y: c.y - 8))
                        p.addLine(to: CGPoint(x: c.x + 10, y: c.y + 8))
                        p.closeSubpath()
                    }
                    context.fill(dome, with: .color(Color.inkBone.opacity(0.85)))
                }
            }
        } else {
            Canvas { context, size in
                let count = nodes.count
                guard count > 0 else { return }
                let cols = max(1, min(4, count))
                let colW = size.width / CGFloat(cols)

                func center(_ index: Int) -> CGPoint {
                    let row = index / cols
                    let colInRow = index % cols
                    let col = row % 2 == 0 ? colInRow : (cols - 1 - colInRow)
                    return CGPoint(x: colW * (CGFloat(col) + 0.5), y: 26 + CGFloat(row) * 76)
                }

                // Пунктирные линии между соседними соборами
                for i in 0..<(count - 1) {
                    let a = center(i)
                    let b = center(i + 1)
                    let active = activeRoutes.contains("\(nodes[i])|\(nodes[i + 1])")
                    let color: Color = active ? .inkAmberHi : Color.inkPurple.opacity(0.65)
                    let dx = b.x - a.x
                    let dy = b.y - a.y
                    let dist = max(1, (dx * dx + dy * dy).squareRoot())
                    var t: CGFloat = 0
                    while t <= dist {
                        let x = a.x + dx * (t / dist)
                        let y = a.y + dy * (t / dist)
                        context.fill(Path(CGRect(x: x - 1.5, y: y - 1.5, width: 3, height: 3)),
                                     with: .color(color))
                        t += 9
                    }
                }

                // Квадраты-соборы с пиксельным силуэтом
                let glyph = ["..#..", ".###.", "#####", "##.##", "#####"]
                for index in 0..<count {
                    let c = center(index)
                    let rect = CGRect(x: c.x - 22, y: c.y - 22, width: 44, height: 44)
                    context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(Color.inkPanelHi))
                    context.stroke(Path(roundedRect: rect, cornerRadius: 4),
                                   with: .color(Color.inkAmber.opacity(0.85)), lineWidth: 2)
                    let cell: CGFloat = 3
                    let ox = c.x - CGFloat(5) * cell / 2
                    let oy = c.y - CGFloat(5) * cell / 2
                    for (gy, row) in glyph.enumerated() {
                        for (gx, ch) in row.enumerated() where ch == "#" {
                            context.fill(
                                Path(CGRect(x: ox + CGFloat(gx) * cell, y: oy + CGFloat(gy) * cell, width: cell, height: cell)),
                                with: .color(Color.inkBone.opacity(0.9))
                            )
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Экран «Паломничество»

struct PilgrimageView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.dismiss) private var dismiss

    private var routes: [PilgrimRoute] { game.pilgrimageRoutes() }

    var body: some View {
        ZStack {
            Color.inkBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "ПАЛОМНИЧЕСТВО",
                                  subtitle: "Возведённые соборы притягивают паломников. Одновременно в пути до трёх групп; маршруты требуют влияния, идут несколько минут и приносят эссенцию бездны и приток влияния.")
                    schemePanel
                    if routes.isEmpty {
                        Text("Для паломничества нужно два возведённых собора.")
                            .font(.pixel(10))
                            .foregroundColor(.inkDim)
                            .multilineTextAlignment(.center)
                    } else {
                        Text("Паломников в пути: \(game.activePilgrimageCount) из \(GameState.maxActivePilgrimages)")
                            .font(.pixel(10, weight: .heavy))
                            .foregroundColor(game.activePilgrimageCount >= GameState.maxActivePilgrimages ? .inkAmberHi : .inkDim)
                        ForEach(routes) { route in
                            PilgrimRouteCard(route: route)
                        }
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

    private var schemePanel: some View {
        let nodes = game.builtCathedralCountries()
        let active = Set(game.pilgrimages.keys)
        let cols = max(1, min(4, nodes.count))
        let rows = max(1, (nodes.count + cols - 1) / cols)
        let height = CGFloat(rows) * 76 + 16
        return VStack(spacing: 6) {
            PilgrimageSchemeArt(nodes: nodes, activeRoutes: active)
                .frame(height: height)
            Text("Схема паломнических путей между возведёнными соборами")
                .font(.pixel(8))
                .foregroundColor(.inkDim.opacity(0.8))
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .pixelPanel(border: .inkAmber.opacity(0.55))
    }
}

// MARK: - Карточка маршрута

struct PilgrimRouteCard: View {
    @EnvironmentObject private var game: GameState
    let route: PilgrimRoute

    @State private var flash = false

    private var fromName: String { CathedralDef.def(route.fromCountryID)?.name ?? "Собор" }
    private var toName: String { CathedralDef.def(route.toCountryID)?.name ?? "Собор" }
    private var progress: PilgrimageProgress? { game.pilgrimages[route.id] }
    private var affordable: Bool { game.canStartPilgrimage(route) }
    private var atLimit: Bool { game.activePilgrimageCount >= GameState.maxActivePilgrimages }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "figure.walk")
                    .font(.pixel(12))
                    .foregroundColor(.inkAmberHi)
                Text("\(fromName) → \(toName)")
                    .font(.pixel(12, weight: .heavy))
                    .foregroundColor(.inkBone)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
                Spacer(minLength: 0)
            }
            Text("В пути: \(Fmt.clock(route.duration))")
                .font(.pixel(10))
                .foregroundColor(.inkDim)
            Text("Награда: +\(Fmt.n(route.influenceReward)) влияния · эссенция бездны +\(route.essenceReward)")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkAmberHi.opacity(0.9))

            if let progress {
                TimelineView(.periodic(from: .now, by: 0.5)) { timeline in
                    let remain = max(0, progress.endsAt.timeIntervalSince(timeline.date))
                    let total = max(1, progress.endsAt.timeIntervalSince(progress.startedAt))
                    let ratio = max(0, min(1, 1 - remain / total))
                    VStack(spacing: 6) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.inkPurple.opacity(0.3))
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.inkAmberHi)
                                    .frame(width: max(2, geo.size.width * CGFloat(ratio)))
                            }
                        }
                        .frame(height: 8)
                        HStack {
                            Text("Паломники в пути")
                                .font(.pixel(9, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                            Spacer()
                            Text("Осталось: \(Fmt.clock(remain))")
                                .font(.pixel(10, weight: .heavy))
                                .foregroundColor(.inkAmberHi)
                        }
                    }
                }
            } else {
                Text("Цена: \(Fmt.n(route.cost)) влияния")
                    .font(.pixel(10, weight: .heavy))
                    .foregroundColor(affordable ? .inkAmberHi : .inkRedBright)
                if atLimit {
                    Text("Все \(GameState.maxActivePilgrimages) групп паломников уже в пути")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkDim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.inkPanelHi)
                        .cornerRadius(UIStyle.smallRadius)
                        .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.5), lineWidth: 2))
                } else {
                    Button {
                        if game.startPilgrimage(route) { pulseFlash() }
                    } label: {
                        VStack(spacing: 2) {
                            Text("ОТПРАВИТЬ ПАЛОМНИКОВ")
                                .font(.pixel(15, weight: .heavy))
                            Text("\(Fmt.n(route.cost)) влияния")
                                .font(.pixel(10, weight: .heavy))
                                .opacity(0.9)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PixelButtonStyle(base: affordable ? .inkRed : .inkPanelHi,
                                                  text: affordable ? .inkBone : .inkDim))
                    .disabled(!affordable)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(progress != nil ? Color.inkAmber.opacity(0.9)
                        : affordable ? Color.inkRed.opacity(0.85)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.26 : 0))
                .allowsHitTesting(false)
        )
        .animation(.easeInOut(duration: 0.3), value: flash)
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}
