import Foundation
import SwiftUI
import XCTest
import UIKit
import GovKit

@testable import govuk_ios

@MainActor
class BenefitsContainerViewControllerSnapshotTests: SnapshotTestCase {
    private var fixedDate: Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 7
        components.hour = 12
        components.timeZone = TimeZone(identifier: "Europe/London")
        return Calendar(identifier: .gregorian).date(from: components)!
    }

    func test_benefitsContainerView_light_rendersCorrectly() async {
        let viewController = await makeSUT()
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .light
        )
    }

    func test_benefitsContainerView_dark_rendersCorrectly() async {
        let viewController = await makeSUT()
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .dark
        )
    }

    private func makeSUT() async -> HostingViewController<BenefitsContainerView<EmptyView>> {
        let viewModel = BenefitsContainerViewModel(
            benefitsService: BenefitsService(
                dwpServiceClient: MockDWPServiceClient.arranged
            ),
            paymentHistoryAction: { _ in },
            now: { self.fixedDate }
        )
        await viewModel.loadBenefits()
        let view = BenefitsContainerView(
            viewModel: viewModel
        )
        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .govUK.fills.surfaceBackground
        return viewController
    }
}

