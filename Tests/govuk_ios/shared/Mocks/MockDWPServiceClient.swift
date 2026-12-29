import Foundation

@testable import govuk_ios

final class MockDWPServiceClient: DWPServiceClientInterface {
    var _stubbedAwardDetailsResult: DWPResult<BenefitsAwardDetailsResponse> = .failure(.unknown)
    var _stubbedPaymentsQueryResult: DWPResult<BenefitsPaymentsQueryResponse> = .failure(.unknown)
    var _stubbedCoreBioResult: DWPResult<BenefitsCoreBioResponse> = .failure(.unknown)
    var _stubbedNINOResult: DWPResult<BenefitsNINOResponse> = .failure(.unknown)
    var _stubbedResidencyResult: DWPResult<BenefitsResidencyResponse> = .failure(.unknown)
    var _stubbedCitizenPreferenceResult: DWPResult<BenefitsCitizenPreferenceResponse> =
        .failure(.unknown)
    var _stubbedBenefitTypesResult: DWPResult<BenefitTypesResponse> = .failure(.unknown)
    var _receivedCalls: [String] = []
    private let lock = NSLock()

    static var arranged: MockDWPServiceClient {
        let client = MockDWPServiceClient()
        client._stubbedAwardDetailsResult = .success(.arrange())
        client._stubbedPaymentsQueryResult = .success(.arrange())
        client._stubbedBenefitTypesResult = .success(.arrange())
        return client
    }

    func fetchAwardDetails() async -> DWPResult<BenefitsAwardDetailsResponse> {
        record("awardDetails", returning: _stubbedAwardDetailsResult)
    }

    func fetchPaymentsQuery(scenario: String?) async -> DWPResult<BenefitsPaymentsQueryResponse> {
        record("paymentsQuery:\(scenario ?? "nil")", returning: _stubbedPaymentsQueryResult)
    }

    func fetchCoreBio() async -> DWPResult<BenefitsCoreBioResponse> {
        record("coreBio", returning: _stubbedCoreBioResult)
    }

    func fetchNINO() async -> DWPResult<BenefitsNINOResponse> {
        record("nino", returning: _stubbedNINOResult)
    }

    func fetchResidency() async -> DWPResult<BenefitsResidencyResponse> {
        record("residency", returning: _stubbedResidencyResult)
    }

    func fetchCitizenPreference() async -> DWPResult<BenefitsCitizenPreferenceResponse> {
        record("citizenPreference", returning: _stubbedCitizenPreferenceResult)
    }

    func fetchBenefitTypes() async -> DWPResult<BenefitTypesResponse> {
        record("benefitTypes", returning: _stubbedBenefitTypesResult)
    }

    func fetchAwardAggregator() async -> DWPResult<Data> {
        record("awardAggregator", returning: .success(Data()))
    }

    func fetchCAPIClaims() async -> DWPResult<Data> {
        record("capiClaims", returning: .success(Data()))
    }

    func validateBankDetails(_ request: DWPBankValidationRequest,
                             correlationId: String,
                             instigatingSystem: String) async -> DWPResult<Data> {
        record("bankValidation", returning: .success(Data()))
    }

    func fetchGUID() async -> DWPResult<Data> {
        record("guid", returning: .success(Data()))
    }

    func fetchRelationship() async -> DWPResult<Data> {
        record("relationship", returning: .success(Data()))
    }

    func fetchNationality() async -> DWPResult<Data> {
        record("nationality", returning: .success(Data()))
    }

    func fetchJSAPSNotes() async -> DWPResult<Data> {
        record("jsapsNotes", returning: .success(Data()))
    }

    func fetchBenefitType(code: String) async -> DWPResult<Data> {
        record("benefitType:\(code)", returning: .success(Data()))
    }

    private func record<T>(_ call: String, returning result: T) -> T {
        lock.lock()
        defer { lock.unlock() }
        _receivedCalls.append(call)
        return result
    }
}
