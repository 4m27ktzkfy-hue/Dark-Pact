import Foundation

/// Форматирование чисел с русскими суффиксами: 1234 -> "1,2К".
enum Fmt {
    private static let suffixes = ["", "К", "М", "Б", "Т", "Кв", "Кн", "Сх", "Сп", "Ок"]

    private static func mantissa(_ value: Double, decimals: Int) -> String {
        var s = String(format: "%.\(decimals)f", value)
        s = s.replacingOccurrences(of: ".", with: ",")
        if decimals > 0 {
            while s.hasSuffix("0") { s.removeLast() }
            if s.hasSuffix(",") { s.removeLast() }
        }
        return s
    }

    static func n(_ value: Double, decimals: Int = 0) -> String {
        var v = max(0, value)
        if v.isNaN || v.isInfinite { v = .infinity }
        if v.isInfinite { return "∞" }
        if v < 1000 {
            if decimals > 0 {
                return mantissa(v, decimals: decimals)
            }
            if v < 10 && v != v.rounded() {
                return mantissa(v, decimals: 1)
            }
            return String(Int(v.rounded(.down)))
        }
        var idx = 0
        while v >= 995 && idx < suffixes.count - 1 {
            v /= 1000
            idx += 1
        }
        return mantissa(v, decimals: v < 100 ? 1 : 0) + suffixes[idx]
    }

    /// Скорости: всегда один знак после запятой для малых чисел.
    static func rate(_ value: Double) -> String {
        n(value, decimals: 1)
    }

    static func duration(_ seconds: TimeInterval) -> String {
        let total = Int(max(0, seconds))
        let h = total / 3600
        let m = (total % 3600) / 60
        if h > 0 { return "\(h) ч \(m) мин" }
        if m > 0 { return "\(m) мин" }
        return "\(total) с"
    }

    /// Таймер обратного отсчёта: 125 -> "2:05"
    static func clock(_ seconds: TimeInterval) -> String {
        let s = Int(max(0, seconds.rounded(.up)))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    /// Таймер с часами: 3661 -> "1:01:01"
    static func hms(_ seconds: TimeInterval) -> String {
        let s = Int(max(0, seconds.rounded(.down)))
        return String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }

    private static let logFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd.MM HH:mm"
        return f
    }()

    static func logDate(_ date: Date) -> String {
        logFormatter.string(from: date)
    }
}
