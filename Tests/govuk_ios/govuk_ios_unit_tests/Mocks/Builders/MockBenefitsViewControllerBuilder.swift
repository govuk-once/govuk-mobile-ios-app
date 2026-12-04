import Foundation
import GovKit
import UIKit

@testable import govuk_ios

@MainActor
final class MockBenefitsViewControllerBuilder: BenefitsViewControllerBuilding {

    var _stubbedBenefitsContainerVC: UIViewController?
    var _receivedBenefitsSubtopicAction: ((DisplayableTopic) -> Void)?
    var _receivedBenefitsStepByStepAction: (([TopicDetailResponse.Content]) -> Void)?
    var _receivedBenefitsOpenAction: ((URL) -> Void)?

    // swiftlint:disable:next function_parameter_count
    func makeBenefitsContainerView(
        topic: DisplayableTopic,
        topicsService: TopicsServiceInterface,
        analyticsService: AnalyticsServiceInterface,
        activityService: ActivityServiceInterface,
        subtopicAction: @escaping (DisplayableTopic) -> Void,
        stepByStepAction: @escaping ([TopicDetailResponse.Content]) -> Void,
        openAction: @escaping (URL) -> Void
    ) -> UIViewController {
        _receivedBenefitsSubtopicAction = subtopicAction
        _receivedBenefitsStepByStepAction = stepByStepAction
        _receivedBenefitsOpenAction = openAction
        return _stubbedBenefitsContainerVC ?? UIViewController()
    }

    var _stubbedBenefitsLinkingVC: UIViewController?
    var _receivedBenefitsLinkAction: (() -> Void)?

    func makeBenefitsLinkingAccountView(
        linkAction: @escaping () -> Void,
        dismissAction: @escaping () -> Void
    ) -> UIViewController {
        _receivedBenefitsLinkAction = linkAction
        return _stubbedBenefitsLinkingVC ?? UIViewController()
    }

    var _stubbedBenefitsConfirmationVC: UIViewController?
    var _receivedBenefitsContinueAction: (() -> Void)?

    func makeBenefitsLinkingConfirmationView(
        continueAction: @escaping () -> Void
    ) -> UIViewController {
        _receivedBenefitsContinueAction = continueAction
        return _stubbedBenefitsConfirmationVC ?? UIViewController()
    }
}

