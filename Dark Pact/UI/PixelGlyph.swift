import SwiftUI
import UIKit

// MARK: - Пиксельные иконки и тематические мотивы

struct GlyphBitmap {
    let rows: [String]
    var width: Int { rows.map(\.count).max() ?? 0 }
    var height: Int { rows.count }
}

enum PixelGlyphLibrary {
    private static let aliasPairs: [(String, String)] = [
        ("flame.fill", "flame"), ("flame", "flame"), ("flame.circle", "flame"),
        ("flame.circle.fill", "flame"), ("smoke.fill", "flame"), ("flame.curved.fill", "flame"),
        ("flame.curved", "flame"),
        ("skull.fill", "skull"), ("skull", "skull"), ("questionmark", "skull"),
        ("questionmark.circle.fill", "skull"),
        ("crown.fill", "crown"), ("crown", "crown"), ("crown.circle.fill", "crown"),
        ("crown.square.fill", "crown"),
        ("eye.fill", "eye"), ("eye", "eye"), ("eye.slash.fill", "eye"), ("eye.slash", "eye"),
        ("magnifyingglass", "eye"), ("magnifyingglass.circle.fill", "eye"), ("eye.circle.fill", "eye"),
        ("book.fill", "book"), ("book.closed.fill", "book"), ("text.book.closed.fill", "book"),
        ("books.vertical.fill", "book"), ("book", "book"), ("book.closed", "book"),
        ("text.book.closed", "book"), ("books.vertical", "book"),
        ("drop.fill", "drop"), ("drop.triangle.fill", "drop"), ("drop.circle.fill", "drop"),
        ("drop.halffull", "drop"), ("drop", "drop"), ("heart.fill", "drop"),
        ("heart.circle.fill", "drop"), ("water.waves", "drop"), ("cloud.rain.fill", "drop"),
        ("shield.fill", "shield"), ("lock.shield.fill", "shield"),
        ("shield.lefthalf.filled", "shield"), ("shield.checkered", "shield"),
        ("shield.slash.fill", "shield"),
        ("lock.fill", "lock"), ("lock", "lock"), ("lock.open.fill", "lock"),
        ("lock.rotation", "lock"), ("lock.slash.fill", "lock"), ("lock.circle.fill", "lock"),
        ("key.fill", "lock"), ("key", "lock"), ("key.horizontal.fill", "lock"),
        ("building.columns.fill", "church"), ("building.columns", "church"),
        ("building.columns.circle.fill", "church"), ("building.2.fill", "church"),
        ("building.2", "church"), ("building", "church"), ("house.fill", "church"),
        ("house", "church"), ("cross.case.fill", "church"),
        ("checkmark.seal.fill", "seal"), ("seal.fill", "seal"), ("seal", "seal"),
        ("checkmark.seal", "seal"), ("xmark.seal.fill", "seal"), ("rosette", "seal"),
        ("medal.fill", "seal"), ("checkmark.circle.fill", "seal"),
        ("circle.circle.fill", "pentagram"), ("circle.dashed", "pentagram"),
        ("circle.hexagongrid.fill", "pentagram"), ("circle.hexagonpath.fill", "pentagram"),
        ("circle.hexagonpath", "pentagram"), ("circle", "pentagram"), ("circle.fill", "pentagram"),
        ("arrow.triangle.2.circlepath", "pentagram"), ("sparkles", "pentagram"),
        ("sparkle", "pentagram"), ("sparkle.circle.fill", "pentagram"),
        ("sparkles.rectangle.stack.fill", "pentagram"), ("sparkles.square.fill", "pentagram"),
        ("wand.and.stars", "pentagram"), ("wand.and.sparkles", "pentagram"),
        ("circle.grid.cross.fill", "pentagram"), ("circle.grid.2x2.fill", "pentagram"),
        ("person.fill", "cultist"), ("person", "cultist"), ("person.crop.circle.fill", "cultist"),
        ("person.crop.circle", "cultist"), ("person.crop.circle.badge.checkmark", "cultist"),
        ("person.2.fill", "cultist"), ("person.2", "cultist"), ("person.3.fill", "cultist"),
        ("person.3", "cultist"), ("person.wave.2.fill", "cultist"), ("person.wave.2", "cultist"),
        ("figure.walk", "cultist"), ("figure.run", "cultist"), ("person.fill.xmark", "cultist"),
        ("figure.stand", "cultist"), ("figure.wave", "cultist"),
        ("person.3.sequence.fill", "cultist"), ("person.3.sequence", "cultist"),
        ("person.badge.plus", "cultist"), ("person.badge.minus", "cultist"),
        ("person.crop.rectangle.fill", "cultist"), ("person.crop.square.fill", "cultist"),
        ("person.2.circle.fill", "cultist"), ("person.crop.circle.badge.plus", "cultist"),
        ("person.crop.circle.badge.minus", "cultist"),
        ("moon.fill", "moon"), ("moon.stars.fill", "moon"), ("moon", "moon"),
        ("moon.zzz.fill", "moon"), ("moon.haze.fill", "moon"), ("moon.haze", "moon"),
        ("moon.circle.fill", "moon"), ("cloud.fog.fill", "moon"), ("cloud", "moon"),
        ("wind", "moon"), ("tornado", "moon"),
        ("sun.max.fill", "sun"), ("sun.haze.fill", "sun"), ("sunrise.fill", "sun"),
        ("sun.max", "sun"), ("sunrise", "sun"), ("sun.horizon.fill", "sun"),
        ("sun.horizon", "sun"), ("sunset.fill", "sun"), ("sun.max.circle.fill", "sun"),
        ("leaf.fill", "leaf"), ("leaf.circle.fill", "leaf"),
        ("snowflake", "snowflake"), ("snowflake.circle.fill", "snowflake"),
        ("bolt.fill", "bolt"), ("bolt", "bolt"), ("bolt.horizontal.fill", "bolt"),
        ("cloud.bolt.fill", "bolt"), ("cloud.bolt.rain.fill", "bolt"),
        ("minus.circle.fill", "bolt"), ("exclamationmark.triangle.fill", "bolt"),
        ("exclamationmark.triangle", "bolt"),
        ("dollarsign.circle.fill", "coin"), ("dollarsign.circle", "coin"),
        ("dollarsign.square.fill", "coin"), ("banknote.fill", "coin"), ("banknote", "coin"),
        ("percent", "coin"), ("bag.fill", "coin"), ("bag", "coin"),
        ("creditcard.fill", "coin"), ("creditcard", "coin"),
        ("map.fill", "globe"), ("globe", "globe"), ("globe.europe.africa.fill", "globe"),
        ("hammer", "hammer"), ("hammer.fill", "hammer"),
        ("scroll.fill", "scroll"), ("scroll", "scroll"), ("doc.text.fill", "scroll"),
        ("newspaper.fill", "scroll"), ("play.rectangle.fill", "scroll"), ("video.fill", "scroll"),
        ("tv.fill", "scroll"), ("radio.fill", "scroll"),
        ("antenna.radiowaves.left.and.right", "scroll"),
        ("exclamationmark.bubble.fill", "scroll"), ("quote.bubble.fill", "scroll"),
        ("bubble.left.and.bubble.right.fill", "scroll"),
        ("envelope.fill", "envelope"), ("envelope", "envelope"), ("phone.fill", "envelope"),
        ("iphone", "envelope"),
        ("shippingbox.fill", "altar"), ("shippingbox", "altar"),
        ("shippingbox.and.arrow.backward.fill", "altar"), ("archivebox.fill", "altar"),
        ("cart.fill", "altar"), ("cart", "altar"), ("square.grid.2x2.fill", "altar"),
        ("ellipsis.circle.fill", "altar"), ("gift.fill", "altar"), ("gift", "altar"),
        ("cup.and.saucer.fill", "chalice"), ("trophy.fill", "chalice"),
        ("star.fill", "star"), ("star", "star"), ("star.circle.fill", "star"),
        ("star.circle", "star"), ("star.square.fill", "star"), ("diamond.fill", "star"),
        ("diamond", "star"), ("arrow.up.circle.fill", "star"), ("arrow.down.circle.fill", "star"),
        ("plus.circle.fill", "star"),
        ("infinity", "infinity"),
        ("link", "chain"), ("link.circle.fill", "chain"), ("link.badge.plus", "chain"),
        ("hand.tap.fill", "hands"), ("hand.raised.fill", "hands"),
        ("flag.fill", "banner"), ("flag", "banner"), ("flag.checkered", "banner"),
        ("bookmark.fill", "banner"), ("bookmark", "banner"), ("tshirt.fill", "banner"),
        ("tag.fill", "banner"), ("tag", "banner"), ("mouth.fill", "cauldron"), ("smoke", "cauldron"),
        ("moon.fill", "moon"),
    ]

