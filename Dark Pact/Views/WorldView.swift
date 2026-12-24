import SwiftUI
import Foundation

// MARK: - Пиксельная карта реального мира

struct WorldMapArt: View {
    let owned: Set<String>
    let captured: Set<String>
    let guarded: Set<String>

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 12.0)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let pulse = 0.5 + 0.5 * sin(t * 1.6)
                let cols = CGFloat(WorldMapLayout.cols)
                let rows = CGFloat(WorldMapLayout.rows)
                let cell = min(size.width / cols, size.height / rows)
                let ox = (size.width - cell * cols) / 2
                let oy = (size.height - cell * rows) / 2

                func px(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
                    context.fill(
                        Path(CGRect(x: ox + x * cell, y: oy + y * cell, width: w * cell, height: h * cell)),
                        with: .color(color)
                    )
                }

                // Море
                for y in 0..<WorldMapLayout.rows {
                    for x in 0..<WorldMapLayout.cols {
                        let shade = (x * 7 + y * 13) % 11
                        px(CGFloat(x), CGFloat(y), 1, 1,
                           shade == 0 ? Color.inkPanel.opacity(0.45) : Color.inkBackground)
                    }
                }

                // Маска суши
                let land = Color.inkPanelHi.opacity(0.9)
                let landLite = Color.inkPanelHi
                for (y, row) in WorldMapLayout.mask.enumerated() {
                    for (x, ch) in row.enumerated() where ch == "#" {
                        let shade = (x * 5 + y * 11) % 9
                        px(CGFloat(x), CGFloat(y), 1, 1, shade == 0 ? landLite : land)
                    }
                }

                // Страны
                let bone = Color.inkBone
                for def in CountryDef.all {
                    let isOwned = owned.contains(def.id)
                    let isCaptured = captured.contains(def.id)
                    let rx = CGFloat(def.mapX), ry = CGFloat(def.mapY)
                    let rw = CGFloat(def.mapW), rh = CGFloat(def.mapH)

                    if isCaptured {
                        px(rx - 1, ry - 1, rw + 2, rh + 2, .inkRedBright.opacity(0.12 + 0.10 * pulse))
                    } else if isOwned {
                        px(rx - 1, ry - 1, rw + 2, rh + 2, .inkPurple.opacity(0.25 + 0.08 * pulse))
                    }

                    let border: Color = isCaptured ? .inkAmberHi : isOwned ? .inkRedBright : .inkPurple.opacity(0.55)
                    px(rx, ry, rw, rh, border)
                    let base: Color = isCaptured ? .inkRedBright : isOwned ? .inkPurple : Color.inkPanel
                    let lite: Color = isCaptured ? .inkRed : isOwned ? .inkPurple.opacity(0.75) : Color.inkPanelHi
                    if rw > 2 && rh > 2 {
                        for y in 1..<Int(rh - 1) {
                            for x in 1..<Int(rw - 1) {
                                let shade = (x * 5 + y * 11 + def.mapX * 3) % 6
                                px(rx + CGFloat(x), ry + CGFloat(y), 1, 1, shade == 0 ? lite : base)
                            }
                        }
                    } else {
                        px(rx + 1, ry + 1, max(1, rw - 2), max(1, rh - 2), base)
                    }

                    if isOwned {
                        // Флаг секты
                        let poleX = rx + 1
                        let poleTop = max(ry - 1.5, 0)
                        px(poleX, poleTop, 1, ry - poleTop + 2, bone)
                        px(poleX + 1, poleTop, 2, 1, isCaptured ? .inkAmberHi : .inkRedBright)
                        px(poleX + 1, poleTop + 1, 1, 1, .inkRed)
                    }

                    // Значок щита у защищённых странами от соперника
                    if guarded.contains(def.id) {
                        let sx = max(0, min(cols - 3, rx + rw - 3))
                        let sy = max(0, ry - 2)
                        px(sx, sy, 3, 1, bone)
                        px(sx, sy + 1, 3, 1, .inkAmberHi)
                        px(sx + 0.5, sy + 2, 2, 1, .inkAmberHi)
                        px(sx + 1, sy + 3, 1, 1, .inkAmberHi)
                    }
                }
            }
        }
        .aspectRatio(CGFloat(WorldMapLayout.cols) / CGFloat(WorldMapLayout.rows), contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.inkPurple.opacity(0.6), lineWidth: 2))
    }
}

