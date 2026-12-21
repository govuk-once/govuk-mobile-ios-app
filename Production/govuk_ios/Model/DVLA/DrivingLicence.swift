import Foundation

struct DrivingLicenceResponse: Codable {
    let customerDrivingLicence: DrivingLicence
}

struct DrivingLicence: Codable {
    let licenceType: String
    let licenceNumber: String
    let driverTitle: String?
    let driverFirstNames: String?
    let driverLastName: String?
    let driverFullAddress: String?
    let tokenValidToDate: Date?
    let licenceStatus: DrivingLicenceStatus
    let statusQualifier: LicenceStatusQualifier?
    let disqualifiedUntil: Date?
    let entitlements: [Entitlement]

    enum CodingKeys: String, CodingKey {
        case licenceType = "licenceType"
        case licenceNumber = "drivingLicenceNumber"
        case driverTitle = "driverTitle"
        case driverFirstNames = "driverFirstNames"
        case driverLastName = "driverLastName"
        case driverFullAddress = "driverFullAddress"
        case tokenValidToDate = "tokenValidToDate"
        case licenceStatus = "licenceStatus"
        case statusQualifier = "statusQualifier"
        case disqualifiedUntil = "disqualifiedUntil"
        case entitlements = "entitlements"
    }
}

extension DrivingLicence {
    /// Returns the disqualification end date if it is still active as of
    /// `now`, or `nil` if no active end date applies.
    ///
    /// Day boundaries are evaluated using `calendar.startOfDay(for:)` rather than
    /// exact timestamps, so a disqualification ending on `now`'s calendar day is still
    /// considered active. The original `disqualifiedUntil` value is returned
    /// unchanged when active.
    ///
    /// - Returns:
    ///   - The original `disqualifiedUntil` date if it is present and on or
    ///     after the start of `now`'s day.
    ///   - `nil` if `disqualifiedUntil` is `nil` or has already expired before `now`'s day.
    func endDateOfActiveDisqualification(
        now: Date = .now,
        calendar: Calendar = .dvla
    ) -> Date? {
        guard let date = disqualifiedUntil else { return nil }
        let isActive = calendar.startOfDay(for: date).timeIntervalSinceReferenceDate >=
        calendar.startOfDay(for: now).timeIntervalSinceReferenceDate
        return isActive ? date : nil
    }
}

enum CategoryType: String, Codable, Equatable {
    case full = "Full"
    case provisional = "Provisional"
}

struct EntitlementRestriction: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    let restrictionCode: String
    let restrictionLiteral: String

    private enum CodingKeys: String, CodingKey {
        case restrictionCode
        case restrictionLiteral
    }
}

struct Entitlement: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    let categoryCode: String
    let categoryLegalLiteral: String
    let categoryType: CategoryType
    let categoryStatus: CategoryStatus
    let fromDate: Date
    let expiryDate: Date
    let restrictions: [EntitlementRestriction]

    private enum CodingKeys: String, CodingKey {
        case categoryCode
        case categoryLegalLiteral
        case categoryType
        case categoryStatus
        case fromDate
        case expiryDate
        case restrictions
    }
}

extension Entitlement {
    var group: LicenceCategoryGroup? {
        LicenceCategory(code: categoryCode)?.group
    }
}

enum CategoryStatus: String, Codable {
    case valid = "Valid"
    case revoked = "Revoked"
    case revokedUntilTestPass = "Revoked until Test Pass"
    case revokedForMedicalReasons = "Revoked for medical reasons"
    case expired = "Expired"
    case surrendered = "Surrendered"
    case disqualified = "Disqualified"
    case disqualifiedUntilTestPass = "Disqualified until Test Pass"
    case disqualifiedUntilExtendedTestPass = "Disqualified until Extended Test Pass"
    case suspended = "Suspended"
    case lapsed = "Lapsed"
    case refused = "Refused"
    case refusedForMedicalReasons = "Refused for medical reasons"
}

enum DrivingLicenceStatus: String, Codable {
    case valid = "Valid"
    case disqualified = "Disqualified"
    case revoked = "Revoked"
    case revokedForMedicalReasons = "Revoked for medical reasons"
    case surrendered = "Surrendered"
    case surrenderedVoluntarily = "Surrendered voluntarily"
    case surrenderedForMedicalReasons = "Surrendered for medical reasons"
    case expired = "Expired"
    case exchanged = "Exchanged"
    case refused = "Refused"
    case refusedForMedicalReasons = "Refused for medical reasons"
    case unknown

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        self = DrivingLicenceStatus(rawValue: rawValue) ?? .unknown
    }
}

enum LicenceStatusQualifier: String, Codable, Equatable {
    case forReassessmentOnly = "For re-assessment only"
    case photoLicenceInvitationSent = "Photo licence invitation sent"
    case shortPeriodDisqualification = "Short period disqualification"
    case untilTestPassed = "Until test passed"
    case untilExtendedTestPassed = "Until extended test passed"
    case pendingSentence = "Pending sentence"
    case forLife = "For life"
    case unknown

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        self = LicenceStatusQualifier(rawValue: rawValue) ?? .unknown
    }
}

/// Represents the specific kind of Licence Disqualification.
///
/// This type is used to select the appropriate notice view content.
///
/// Derived from a `DrivingLicence`'s:
/// - `statusQualifier`
/// - `disqualifiedUntil` date
///
enum DisqualificationKind: Equatable {
    case fixedTerm(until: Date)                       // #1
    case untilExtendedTestPassed(until: Date)         // #2
    case untilExtendedTestPassedNoDate                // #3
    case untilTestPassed(until: Date)                 // #4
    case untilTestPassedNoDate                        // #5
    case forLife                                      // #6
    case shortPeriod(until: Date, daysRemaining: Int) // #7
    case pendingSentence                              // #8
}
