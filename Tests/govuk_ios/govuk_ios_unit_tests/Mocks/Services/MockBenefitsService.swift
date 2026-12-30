import Foundation

@testable import govuk_ios

final class MockBenefitsService: BenefitsServiceInterface {
    var _stubbedPayments: [String: [BenefitsPaymentsQueryResponse.Payment]] = [:]
    var _stubbedBenefitTypes: [BenefitTypesResponse.BenefitType] = []
    var _stubbedPersonalDetails: BenefitsPersonalDetails?
    var _stubbedError: Error?
    var _receivedScenarios: [String?] = []

    func fetchPayments(scenario: String?) async throws -> [BenefitsPaymentsQueryResponse.Payment] {
        _receivedScenarios.append(scenario)
        if let error = _stubbedError { throw error }
        return _stubbedPayments[scenario ?? ""] ?? []
    }

    func fetchBenefitTypes() async throws -> [BenefitTypesResponse.BenefitType] {
        if let error = _stubbedError { throw error }
        return _stubbedBenefitTypes
    }

    func fetchPersonalDetails() async throws -> BenefitsPersonalDetails {
        guard let details = _stubbedPersonalDetails else { throw DWPServiceError.unknown }
        return details
    }
}
