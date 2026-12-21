import Foundation
import Testing

@testable import govuk_ios

@Suite
struct DisqualificationEvaluatorTests {

    // Tuesday, 7 July 2026 at 10:45:00 UTC+1
    private let referenceNow = Date(timeIntervalSince1970: 1783417500)

    private var londonCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London")!
        return calendar
    }

    // MARK: - endDateOfActiveDisqualification

    @Test
    func endDateOfActiveDisqualification_nil_returnsNil() {
        let result = DisqualificationEvaluator.endDateOfActiveDisqualification(
            disqualifiedUntil: nil,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == nil)
    }

    @Test
    func endDateOfActiveDisqualification_expiredYesterday_returnsNil() {
        let endDate = Date.arrange(daysFromNow: -1, from: referenceNow, calendar: londonCalendar)

        let result = DisqualificationEvaluator.endDateOfActiveDisqualification(
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == nil)
    }

    @Test
    func endDateOfActiveDisqualification_endingTodayExactStartOfDay_returnsOriginalDate() {
        let endDate = londonCalendar.startOfDay(for: referenceNow)

        let result = DisqualificationEvaluator.endDateOfActiveDisqualification(
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == endDate)
    }

    @Test
    func endDateOfActiveDisqualification_endingTodayLaterTimestamp_returnsOriginalDate() {
        let endDate = Date.arrange(daysFromNow: 0, from: referenceNow, calendar: londonCalendar)

        let result = DisqualificationEvaluator.endDateOfActiveDisqualification(
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == endDate)
    }

    @Test
    func endDateOfActiveDisqualification_endingTomorrow_returnsOriginalDate() {
        let endDate = Date.arrange(daysFromNow: 1, from: referenceNow, calendar: londonCalendar)

        let result = DisqualificationEvaluator.endDateOfActiveDisqualification(
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == endDate)
    }

    @Test
    func endDateOfActiveDisqualification_usesProvidedCalendarForDayBoundary() {
        let utcTimeZone = TimeZone(secondsFromGMT: 0)!
        let minusOneTimeZone = TimeZone(secondsFromGMT: -3600)!

        var utcCalendar = Calendar(identifier: .gregorian)
        utcCalendar.timeZone = utcTimeZone

        var minusOneCalendar = Calendar(identifier: .gregorian)
        minusOneCalendar.timeZone = minusOneTimeZone

        let now = Date.arrange("07/07/2026").addingTimeInterval(12 * 3600)
        let endDate = Date.arrange("07/07/2026").addingTimeInterval(30 * 60)

        #expect(
            DisqualificationEvaluator.endDateOfActiveDisqualification(
                disqualifiedUntil: endDate,
                now: now,
                calendar: utcCalendar
            ) == endDate
        )
        #expect(
            DisqualificationEvaluator.endDateOfActiveDisqualification(
                disqualifiedUntil: endDate,
                now: now,
                calendar: minusOneCalendar
            ) == nil
        )
    }

    // MARK: - disqualificationKind

    @Test
    func disqualificationKind_nilQualifierWithActiveDate_returnsFixedTerm() {
        let endDate = Date.arrange("01/09/2026")

        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: nil,
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == .fixedTerm(until: endDate))
    }

    @Test
    func disqualificationKind_nilQualifierWithExpiredDate_returnsNil() {
        let endDate = Date.arrange(daysFromNow: -1, from: referenceNow, calendar: londonCalendar)

        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: nil,
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == nil)
    }

    @Test
    func disqualificationKind_untilExtendedTestPassedWithActiveDate_returnsDatedCase() {
        let endDate = Date.arrange("15/01/2027")

        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: .untilExtendedTestPassed,
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == .untilExtendedTestPassed(until: endDate))
    }

    @Test(arguments: [nil, Date.arrange("06/07/2026")])
    func disqualificationKind_untilExtendedTestPassedWithoutActiveDate_returnsNoDateCase(
        disqualifiedUntil: Date?
    ) {
        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: .untilExtendedTestPassed,
            disqualifiedUntil: disqualifiedUntil,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == .untilExtendedTestPassedNoDate)
    }

    @Test
    func disqualificationKind_untilTestPassedWithActiveDate_returnsDatedCase() {
        let endDate = Date.arrange("20/11/2026")

        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: .untilTestPassed,
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == .untilTestPassed(until: endDate))
    }

    @Test(arguments: [nil, Date.arrange("06/07/2026")])
    func disqualificationKind_untilTestPassedWithoutActiveDate_returnsNoDateCase(
        disqualifiedUntil: Date?
    ) {
        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: .untilTestPassed,
            disqualifiedUntil: disqualifiedUntil,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == .untilTestPassedNoDate)
    }

    @Test
    func disqualificationKind_forLife_ignoresDateAndReturnsForLife() {
        let futureDate = Date.arrange("01/01/2099")

        #expect(
            DisqualificationEvaluator.disqualificationKind(
                statusQualifier: .forLife,
                disqualifiedUntil: nil,
                now: referenceNow,
                calendar: londonCalendar
            ) == .forLife
        )
        #expect(
            DisqualificationEvaluator.disqualificationKind(
                statusQualifier: .forLife,
                disqualifiedUntil: futureDate,
                now: referenceNow,
                calendar: londonCalendar
            ) == .forLife
        )
    }

    @Test
    func disqualificationKind_shortPeriodWithActiveDate_returnsDaysRemaining() {
        let endDate = Date.arrange(daysFromNow: 14, from: referenceNow, calendar: londonCalendar)

        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: .shortPeriodDisqualification,
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == .shortPeriod(until: endDate, daysRemaining: 14))
    }

    @Test
    func disqualificationKind_shortPeriodEndingToday_returnsZeroDaysRemaining() {
        let endDate = londonCalendar.startOfDay(for: referenceNow)
            .addingTimeInterval(23 * 3600 + 59 * 60)

        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: .shortPeriodDisqualification,
            disqualifiedUntil: endDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == .shortPeriod(until: endDate, daysRemaining: 0))
    }

    @Test(arguments: [nil, Date.arrange("06/07/2026")])
    func disqualificationKind_shortPeriodWithoutActiveDate_returnsNil(
        disqualifiedUntil: Date?
    ) {
        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: .shortPeriodDisqualification,
            disqualifiedUntil: disqualifiedUntil,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == nil)
    }

    @Test
    func disqualificationKind_pendingSentence_returnsPendingSentence() {
        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: .pendingSentence,
            disqualifiedUntil: nil,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == .pendingSentence)
    }

    @Test(
        arguments: [
            LicenceStatusQualifier.photoLicenceInvitationSent,
            LicenceStatusQualifier.forReassessmentOnly,
            LicenceStatusQualifier.unknown
        ]
    )
    func disqualificationKind_nonDisqualificationQualifiers_returnNil(
        qualifier: LicenceStatusQualifier
    ) {
        let futureDate = Date.arrange("01/01/2027")

        let result = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: qualifier,
            disqualifiedUntil: futureDate,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(result == nil)
    }

    // MARK: - inputs

    @Test(
        arguments: [
            (DisqualificationKind.forLife, LicenceStatusQualifier.forLife),
            (.pendingSentence, .pendingSentence)
        ]
    )
    func inputs_nilDateKinds_returnQualifierAndNilDate(
        kind: DisqualificationKind,
        expectedQualifier: LicenceStatusQualifier
    ) {
        let inputs = DisqualificationEvaluator.inputs(
            for: kind,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(
            inputs == DisqualificationInputs(
                statusQualifier: expectedQualifier,
                disqualifiedUntil: nil
            )
        )
    }

    @Test(
        arguments: [
            (DisqualificationKind.untilExtendedTestPassedNoDate, LicenceStatusQualifier.untilExtendedTestPassed),
            (.untilTestPassedNoDate, .untilTestPassed)
        ]
    )
    func inputs_noDateKinds_returnExpiredDateInCalendar(
        kind: DisqualificationKind,
        expectedQualifier: LicenceStatusQualifier
    ) {
        let expectedDate = londonCalendar.date(
            byAdding: .day,
            value: -1,
            to: londonCalendar.startOfDay(for: referenceNow)
        )

        let inputs = DisqualificationEvaluator.inputs(
            for: kind,
            now: referenceNow,
            calendar: londonCalendar
        )

        #expect(
            inputs == DisqualificationInputs(
                statusQualifier: expectedQualifier,
                disqualifiedUntil: expectedDate
            )
        )
    }

    @Test
    func inputs_datedKinds_returnQualifierAndOriginalDate() {
        let fixedDate = Date.arrange("01/10/2026")
        let extendedDate = Date.arrange("01/02/2027")
        let testDate = Date.arrange("01/12/2026")
        let shortDate = Date.arrange(daysFromNow: 14, from: referenceNow, calendar: londonCalendar)

        let cases: [(DisqualificationKind, LicenceStatusQualifier?, Date)] = [
            (.fixedTerm(until: fixedDate), nil, fixedDate),
            (.untilExtendedTestPassed(until: extendedDate), .untilExtendedTestPassed, extendedDate),
            (.untilTestPassed(until: testDate), .untilTestPassed, testDate),
            (.shortPeriod(until: shortDate, daysRemaining: 14), .shortPeriodDisqualification, shortDate)
        ]

        for (kind, expectedQualifier, expectedDate) in cases {
            let inputs = DisqualificationEvaluator.inputs(
                for: kind,
                now: referenceNow,
                calendar: londonCalendar
            )

            #expect(
                inputs == DisqualificationInputs(
                    statusQualifier: expectedQualifier,
                    disqualifiedUntil: expectedDate
                )
            )
        }
    }

    @Test(
        arguments: [
            DisqualificationKind.fixedTerm(until: Date.arrange("11/07/2026")),
            .untilExtendedTestPassed(until: Date.arrange("11/07/2026")),
            .untilExtendedTestPassedNoDate,
            .untilTestPassed(until: Date.arrange("11/07/2026")),
            .untilTestPassedNoDate,
            .forLife,
            .shortPeriod(until: Date.arrange("11/07/2026"), daysRemaining: 10),
            .pendingSentence
        ]
    )
    func roundTrip_inputsThenDisqualificationKind_preservesKind(kind: DisqualificationKind) {
        let now = Date.arrange("01/07/2026")
        let inputs = DisqualificationEvaluator.inputs(
            for: kind,
            now: now,
            calendar: londonCalendar
        )

        let roundTripped = DisqualificationEvaluator.disqualificationKind(
            statusQualifier: inputs.statusQualifier,
            disqualifiedUntil: inputs.disqualifiedUntil,
            now: now,
            calendar: londonCalendar
        )

        #expect(roundTripped == kind)
    }
}
