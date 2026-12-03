
import Foundation
import XCTest
import UIKit
import GovKit

@testable import govuk_ios

@MainActor
class BenefitsLinkingAccountViewControllerSnapshotTests: SnapshotTestCase {
    func test_benefitsLinkingAccountView_light_rendersCorrectly() {
        let viewModel = BenefitsLinkingAccountViewModel(
            linkAction: {},
            dismissAction: {}
        )
        let view = BenefitsLinkingAccountView(viewModel: viewModel)
        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .light
        )
    }
    
    func test_benefitsLinkingAccountView_dark_rendersCorrectly() {
        let viewModel = BenefitsLinkingAccountViewModel(
            linkAction: {},
            dismissAction: {}
        )
        let view = BenefitsLinkingAccountView(viewModel: viewModel)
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


