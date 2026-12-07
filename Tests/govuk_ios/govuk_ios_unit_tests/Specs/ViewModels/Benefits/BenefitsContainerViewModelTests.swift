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
    func init_setsDefaultTab_and_loadsBenefits() {
        let sut = BenefitsContainerViewModel(now: { Self.fixedNow })

        #expect(sut.selectedTab == .yourBenefits)
        #expect(sut.benefits.count == 7)
    }

    @Test
    func loadBenefits_mapsExpectedBenefitsFromResponse() {
        let sut = BenefitsContainerViewModel(now: { Self.fixedNow })

        let dla = sut.benefits.first { $0.title == "Disability Living Allowance" }
        #expect(dla?.frequency == "Paid every 4 weeks")
        #expect(dla?.amount == "£500.00")
        #expect(dla?.nextPaymentText == "14 November 2026 (4 days ago)")
        #expect(dla?.category == .yourBenefits)

        let pip = sut.benefits.first { $0.title == "Personal Independence Payment" }
        #expect(pip?.frequency == "Paid every 4 weeks")
        #expect(pip?.amount == "£2,000.00")
        #expect(pip?.nextPaymentText == "14 November 2026 (4 days ago)")
        #expect(pip?.category == .yourBenefits)

        let pensionCredit = sut.benefits.first { $0.title == "Pension Credit" }
        #expect(pensionCredit?.frequency == "Paid every 4 weeks")
        #expect(pensionCredit?.amount == "£500.00")
        #expect(pensionCredit?.category == .yourBenefits)

        let jsa = sut.benefits.first { $0.title == "Jobseeker's Allowance" }
        #expect(jsa?.frequency == "Paid every 2 weeks")
        #expect(jsa?.amount == "£500.00")
        #expect(jsa?.category == .yourBenefits)
    }

    @Test
    func loadBenefits_deduplicatesBenefits_and_formatsUpcomingDays() {
        let upcomingPip = PaymentItem(
            status: "ISS",
            statusCode: 1,
            statusDescription: "Issued",
            amountsPerBenefitCode: [
                BenefitAmount(
                    benefitCode: 5100,
                    benefitShortName: "PIP",
                    benefitName: "Personal Independence Payment",
                    amount: 737.20
                )
            ],
            issueDate: "2026-11-20",
            dueDate: "2026-11-20",
            netAmount: 737.20,
            deductionValue: 0,
            benefitCodes: Array([5100]),
            amount: 737.20,
            translatedDueDate: "20 November 2026"
        )

        let previousPip = PaymentItem(
            status: "ISS",
            statusCode: 1,
            statusDescription: "Issued",
            amountsPerBenefitCode: [
                BenefitAmount(
                    benefitCode: 5100,
                    benefitShortName: "PIP",
                    benefitName: "Personal Independence Payment",
                    amount: 500.00
                )
            ],
            issueDate: "2026-11-11",
            dueDate: "2026-11-11",
            netAmount: 500.00,
            deductionValue: 0,
            benefitCodes: Array([5100]),
            amount: 500.00,
            translatedDueDate: "11 November 2026"
        )

        let stubResponse = AwardDetailsResponse(
            statusCode: 200,
            status: "success",
            data: AwardDetailsData(
                ameLastIssued: PaymentSection(statusCode: 200, status: "success", data: [previousPip]),
                ameUpcoming: PaymentSection(statusCode: 200, status: "success", data: [upcomingPip])
            )
        )

        let sut = BenefitsContainerViewModel(
            fetchPayments: { stubResponse },
            now: { Self.fixedNow }
        )

        #expect(sut.benefits.count == 1)
        #expect(sut.benefits.first?.amount == "£737.20")
        #expect(sut.benefits.first?.nextPaymentText == "20 November 2026 (in 2 days)")
    }

    @Test
    func loadBenefits_whenFetchThrows_setsEmptyBenefits() {
        struct StubError: Error {}

        let sut = BenefitsContainerViewModel(fetchPayments: { throw StubError() })

        #expect(sut.benefits.isEmpty)
    }

    @Test
    func filteredBenefits_whenYourBenefitsSelected_returnsOnlyYourBenefits() {
        let sut = BenefitsContainerViewModel(now: { Self.fixedNow })
        sut.selectedTab = .yourBenefits

        let filtered = sut.filteredBenefits

        #expect(filtered.count == 7)
        #expect(filtered.allSatisfy { $0.category == .yourBenefits })
    }

    @Test
    func filteredBenefits_whenOtherBenefitsSelected_returnsEmpty() {
        let sut = BenefitsContainerViewModel(now: { Self.fixedNow })
        sut.selectedTab = .otherBenefits

        let filtered = sut.filteredBenefits

        #expect(filtered.isEmpty)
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
