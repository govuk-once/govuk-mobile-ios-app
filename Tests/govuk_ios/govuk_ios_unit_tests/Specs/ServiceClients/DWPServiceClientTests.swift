import Foundation
import Testing

@testable import govuk_ios

@Suite
struct DWPServiceClientTests {

    let mockAPI: MockAPIServiceClient
    let sut: DWPServiceClient

    init() {
        let mockAPI = MockAPIServiceClient()
        mockAPI._stubbedSendResponse = .success(Data("{}".utf8))
        self.mockAPI = mockAPI
        sut = DWPServiceClient(apiServiceClient: mockAPI)
    }

    @Test
    func getRequests_sendExpectedRequests() async {
        let payment = "/app/dwp/v1/payment-data-aggregator"
        let personal = "/app/dwp/v1/personal-data-aggregator"
        let referenceData = "/app/dwp/v1/reference-data"
        let expectations: [(String, (DWPServiceClient) async -> Void)] = [
            ("\(payment)/award-details", { _ = await $0.fetchAwardDetails() }),
            ("\(payment)/payments-query", { _ = await $0.fetchPaymentsQuery(scenario: nil) }),
            ("\(payment)/payments-query/SCENARIO-4", {
                _ = await $0.fetchPaymentsQuery(scenario: "SCENARIO-4")
            }),
            ("\(payment)/award-aggregator", { _ = await $0.fetchAwardAggregator() }),
            ("\(payment)/capi-claims", { _ = await $0.fetchCAPIClaims() }),
            ("\(personal)/core-bio", { _ = await $0.fetchCoreBio() }),
            ("\(personal)/nino", { _ = await $0.fetchNINO() }),
            ("\(personal)/residency", { _ = await $0.fetchResidency() }),
            ("\(personal)/citizen-preference", { _ = await $0.fetchCitizenPreference() }),
            ("\(personal)/guid", { _ = await $0.fetchGUID() }),
            ("\(personal)/relationship", { _ = await $0.fetchRelationship() }),
            ("\(personal)/nationality", { _ = await $0.fetchNationality() }),
            ("\(personal)/jsaps-notes", { _ = await $0.fetchJSAPSNotes() }),
            ("\(referenceData)/benefit-types", { _ = await $0.fetchBenefitTypes() }),
            ("\(referenceData)/benefit-types/DLA", { _ = await $0.fetchBenefitType(code: "DLA") })
        ]

        for (expectedPath, call) in expectations {
            await call(sut)
            let request = mockAPI._receivedSendRequest
            #expect(request?.urlPath == expectedPath)
            #expect(request?.method == .get)
            #expect(request?.requiresAuthentication == true)
            #expect(request?.additionalHeaders == ["Content-Type": "application/json"])
        }
    }