    private static let aliases: [String: String] = Dictionary(aliasPairs) { _, new in new }

    private static let bitmaps: [String: GlyphBitmap] = [
        "flame": GlyphBitmap(rows: [
            "....#....",
            "...##a...",
            "..#o##a..",
            ".#oo###..",
            ".#o####r.",
            "#oo####r.",
            "#o#####r.",
            ".#####rr.",
            "..###rr..",
        ]),
        "skull": GlyphBitmap(rows: [
            "..#####..",
            ".#######.",
            ".#xx#xx#.",
            ".#xx#xx#.",
            ".###x###.",
            "..#####..",
            "..#x#x#..",
            "..#.#.#..",
            ".........",
        ]),
        "hornedSkull": GlyphBitmap(rows: [
            "#.........#",
            "##.......##",
            ".##.....##.",
            "..#######..",
            ".#########.",
            ".#xx###xx#.",
            ".#xx#o#xx#.",
            ".###ooo###.",
            "..#######..",
            "...##.##...",
            "....#.#....",
        ]),
        "crown": GlyphBitmap(rows: [
            "#...#...#",
            "#...#...#",
            "##..#..##",
            "###.#.###",
            "#########",
            "#a#####a#",
            "#########",
            ".#######.",
            ".........",
        ]),
        "eye": GlyphBitmap(rows: [
            "...#####...",
            ".##.....##.",
            "#...aaa...#",
            "#..aa#aa..#",
            "#..aa#aa..#",
            "#...aaa...#",
            ".##.....##.",
            "...#####...",
            "...........",
        ]),
        "book": GlyphBitmap(rows: [
            ".#######.",
            "#oooooo##",
            "#o#####o#",
            "#o#aaa#o#",
            "#o#####o#",
            "#o#####o#",
            "#oooooo##",
            ".#######.",
            "....r....",
        ]),
        "dagger": GlyphBitmap(rows: [
            "....#....",
            "....#....",
            "....#....",
            "...###...",
            "...###...",
            "...###...",
            "....#....",
            "....r....",
            "....r....",
            "...rrr...",
            "....r....",
        ]),
        "cultist": GlyphBitmap(rows: [
            "...###...",
            "..#####..",
            "..#+++#..",
            "..#+#+#..",
            "..#####..",
            ".#######.",
            "##oo#oo##",
            "#o##r##o#",
            "#o#####o#",
            ".#######.",
            "..##.##..",
        ]),
        "chalice": GlyphBitmap(rows: [
            "#########",
            "#ooooooo#",
            ".#ooooo#.",
            "..#####..",
            "....#....",
            "....#....",
            "...###...",
            "..#####..",
            ".........",
        ]),
        "altar": GlyphBitmap(rows: [
            "..r.r.r..",
            ".#######.",
            "#ooooooo#",
            "#########",
            "#a#a#a#a#",
            "#########",
            "#.......#",
            "#########",
            ".........",
        ]),
        "chain": GlyphBitmap(rows: [
            "......###",
            ".....##o#",
            "....##o#.",
            "...##o#..",
            "..#o##...",
            ".#o##....",
            "#o##.....",
            "###......",
            ".........",
        ]),
        "drop": GlyphBitmap(rows: [
            "....#....",
            "...#o#...",
            "...#o#...",
            "..##o##..",
            ".##oo###.",
            "#ooo####.",
            "#o######.",
            ".#######.",
            "..#####..",
        ]),
        "church": GlyphBitmap(rows: [
            "....#....",
            "...###...",
            "..#.#.#..",
            ".#######.",
            "##ooooo##",
            "#o##r##o#",
            "#o##r##o#",
            "#########",
            "#########",
        ]),
        "banner": GlyphBitmap(rows: [
            "...###...",
            "..#o#o#..",
            "..#o#o#..",
            "..#o#o#..",
            "..#aaa#..",
            "..#o#o#..",
            "..#####..",
            "...#.#...",
            "...#.#...",
            "..##.##..",
            ".........",
        ]),
        "gate": GlyphBitmap(rows: [
            "..#####..",
            ".##...##.",
            "##..#..##",
            "#...#...#",
            "#...#...#",
            "#...#...#",
            "#..#a#..#",
            "#########",
            "#########",
        ]),
        "cauldron": GlyphBitmap(rows: [
            "..#.#.#..",
            ".#######.",
            "#ooooooo#",
            "#o#a#a#o#",
            "##aaaaa##",
            ".#######.",
            "..#.#.#..",
            ".#######.",
            ".........",
        ]),
        "hands": GlyphBitmap(rows: [
            "#.......#",
            "##.....##",
            "#o#...#o#",
            "#o#...#o#",
            "#oo###oo#",
            "#ooooooo#",
            ".#######.",
            "..#####..",
            ".........",
        ]),
        "coin": GlyphBitmap(rows: [
            "....#....",
            "..#####..",
            ".#..#..#.",
            "#...#....",
            "..#####..",
            "....#...#",
            ".#..#..#.",
            "..#####..",
            "....#....",
        ]),
        "globe": GlyphBitmap(rows: [
            "..#####..",
            ".##o#oo#.",
            "#o#o#o#o#",
            "#oo#oo#o#",
            "#o#o#o#o#",
            "#oo#oo#o#",
            ".##o#oo#.",
            "..#####..",
            ".........",
        ]),
        "hammer": GlyphBitmap(rows: [
            ".#######.",
            "#ooooooo#",
            "##.....##",
            "..##.##..",
            "...###...",
            "....#....",
            "....#....",
            "....#....",
            ".........",
        ]),
        "shield": GlyphBitmap(rows: [
            "#########",
            "#########",
            "##ooooo##",
            "##o###o##",
            ".##ooo##.",
            ".##ooo##.",
            "..#####..",
            "...###...",
            "....#....",
        ]),
        "lock": GlyphBitmap(rows: [
            "..#####..",
            ".##...##.",
            ".#.....#.",
            "#########",
            "#ooooooo#",
            "#ooo#ooo#",
            "#ooo#ooo#",
            "#########",
            ".........",
        ]),
        "moon": GlyphBitmap(rows: [
            "...####..",
            "..#ooo#..",
            ".#oo##...",
            "#ooo#....",
            "#ooo#....",
            "#ooo#....",
            ".#oo##...",
            "..#ooo#..",
            "...####..",
        ]),
        "sun": GlyphBitmap(rows: [
            "....#....",
            ".#..#..#.",
            "..#####..",
            ".##ooo##.",
            "#oo#a#oo#",
            ".##ooo##.",
            "..#####..",
            ".#..#..#.",
            "....#....",
        ]),
        "leaf": GlyphBitmap(rows: [
            "......###",
            "....##o##",
            "...##oo#.",
            "..##oo#..",
            ".##oo#...",
            "##oo#....",
            "#oo#.....",
            "##.......",
            "#........",
        ]),
        "snowflake": GlyphBitmap(rows: [
            "....#....",
            ".#..#..#.",
            "..#.#.#..",
            "...#.#...",
            "####a####",
            "...#.#...",
            "..#.#.#..",
            ".#..#..#.",
            "....#....",
        ]),
        "bolt": GlyphBitmap(rows: [
            "....###..",
            "...###...",
            "..###....",
            ".#######.",
            "....###..",
            "...###...",
            "..###....",
            ".###.....",
            "##.......",
        ]),
        "scroll": GlyphBitmap(rows: [
            ".#######.",
            "#o#aaa#o#",
            "#o#####o#",
            "#o#aaa#o#",
            "#o#####o#",
            "#o#aaa#o#",
            "#o#####o#",
            ".#######.",
            ".........",
        ]),
        "envelope": GlyphBitmap(rows: [
            "#########",
            "##ooooo##",
            "#o##o##o#",
            "#oo###oo#",
            "#o#####o#",
            "#ooooooo#",
            "#########",
            ".........",
            ".........",
        ]),
        "star": GlyphBitmap(rows: [
            "....#....",
            "...###...",
            "#########",
            ".#######.",
            "..#####..",
            ".###.###.",
            "###...###",
            "#.......#",
            ".........",
        ]),
        "infinity": GlyphBitmap(rows: [
            "..##...##..",
            ".#oo#.#oo#.",
            "#o#o#o#o#o#",
            "#o##o#o##o#",
            "#o#o#o#o#o#",
            ".#oo#.#oo#.",
            "..##...##..",
            "...........",
            "...........",
        ]),
        "serpent": GlyphBitmap(rows: [
            "...####..",
            "..#ooo#..",
            ".#o##o#..",
            ".#o#.#o#.",
            "..#o##o#.",
            "...#oo#..",
            "..#o##...",
            ".#o#.....",
            ".##......",
        ]),
    ]

