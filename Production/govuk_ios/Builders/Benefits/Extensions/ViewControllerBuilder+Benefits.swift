import Foundation
import GovKit
import SwiftUI
import UIKit

@MainActor
protocol BenefitsViewControllerBuilding: AnyObject {
    // swiftlint:disable:next function_parameter_count
    func makeBenefitsContainer(
        topic: DisplayableTopic,
        topicsService: TopicsServiceInterface,
        analyticsService: AnalyticsServiceInterface,
        activityService: ActivityServiceInterface,
        subtopicAction: @escaping (DisplayableTopic) -> Void,
        stepByStepAction: @escaping ([TopicDetailResponse.Content]) -> Void,
        openAction: @escaping (URL) -> Void
    ) -> UIViewController

    func makeBenefitsLinkingAccountView(
        linkAction: @escaping () -> Void
    ) -> UIViewController

    func makeBenefitsLinkingAccountConfirmation(
        continueAction: @escaping () -> Void
    ) -> UIViewController
}

@MainActor
extension ViewControllerBuilder: BenefitsViewControllerBuilding {
    // swiftlint:disable:next function_parameter_count
    func makeBenefitsContainer(
        topic: DisplayableTopic,
        topicsService: TopicsServiceInterface,
        analyticsService: AnalyticsServiceInterface,
        activityService: ActivityServiceInterface,
        subtopicAction: @escaping (DisplayableTopic) -> Void,
        stepByStepAction: @escaping ([TopicDetailResponse.Content]) -> Void,
        openAction: @escaping (URL) -> Void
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

        let containerViewModel = BenefitsContainerViewModel()
        let view = BenefitsContainerView(viewModel: containerViewModel) {
            TopicDetailView(
                viewModel: topicViewModel,
                widgetView: nil,
                showHeader: false
            )
        }

        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .clear
        viewController.title = "Benefits"
        viewController.navigationItem.largeTitleDisplayMode = .always
        return viewController
    }

    func makeBenefitsLinkingAccountView(
        linkAction: @escaping () -> Void
    ) -> UIViewController {
        let viewModel = BenefitsLinkingAccountViewModel(
            linkAction: linkAction
        )
        let view = BenefitsLinkingAccountview(
            viewModel: viewModel
        )
        let viewController = HostingViewController(
            rootView: view
        )
        viewController.view.backgroundColor = .clear
        viewController.navigationItem.largeTitleDisplayMode = .always
        return viewController
    }

    func makeBenefitsLinkingAccountConfirmation(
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
}
