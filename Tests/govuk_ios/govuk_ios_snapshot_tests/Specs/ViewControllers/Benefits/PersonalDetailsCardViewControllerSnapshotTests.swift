import Foundation
import XCTest
import UIKit
import GovKit


@testable import govuk_ios

@MainActor
class PersonalDetailsCardViewControllerSnapshotTests: SnapshotTestCase {
    func test_personalDetailsCard_light_rendersCorrectly() {
        let view = PersonalDetailsCardView(
            fullName: "test name",
            onViewPersonalDetails: {}
        )
        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .light
        )
    }
    
    func test_personalDetails_dark_rendersCorrectly() {
        let view = PersonalDetailsCardView(
            fullName: "testName",
            onViewPersonalDetails: {}
        )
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