    @Test
    func validateBankDetails_sendsPostWithBodyAndHeaders() async {
        let body = DWPBankValidationRequest(sortCode: "", accountNumber: "", rollNumber: "")

        _ = await sut.validateBankDetails(body, correlationId: "id", instigatingSystem: "app")

        let request = mockAPI._receivedSendRequest
        #expect(request?.urlPath == "/app/dwp/v1/payment-data-aggregator/bank-validation")
        #expect(request?.method == .post)
        #expect(request?.body as? DWPBankValidationRequest == body)
        #expect(request?.additionalHeaders == [
            "Content-Type": "application/json",
            "correlation-id": "id",
            "instigating-system": "app"
        ])
    }

    @Test
    func fetchAwardDetails_validResponse_decodesUpcomingPayments() async throws {
        mockAPI._stubbedSendResponse = .success(Data("""
        {"ame_upcoming":{"status":"abc","statusCode":"123","data":[{"amount":2000,\
        "dueDate":"2026-12-17","translatedDueDate":"17 December 2026","amountsPerBenefitCode":[\
        {"benefitShortName":"PIP","benefitName":"Personal Independence Payment","amount":1000.5},\
        {"benefitShortName":"PIP","benefitName":"Personal Independence Payment","amount":999.5}]}]}}
        """.utf8))

        let payment = try #require(try await sut.fetchAwardDetails().get().upcoming.data.first)

        #expect(payment.amount == 2000)
        #expect(payment.dueDate == "2026-12-17")
        #expect(payment.amountsPerBenefitCode.map(\.benefitShortName) == ["PIP", "PIP"])
    }

    @Test
    func fetchPaymentsQuery_validResponse_decodesAmountAndFormatsDate() async throws {
        mockAPI._stubbedSendResponse = .success(Data("""
        [{"benefitShortName":"JSA","benefitName":"Jobseeker's Allowance","amount":"95.55",\
        "awardAmount":"","status":"ISS","dueDate":"2026-09-28","translatedDueDate":"28 medi 2026"}]
        """.utf8))

        let payment = try #require(try await sut.fetchPaymentsQuery(scenario: nil).get().payments.first)

        #expect(payment.amount == Decimal(string: "95.55"))
        #expect(payment.status == "ISS")
        #expect(payment.isPending == false)
        #expect(payment.translatedDueDate == "28 September 2026")
    }

    @Test
    func fetchPaymentsQuery_emptyResponse_returnsNoPayments() async throws {
        mockAPI._stubbedSendResponse = .success(Data("[]".utf8))

        let payments = try await sut.fetchPaymentsQuery(scenario: nil).get().payments

        #expect(payments.isEmpty)
    }

    @Test
    func fetchPaymentsQuery_invalidAmount_returnsDecodingError() async {
        mockAPI._stubbedSendResponse = .success(Data("""
        [{"benefitShortName":"DLA","benefitName":"Disability Living Allowance",\
        "amount":"abc","status":"ISS","dueDate":"2026-10-12"}]
        """.utf8))

        let result = await sut.fetchPaymentsQuery(scenario: nil)

        #expect(result.getError() == .decodingError)
    }

    @Test
    func fetchBenefitTypes_validResponse_decodesBenefitTypes() async throws {
        mockAPI._stubbedSendResponse = .success(Data("""
        [{"code":"AA","name":"Attendance Allowance",\
        "frequency":"Usually every 4 weeks","url":"https://www.gov.uk/attendance-allowance"}]
        """.utf8))

        let benefitTypes = try await sut.fetchBenefitTypes().get().benefitTypes

        #expect(benefitTypes == [
            .init(
                code: "AA",
                name: "Attendance Allowance",
                frequency: "Usually every 4 weeks",
                url: "https://www.gov.uk/attendance-allowance"
            )
        ])
    }

    @Test
    func fetchResidency_validResponse_decodesSnakeCaseKeys() async throws {
        mockAPI._stubbedSendResponse = .success(Data("""
        {"address_line1":"53 Alexandra Hill","address_line2":"Cyncoed",\
        "post_town":"Cardiff","postcode":"CF23 8ST"}
        """.utf8))

        let residency = try await sut.fetchResidency().get()

        #expect(residency.addressLine1 == "53 Alexandra Hill")
        #expect(residency.postTown == "Cardiff")
    }

    @Test
    func fetchCoreBio_unexpectedShape_returnsDecodingError() async {
        let result = await sut.fetchCoreBio()

        #expect(result.getError() == .decodingError)
    }

    @Test
    func fetchAwardAggregator_success_returnsRawData() async throws {
        let data = try await sut.fetchAwardAggregator().get()

        #expect(data == Data("{}".utf8))
    }

    @Test(arguments: [
        (DWPServiceError.httpError(statusCode: 404), DWPServiceError.httpError(statusCode: 404)),
        (URLError(.notConnectedToInternet), .networkUnavailable),
        (URLError(.timedOut), .unknown),
        (SigningError.invalidSignature, .unknown)
    ] as [(Error, DWPServiceError)])
    func failure_mapsError(error: Error, expected: DWPServiceError) async {
        mockAPI._stubbedSendResponse = .failure(error)

        let result = await sut.fetchNationality()

        #expect(result.getError() == expected)
    }
}
