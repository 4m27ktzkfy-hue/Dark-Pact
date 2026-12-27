import SwiftUI

// MARK: - Пиксельная карта мира в стиле трафарета

/// Полигоны в координатах долготы и широты, растрируемые в пиксельную сетку.
/// Внешне повторяют чёрно-белую пиксельную карту мира: белые контуры
/// побережий и границ на чёрном фоне, а крупнейшие державы подсвечиваются контурами,
/// остальные страны — метками в координатах их столиц.
enum WorldPixelMap {
    struct Point {
        let lon: Double
        let lat: Double
    }

    struct Cell: Hashable {
        let x: Int
        let y: Int
    }

    static let cols = 128
    static let rows = 64
    private static let maxLat = 78.0
    private static let minLat = -56.0

    // MARK: Проекция

    private static func cell(lon: Double, lat: Double) -> Cell {
        let fx = (lon + 180.0) / 360.0 * Double(cols)
        let fy = (maxLat - lat) / (maxLat - minLat) * Double(rows)
        return Cell(x: max(0, min(cols - 1, Int(fx.rounded()))),
                    y: max(0, min(rows - 1, Int(fy.rounded()))))
    }

    private static func cellCenter(_ cell: Cell) -> (lon: Double, lat: Double) {
        let lon = -180.0 + (Double(cell.x) + 0.5) / Double(cols) * 360.0
        let lat = maxLat - (Double(cell.y) + 0.5) / Double(rows) * (maxLat - minLat)
        return (lon, lat)
    }

    private static func p(_ lon: Double, _ lat: Double) -> Point {
        Point(lon: lon, lat: lat)
    }

    // MARK: Линии

    private static func lineCells(from a: Cell, to b: Cell) -> [Cell] {
        var result: [Cell] = []
        var x0 = a.x, y0 = a.y
        let x1 = b.x, y1 = b.y
        let dx = abs(x1 - x0), sx = x0 < x1 ? 1 : -1
        let dy = -abs(y1 - y0), sy = y0 < y1 ? 1 : -1
        var err = dx + dy
        while true {
            if x0 >= 0, x0 < cols, y0 >= 0, y0 < rows {
                result.append(Cell(x: x0, y: y0))
            }
            if x0 == x1 && y0 == y1 { break }
            let e2 = 2 * err
            if e2 >= dy {
                err += dy
                x0 += sx
            }
            if e2 <= dx {
                err += dx
                y0 += sy
            }
        }
        return result
    }

    private static func outlineCells(_ polygon: [Point]) -> Set<Cell> {
        guard polygon.count >= 2 else { return [] }
        var cells = Set<Cell>()
        for i in polygon.indices {
            let a = cell(lon: polygon[i].lon, lat: polygon[i].lat)
            let b = cell(lon: polygon[(i + 1) % polygon.count].lon,
                         lat: polygon[(i + 1) % polygon.count].lat)
            for c in lineCells(from: a, to: b) {
                cells.insert(c)
            }
        }
        return cells
    }

    private static func isInside(_ lon: Double, _ lat: Double, polygon: [Point]) -> Bool {
        guard polygon.count >= 3 else { return false }
        var inside = false
        var j = polygon.count - 1
        for i in polygon.indices {
            let a = polygon[i]
            let b = polygon[j]
            if (a.lat > lat) != (b.lat > lat) {
                let x = (b.lon - a.lon) * (lat - a.lat) / (b.lat - a.lat) + a.lon
                if lon < x { inside.toggle() }
            }
            j = i
        }
        return inside
    }

    // MARK: Побережья материков

