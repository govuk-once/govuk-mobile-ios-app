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
}
