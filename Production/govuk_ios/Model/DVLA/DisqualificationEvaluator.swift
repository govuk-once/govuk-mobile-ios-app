import Foundation

/// Pure helpers for evaluating and creating driving-licence disqualification states
/// from a status qualifier and optional end date.
enum DisqualificationEvaluator {
    /// Derives the active `DisqualificationKind` for a status qualifier and optional end date
    /// as of `now` using `calendar`, or `nil` when no disqualification state applies.
    static func disqualificationKind(
        statusQualifier: LicenceStatusQualifier?,
        disqualifiedUntil: Date?,
        now: Date = .now,
        calendar: Calendar = .dvla
    ) -> DisqualificationKind? {
        let activeDate = endDateOfActiveDisqualification(
            disqualifiedUntil: disqualifiedUntil,
            now: now,
            calendar: calendar
        )

        switch statusQualifier {
        case nil:
            return activeDate.map(DisqualificationKind.fixedTerm)
        case .untilExtendedTestPassed:
            return activeDate.map(DisqualificationKind.untilExtendedTestPassed)
                ?? .untilExtendedTestPassedNoDate
        case .untilTestPassed:
            return activeDate.map(DisqualificationKind.untilTestPassed)
                ?? .untilTestPassedNoDate
        case .forLife:
            return .forLife
        case .shortPeriodDisqualification:
            guard let endDate = activeDate else { return nil }
            let days = calendar.dateComponents(
                [.day],
                from: calendar.startOfDay(for: now),
                to: calendar.startOfDay(for: endDate)
            ).day ?? 0
            return .shortPeriod(until: endDate, daysRemaining: days)
        case .pendingSentence:
            return .pendingSentence
        case .photoLicenceInvitationSent, .forReassessmentOnly, .unknown:
            return nil
        }
    }

    /// Returns a representative `(statusQualifier, disqualifiedUntil)` pair that
    /// produces `kind` when evaluated at `now` using `calendar`.
    static func inputs(
        for kind: DisqualificationKind,
        now: Date = .now,
        calendar: Calendar = .dvla
    ) -> DisqualificationInputs {
        let startOfToday = calendar.startOfDay(for: now)
        let expiredDate = calendar.date(byAdding: .day, value: -1, to: startOfToday)

        switch kind {
        case .fixedTerm(let until):
            return .init(statusQualifier: nil, disqualifiedUntil: until)
        case .untilExtendedTestPassed(let until):
            return .init(statusQualifier: .untilExtendedTestPassed, disqualifiedUntil: until)
        case .untilExtendedTestPassedNoDate:
            return .init(statusQualifier: .untilExtendedTestPassed, disqualifiedUntil: expiredDate)
        case .untilTestPassed(let until):
            return .init(statusQualifier: .untilTestPassed, disqualifiedUntil: until)
        case .untilTestPassedNoDate:
            return .init(statusQualifier: .untilTestPassed, disqualifiedUntil: expiredDate)
        case .forLife:
            return .init(statusQualifier: .forLife, disqualifiedUntil: nil)
        case .shortPeriod(let until, _):
            // Note: forward evaluator derives `daysRemaining` from `now` -> `until`,
            // so a passed `daysRemaining` is only guaranteed to match if `until`
            // is already `now + daysRemaining` days in `calendar`.
            return .init(statusQualifier: .shortPeriodDisqualification, disqualifiedUntil: until)
        case .pendingSentence:
            return .init(statusQualifier: .pendingSentence, disqualifiedUntil: nil)
        }
    }

    /// Returns `disqualifiedUntil` if it is active as of `now` (inclusive of `now`'s calendar day),
    /// or `nil` if absent or already expired before `now`'s day.
    static func endDateOfActiveDisqualification(
        disqualifiedUntil: Date?,
        now: Date = .now,
        calendar: Calendar = .dvla
    ) -> Date? {
        guard let date = disqualifiedUntil else { return nil }
        let isActive =
            calendar.startOfDay(for: date).timeIntervalSinceReferenceDate
            >= calendar.startOfDay(for: now).timeIntervalSinceReferenceDate
        return isActive ? date : nil
    }
}

struct DisqualificationInputs: Equatable {
    let statusQualifier: LicenceStatusQualifier?
    let disqualifiedUntil: Date?
}