    private static let coastlines: [[Point]] = [
        // Северная Америка
        [p(-168, 66), p(-162, 70), p(-140, 70), p(-120, 72), p(-100, 70), p(-80, 70),
         p(-64, 60), p(-56, 52), p(-65, 46), p(-70, 42), p(-74, 40), p(-76, 35),
         p(-81, 31), p(-80, 25), p(-84, 30), p(-90, 29), p(-97, 26), p(-98, 20),
         p(-91, 19), p(-88, 21), p(-88, 16), p(-83, 10), p(-79, 9), p(-77, 8),
         p(-84, 10), p(-92, 15), p(-97, 16), p(-105, 20), p(-112, 25), p(-117, 32),
         p(-124, 40), p(-124, 48), p(-131, 54), p(-140, 60), p(-150, 59), p(-158, 56),
         p(-166, 60)],
        // Гренландия
        [p(-46, 82), p(-22, 80), p(-20, 70), p(-40, 60), p(-52, 64), p(-58, 74)],
        // Исландия
        [p(-24, 66), p(-14, 66), p(-14, 63), p(-24, 63)],
        // Британские острова
        [p(-10, 52), p(-10, 55), p(-5, 58), p(0, 58), p(1, 52), p(-4, 50)],
        // Южная Америка
        [p(-77, 8), p(-72, 11), p(-62, 10), p(-52, 5), p(-50, 0), p(-44, -2),
         p(-35, -6), p(-38, -13), p(-40, -22), p(-48, -26), p(-53, -34), p(-58, -38),
         p(-62, -42), p(-65, -50), p(-68, -54), p(-72, -52), p(-72, -42), p(-70, -33),
         p(-71, -18), p(-75, -14), p(-81, -6), p(-80, 0)],
        // Африка
        [p(-17, 36), p(-10, 36), p(-5, 36), p(10, 37), p(25, 32), p(33, 31),
         p(35, 24), p(43, 12), p(51, 12), p(48, 2), p(41, -2), p(40, -10),
         p(35, -18), p(32, -26), p(25, -34), p(18, -34), p(12, -18), p(9, -2),
         p(9, 4), p(3, 6), p(-8, 5), p(-17, 15), p(-17, 21), p(-10, 29)],
        // Мадагаскар
        [p(44, -13), p(50, -15), p(48, -25), p(44, -20)],
        // Евразия
        [p(-9, 37), p(-9, 43), p(-2, 44), p(-1, 46), p(2, 51), p(5, 54),
         p(8, 55), p(10, 58), p(5, 60), p(10, 64), p(20, 70), p(30, 71),
         p(45, 68), p(60, 72), p(80, 74), p(100, 76), p(120, 74), p(140, 72),
         p(160, 70), p(178, 68), p(178, 64), p(160, 60), p(155, 52), p(140, 52),
         p(135, 45), p(129, 40), p(122, 38), p(121, 30), p(118, 24), p(110, 20),
         p(105, 10), p(101, 3), p(98, 8), p(96, 16), p(92, 21), p(88, 22),
         p(80, 15), p(77, 8), p(73, 17), p(70, 22), p(66, 25), p(60, 25),
         p(56, 26), p(59, 22), p(57, 18), p(52, 15), p(45, 13), p(43, 17),
         p(39, 21), p(35, 28), p(34, 31), p(36, 36), p(30, 40), p(28, 41),
         p(26, 40), p(23, 38), p(20, 40), p(16, 42), p(12, 45), p(8, 44),
         p(3, 43), p(0, 40), p(-5, 36)],
        // Италия
        [p(8, 44), p(12, 46), p(13, 43), p(18, 40), p(16, 38), p(12, 42), p(10, 43)],
        // Шпицберген
        [p(10, 79), p(25, 79), p(20, 77), p(12, 77)],
        // Шри-Ланка
        [p(80, 9), p(82, 8), p(81, 6), p(80, 7)],
        // Япония
        [p(129, 33), p(135, 35), p(141, 45), p(145, 43), p(142, 39), p(137, 34), p(131, 31)],
        // Филиппины
        [p(119, 18), p(124, 18), p(126, 10), p(122, 6), p(119, 12)],
        // Суматра
        [p(95, 5), p(105, 0), p(104, -5), p(99, -3)],
        // Борнео
        [p(109, 7), p(117, 4), p(116, -3), p(110, -3)],
        // Ява
        [p(105, -6), p(115, -8), p(114, -9), p(105, -8)],
        // Новая Гвинея
        [p(131, -1), p(141, -3), p(150, -8), p(147, -10), p(138, -7)],
        // Австралия
        [p(113, -22), p(122, -18), p(132, -12), p(142, -12), p(146, -18),
         p(153, -27), p(150, -38), p(140, -38), p(130, -32), p(115, -34)],
        // Новая Зеландия
        [p(166, -46), p(174, -41), p(178, -38), p(176, -40), p(169, -44)],
    ]

