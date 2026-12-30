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
    private static let relativeDayFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "en_GB")
        formatter.dateTimeStyle = .named
        formatter.unitsStyle = .full
        return formatter
    }()

    static func date(fromISODate isoDate: String) -> Date? {
        try? isoDateStyle.parse(isoDate)
    }

    static func isoDate(from date: Date) -> String {
        date.formatted(isoDateStyle)
    }

    static func displayDate(fromISODate isoDate: String) -> String {
        date(fromISODate: isoDate)?.formatted(displayDateStyle) ?? isoDate
    }

    static func relativeDays(fromISODate isoDate: String, now: Date) -> String? {
        guard let dueDate = date(fromISODate: isoDate) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: now),
            to: calendar.startOfDay(for: dueDate)
        ).day ?? 0
        return relativeDayFormatter.localizedString(from: DateComponents(day: days))
    }
}
