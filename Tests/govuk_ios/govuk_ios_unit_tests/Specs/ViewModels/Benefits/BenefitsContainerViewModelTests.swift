import Foundation
import Testing

@testable import govuk_ios

@MainActor
struct BenefitsContainerViewModelTests {

    private static let fixedNow: Date = {
        var components = DateComponents()
        components.year = 2026
        components.month = 11
        components.day = 18
        return Calendar.current.date(from: components)!
    }()

    @Test
    func init_setsDefaultTab_and_hasNoBenefits() {
        let sut = BenefitsContainerViewModel(
            paymentsService: MockBenefitsPaymentsService(),
            paymentHistoryAction: { _ in },
            now: { Self.fixedNow }
        )

        #expect(sut.selectedTab == .yourBenefits)
        #expect(sut.benefits.isEmpty)
    }

    @Test
    func loadBenefits_success_mapsUpcomingPaymentsToCards() async {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [
            BenefitsAwardDetailsResponse.Payment(
                amount: 1000.5,
                dueDate: "2026-11-14",
                translatedDueDate: "14 November 2026",
                amountsPerBenefitCode: [
                    .init(
                        benefitShortName: "DLA",
                        benefitName: "Disability Living Allowance"
                    )
                ]
            ),
            .arrange(benefitShortName: "XX", benefitName: "Unknown benefit"),
            .arrange(hasBenefitAmounts: false)
        ]
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { _ in },
            now: { Self.fixedNow }
        )

        await sut.loadBenefits()

        #expect(sut.benefits.count == 2)
        let card = sut.benefits.first
        #expect(card?.title == "Disability Living Allowance")
        #expect(card?.shortName == "DLA")
        #expect(card?.frequency == "Usually every 4 weeks")
        #expect(card?.amount == "£1,000.50")
        #expect(card?.nextPaymentText == "14 November 2026 (4 days ago)")
        #expect(card?.category == .yourBenefits)
        #expect(card?.isAmountHidden == true)
        #expect(sut.benefits.last?.frequency == "")
    }

    @Test(arguments: [
        ("2026-11-14", "14 November 2026", "14 November 2026 (4 days ago)"),
        ("2026-11-17", "17 November 2026", "17 November 2026 (1 day ago)"),
        ("2026-11-18", "18 November 2026", "18 November 2026 (today)"),
        ("2026-11-19", "19 November 2026", "19 November 2026 (in 1 day)"),
        ("2026-11-20", "20 November 2026", "20 November 2026 (in 2 days)")
    ])
    func loadBenefits_formatsRelativeNextPaymentText(
        dueDate: String,
        translatedDueDate: String,
        expectedText: String
    ) async {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [
            BenefitsAwardDetailsResponse.Payment(
                amount: 500,
                dueDate: dueDate,
                translatedDueDate: translatedDueDate,
                amountsPerBenefitCode: [
                    .init(
                        benefitShortName: "PIP",
                        benefitName: "Personal Independence Payment"
                    )
                ]
            )
        ]
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { _ in },
            now: { Self.fixedNow }
        )

        await sut.loadBenefits()

        #expect(sut.benefits.first?.nextPaymentText == expectedText)
    }

    @Test
    func loadBenefits_failure_clearsBenefits() async {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [.arrange]
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { _ in },
            now: { Self.fixedNow }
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
            paymentHistoryAction: { receivedHistory = $0 },
            now: { Self.fixedNow }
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
            paymentHistoryAction: { receivedHistory = $0 },
            now: { Self.fixedNow }
        )
        await sut.loadBenefits()
        let card = try #require(sut.benefits.first)

        sut.showPaymentHistory(for: card)

        #expect(receivedHistory?.benefitName == "Employment and Support Allowance")
        #expect(receivedHistory?.benefitShortName == "ESA")
        #expect(receivedHistory?.payments.isEmpty == true)
    }

    @Test
    func filteredBenefits_filtersBySelectedTab() async {
        let mockService = MockBenefitsPaymentsService()
        mockService._stubbedUpcomingPayments = [
            .arrange(benefitShortName: "DLA", benefitName: "Disability Living Allowance")
        ]
        let sut = BenefitsContainerViewModel(
            paymentsService: mockService,
            paymentHistoryAction: { _ in },
            now: { Self.fixedNow }
        )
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
}

