import Foundation
import Testing

@testable import govuk_ios

@Suite
struct LicenceStatusQualifierTests {
    private let decoder = JSONDecoder()

    private func encoded(_ string: String) -> Data {
        "\"\(string)\"".data(using: .utf8)!
    }

    @Test(arguments: [
        ("For re-assessment only", LicenceStatusQualifier.forReassessmentOnly),
        ("Photo licence invitation sent", LicenceStatusQualifier.photoLicenceInvitationSent),
        ("Short period disqualification", LicenceStatusQualifier.shortPeriodDisqualification),
        ("Until test passed", LicenceStatusQualifier.untilTestPassed),
        ("Until extended test passed", LicenceStatusQualifier.untilExtendedTestPassed),
        ("Pending sentence", LicenceStatusQualifier.pendingSentence),
        ("For life", LicenceStatusQualifier.forLife)
    ])
    func decode_knownRawValue_returnsExpectedCase(
        rawValue: String,
        expected: LicenceStatusQualifier
    ) throws {
        let result = try decoder.decode(LicenceStatusQualifier.self, from: encoded(rawValue))
        #expect(result == expected)
    }

    @Test
    func decode_unknownRawValue_returnsUnknown() throws {
        let result = try decoder.decode(LicenceStatusQualifier.self, from: encoded("SomeFutureQualifier"))
        #expect(result == .unknown)
    }
}