// MARK: - Мини-шкала сфер страны

struct SphereMiniBars: View {
    @EnvironmentObject private var game: GameState
    let countryID: String

    var body: some View {
        HStack(spacing: 3) {
            ForEach(SphereID.allCases) { sphere in
                let value = game.sphereSegments(countryID, sphere)
                RoundedRectangle(cornerRadius: 1)
                    .fill(value >= SphereID.segments ? Color.inkRedBright
                          : value > 0 ? Color.inkAmber.opacity(0.85)
                          : Color.inkPurple.opacity(0.35))
                    .frame(width: 16, height: 4)
            }
        }
    }
}

// MARK: - Строка страны

struct CountryRow: View {
    @EnvironmentObject private var game: GameState
    let def: CountryDef
    var onOpen: () -> Void = {}

    @State private var flash = false

    private var owned: Bool { game.countryOwned(def.id) }
    private var captured: Bool { game.isCountryCaptured(def.id) }
    private var cost: Double { game.countryCost(def) }
    private var affordable: Bool { game.influence >= cost }

    var body: some View {
        HStack(spacing: 12) {
            PixelIconBox(symbol: def.symbol,
                         tint: captured ? .inkAmberHi : owned ? .inkRedBright : .inkAmber.opacity(0.7),
                         size: 46)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(def.name)
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    if captured {
                        PixelBadge(text: "ПОД ПАКТОМ", color: .inkAmberHi)
                    } else if owned {
                        PixelBadge(text: "ПОД НАЧАЛОМ", color: .inkRedBright)
                    }
                }
                Text(def.desc)
                    .font(.pixel(10))
                    .foregroundColor(.inkDim)
                if owned {
                    HStack(spacing: 6) {
                        SphereMiniBars(countryID: def.id)
                        Text("\(Int(game.countrySpherePercent(def.id).rounded()))% · филиалов \(game.branchCount(def.id))/\(def.cities.count)")
                            .font(.pixel(9))
                            .foregroundColor(.inkDim)
                    }
                    Text("Доход страны: +\(Fmt.rate(game.countryIncome(def))) /с")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                } else {
                    Text("Войти: \(Fmt.n(cost)) влияния")
                        .font(.pixel(10))
                        .foregroundColor(affordable ? .inkAmberHi : .inkDim)
                }
            }
            Spacer(minLength: 4)
            if owned {
                Image(systemName: captured ? "crown.fill" : "chevron.right")
                    .font(.pixel(14))
                    .foregroundColor(captured ? .inkAmberHi : .inkDim)
            } else {
                PixelBuyButton(title: "ОБРАТИТЬ", caption: Fmt.n(cost), affordable: affordable) {
                    if game.buyCountry(def.id) { pulseFlash() }
                }
            }
        }
        .padding(10)
        .background(Color.inkPanel)
        .cornerRadius(UIStyle.smallRadius)
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(captured ? Color.inkAmber.opacity(0.9)
                        : owned ? Color.inkRed.opacity(0.75)
                        : affordable ? Color.inkRed.opacity(0.9)
                        : Color.inkPurple.opacity(0.45), lineWidth: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.inkRedBright.opacity(flash ? 0.30 : 0))
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .animation(.easeInOut(duration: 0.3), value: flash)
        .onTapGesture {
            if owned { onOpen() }
        }
    }

    private func pulseFlash() {
        withAnimation(.easeOut(duration: 0.25)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.35)) { flash = false }
        }
    }
}

// MARK: - Экран «Мир»

struct WorldView: View {
    @EnvironmentObject private var game: GameState
    @State private var selectedCountry: CountryDef?
    @State private var showMediaStars = false
    @State private var showFinale = false
    @State private var showCathedrals = false
    @State private var showPilgrimage = false
    @State private var showPactPowers = false
    @State private var showMissions = false

    private var capturedIDs: Set<String> {
        Set(game.ownedCountries.filter { game.isCountryCaptured($0) })
    }

