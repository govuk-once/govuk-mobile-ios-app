import Foundation
import SwiftUI
import GovKit
import UIKit

final class BenefitsTopicWidgetCoordinator: BaseCoordinator,
                                           TopicWidgetProvider {
    private let widgetViewBuilder: WidgetViewBuilder
    private let analyticsService: AnalyticsServiceInterface
    private let configService: AppConfigServiceInterface
    private let coordinatorBuilder: BenefitsCoordinatorBuilding
    private let viewControllerBuilder: BenefitsViewControllerBuilding
    private var currentTopic: DisplayableTopic?

    init(navigationController: UINavigationController,
         analyticsService: AnalyticsServiceInterface,
         configService: AppConfigServiceInterface,
         coordinatorBuilder: BenefitsCoordinatorBuilding,
         widgetViewBuilder: WidgetViewBuilder,
         viewControllerBuilder: BenefitsViewControllerBuilding) {
        self.analyticsService = analyticsService
        self.configService = configService
        self.coordinatorBuilder = coordinatorBuilder
        self.widgetViewBuilder = widgetViewBuilder
        self.viewControllerBuilder = viewControllerBuilder
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        let navigationController = BaseNavigationController()
        navigationController.navigationBar.prefersLargeTitles = true
        navigationController.navigationItem.backButtonDisplayMode = .minimal

        let coordinator = coordinatorBuilder.benefitsAccountLinking(
            navigationController: navigationController,
            viewControllerBuilder: viewControllerBuilder,
            coordinatiorBuilder: coordinatorBuilder,
            onLinkingComplete: { [weak self] in
                self?.showBenefitsContainer()
            }
        )
        present(coordinator)
    }

    func makeWidget(
        for topic: DisplayableTopic
    ) -> AnyView? {
        guard topic.ref == "benefits",
              configService.isFeatureEnabled(key: .dwp)
        else {
            return nil
        }
        self.currentTopic = topic
        return widgetViewBuilder.makeBenefitsWidget(
            analyticsService: analyticsService,
            linkAction: { [weak self] in
                self?.start()
            }
        )
    }

    private func showBenefitsContainer() {
        guard let topic = currentTopic else { return }

        let containerCoordinator = coordinatorBuilder.benefitsContainer(
            navigationController: root,
            viewControllerBuilder: viewControllerBuilder,
            topic: topic
        )

        root.popViewController(animated: false)
        root.delegate = containerCoordinator
        containerCoordinator.start()
    }
}
