import SwiftUI
import Foundation

// MARK: - Пиксельная карта реального мира

struct WorldMapArt: View {
    let owned: Set<String>
    let captured: Set<String>
    let guarded: Set<String>

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { timeline in
            let pulse = 0.5 + 0.5 * sin(timeline.date.timeIntervalSinceReferenceDate * 2.0)
            Canvas { context, size in
                let cols = CGFloat(WorldPixelMap.cols)
                let rows = CGFloat(WorldPixelMap.rows)
                let cell = min(size.width / cols, size.height / rows)
                let ox = (size.width - cell * cols) / 2
                let oy = (size.height - cell * rows) / 2

                context.fill(Path(CGRect(origin: .zero, size: size)),
                             with: .color(Color(red: 0.008, green: 0.007, blue: 0.016)))

                // Редкие звёзды в океане
                for i in 0..<28 {
                    let fx = Double((i * 47 + 13) % 97) / 100.0
                    let fy = Double((i * 71 + 7) % 89) / 100.0
                    let rect = CGRect(x: CGFloat(fx) * size.width,
                                      y: CGFloat(fy) * size.height,
                                      width: 1.2, height: 1.2)
                    context.fill(Path(ellipseIn: rect), with: .color(Color.white.opacity(0.10)))
                }

                context.translateBy(x: ox, y: oy)
                context.scaleBy(x: cell, y: cell)
                let map = WorldPixelMap.prepared
                let ownedIDs = owned
                let capturedIDs = captured
                let guardedIDs = guarded

                // Цветные страны под белыми линиями карты
                for def in CountryDef.all {
                    guard let fill = map.countryFillPaths[def.id] else { continue }
                    if capturedIDs.contains(def.id) {
                        context.fill(fill, with: .color(Color.inkRedBright.opacity(0.32 + 0.16 * pulse)))
                        context.fill(fill, with: .color(Color.inkAmber.opacity(0.08)))
                    } else if ownedIDs.contains(def.id) {
                        context.fill(fill, with: .color(Color.inkPurple.opacity(0.55)))
                    }
                }

                // Белый трафарет границ, как на карте-референсе
                context.fill(map.borderPath, with: .color(Color.white.opacity(0.92)))

                for def in CountryDef.all {
                    guard let outline = map.countryOutlinePaths[def.id] else { continue }
                    if capturedIDs.contains(def.id) {
                        context.fill(outline, with: .color(Color.inkAmberHi.opacity(0.92 + 0.08 * pulse)))
                    } else if ownedIDs.contains(def.id) {
                        context.fill(outline, with: .color(Color.inkAmber.opacity(0.92)))
                    } else {
                        context.fill(outline, with: .color(Color.white.opacity(0.78)))
                    }
                }

                // Метки стран: цели, под началом, под Пактом и стражи
                for def in CountryDef.all {
                    guard let center = WorldPixelMap.center(of: def.id) else { continue }
                    let isOwned = ownedIDs.contains(def.id)
                    let isCaptured = capturedIDs.contains(def.id)
                    if isCaptured {
                        let r = CGRect(x: Double(center.x) - 1.0, y: Double(center.y) - 1.0,
                                       width: 2.0, height: 2.0)
                        context.stroke(Path(ellipseIn: r),
                                       with: .color(Color.inkAmberHi.opacity(0.85 + 0.15 * pulse)),
                                       lineWidth: 0.7)
                    } else if isOwned {
                        let r = CGRect(x: Double(center.x) - 0.9, y: Double(center.y) - 0.9,
                                       width: 1.8, height: 1.8)
                        context.fill(Path(ellipseIn: r), with: .color(Color.inkAmberHi))
                    } else {
                        let r = CGRect(x: Double(center.x) - 0.8, y: Double(center.y) - 0.8,
                                       width: 1.6, height: 1.6)
                        context.fill(Path(ellipseIn: r),
                                     with: .color(Color.inkAmber.opacity(0.45 + 0.35 * pulse)))
                    }
                    if guardedIDs.contains(def.id) {
                        let r = CGRect(x: Double(center.x) - 1.8, y: Double(center.y) - 1.8,
                                       width: 3.6, height: 3.6)
                        context.stroke(Path(r), with: .color(Color.inkAmberHi), lineWidth: 0.5)
                    }
                }
            }
        }
        .aspectRatio(CGFloat(WorldPixelMap.cols) / CGFloat(WorldPixelMap.rows), contentMode: .fit)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: UIStyle.smallRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: UIStyle.smallRadius, style: .continuous)
                .stroke(Color.inkPurple.opacity(0.8), lineWidth: 2)
        )
        .shadow(color: Color.black.opacity(0.5), radius: 10, x: 0, y: 4)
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
    private var affordable: Bool { game.usdt >= cost }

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
                    Text("Доход страны: +\(Fmt.rate(game.countryIncome(def))) USDT/с")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkUsdt)
                    HStack(spacing: 4) {
                        Text("Цена:")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkDim)
                        UsdtPrice(amount: Fmt.n(cost),
                                  amountColor: affordable ? .inkAmberHi : .inkDim,
                                  fontSize: 9)
                        Text("· окупаемость \(game.countryPaybackText(def))")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                } else {
                    Text("Доход: +\(Fmt.rate(game.countryBaseIncome(def))) USDT/с")
                        .font(.pixel(10, weight: .heavy))
                        .foregroundColor(.inkUsdt)
                    HStack(spacing: 4) {
                        Text("Цена:")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkDim)
                        UsdtPrice(amount: Fmt.n(cost),
                                  amountColor: affordable ? .inkAmberHi : .inkDim,
                                  fontSize: 9)
                        Text("· окупаемость \(game.countryPaybackText(def))")
                            .font(.pixel(9, weight: .heavy))
                            .foregroundColor(.inkDim)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                }
            }
            Spacer(minLength: 4)
            if owned {
                Image(systemName: captured ? "crown.fill" : "chevron.right")
                    .font(.pixel(14))
                    .foregroundColor(captured ? .inkAmberHi : .inkDim)
            } else {
                PixelBuyButton(title: "ОБРАТИТЬ", caption: "\(Fmt.n(cost))", affordable: affordable, currency: "USDT") {
                    if game.buyCountry(def.id) { pulseFlash() }
                }
            }
        }
        .padding(10)
        .pixelPanel(border: captured ? Color.inkAmber.opacity(0.9)
                    : owned ? Color.inkRed.opacity(0.75)
                    : affordable ? Color.inkRed.opacity(0.9)
                    : Color.inkPurple.opacity(0.45))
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
                                  subtitle: "13 реальных стран. Белые контуры — границы мира, цветом отмечены страны под началом и под Пактом. Цены стран и операций — в USDT.")
                    WorldMapArt(owned: game.ownedCountries, captured: capturedIDs, guarded: guardedIDs)
                        .frame(maxWidth: .infinity)
                    mapLegend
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
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showMediaStars) {
            MediaStarsView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showCathedrals) {
            CathedralsView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showPilgrimage) {
            PilgrimageView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showPactPowers) {
            PactPowersView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showMissions) {
            MissionsView()
                .uiScaleSheet()
                .presentationBackground(Color.inkBackground)
        }
        .sheet(isPresented: $showFinale) {
            FinaleView()
                .uiScaleSheet()
        }
    }

    private var mapLegend: some View {
        HStack(spacing: 10) {
            mapLegendItem(color: .inkPurple, text: "под началом")
            mapLegendItem(color: .inkRedBright, text: "под Пактом")
            mapLegendItem(color: .inkAmberHi, text: "стражи")
            mapLegendItem(color: .inkAmber.opacity(0.7), text: "цели")
        }
        .frame(maxWidth: .infinity)
    }

    private func mapLegendItem(color: Color, text: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
            Text(text.uppercased())
                .font(.pixel(8, weight: .heavy))
                .foregroundColor(.inkDim)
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
            game.acknowledgeBadge(.worldPactPowers)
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.worldPactPowers))
    }

    private var missionsButton: some View {
        Button {
            game.acknowledgeBadge(.worldMissions)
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.worldMissions))
    }

    private var summaryPanel: some View {
        VStack(spacing: 9) {
            StatRow(label: "Стран под началом", value: "\(game.countryCount) из \(CountryDef.all.count)")
            StatRow(label: "Полностью под Пактом", value: "\(game.capturedCountryCount) из \(CountryDef.all.count)",
                    valueColor: game.capturedCountryCount > 0 ? .inkAmberHi : .inkBone)
            StatRow(label: "Сфер под контролем", value: "\(game.controlledSphereCount) из \(CountryDef.all.count * SphereID.allCases.count)")
            Divider().background(Color.inkPurple.opacity(0.5))
            StatRow(label: "Доход стран", value: "+\(Fmt.rate(game.countryIncomePerSecond)) USDT/с", valueColor: .inkUsdt)
            StatRow(label: "Общий доход секты", value: "+\(Fmt.rate(game.incomePerSecond)) USDT/с", valueColor: .inkUsdt)
            StatRow(label: "USDT на руках", value: Fmt.n(game.usdt), valueColor: .inkUsdt)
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
            Text("Каждая сфера даёт секте свой бонус: +\(Fmt.rate(GameState.sphereSegmentBonus * 100))% за сегмент, филиалы усиливают особую сферу страны.")
                .font(.pixel(9))
                .foregroundColor(.inkDim.opacity(0.85))
                .multilineTextAlignment(.center)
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
            game.acknowledgeBadge(.worldMediaStars)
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.worldMediaStars))
    }

    private var cathedralsButton: some View {
        Button {
            game.acknowledgeBadge(.worldCathedrals)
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.worldCathedrals))
    }

    private var pilgrimageButton: some View {
        Button {
            game.acknowledgeBadge(.worldPilgrimage)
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
            .pixelPanel(border: .inkAmber.opacity(0.65))
            .contentShape(Rectangle())
        }
        .buttonStyle(PixelPressStyle())
        .notifBadge(game.badgeCount(.worldPilgrimage))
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
