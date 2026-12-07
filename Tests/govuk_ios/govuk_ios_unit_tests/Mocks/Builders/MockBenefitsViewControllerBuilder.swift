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
    var _receivedBenefitsPaymentsService: BenefitsPaymentsServiceInterface?
    var _receivedBenefitsPaymentHistoryAction: ((BenefitPaymentHistory) -> Void)?

    // swiftlint:disable:next function_parameter_count
    func makeBenefitsContainerView(
        topic: DisplayableTopic,
        topicsService: TopicsServiceInterface,
        analyticsService: AnalyticsServiceInterface,
        activityService: ActivityServiceInterface,
        subtopicAction: @escaping (DisplayableTopic) -> Void,
        stepByStepAction: @escaping ([TopicDetailResponse.Content]) -> Void,
        openAction: @escaping (URL) -> Void,
        paymentsService: BenefitsPaymentsServiceInterface,
        paymentHistoryAction: @escaping (BenefitPaymentHistory) -> Void
    ) -> UIViewController {
        _receivedBenefitsSubtopicAction = subtopicAction
        _receivedBenefitsStepByStepAction = stepByStepAction
        _receivedBenefitsOpenAction = openAction
        _receivedBenefitsPaymentsService = paymentsService
        _receivedBenefitsPaymentHistoryAction = paymentHistoryAction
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

    var _stubbedBenefitsPaymentHistoryVC: UIViewController?
    var _receivedPaymentHistory: BenefitPaymentHistory?
    var _receivedPaymentHistoryOpenURLAction: ((URL) -> Void)?
    var _receivedPaymentHistoryDismissAction: (() -> Void)?

    func makeBenefitsPaymentHistoryView(
        paymentHistory: BenefitPaymentHistory,
        openURLAction: @escaping (URL) -> Void,
        dismissAction: @escaping () -> Void
    ) -> UIViewController {
        _receivedPaymentHistory = paymentHistory
        _receivedPaymentHistoryOpenURLAction = openURLAction
        _receivedPaymentHistoryDismissAction = dismissAction
        return _stubbedBenefitsPaymentHistoryVC ?? UIViewController()
    }
}

