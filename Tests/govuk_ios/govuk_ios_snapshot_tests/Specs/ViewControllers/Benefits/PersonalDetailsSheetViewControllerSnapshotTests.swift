import Foundation
import XCTest
import UIKit
import GovKit


@testable import govuk_ios

@MainActor
class PersonalDetailsSheetViewControllerSnapshotTests: SnapshotTestCase {
    func test_personalDetails_light_rendersCorrectly() {
        let model = BenefitsPersonalDetails(
            fullName: "Name",
            dateOfBirth: "Date",
            nationalInsuranceNumber: "xxxx",
            homeAddress: ["Address"],
            mobilePhone: "Number",
            emailAddress: "Address"
        )
        let view = PersonalDetailsSheetView(
            details: model,
            onDismiss: {}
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
        let model = BenefitsPersonalDetails(
            fullName: "Name",
            dateOfBirth: "Date",
            nationalInsuranceNumber: "xxxx",
            homeAddress: ["Address"],
            mobilePhone: "Number",
            emailAddress: "Address"
        )
        let view = PersonalDetailsSheetView(
            details: model,
            onDismiss: {}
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


