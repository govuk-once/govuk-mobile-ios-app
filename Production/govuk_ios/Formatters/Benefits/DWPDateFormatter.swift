import Foundation

enum DWPDateFormatter {
    private static let isoDateStyle = Date.ISO8601FormatStyle(timeZone: .gmt)
        .year()
        .month()
        .day()
    private static let displayDateStyle = Date.FormatStyle(
        locale: Locale(identifier: "en_GB"),
        timeZone: .gmt
    )
    .day()
    .month(.wide)
    .year()

    static func date(fromISODate isoDate: String) -> Date? {
        try? isoDateStyle.parse(isoDate)
    }

    static func isoDate(from date: Date) -> String {
        date.formatted(isoDateStyle)
    }

    static func displayDate(fromISODate isoDate: String) -> String {
        date(fromISODate: isoDate)?.formatted(displayDateStyle) ?? isoDate
    }
}
