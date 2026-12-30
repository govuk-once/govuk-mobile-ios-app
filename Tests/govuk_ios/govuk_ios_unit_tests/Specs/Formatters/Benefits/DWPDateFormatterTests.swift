import Foundation
import Testing

@testable import govuk_ios

@Suite
struct DWPDateFormatterTests {
    @Test(arguments: [
        ("2026-10-12", "12 October 2026"),
        ("2027-01-04", "4 January 2027"),
        ("1958-01-30", "30 January 1958"),
        ("2026-13-01", "2026-13-01"),
        ("not-a-date", "not-a-date"),
        ("", "")
    ])
    func displayDate_returnsExpectedText(isoDate: String, expected: String) {
        #expect(DWPDateFormatter.displayDate(fromISODate: isoDate) == expected)
    }

    @Test
    func isoDate_roundTripsParsedDate() throws {
        let date = try #require(DWPDateFormatter.date(fromISODate: "2026-12-21"))

        #expect(DWPDateFormatter.isoDate(from: date) == "2026-12-21")
    }

    @Test
    func date_invalidInput_returnsNil() {
        #expect(DWPDateFormatter.date(fromISODate: "21/12/2026") == nil)
    }

    @Test(arguments: [
        ("2026-12-21", "today"),
        ("2026-12-22", "tomorrow"),
        ("2026-12-20", "yesterday"),
        ("2027-01-04", "in 14 days"),
        ("2026-12-14", "7 days ago")
    ])
    func relativeDays_returnsExpectedText(isoDate: String, expected: String) throws {
        let now = try #require(DWPDateFormatter.date(fromISODate: "2026-12-21"))

        #expect(DWPDateFormatter.relativeDays(fromISODate: isoDate, now: now) == expected)
    }

    @Test
    func relativeDays_invalidInput_returnsNil() {
        #expect(DWPDateFormatter.relativeDays(fromISODate: "not-a-date", now: .now) == nil)
    }
}
