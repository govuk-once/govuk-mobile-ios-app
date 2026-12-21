import Foundation
import Testing

@testable import govuk_ios

@Suite
struct BenefitsServiceTests {
    @Test
    func fetchUpcomingPayments_success_returnsUpcomingPayments() async throws {
        let sut = BenefitsService(dwpServiceClient: MockDWPServiceClient.arranged)

        let payments = try await sut.fetchUpcomingPayments()

        let shortNames = payments.compactMap { $0.amountsPerBenefitCode.first?.benefitShortName }
        #expect(shortNames == ["DLA", "SP", "ESA", "CA"])
    }

    @Test
    func fetchPaymentHistory_success_returnsPayments() async throws {
        let sut = BenefitsService(dwpServiceClient: MockDWPServiceClient.arranged)

        let payments = try await sut.fetchPaymentHistory()

        #expect(payments == BenefitsPaymentsQueryResponse.Payment.arrangeHistory)
    }

    @Test
    func fetchBenefitTypes_success_returnsBenefitTypes() async throws {
        let sut = BenefitsService(dwpServiceClient: MockDWPServiceClient.arranged)

        let benefitTypes = try await sut.fetchBenefitTypes()

        #expect(benefitTypes == BenefitTypesResponse.BenefitType.arrangeAll)
    }

    @Test
    func fetchUpcomingPayments_failure_throwsServiceError() async {
        let mockClient = MockDWPServiceClient()
        mockClient._stubbedAwardDetailsResult = .failure(.httpError(statusCode: 500))
        let sut = BenefitsService(dwpServiceClient: mockClient)

        await #expect(throws: DWPServiceError.httpError(statusCode: 500)) {
            try await sut.fetchUpcomingPayments()
        }
    }

    @Test
    func fetchPersonalDetails_success_mapsResponses() async throws {
        let mockClient = MockDWPServiceClient.arrangedPersonalDetails
        let sut = BenefitsService(dwpServiceClient: mockClient)

        let details = try await sut.fetchPersonalDetails()

        #expect(details == BenefitsPersonalDetails(
            fullName: "John Yossarian",
            dateOfBirth: "30 January 1958",
            nationalInsuranceNumber: "Identifier 1",
            homeAddress: ["53 Alexandra Hill", "Cardiff", "CF23 8ST"],
            mobilePhone: "07700 900 123",
            emailAddress: "myemail@somemailbox.com"
        ))
    }

    @Test
    func fetchPersonalDetails_oneEndpointFails_throwsError() async {
        let mockClient = MockDWPServiceClient.arrangedPersonalDetails
        mockClient._stubbedResidencyResult = .failure(.decodingError)
        let sut = BenefitsService(dwpServiceClient: mockClient)

        await #expect(throws: DWPServiceError.decodingError) {
            try await sut.fetchPersonalDetails()
        }
    }

}

private extension MockDWPServiceClient {
    static var arrangedPersonalDetails: MockDWPServiceClient {
        let client = MockDWPServiceClient()
        client._stubbedCoreBioResult = .success(.init(
            firstName: "John", middleName: "", lastName: "Yossarian", dob: "1958-01-30"
        ))
        client._stubbedNINOResult = .success(.init(identifier: "Identifier 1"))
        client._stubbedResidencyResult = .success(.init(
            addressLine1: "53 Alexandra Hill", addressLine2: "",
            postTown: "Cardiff", postcode: "CF23 8ST"
        ))
        client._stubbedCitizenPreferenceResult = .success(.init(
            mobileNumbers: ["07700 900 123", "07700 900 601"],
            emailAddresses: ["myemail@somemailbox.com"]
        ))
        return client
    }
}
