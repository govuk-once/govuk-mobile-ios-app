import Foundation
import XCTest
import UIKit
import GovKit

@testable import govuk_ios

@MainActor
class BenefitsPaymentHistoryViewSnapshotTests: SnapshotTestCase {
    func test_paymentHistory_firstPage_light_rendersCorrectly() async throws {
        let viewModel = try await makeViewModel(benefitShortName: "SP")

        VerifySnapshotInNavigationController(
            viewController: makeViewController(viewModel: viewModel),
            mode: .light
        )
    }

    func test_paymentHistory_firstPage_dark_rendersCorrectly() async throws {
        let viewModel = try await makeViewModel(benefitShortName: "SP")

        VerifySnapshotInNavigationController(
            viewController: makeViewController(viewModel: viewModel),
            mode: .dark
        )
    }

    func test_paymentHistory_lastPage_light_rendersCorrectly() async throws {
        let viewModel = try await makeViewModel(benefitShortName: "SP")
        viewModel.goToPage(3)

        VerifySnapshotInNavigationController(
            viewController: makeViewController(viewModel: viewModel),
            mode: .light
        )
    }

    func test_paymentHistory_manyPages_middlePage_light_rendersCorrectly() {
        let payments = (1...108).map {
            BenefitsPaymentsQueryResponse.Payment(
                benefitShortName: "JSA",
                benefitName: "Jobseeker's Allowance",
                amount: 90.5,
                status: "ISS",
                dueDate: "2026-01-01",
                translatedDueDate: "Payment \($0)"
            )
        }
        let viewModel = BenefitsPaymentHistoryViewModel(
            paymentHistory: BenefitPaymentHistory(
                benefitName: "Jobseeker's Allowance",
                benefitShortName: "JSA",
                frequency: "Usually every 2 weeks",
                guidanceURL: URL(string: "https://www.gov.uk/jobseekers-allowance"),
                payments: payments
            ),
            openURLAction: { _ in },
            dismissAction: { }
        )
        viewModel.goToPage(7)

        VerifySnapshotInNavigationController(
            viewController: makeViewController(viewModel: viewModel),
            mode: .light
        )
    }

    func test_paymentHistory_singlePage_light_rendersCorrectly() async throws {
        let viewModel = try await makeViewModel(benefitShortName: "DLA")

        VerifySnapshotInNavigationController(
            viewController: makeViewController(viewModel: viewModel),
            mode: .light
        )
    }

    func test_paymentHistory_empty_light_rendersCorrectly() async throws {
        let viewModel = try await makeViewModel(benefitShortName: "ESA")

        VerifySnapshotInNavigationController(
            viewController: makeViewController(viewModel: viewModel),
            mode: .light
        )
    }

    private func makeViewModel(
        benefitShortName: String
    ) async throws -> BenefitsPaymentHistoryViewModel {
        var paymentHistory: BenefitPaymentHistory?
        let containerViewModel = BenefitsContainerViewModel(
            benefitsService: BenefitsService(
                dwpServiceClient: MockDWPServiceClient.arranged
            ),
            paymentHistoryAction: { paymentHistory = $0 },
            now: { DWPDateFormatter.date(fromISODate: "2026-12-07")!.addingTimeInterval(12 * 60 * 60) }
        )
        await containerViewModel.loadBenefits()
        let card = try XCTUnwrap(
            containerViewModel.benefits.first { $0.shortName == benefitShortName }
        )
        containerViewModel.showPaymentHistory(for: card)
        return BenefitsPaymentHistoryViewModel(
            paymentHistory: try XCTUnwrap(paymentHistory),
            openURLAction: { _ in },
            dismissAction: { }
        )
    }

    private func makeViewController(
        viewModel: BenefitsPaymentHistoryViewModel
    ) -> UIViewController {
        let view = BenefitsPaymentHistoryView(
            viewModel: viewModel,
            accessibilityAnnouncer: AccessibilityAnnouncerService()
        )
        return HostingViewController(rootView: view)
    }
}