    static func canonical(_ symbol: String) -> String? {
        if bitmaps[symbol] != nil { return symbol }
        return aliases[symbol]
    }

    static func bitmap(for symbol: String) -> GlyphBitmap? {
        guard let key = canonical(symbol) else { return nil }
        // Символ-пентаграмма и производные иконки подменяются клеймом активной темы:
        // так иконки визуально меняются вместе с оформлением.
        if key == "pentagram" {
            return motif(for: ThemeManager.currentTheme) ?? pentagramBitmap()
        }
        return bitmaps[key]
    }

    /// Мотив темы для фонового клейма на иконках.
    static func motif(for theme: GameTheme) -> GlyphBitmap? {
        switch theme {
        case .crimsonPact: return pentagramBitmap()
        case .ashBone: return bitmaps["hornedSkull"]
        case .venomSilk: return bitmaps["serpent"]
        case .frostObelisk: return bitmaps["snowflake"]
        case .goldenHorde: return bitmaps["crown"]
        case .bloodMoon: return bitmaps["moon"]
        case .emberForge: return bitmaps["flame"]
        case .abyssVoid: return bitmaps["eye"]
        case .plagueGarden: return bitmaps["leaf"]
        case .sunkenTemple: return bitmaps["drop"]
        }
    }

    private static let pentagramCache: GlyphBitmap = {
        let n = 11
        var grid = Array(repeating: Array(repeating: Character("."), count: n), count: n)
        let cx = 5.0, cy = 5.0, r = 4.5
        func plot(_ x: Double, _ y: Double) {
            let ix = Int(x.rounded()), iy = Int(y.rounded())
            if ix >= 0, ix < n, iy >= 0, iy < n { grid[iy][ix] = "#" }
        }
        for i in 0..<140 {
            let a = Double(i) / 140.0 * Double.pi * 2.0
            plot(cx + cos(a) * r, cy + sin(a) * r)
        }
        var pts: [(Double, Double)] = []
        for i in 0..<5 {
            let a = -Double.pi / 2.0 + Double(i) * 4.0 * Double.pi / 5.0
            pts.append((cx + cos(a) * r, cy + sin(a) * r))
        }
        for i in 0..<5 {
            let a = pts[i], b = pts[(i + 1) % 5]
            for s in 0...48 {
                let k = Double(s) / 48.0
                plot(a.0 + (b.0 - a.0) * k, a.1 + (b.1 - a.1) * k)
            }
        }
        return GlyphBitmap(rows: grid.map { String($0) })
    }()

