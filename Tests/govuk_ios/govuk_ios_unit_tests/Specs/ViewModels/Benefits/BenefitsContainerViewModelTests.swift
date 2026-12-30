import Foundation
import Testing

@testable import govuk_ios

@MainActor
struct BenefitsContainerViewModelTests {

    private static let fixedNow: Date = DWPDateFormatter.date(fromISODate: "2026-12-21")!
        .addingTimeInterval(12 * 60 * 60)

    @Test
    func init_setsDefaults() {
        let sut = makeSUT(service: MockBenefitsService())

        #expect(sut.selectedTab == .yourBenefits)
        #expect(sut.selectedScenario == .historicFutureAndPending)
        #expect(sut.benefits.isEmpty)
        #expect(sut.isLoading)
        #expect(sut.personalDetails == nil)
    }

    @Test
    func loadBenefits_requestsScenarioSevenAndBuildsCards() async {
        let mockService = MockBenefitsService()
        mockService._stubbedBenefitTypes = BenefitTypesResponse.BenefitType.arrangeAll
        mockService._stubbedPayments["SCENARIO-7"] = [
            .arrange(status: "PEN", dueDate: "2027-01-04", translatedDueDate: "4 January 2027"),
            .arrange(benefitShortName: "PIP", benefitName: "Personal Independence Payment",
                     dueDate: "2026-11-14", translatedDueDate: "14 November 2026")
        ]
        let sut = makeSUT(service: mockService)

        await sut.loadBenefits()

        #expect(mockService._receivedScenarios == ["SCENARIO-7"])
        #expect(sut.benefits.map(\.shortName) == ["SP", "PIP"])
        #expect(sut.benefits.first?.frequency == "Usually every 4 weeks")
        #expect(sut.benefits.first?.paymentDetail == "4 January 2027 (in 14 days)")
        #expect(sut.benefits.last?.paymentHeadline == "No upcoming payments")
        #expect(sut.isLoading == false)
    }

    @Test
    func loadBenefits_failure_showsNoCardsAndStopsLoading() async {
        let mockService = MockBenefitsService()
        mockService._stubbedError = DWPServiceError.unknown
        let sut = makeSUT(service: mockService)

        await sut.loadBenefits()

        #expect(sut.benefits.isEmpty)
        #expect(sut.isLoading == false)
    }

    @Test
    func loadBenefits_benefitTypesMissing_showsCardsWithoutFrequency() async {
        let mockService = MockBenefitsService()
        mockService._stubbedPayments["SCENARIO-7"] = [.arrange]
        let sut = makeSUT(service: mockService)

        await sut.loadBenefits()

        #expect(sut.benefits.count == 1)
        #expect(sut.benefits.first?.frequency == "")
    }

    @Test
    func selectScenario_newScenario_reloadsPaymentsAndCards() async {
        let mockService = MockBenefitsService()
        mockService._stubbedPayments["SCENARIO-7"] = [.arrange]
        let sut = makeSUT(service: mockService)
        await sut.loadBenefits()

        await sut.selectScenario(.historic)

        #expect(sut.selectedScenario == .historic)
        #expect(mockService._receivedScenarios == ["SCENARIO-7", "SCENARIO-2"])
        #expect(sut.benefits.isEmpty)
    }

    @Test
    func selectScenario_sameScenario_doesNotReload() async {
        let mockService = MockBenefitsService()
        let sut = makeSUT(service: mockService)
        await sut.loadBenefits()

        await sut.selectScenario(.historicFutureAndPending)

        #expect(mockService._receivedScenarios == ["SCENARIO-7"])
    }

    @Test
    func showPaymentHistory_sendsHistoricPaymentsOnlyWithGuidance() async throws {
        let mockService = MockBenefitsService()
        mockService._stubbedBenefitTypes = BenefitTypesResponse.BenefitType.arrangeAll
        mockService._stubbedPayments["SCENARIO-7"] = [
            .arrange(dueDate: "2026-10-11"),
            .arrange(status: "PEN", dueDate: "2027-01-04"),
            .arrange(dueDate: "2026-12-11"),
            .arrange(benefitShortName: "PIP", dueDate: "2026-12-01")
        ]
        var receivedHistory: BenefitPaymentHistory?
        let sut = makeSUT(service: mockService, paymentHistoryAction: { receivedHistory = $0 })
        await sut.loadBenefits()
        let card = try #require(sut.benefits.first { $0.shortName == "SP" })

        sut.showPaymentHistory(for: card)

        #expect(receivedHistory?.benefitShortName == "SP")
        #expect(receivedHistory?.frequency == "Usually every 4 weeks")
        #expect(receivedHistory?.payments.map(\.dueDate) == ["2026-12-11", "2026-10-11"])
        #expect(receivedHistory?.guidanceURL == URL(string: "https://www.gov.uk/new-state-pension"))
    }

    @Test
    func loadBenefits_personalDetailsSuccess_setsPersonalDetails() async {
        let mockService = MockBenefitsService()
        let details = BenefitsPersonalDetails.arrange
        mockService._stubbedPersonalDetails = details
        let sut = makeSUT(service: mockService)

        await sut.loadBenefits()

        #expect(sut.personalDetails == details)
    }

    @Test
    func loadBenefits_personalDetailsFailure_leavesPersonalDetailsNil() async {
        let sut = makeSUT(service: MockBenefitsService())

        await sut.loadBenefits()

        #expect(sut.personalDetails == nil)
    }

    @Test
    func filteredBenefits_filtersBySelectedTab() async {
        let mockService = MockBenefitsService()
        mockService._stubbedPayments["SCENARIO-7"] = [.arrange]
        let sut = makeSUT(service: mockService)
        await sut.loadBenefits()

        sut.selectedTab = .yourBenefits
        #expect(sut.filteredBenefits.count == 1)

        sut.selectedTab = .otherBenefits
        #expect(sut.filteredBenefits.isEmpty)
    }

    @Test
    func benefitsTab_properties_returnExpectedValues() {
        #expect(BenefitsTab.allCases == [.yourBenefits, .otherBenefits])

        #expect(BenefitsTab.yourBenefits.id == "yourBenefits")
        #expect(BenefitsTab.yourBenefits.title == "Your Benefits")

        #expect(BenefitsTab.otherBenefits.id == "otherBenefits")
        #expect(BenefitsTab.otherBenefits.title == "Other Benefits")
    }

    private func makeSUT(
        service: MockBenefitsService,
        paymentHistoryAction: @escaping (BenefitPaymentHistory) -> Void = { _ in }
    ) -> BenefitsContainerViewModel {
        BenefitsContainerViewModel(
            benefitsService: service,
            paymentHistoryAction: paymentHistoryAction,
            now: { Self.fixedNow }
        )
    }
}
