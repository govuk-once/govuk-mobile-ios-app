import Foundation
import GovKit
import SwiftUI
import UIKit

@MainActor
final class BenefitsContainerCoordinator: BaseCoordinator {
    private let viewControllerBuilder: BenefitsViewControllerBuilding
    private let coordinatorBuilder: CoordinatorBuilder
    private let analyticsService: AnalyticsServiceInterface
    private let topicsService: TopicsServiceInterface
    private let activityService: ActivityServiceInterface
    private let topic: DisplayableTopic

    init(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        coordinatorBuilder: CoordinatorBuilder,
        analyticsService: AnalyticsServiceInterface,
        topicsService: TopicsServiceInterface,
        activityService: ActivityServiceInterface,
        topic: DisplayableTopic
    ) {
        self.viewControllerBuilder = viewControllerBuilder
        self.coordinatorBuilder = coordinatorBuilder
        self.analyticsService = analyticsService
        self.topicsService = topicsService
        self.activityService = activityService
        self.topic = topic
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        root.navigationBar.prefersLargeTitles = true
        let viewController = viewControllerBuilder.makeBenefitsContainerView(
            topic: topic,
            topicsService: topicsService,
            analyticsService: analyticsService,
            activityService: activityService,
            subtopicAction: { [weak self] subtopic in
                self?.pushSubtopic(subtopic)
            },
            stepByStepAction: { [weak self] content in
                self?.pushStepBySteps(content)
            },
            openAction: { [weak self] url in
                self?.presentWebView(url: url)
            }
        )
        push(viewController, animated: false)
    }

    private func pushSubtopic(_ localTopic: DisplayableTopic) {
        guard let builder = viewControllerBuilder as? ViewControllerBuilder else { return }
        let viewController = builder.topicDetail(
            topic: localTopic,
            topicsService: topicsService,
            analyticsService: analyticsService,
            activityService: activityService,
            subtopicAction: { [weak self] nextTopic in
                self?.pushSubtopic(nextTopic)
            },
            stepByStepAction: { [weak self] content in
                self?.pushStepBySteps(content)
            },
            openAction: { [weak self] url in
                self?.presentWebView(url: url)
            },
            widgetView: nil
        )
        push(viewController, animated: true)
    }

    private func pushStepBySteps(_ localContent: [TopicDetailResponse.Content]) {
        guard let builder = viewControllerBuilder as? ViewControllerBuilder else { return }
        let viewController = builder.stepByStep(
            content: localContent,
            analyticsService: analyticsService,
            activityService: activityService,
            selectedAction: { [weak self] content in
                self?.presentWebView(url: content.url)
            }
        )
        push(viewController, animated: true)
    }

    private func presentWebView(url: URL) {
        let coordinator = coordinatorBuilder.safari(
            navigationController: root,
            url: url,
            fullScreen: true
        )
        start(coordinator, url: url)
    }
}
