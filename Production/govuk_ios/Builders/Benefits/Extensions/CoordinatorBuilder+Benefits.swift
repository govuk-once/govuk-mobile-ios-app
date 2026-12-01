import UIKit
import SwiftUI
import GovKit
import Foundation
import FactoryKit

@MainActor
protocol BenefitsCoordinatorBuilding {
    func benefitsContainer(
    navigationController: UINavigationController,
    viewControllerBuilder: BenefitsViewControllerBuilding,
    topic: DisplayableTopic
    ) -> BaseCoordinator

    func benefitsAccountLinking(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        coordinatiorBuilder: BenefitsCoordinatorBuilding,
        onLinkingComplete: @escaping () -> Void
    ) -> BaseCoordinator

    func benefitsAccountConfirmationCoordinator(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        onLinkingComplete: @escaping () -> Void
    ) -> BaseCoordinator
}

@MainActor
extension CoordinatorBuilder: BenefitsCoordinatorBuilding {
    func benefitsAccountLinking(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        coordinatiorBuilder: BenefitsCoordinatorBuilding,
        onLinkingComplete: @escaping () -> Void
    ) -> BaseCoordinator {
        BenefitsAccountLinkingCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: viewControllerBuilder,
            coordinatiorBuilder: coordinatiorBuilder,
            onLinkingComplete: onLinkingComplete
        )
    }

    func benefitsAccountConfirmationCoordinator(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        onLinkingComplete: @escaping () -> Void
    ) -> BaseCoordinator {
        BenefitsAccountConfirmationCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: viewControllerBuilder,
            onLinkingComplete: onLinkingComplete
        )
    }

    func benefitsContainer(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        topic: DisplayableTopic
    ) -> BaseCoordinator {
        BenefitsContainerCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: viewControllerBuilder,
            coordinatorBuilder: self,
            analyticsService: container.analyticsService.resolve(),
            topicsService: container.topicsService.resolve(),
            activityService: container.activityService.resolve(),
            topic: topic
        )
    }
}
