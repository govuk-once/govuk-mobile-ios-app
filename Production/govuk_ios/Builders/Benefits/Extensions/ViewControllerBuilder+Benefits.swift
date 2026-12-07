import Foundation
import GovKit
import SwiftUI
import UIKit

@MainActor
protocol BenefitsViewControllerBuilding: AnyObject {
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
    ) -> UIViewController

    func makeBenefitsLinkingAccountView(
        linkAction: @escaping () -> Void,
        dismissAction: @escaping () -> Void
    ) -> UIViewController

    func makeBenefitsLinkingConfirmationView(
        continueAction: @escaping () -> Void
    ) -> UIViewController

    func makeBenefitsPaymentHistoryView(
        paymentHistory: BenefitPaymentHistory,
        openURLAction: @escaping (URL) -> Void,
        dismissAction: @escaping () -> Void
    ) -> UIViewController
}

@MainActor
extension ViewControllerBuilder: BenefitsViewControllerBuilding {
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
        let actions = TopicDetailViewModel.Actions(
            subtopicAction: subtopicAction,
            stepByStepAction: stepByStepAction,
            openAction: openAction
        )
        let topicViewModel = TopicDetailViewModel(
            topic: topic,
            topicsService: topicsService,
            analyticsService: analyticsService,
            activityService: activityService,
            urlOpener: UIApplication.shared,
            actions: actions
        )

        let viewModel = BenefitsContainerViewModel(
            paymentsService: paymentsService,
            paymentHistoryAction: paymentHistoryAction
        )
        let view = BenefitsContainerView(viewModel: viewModel) {
            TopicDetailView(
                viewModel: topicViewModel,
                widgetView: nil,
                showHeader: false
            )
        }

        let viewController = HostingViewController(
            rootView: view
        )
        viewController.navigationController?.navigationBar.prefersLargeTitles = true

        viewController.view.backgroundColor = .clear
        viewController.title = "Benefits"
        viewController.navigationItem.largeTitleDisplayMode = .always
        return viewController
    }

    func makeBenefitsLinkingAccountView(
        linkAction: @escaping () -> Void,
        dismissAction: @escaping () -> Void
    ) -> UIViewController {
        let viewModel = BenefitsLinkingAccountViewModel(
            linkAction: linkAction,
            dismissAction: dismissAction
        )
        let view = BenefitsLinkingAccountView(
            viewModel: viewModel
        )
        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .clear
        viewController.navigationItem.largeTitleDisplayMode = .always
        return viewController
    }

    func makeBenefitsLinkingConfirmationView(
        continueAction: @escaping () -> Void
    ) -> UIViewController {
        let viewModel = BenefitsAccountConfirmationViewModel(
            continueAction: continueAction
        )
        let view = BenefitsAccountConfirmationView(
            viewModel: viewModel
        )
        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .clear
        viewController.navigationItem.largeTitleDisplayMode = .always
        return viewController
    }

    func makeBenefitsPaymentHistoryView(
        paymentHistory: BenefitPaymentHistory,
        openURLAction: @escaping (URL) -> Void,
        dismissAction: @escaping () -> Void
    ) -> UIViewController {
        let viewModel = BenefitsPaymentHistoryViewModel(
            paymentHistory: paymentHistory,
            openURLAction: openURLAction,
            dismissAction: dismissAction
        )
        let view = BenefitsPaymentHistoryView(
            viewModel: viewModel,
            accessibilityAnnouncer: AccessibilityAnnouncerService()
        )
        let viewController = HostingViewController(rootView: view)
        viewController.navigationItem.largeTitleDisplayMode = .never
        return viewController
    }
}
