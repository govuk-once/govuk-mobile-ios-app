import Foundation
import Testing


@testable import govuk_ios

@Suite
struct Date_ExtensionsTests {
    @Test
    func isToday_today_returnsTrue() {
        let sut = Date()
        #expect(sut.isToday())
    }

    @Test(
        arguments: [
            "01/01/2001",
            "02/12/2004",
            "02/12/2025",
        ]
    )
    func isToday_notToday_returnsFalse(dateString: String) {
        let sut = Date.arrange(dateString)
        #expect(!sut.isToday())
    }

    @Test
    func isToday_notToday_inFuture_returnsFalse() {
        let sut = Date(timeIntervalSinceNow: 100000000)
        #expect(!sut.isToday())
    }

    @Test
    func isThisMonth_sameMonth_differentDay_returnsTrue() {
        let sut = Date.arrangeRandomDateFromThisMonthNotToday
        #expect(sut.isThisMonth())
    }

    @Test
    func isThisMonth_sameMonth_differentYear_returnsFalse() {
        let calendar = Calendar.current
        var components = calendar.dateComponents(
            [.day, .month, .year, .hour, .minute, .second],
            from: Date()
        )
        components.year = 2022
        let sut = calendar.date(from: components)!
        #expect(!sut.isThisMonth())
    }

    @Test
    func isThisMonth_differentMonth_sameDay_returnsFalse() {
        let today = Date()
        let calendar = Calendar.current
        let month = calendar.component(.month, from: today)
        var months = Array(1...12)
        months.remove(at: month - 1)
        let modifiedDate = calendar.date(
            bySetting: .month,
            value: months.randomElement()!,
            of: today
        )!
        #expect(!modifiedDate.isThisMonth())
    }

    private static var utcCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    @Test(arguments: [-14, -1, 0, 1, 7, 30, 365])
    func arrange_daysFromNow_offsetsFromBaseDate(days: Int) {
        let baseDate = Date.arrange("15/06/2026")
        let calendar = Self.utcCalendar

        let result = Date.arrange(daysFromNow: days, from: baseDate, calendar: calendar)
        let expected = calendar.date(byAdding: .day, value: days, to: baseDate)!

        #expect(result == expected)
    }

    @Test
    func arrange_daysFromNow_crossesYearBoundary() {
        let yearEnd = Date.arrange("30/12/2026")
        let result = Date.arrange(daysFromNow: 5, from: yearEnd, calendar: Self.utcCalendar)

        #expect(result == Date.arrange("04/01/2027"))
    }

    @Test
    func arrange_daysFromNow_acrossDSTTransition_preservesCalendarDay() {
        var londonCalendar = Calendar(identifier: .gregorian)
        londonCalendar.timeZone = TimeZone(identifier: "Europe/London")!
        let beforeDST = londonCalendar.date(
            from: DateComponents(year: 2026, month: 3, day: 28, hour: 12)
        )!

        let result = Date.arrange(daysFromNow: 1, from: beforeDST, calendar: londonCalendar)
        let day = londonCalendar.component(.day, from: result)

        #expect(day == 29)
    }
}
