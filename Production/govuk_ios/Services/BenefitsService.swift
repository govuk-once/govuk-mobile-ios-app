import Foundation

protocol BenefitsServiceInterface {
    func fetchUpcomingPayments() async throws -> [BenefitsAwardDetailsResponse.Payment]
    func fetchPaymentHistory() async throws -> [BenefitsPaymentsQueryResponse.Payment]
    func fetchBenefitTypes() async throws -> [BenefitTypesResponse.BenefitType]
    func fetchPersonalDetails() async throws -> BenefitsPersonalDetails
}

struct BenefitsService: BenefitsServiceInterface {
    private let dwpServiceClient: DWPServiceClientInterface

    init(dwpServiceClient: DWPServiceClientInterface) {
        self.dwpServiceClient = dwpServiceClient
    }

    func fetchUpcomingPayments() async throws -> [BenefitsAwardDetailsResponse.Payment] {
        try await dwpServiceClient.fetchAwardDetails().get().upcoming.data
    }

    func fetchPaymentHistory() async throws -> [BenefitsPaymentsQueryResponse.Payment] {
        try await dwpServiceClient.fetchPaymentsQuery().get().payments
    }

    func fetchBenefitTypes() async throws -> [BenefitTypesResponse.BenefitType] {
        try await dwpServiceClient.fetchBenefitTypes().get().benefitTypes
    }

    func fetchPersonalDetails() async throws -> BenefitsPersonalDetails {
        async let coreBio = dwpServiceClient.fetchCoreBio()
        async let nino = dwpServiceClient.fetchNINO()
        async let residency = dwpServiceClient.fetchResidency()
        async let citizenPreference = dwpServiceClient.fetchCitizenPreference()
        return try await BenefitsPersonalDetails(
            coreBio: coreBio.get(),
            nino: nino.get(),
            residency: residency.get(),
            citizenPreference: citizenPreference.get()
        )
    }
}