    private static func pentagramBitmap() -> GlyphBitmap { pentagramCache }

    private static let imageCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 400
        cache.totalCostLimit = 16 * 1024 * 1024
        return cache
    }()

    /// Растеризует глиф один раз в UIImage и кладёт в кеш:
    /// повторные отрисовки идут одним слоем без сотен прямоугольников на кадр.
    static func cachedImage(_ bitmap: GlyphBitmap, cacheKey: String, size: CGFloat,
                            tint: Color, opacity: Double = 1) -> UIImage? {
        let scale = UIScreen.main.scale
        let pixelSize = max(1, Int((size * scale).rounded()))
        let key = "\(cacheKey)|\(pixelSize)|\(ThemeManager.currentTheme.rawValue)|\(ThemeManager.style.rawValue)|\(tint)|\(opacity)" as NSString
        if let cached = imageCache.object(forKey: key) { return cached }
        let cols = bitmap.width
        let rows = bitmap.height
        guard cols > 0, rows > 0 else { return nil }
        let cellPx = max(1, Int(floor(Double(pixelSize) / Double(max(cols, rows)))))
        let gridW = CGFloat(cols * cellPx)
        let gridH = CGFloat(rows * cellPx)
        let ox = (CGFloat(pixelSize) - gridW) / 2
        let oy = (CGFloat(pixelSize) - gridH) / 2
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: pixelSize, height: pixelSize),
                                               format: format)
        let palette = ThemeManager.current
        let image = renderer.image { context in
            let cg = context.cgContext
            for (y, row) in bitmap.rows.enumerated() {
                for (x, ch) in row.enumerated() {
                    let color: Color?
                    switch ch {
                    case "#": color = tint
                    case "o": color = tint.opacity(0.55)
                    case "+": color = palette.bone.opacity(0.9)
                    case "r": color = palette.redBright
                    case "a": color = palette.amberHi
                    case "x": color = Color.black.opacity(0.75)
                    case "b": color = palette.bone
                    default: color = nil
                    }
                    guard let color else { continue }
                    UIColor(color.opacity(opacity)).setFill()
                    cg.fill(CGRect(x: ox + CGFloat(x * cellPx),
                                   y: oy + CGFloat(y * cellPx),
                                   width: CGFloat(cellPx),
                                   height: CGFloat(cellPx)))
                }
            }
        }
        imageCache.setObject(image, forKey: key, cost: pixelSize * pixelSize * 4)
        return image
    }

    static func draw(_ bitmap: GlyphBitmap, in context: inout GraphicsContext,
                     size: CGSize, tint: Color, opacity: Double = 1) {
        let cols = bitmap.width
        let rows = bitmap.height
        guard cols > 0, rows > 0, size.width > 0, size.height > 0 else { return }
        let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
        let ox = (size.width - cell * CGFloat(cols)) / 2
        let oy = (size.height - cell * CGFloat(rows)) / 2
        let palette = ThemeManager.current
        for (y, row) in bitmap.rows.enumerated() {
            for (x, ch) in row.enumerated() {
                let color: Color?
                switch ch {
                case "#": color = tint
                case "o": color = tint.opacity(0.55)
                case "+": color = palette.bone.opacity(0.9)
                case "r": color = palette.redBright
                case "a": color = palette.amberHi
                case "x": color = Color.black.opacity(0.75)
                case "b": color = palette.bone
                default: color = nil
                }
                guard let color else { continue }
                let rect = CGRect(x: ox + CGFloat(x) * cell + 0.2,
                                  y: oy + CGFloat(y) * cell + 0.2,
                                  width: cell - 0.4,
                                  height: cell - 0.4)
                context.fill(Path(rect), with: .color(color.opacity(opacity)))
            }
        }
    }
}

