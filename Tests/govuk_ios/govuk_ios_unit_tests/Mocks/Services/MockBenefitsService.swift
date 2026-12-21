import Foundation

@testable import govuk_ios

final class MockBenefitsService: BenefitsServiceInterface {
    var _stubbedUpcomingPayments: [BenefitsAwardDetailsResponse.Payment] = []
    var _stubbedPaymentHistory: [BenefitsPaymentsQueryResponse.Payment] = []
    var _stubbedBenefitTypes: [BenefitTypesResponse.BenefitType] = []
    var _stubbedPersonalDetails: BenefitsPersonalDetails?
    var _stubbedError: Error?
    var _stubbedPaymentHistoryError: Error?

    func fetchUpcomingPayments() async throws -> [BenefitsAwardDetailsResponse.Payment] {
        if let error = _stubbedError { throw error }
        return _stubbedUpcomingPayments
    }

    func fetchPaymentHistory() async throws -> [BenefitsPaymentsQueryResponse.Payment] {
        if let error = _stubbedError ?? _stubbedPaymentHistoryError { throw error }
        return _stubbedPaymentHistory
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
