
import Foundation
import XCTest
import UIKit
import GovKit

@testable import govuk_ios

@MainActor
class BenefitsAccountConfirmationViewControllerSnapshotTests: SnapshotTestCase {
    func test_benefitsAccountsConfirmation_light_rendersCorrectly() {
        let viewModel = BenefitsAccountConfirmationViewModel(continueAction: {})
        let view = BenefitsAccountConfirmationView(viewModel: viewModel)
        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .light
        )
    }
    
    func test_benefitsAccountsConfirmation_dark_rendersCorrectly() {
        let viewModel = BenefitsAccountConfirmationViewModel(continueAction: {})
        let view = BenefitsAccountConfirmationView(viewModel: viewModel)
        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .dark
        )
    }
}