/// Пиксельная иконка; если для SF-символа нет пиксельного аналога — обычный SF-символ.
struct PixelGlyph: View {
    let symbol: String
    var tint: Color = .inkAmber
    var size: CGFloat = 18

    var body: some View {
        if let bitmap = PixelGlyphLibrary.bitmap(for: symbol),
           let image = PixelGlyphLibrary.cachedImage(bitmap, cacheKey: "g:\(symbol)",
                                                     size: size, tint: tint) {
            Image(uiImage: image)
                .interpolation(.none)
                .resizable()
                .frame(width: size, height: size)
        } else if let bitmap = PixelGlyphLibrary.bitmap(for: symbol) {
            Canvas { context, canvasSize in
                PixelGlyphLibrary.draw(bitmap, in: &context, size: canvasSize, tint: tint)
            }
            .frame(width: size, height: size)
        } else {
            Image(systemName: symbol)
                .resizable()
                .scaledToFit()
                .symbolRenderingMode(.monochrome)
                .foregroundColor(tint)
                .frame(width: size, height: size)
        }
    }
}

/// Клеймо текущей темы: пентаграмма, рогатый череп, змей, кристалл, корона и т.д.
struct ThemeMotifMark: View {
    var tint: Color = .inkAmber
    var opacity: Double = 0.2
    var theme: GameTheme? = nil

    var body: some View {
        let resolved = theme ?? ThemeManager.currentTheme
        if let motif = PixelGlyphLibrary.motif(for: resolved) {
            GeometryReader { geo in
                let side = max(1, min(geo.size.width, geo.size.height))
                if let image = PixelGlyphLibrary.cachedImage(motif,
                                                             cacheKey: "m:\(resolved.rawValue)",
                                                             size: side, tint: tint,
                                                             opacity: opacity) {
                    Image(uiImage: image)
                        .interpolation(.none)
                        .resizable()
                        .frame(width: geo.size.width, height: geo.size.height)
                } else {
                    Canvas { context, canvasSize in
                        PixelGlyphLibrary.draw(motif, in: &context, size: canvasSize,
                                               tint: tint, opacity: opacity)
                    }
                }
            }
        }
    }
}