    // MARK: Внутренние границы стран

    private static let borderLines: [(Point, Point)] = [
        // Северная Америка
        (p(-124, 49), p(-95, 49)), (p(-95, 49), p(-83, 46)), (p(-83, 46), p(-70, 45)),
        (p(-117, 32), p(-106, 31)), (p(-106, 31), p(-97, 25)),
        // Африка
        (p(-10, 29), p(10, 30)), (p(10, 30), p(25, 22)), (p(25, 22), p(33, 20)),
        (p(10, 30), p(10, 15)), (p(0, 15), p(25, 15)), (p(25, 15), p(35, 10)),
        (p(25, 22), p(25, 10)), (p(25, 10), p(10, 15)), (p(10, 15), p(0, 15)),
        (p(25, 10), p(35, 10)), (p(25, 10), p(25, 0)), (p(10, 15), p(10, 0)),
        (p(10, 0), p(25, 0)), (p(25, 0), p(35, -5)), (p(12, -18), p(25, -18)),
        (p(25, -18), p(32, -26)), (p(10, 0), p(12, -18)), (p(25, 0), p(25, -18)),
        // Европа
        (p(-5, 48), p(8, 48)), (p(2, 51), p(8, 50)), (p(8, 50), p(15, 50)),
        (p(8, 48), p(13, 46)), (p(13, 46), p(18, 45)), (p(13, 46), p(10, 42)),
        (p(10, 42), p(5, 43)), (p(18, 45), p(25, 44)), (p(25, 44), p(30, 48)),
        (p(30, 48), p(40, 48)), (p(5, 60), p(15, 60)), (p(15, 60), p(25, 64)),
        // Азия
        (p(40, 48), p(60, 50)), (p(60, 50), p(80, 50)), (p(80, 50), p(100, 48)),
        (p(100, 48), p(120, 48)), (p(60, 50), p(60, 70)), (p(90, 48), p(90, 70)),
        (p(120, 48), p(120, 70)), (p(35, 36), p(45, 36)), (p(45, 36), p(55, 30)),
        (p(55, 30), p(60, 25)), (p(35, 36), p(45, 40)), (p(45, 40), p(60, 42)),
        (p(60, 42), p(80, 48)),
    ]

    // MARK: Игровые страны

    private static let countryShapes: [String: [[Point]]] = [
        "russia": [[
            p(30, 60), p(30, 70), p(180, 68), p(180, 60), p(160, 60), p(140, 52),
            p(135, 45), p(120, 50), p(110, 50), p(95, 50), p(80, 52), p(60, 50),
            p(40, 50), p(30, 55),
        ]],
        "germany": [[p(6, 54), p(14, 54), p(15, 50), p(13, 47), p(8, 47), p(6, 50)]],
        "france": [[p(-5, 48), p(-1, 51), p(4, 50), p(8, 49), p(7, 43), p(3, 42), p(-1, 43), p(-2, 47)]],
        "uk": [[p(-6, 50), p(-6, 55), p(-3, 59), p(1, 58), p(1, 51), p(-4, 50)]],
        "italy": [[p(8, 46), p(12, 47), p(14, 42), p(18, 40), p(16, 38), p(12, 42), p(10, 44)]],
        "usa": [
            [p(-125, 48), p(-125, 31), p(-117, 32), p(-106, 31), p(-97, 25), p(-90, 29),
             p(-82, 25), p(-80, 31), p(-75, 35), p(-70, 42), p(-67, 45), p(-82, 45),
             p(-95, 49), p(-124, 49)],
            [p(-165, 68), p(-165, 58), p(-140, 59), p(-140, 70)],
        ],
        "brazil": [[
            p(-50, 0), p(-44, -2), p(-35, -6), p(-38, -14), p(-42, -23), p(-48, -27),
            p(-54, -33), p(-58, -38), p(-66, -30), p(-70, -20), p(-70, -8), p(-60, -2),
        ]],
        "turkey": [[p(26, 41), p(36, 42), p(44, 41), p(44, 37), p(36, 36), p(28, 37)]],
        "egypt": [[p(25, 31), p(34, 31), p(35, 24), p(36, 22), p(25, 22)]],
        "india": [[p(68, 24), p(72, 32), p(78, 35), p(88, 28), p(90, 22), p(82, 15), p(77, 8), p(72, 18)]],
        "china": [[
            p(73, 40), p(85, 48), p(100, 52), p(120, 50), p(130, 45), p(122, 38),
            p(121, 28), p(118, 22), p(108, 20), p(98, 25), p(85, 28), p(78, 35),
        ]],
        "japan": [[p(129, 33), p(135, 35), p(141, 45), p(145, 43), p(142, 39), p(137, 34), p(131, 31)]],
        "australia": [[
            p(113, -22), p(122, -18), p(132, -12), p(142, -12), p(146, -18),
            p(153, -27), p(150, -38), p(140, -38), p(130, -32), p(115, -34),
        ]],
    ]

