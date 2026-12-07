import Foundation

protocol BenefitsPaymentsServiceInterface {
    func fetchUpcomingPayments() async throws -> [BenefitsAwardDetailsResponse.Payment]
    func fetchPaymentHistory() async throws -> [BenefitsPaymentsQueryResponse.Payment]
}

struct BenefitsPaymentsService: BenefitsPaymentsServiceInterface {
    private let bundle: Bundle

    init(bundle: Bundle) {
        self.bundle = bundle
    }

    func fetchUpcomingPayments() async throws -> [BenefitsAwardDetailsResponse.Payment] {
        let response: BenefitsAwardDetailsResponse = try decode(
            resource: "dwp_award_details"
        )
        return response.data.upcoming.data
    }

    func fetchPaymentHistory() async throws -> [BenefitsPaymentsQueryResponse.Payment] {
        let response: BenefitsPaymentsQueryResponse = try decode(
            resource: "dwp_payments_query"
        )
        return response.data
    }

    private func decode<T: Decodable>(resource: String) throws -> T {
        guard let url = bundle.url(forResource: resource, withExtension: "json")
        else { throw BenefitsPaymentsServiceError.missingResource }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
}

enum BenefitsPaymentsServiceError: Error {
    case missingResource
}