    private var guardedIDs: Set<String> {
        Set(game.ownedCountries.filter { game.isCountryProtectedByGuards($0) })
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar()
            ScrollView {
                VStack(spacing: 12) {
                    SectionHeader(title: "КАРТА МИРА",
                                  subtitle: "13 реальных стран. Обращай страны через сферы влияния: улицу, веру, СМИ, бизнес, власть и звёзд.")
                    WorldMapArt(owned: game.ownedCountries, captured: capturedIDs, guarded: guardedIDs)
                        .frame(maxWidth: .infinity)
                    worldEraPanel
                    summaryPanel
                    worldSpheresPanel
                    pactPowersButton
                    missionsButton
                    mediaStarsButton
                    cathedralsButton
                    if game.pilgrimageUnlocked {
                        pilgrimageButton
                    }
                    if game.finaleUnlocked {
                        finaleBanner
                    }
                    molvaSection
                    HStack(spacing: 8) {
                        Rectangle().fill(Color.inkPurple.opacity(0.65)).frame(height: 2)
                        Text("СТРАНЫ")
                            .font(.pixel(11, weight: .heavy))
                            .tracking(3)
                            .foregroundColor(.inkDim)
                        Rectangle().fill(Color.inkPurple.opacity(0.65)).frame(height: 2)
                    }
                    .padding(.top, 4)
                    ForEach(CountryDef.all) { def in
                        CountryRow(def: def) {
                            selectedCountry = def
                        }
                    }
                }
                .padding(14)
            }
        }
        .sheet(item: $selectedCountry) { country in
            CountryDetailView(country: country)
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showMediaStars) {
            MediaStarsView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showCathedrals) {
            CathedralsView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showPilgrimage) {
            PilgrimageView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showPactPowers) {
            PactPowersView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showMissions) {
            MissionsView()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showFinale) {
            FinaleView()
        }
    }

    private var worldEraPanel: some View {
        let era = game.worldEra
        return VStack(spacing: 6) {
            HStack(spacing: 10) {
                PixelIconBox(symbol: era.symbol, tint: era.tint, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(era.name.uppercased())
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text(era.desc)
                        .font(.pixel(9))
                        .foregroundColor(.inkDim)
                    Text("Смена эпохи через: \(Fmt.duration(game.worldEraSecondsRemaining))")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmber)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(12)
        .pixelPanel(border: era.tint.opacity(0.7))
    }

    private var pactPowersButton: some View {
        Button {
            showPactPowers = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "bolt.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("СИЛЫ ПАКТА")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Молния, чума, золотой дождь, благословение и огненный столп — чудеса над миром")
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
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.7), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var missionsButton: some View {
        Button {
            showMissions = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "paperplane.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("МИССИИ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("В пути: \(game.missions.count) из \(MissionRule.maxActive) · скидок получено: \(game.missionCompletedCountries.count)")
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
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.7), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var summaryPanel: some View {
        VStack(spacing: 9) {
            StatRow(label: "Стран под началом", value: "\(game.countryCount) из \(CountryDef.all.count)")
            StatRow(label: "Полностью под Пактом", value: "\(game.capturedCountryCount) из \(CountryDef.all.count)",
                    valueColor: game.capturedCountryCount > 0 ? .inkAmberHi : .inkBone)
            StatRow(label: "Сфер под контролем", value: "\(game.controlledSphereCount) из \(CountryDef.all.count * SphereID.allCases.count)")
            Divider().background(Color.inkPurple.opacity(0.5))
            StatRow(label: "Доход стран", value: "+\(Fmt.rate(game.countryIncomePerSecond)) /с", valueColor: .inkAmberHi)
            StatRow(label: "Общий доход секты", value: "+\(Fmt.rate(game.incomePerSecond)) /с", valueColor: .inkAmberHi)
            Divider().background(Color.inkPurple.opacity(0.5))
            StatRow(label: "Главный соперник", value: "\(game.rivalName) · \(Fmt.n(game.rivalInfluence))")
            Text("Атаки на чужие секты — во вкладке «Рейды».")
                .font(.pixel(9))
                .foregroundColor(.inkDim.opacity(0.8))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .pixelPanel()
    }

    private var worldSpheresPanel: some View {
        VStack(spacing: 8) {
            Text("ЗАХВАТ МИРА ПО СФЕРАМ")
                .font(.pixel(10, weight: .heavy))
                .foregroundColor(.inkDim)
            ForEach(SphereDef.all) { sphere in
                let avg = game.sphereWorldAverage(sphere.id)
                HStack(spacing: 8) {
                    Image(systemName: sphere.symbol)
                        .font(.pixel(10))
                        .foregroundColor(.inkAmber)
                        .frame(width: 18)
                    Text(sphere.name)
                        .font(.pixel(10))
                        .foregroundColor(.inkBone)
                        .frame(width: 58, alignment: .leading)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2).fill(Color.inkPurple.opacity(0.3))
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.inkRedBright)
                                .frame(width: max(2, geo.size.width * CGFloat(avg / 100)))
                        }
                    }
                    .frame(height: 8)
                    Text("\(Int(avg.rounded()))%")
                        .font(.pixel(9, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                        .frame(width: 34, alignment: .trailing)
                }
            }
        }
        .padding(12)
        .pixelPanel(border: .inkAmber.opacity(0.5))
    }

    private var mediaStarsButton: some View {
        Button {
            showMediaStars = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "tv.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("СМИ И ЗВЁЗДЫ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Охват \(Fmt.n(game.mediaReach)) · бонус ×\(Fmt.rate(game.mediaBoost)) · звёзд: \(game.starsTotalLevels)")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.pixel(12))
                    .foregroundColor(.inkDim)
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.7), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var cathedralsButton: some View {
        Button {
            showCathedrals = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "building.columns.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("СОБОРЫ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Возведено соборов: \(game.cathedralBuiltCount) из \(CathedralDef.all.count) · открываются в обращённых странах")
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
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.7), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var pilgrimageButton: some View {
        Button {
            showPilgrimage = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "figure.walk", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ПАЛОМНИЧЕСТВО")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkBone)
                    Text("Маршруты между соборами · идут сейчас: \(game.pilgrimages.count)")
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
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.7), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    private var finaleBanner: some View {
        Button {
            showFinale = true
        } label: {
            HStack(spacing: 12) {
                PixelIconBox(symbol: "crown.fill", tint: .inkAmberHi, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("ЗЕМЛЯ ПОД ПАКТОМ")
                        .font(.pixel(13, weight: .heavy))
                        .foregroundColor(.inkAmberHi)
                    Text("Финал открыт: все страны мира под знаменем секты.")
                        .font(.pixel(10))
                        .foregroundColor(.inkDim)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.pixel(12))
                    .foregroundColor(.inkDim)
            }
            .padding(10)
            .background(Color.inkPanel)
            .cornerRadius(UIStyle.smallRadius)
            .overlay(RoundedRectangle(cornerRadius: UIStyle.smallRadius).stroke(Color.inkAmber.opacity(0.9), lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
    }

    /// Лента «Молва»: последние события мира с иконками.
    private var molvaSection: some View {
        let news = Array(game.chronicle.filter { $0.icon != nil }.prefix(6))
        return VStack(spacing: 10) {
            SectionHeader(title: "МОЛВА")
            if news.isEmpty {
                Text("Мир молчит. Всплески, соперник, рейды и захваты появятся здесь.")
                    .font(.pixel(10))
                    .foregroundColor(.inkDim.opacity(0.85))
                    .multilineTextAlignment(.center)
            } else {
                VStack(spacing: 8) {
                    ForEach(news) { entry in
                        HStack(alignment: .top, spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.inkPurple.opacity(0.55))
                                Image(systemName: entry.icon ?? "megaphone.fill")
                                    .font(.pixel(11))
                                    .foregroundColor(.inkAmberHi)
                            }
                            .frame(width: 26, height: 26)
                            Text(entry.text)
                                .font(.pixel(10))
                                .foregroundColor(.inkBone.opacity(0.9))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(Fmt.logDate(entry.date))
                                .font(.pixel(8))
                                .foregroundColor(.inkDim)
                        }
                    }
                }
                .padding(12)
                .pixelPanel()
            }
        }
    }
}
