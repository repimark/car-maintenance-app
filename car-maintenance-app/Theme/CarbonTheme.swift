import SwiftUI

// Carbon visual language — pure black + electric amber, hypercar instrument cluster.
// Barlow Condensed is substituted with SF Pro Condensed; JetBrains Mono with SF Mono.
enum CarbonTheme {
    static let bg        = Color(hex: 0x000000)
    static let surface   = Color(hex: 0x0A0A0C)
    static let surfaceHi = Color(hex: 0x121215)
    static let line      = Color.white.opacity(0.06)
    static let lineHi    = Color.white.opacity(0.12)
    static let text      = Color.white
    static let textDim   = Color.white.opacity(0.55)
    static let textDimr  = Color.white.opacity(0.28)
    static let amber     = Color(hex: 0xFFB200)
    static let amberDim  = Color(red: 1.0, green: 178.0/255.0, blue: 0.0).opacity(0.12)
    static let amberSoft = Color(red: 1.0, green: 178.0/255.0, blue: 0.0).opacity(0.04)
    static let cyan      = Color(hex: 0x00E5FF)
    static let red       = Color(hex: 0xFF3B3B)
    static let green     = Color(hex: 0x00E08F)

    static func display(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight).width(.condensed)
    }
    static func mono(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
    static func sans(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >>  8) & 0xFF) / 255.0
        let b = Double( hex        & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Formatters
enum Fmt {
    static func money(_ n: Double, decimals: Int = 0) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = decimals
        f.maximumFractionDigits = decimals
        f.usesGroupingSeparator = true
        f.locale = Locale(identifier: "en_US")
        return "$" + (f.string(from: NSNumber(value: n)) ?? String(n))
    }

    static func mileage(_ n: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.locale = Locale(identifier: "en_US")
        return f.string(from: NSNumber(value: n)) ?? String(n)
    }

    static func mpg(_ n: Double?) -> String {
        guard let n else { return "—" }
        return String(format: "%.1f", n)
    }

    enum DateStyle { case short, med, long, mono }
    static func date(_ iso: String, _ style: DateStyle = .short) -> String {
        guard let d = isoDate(iso) else { return iso }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        switch style {
        case .long:  f.dateFormat = "MMMM d, yyyy"
        case .med:   f.dateFormat = "MMM d, yyyy"
        case .mono:  f.dateFormat = "yyyy.MM.dd"
        case .short: f.dateFormat = "MMM d"
        }
        return f.string(from: d)
    }

    static func isoDate(_ s: String) -> Date? {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "UTC")
        return f.date(from: s)
    }

    // "2026-04-12" -> "12"
    static func dayOfMonth(_ iso: String) -> String {
        String(iso.suffix(2))
    }
    // "2026-04-12" -> "APR"
    static func monthAbbr(_ iso: String) -> String {
        guard let d = isoDate(iso) else { return "" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "MMM"
        f.timeZone = TimeZone(identifier: "UTC")
        return f.string(from: d).uppercased()
    }
    // "2026-04-12" -> "26"
    static func yearShort(_ iso: String) -> String {
        let yearPart = iso.split(separator: "-").first.map(String.init) ?? ""
        return String(yearPart.suffix(2))
    }
}
