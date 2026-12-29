import Foundation

typealias DWPResult<T> = Result<T, DWPServiceError>

enum DWPServiceError: Error, Equatable {
    case networkUnavailable
    case httpError(statusCode: Int)
    case decodingError
    case unknown
}

protocol DWPServiceClientInterface {
    func fetchAwardDetails() async -> DWPResult<BenefitsAwardDetailsResponse>
    func fetchPaymentsQuery(scenario: String?) async -> DWPResult<BenefitsPaymentsQueryResponse>
    func fetchCoreBio() async -> DWPResult<BenefitsCoreBioResponse>
    func fetchNINO() async -> DWPResult<BenefitsNINOResponse>
    func fetchResidency() async -> DWPResult<BenefitsResidencyResponse>
    func fetchCitizenPreference() async -> DWPResult<BenefitsCitizenPreferenceResponse>
    func fetchBenefitTypes() async -> DWPResult<BenefitTypesResponse>
    func fetchAwardAggregator() async -> DWPResult<Data>
    func fetchCAPIClaims() async -> DWPResult<Data>
    func validateBankDetails(_ request: DWPBankValidationRequest,
                             correlationId: String,
                             instigatingSystem: String) async -> DWPResult<Data>
    func fetchGUID() async -> DWPResult<Data>
    func fetchRelationship() async -> DWPResult<Data>
    func fetchNationality() async -> DWPResult<Data>
    func fetchJSAPSNotes() async -> DWPResult<Data>
    func fetchBenefitType(code: String) async -> DWPResult<Data>
}

struct DWPServiceClient: DWPServiceClientInterface {
    private let apiServiceClient: APIServiceClientInterface

    init(apiServiceClient: APIServiceClientInterface) {
        self.apiServiceClient = apiServiceClient
    }

    func fetchAwardDetails() async -> DWPResult<BenefitsAwardDetailsResponse> {
        await decode(.dwpAwardDetails)
    }

    func fetchPaymentsQuery(scenario: String?) async -> DWPResult<BenefitsPaymentsQueryResponse> {
        await decode(.dwpPaymentsQuery(scenario: scenario))
    }

    func fetchCoreBio() async -> DWPResult<BenefitsCoreBioResponse> {
        await decode(.dwpCoreBio)
    }

    func fetchNINO() async -> DWPResult<BenefitsNINOResponse> {
        await decode(.dwpNINO)
    }

    func fetchResidency() async -> DWPResult<BenefitsResidencyResponse> {
        await decode(.dwpResidency)
    }

    func fetchCitizenPreference() async -> DWPResult<BenefitsCitizenPreferenceResponse> {
        await decode(.dwpCitizenPreference)
    }

    func fetchBenefitTypes() async -> DWPResult<BenefitTypesResponse> {
        await decode(.dwpBenefitTypes)
    }

    func fetchAwardAggregator() async -> DWPResult<Data> {
        await send(.dwpAwardAggregator)
    }

    func fetchCAPIClaims() async -> DWPResult<Data> {
        await send(.dwpCAPIClaims)
    }

    func validateBankDetails(_ request: DWPBankValidationRequest,
                             correlationId: String,
                             instigatingSystem: String) async -> DWPResult<Data> {
        await send(
            .dwpBankValidation(
                request,
                correlationId: correlationId,
                instigatingSystem: instigatingSystem
            )
        )
    }

    func fetchGUID() async -> DWPResult<Data> {
        await send(.dwpGUID)
    }

    func fetchRelationship() async -> DWPResult<Data> {
        await send(.dwpRelationship)
    }

    func fetchNationality() async -> DWPResult<Data> {
        await send(.dwpNationality)
    }

    func fetchJSAPSNotes() async -> DWPResult<Data> {
        await send(.dwpJSAPSNotes)
    }

    func fetchBenefitType(code: String) async -> DWPResult<Data> {
        await send(.dwpBenefitType(code: code))
    }

    private func decode<T: Decodable>(_ request: GOVRequest) async -> DWPResult<T> {
        await send(request).flatMap { data in
            do {
                return .success(try JSONDecoder().decode(T.self, from: data))
            } catch {
                return .failure(.decodingError)
            }
        }
    }

    private func send(_ request: GOVRequest) async -> DWPResult<Data> {
        await withCheckedContinuation { continuation in
            apiServiceClient.send(request: request) { result in
                continuation.resume(returning: result.mapError(Self.mapError))
            }
        }
    }

    private static func mapError(_ error: Error) -> DWPServiceError {
        switch error {
        case let serviceError as DWPServiceError:
            return serviceError
        case let urlError as URLError where urlError.code == .notConnectedToInternet:
            return .networkUnavailable
        default:
            return .unknown
        }
    }
}
