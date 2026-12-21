import Foundation
import Testing

@testable import govuk_ios

@Suite
struct DrivingLicenceEndDateOfActiveDisqualificationTests {

    // Tuesday, 7 July 2026 at 10:45:00 UTC+1
    private let referenceNow = Date(timeIntervalSince1970: 1783417500)

    private var londonCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London")!
        return calendar
    }

    private func makeDate(
        year: Int,
        month: Int,
        day: Int,
        hour: Int = 12,
        minute: Int = 0,
        second: Int = 0,
        timeZone: TimeZone = TimeZone(identifier: "Europe/London")!
    ) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second
        components.timeZone = timeZone

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.date(from: components)!
    }

    private func makeLicence(disqualifiedUntil: Date?) -> DrivingLicence {
        DrivingLicence(
            licenceType: "Full",
            licenceNumber: "TEST12345",
            driverTitle: nil,
            driverFirstNames: "JANE",
            driverLastName: "DOE",
            driverFullAddress: nil,
            tokenValidToDate: nil,
            licenceStatus: .disqualified,
            statusQualifier: nil,
            disqualifiedUntil: disqualifiedUntil,
            entitlements: []
        )
    }

    // MARK: - endDateOfActiveDisqualification

    @Test
    func endDateOfActiveDisqualification_nil_returnsNil() {
        let licence = makeLicence(disqualifiedUntil: nil)
        #expect(licence.endDateOfActiveDisqualification(now: referenceNow, calendar: londonCalendar) == nil)
    }

    @Test
    func endDateOfActiveDisqualification_expiredYesterday_returnsNil() {
        let endDate = makeDate(year: 2026, month: 7, day: 6, hour: 23, minute: 59, second: 59)
        let licence = makeLicence(disqualifiedUntil: endDate)

        #expect(licence.endDateOfActiveDisqualification(now: referenceNow, calendar: londonCalendar) == nil)
    }

    @Test
    func endDateOfActiveDisqualification_expiredEarlierYear_returnsNil() {
        let endDate = makeDate(year: 2025, month: 12, day: 31)
        let licence = makeLicence(disqualifiedUntil: endDate)

        #expect(licence.endDateOfActiveDisqualification(now: referenceNow, calendar: londonCalendar) == nil)
    }

    @Test
    func endDateOfActiveDisqualification_endingTodayEarlierTimestamp_returnsOriginalDate() {
        let endDate = makeDate(year: 2026, month: 7, day: 7, hour: 0, minute: 0, second: 1)
        let licence = makeLicence(disqualifiedUntil: endDate)

        let result = licence.endDateOfActiveDisqualification(now: referenceNow, calendar: londonCalendar)
        #expect(result == endDate)
    }

    @Test
    func endDateOfActiveDisqualification_endingTodayExactStartOfDay_returnsOriginalDate() {
        let endDate = londonCalendar.startOfDay(for: referenceNow)
        let licence = makeLicence(disqualifiedUntil: endDate)

        let result = licence.endDateOfActiveDisqualification(now: referenceNow, calendar: londonCalendar)
        #expect(result == endDate)
    }

    @Test
    func endDateOfActiveDisqualification_endingTodayLaterTimestamp_returnsOriginalDate() {
        let endDate = makeDate(year: 2026, month: 7, day: 7, hour: 23, minute: 59, second: 59)
        let licence = makeLicence(disqualifiedUntil: endDate)

        let result = licence.endDateOfActiveDisqualification(now: referenceNow, calendar: londonCalendar)
        #expect(result == endDate)
    }

    @Test
    func endDateOfActiveDisqualification_endingTomorrow_returnsOriginalDate() {
        let endDate = makeDate(year: 2026, month: 7, day: 8, hour: 0, minute: 0, second: 0)
        let licence = makeLicence(disqualifiedUntil: endDate)

        let result = licence.endDateOfActiveDisqualification(now: referenceNow, calendar: londonCalendar)
        #expect(result == endDate)
    }

    @Test
    func endDateOfActiveDisqualification_usesProvidedCalendarForDayBoundary() {
        // 2026-07-07 00:30:00 UTC is 2026-07-06 23:30:00 UTC-1 (still previous day in UTC-1)
        let utcCalendar: Calendar = {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = TimeZone(secondsFromGMT: 0)!
            return cal
        }()
        let minusOneCalendar: Calendar = {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = TimeZone(secondsFromGMT: -3600)!
            return cal
        }()

        let now = makeDate(year: 2026, month: 7, day: 7, hour: 12, minute: 0, timeZone: TimeZone(secondsFromGMT: 0)!)
        let endDate = makeDate(year: 2026, month: 7, day: 7, hour: 0, minute: 30, timeZone: TimeZone(secondsFromGMT: 0)!)
        let licence = makeLicence(disqualifiedUntil: endDate)

        #expect(licence.endDateOfActiveDisqualification(now: now, calendar: utcCalendar) == endDate)
        #expect(licence.endDateOfActiveDisqualification(now: now, calendar: minusOneCalendar) == nil)
    }
}