    // MARK: Подготовленные пути для Canvas

    struct Prepared {
        let borderPath: Path
        let countryFillPaths: [String: Path]
        let countryOutlinePaths: [String: Path]
        let countryCenters: [String: Cell]
    }

    static let prepared: Prepared = {
        var borders = Set<Cell>()
        for polygon in coastlines {
            borders.formUnion(outlineCells(polygon))
        }
        for (a, b) in borderLines {
            let ca = cell(lon: a.lon, lat: a.lat)
            let cb = cell(lon: b.lon, lat: b.lat)
            for c in lineCells(from: ca, to: cb) { borders.insert(c) }
        }

        var fillPaths: [String: Path] = [:]
        var outlinePaths: [String: Path] = [:]
        var centers: [String: Cell] = [:]

        for defID in ["russia", "germany", "france", "uk", "italy", "usa",
                      "brazil", "turkey", "egypt", "india", "china", "japan", "australia"] {
            guard let polygons = countryShapes[defID] else { continue }
            var cells = Set<Cell>()
            for y in 0..<rows {
                for x in 0..<cols {
                    let c = Cell(x: x, y: y)
                    let center = cellCenter(c)
                    if polygons.contains(where: { isInside(center.lon, center.lat, polygon: $0) }) {
                        cells.insert(c)
                    }
                }
            }
            var fill = Path()
            for c in cells {
                fill.addRect(CGRect(x: Double(c.x) - 0.04, y: Double(c.y) - 0.04,
                                    width: 1.08, height: 1.08))
            }
            fillPaths[defID] = fill

            var outline = Path()
            for c in cells {
                let neighbors = [Cell(x: c.x + 1, y: c.y), Cell(x: c.x - 1, y: c.y),
                                 Cell(x: c.x, y: c.y + 1), Cell(x: c.x, y: c.y - 1)]
                if neighbors.contains(where: { !cells.contains($0) }) {
                    outline.addRect(CGRect(x: Double(c.x) - 0.04, y: Double(c.y) - 0.04,
                                           width: 1.08, height: 1.08))
                }
            }
            outlinePaths[defID] = outline

            let xs = cells.map(\.x)
            let ys = cells.map(\.y)
            if let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max() {
                centers[defID] = Cell(x: (minX + maxX) / 2, y: (minY + maxY) / 2)
            }
        }

        var borderPath = Path()
        for c in borders {
            borderPath.addRect(CGRect(x: Double(c.x) - 0.04, y: Double(c.y) - 0.04,
                                      width: 1.08, height: 1.08))
        }
        return Prepared(borderPath: borderPath,
                        countryFillPaths: fillPaths,
                        countryOutlinePaths: outlinePaths,
                        countryCenters: centers)
    }()

    static func center(of countryID: String) -> Cell? {
        if let c = prepared.countryCenters[countryID] { return c }
        guard let def = CountryDef.def(countryID) else { return nil }
        return cell(lon: def.lon, lat: def.lat)
    }
}
