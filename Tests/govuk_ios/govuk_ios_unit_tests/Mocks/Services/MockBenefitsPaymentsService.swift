import Foundation

@testable import govuk_ios

final class MockBenefitsPaymentsService: BenefitsPaymentsServiceInterface {
    var _stubbedUpcomingPayments: [BenefitsAwardDetailsResponse.Payment] = []
    var _stubbedPaymentHistory: [BenefitsPaymentsQueryResponse.Payment] = []
    var _stubbedError: Error?

    func fetchUpcomingPayments() async throws -> [BenefitsAwardDetailsResponse.Payment] {
        if let error = _stubbedError { throw error }
        return _stubbedUpcomingPayments
    }

    func fetchPaymentHistory() async throws -> [BenefitsPaymentsQueryResponse.Payment] {
        if let error = _stubbedError { throw error }
        return _stubbedPaymentHistory
    }
}
