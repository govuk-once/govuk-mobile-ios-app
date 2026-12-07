import Foundation
import Testing

@testable import govuk_ios

@Suite
struct BenefitsPaymentsServiceTests {
    @Test
    func fetchUpcomingPayments_mainBundle_returnsUpcomingPayments() async throws {
        let sut = BenefitsPaymentsService(bundle: .main)

        let payments = try await sut.fetchUpcomingPayments()

        let shortNames = payments.compactMap { $0.amountsPerBenefitCode.first?.benefitShortName }
        #expect(shortNames == ["DLA", "SP", "ESA", "CA"])
        #expect(payments.first?.amount == 500)
        #expect(payments.first?.translatedDueDate == "14 November 2026")
    }

    @Test
    func fetchPaymentHistory_mainBundle_returnsHistoricalPayments() async throws {
        let sut = BenefitsPaymentsService(bundle: .main)

        let payments = try await sut.fetchPaymentHistory()

        #expect(payments.count == 20)
        #expect(payments.filter { $0.benefitShortName == "SP" }.count == 14)
        #expect(payments.contains { $0.benefitShortName == "ESA" } == false)
        #expect(payments.first == .arrange(
            benefitShortName: "DLA",
            benefitName: "Disability Living Allowance",
            awardAmount: 500,
            dueDate: "2026-10-12",
            translatedDueDate: "12 October 2026"
        ))
    }

    @Test
    func fetchUpcomingPayments_missingResource_throwsError() async throws {
        let bundle = try #require(Bundle(url: FileManager.default.temporaryDirectory))
        let sut = BenefitsPaymentsService(bundle: bundle)

        await #expect(throws: BenefitsPaymentsServiceError.self) {
            try await sut.fetchUpcomingPayments()
        }
    }

    @Test
    func fetchPaymentHistory_missingResource_throwsError() async throws {
        let bundle = try #require(Bundle(url: FileManager.default.temporaryDirectory))
        let sut = BenefitsPaymentsService(bundle: bundle)

        await #expect(throws: BenefitsPaymentsServiceError.self) {
            try await sut.fetchPaymentHistory()
        }
    }
}
