import Testing
import Foundation

@testable import govuk_ios

@MainActor
struct BenefitsContainerViewModelTests {

    @Test
    func init_setsDefaultTab_and_hasNoBenefits() {
        let sut = BenefitsContainerViewModel(
            paymentsService: MockBenefitsPaymentsService(),
            paymentHistoryAction: { _ in }
        )

        #expect(sut.selectedTab == .yourBenefits)
        #expect(sut.benefits.isEmpty)
    }

    @Test
    func loadBenefits_success_mapsUpcomingPaymentsToCards() async {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [
            .arrange(
                benefitShortName: "DLA",
                benefitName: "Disability Living Allowance",
                amount: 1000.5,
                translatedDueDate: "14 November 2026"
            ),
            .arrange(benefitShortName: "XX", benefitName: "Unknown benefit"),
            .arrange(hasBenefitAmounts: false)
        ]
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { _ in }
        )

        await sut.loadBenefits()

        #expect(sut.benefits.count == 2)
        let card = sut.benefits.first
        #expect(card?.title == "Disability Living Allowance")
        #expect(card?.shortName == "DLA")
        #expect(card?.frequency == "Usually every 4 weeks")
        #expect(card?.amount == "£1,000.50")
        #expect(card?.nextPaymentText == "14 November 2026")
        #expect(card?.category == .yourBenefits)
        #expect(card?.isAmountHidden == true)
        #expect(sut.benefits.last?.frequency == "")
    }

    @Test
    func loadBenefits_failure_clearsBenefits() async {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [.arrange]
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { _ in }
        )
        await sut.loadBenefits()
        #expect(sut.benefits.count == 1)

        mockService._stubbedError = URLError(.notConnectedToInternet)
        await sut.loadBenefits()

        #expect(sut.benefits.isEmpty)
    }

    @Test
    func showPaymentHistory_filtersAndSortsMostRecentFirst() async throws {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [.arrange(benefitShortName: "SP")]
        mockService._stubbedPaymentHistory = [
            .arrange(benefitShortName: "SP", dueDate: "2026-08-15"),
            .arrange(benefitShortName: "DLA", dueDate: "2026-10-12"),
            .arrange(benefitShortName: "SP", dueDate: "2026-10-11"),
            .arrange(benefitShortName: "SP", dueDate: "2025-12-06")
        ]
        var receivedHistory: BenefitPaymentHistory?
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { receivedHistory = $0 }
        )
        await sut.loadBenefits()
        let card = try #require(sut.benefits.first)

        sut.showPaymentHistory(for: card)

        #expect(receivedHistory?.benefitName == "State Pension")
        #expect(receivedHistory?.benefitShortName == "SP")
        #expect(receivedHistory?.frequency == "Usually every 4 weeks")
        #expect(receivedHistory?.payments.map(\.dueDate) == [
            "2026-10-11",
            "2026-08-15",
            "2025-12-06"
        ])
    }

    @Test
    func showPaymentHistory_noMatchingPayments_sendsEmptyHistory() async throws {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [
            .arrange(
                benefitShortName: "ESA",
                benefitName: "Employment and Support Allowance"
            )
        ]
        mockService._stubbedPaymentHistory = [.arrange(benefitShortName: "SP")]
        var receivedHistory: BenefitPaymentHistory?
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { receivedHistory = $0 }
        )
        await sut.loadBenefits()
        let card = try #require(sut.benefits.first)

        sut.showPaymentHistory(for: card)

        #expect(receivedHistory?.benefitShortName == "ESA")
        #expect(receivedHistory?.payments.isEmpty == true)
    }

    @Test
    func filteredBenefits_returnsBenefitsForSelectedTab() async {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [.arrange, .arrange(benefitShortName: "DLA")]
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { _ in }
        )
        await sut.loadBenefits()

        sut.selectedTab = .yourBenefits
        #expect(sut.filteredBenefits.count == 2)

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
}
