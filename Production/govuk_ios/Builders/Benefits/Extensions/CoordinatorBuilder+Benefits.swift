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
        coordinatorBuilder: BenefitsCoordinatorBuilding,
        onLinkingComplete: @escaping () -> Void
    ) -> BaseCoordinator

    func benefitsAccountConfirmation(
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
        coordinatorBuilder: BenefitsCoordinatorBuilding,
        onLinkingComplete: @escaping () -> Void
    ) -> BaseCoordinator {
        BenefitsAccountLinkingCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: viewControllerBuilder,
            coordinatorBuilder: coordinatorBuilder,
            onLinkingComplete: onLinkingComplete
        )
    }

    func benefitsAccountConfirmation(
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
            paymentsService: container.benefitsPaymentsService.resolve(),
            topic: topic
        )
    }
}
