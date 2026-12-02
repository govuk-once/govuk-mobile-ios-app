import Foundation
import GovKit
import UIKit

@testable import govuk_ios

@MainActor
final class MockBenefitsCoordinatorBuilder: BenefitsCoordinatorBuilding {
    var _stubbedBenefitsContainerCoordinator: BaseCoordinator?
    var _receivedBenefitsContainerNavigationController: UINavigationController?
    var _receivedBenefitsContainerViewControllerBuilder: BenefitsViewControllerBuilding?
    var _receivedBenefitsContainerTopic: DisplayableTopic?

    func benefitsContainer(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        topic: DisplayableTopic
    ) -> BaseCoordinator {
        _receivedBenefitsContainerNavigationController = navigationController
        _receivedBenefitsContainerViewControllerBuilder = viewControllerBuilder
        _receivedBenefitsContainerTopic = topic
        return _stubbedBenefitsContainerCoordinator ?? MockBaseCoordinator()
    }

    var _stubbedBenefitsAccountLinkingCoordinator: BaseCoordinator?
    var _receivedBenefitsAccountLinkingNavigationController: UINavigationController?
    var _receivedBenefitsAccountLinkingViewControllerBuilder: BenefitsViewControllerBuilding?
    var _receivedBenefitsAccountLinkingCoordinatorBuilder: BenefitsCoordinatorBuilding?
    var _receivedBenefitsAccountLinkingOnLinkingComplete: (() -> Void)?

    func benefitsAccountLinking(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        coordinatiorBuilder: BenefitsCoordinatorBuilding,
        onLinkingComplete: @escaping () -> Void
    ) -> BaseCoordinator {
        _receivedBenefitsAccountLinkingNavigationController = navigationController
        _receivedBenefitsAccountLinkingViewControllerBuilder = viewControllerBuilder
        _receivedBenefitsAccountLinkingCoordinatorBuilder = coordinatiorBuilder
        _receivedBenefitsAccountLinkingOnLinkingComplete = onLinkingComplete
        return _stubbedBenefitsAccountLinkingCoordinator ?? MockBaseCoordinator()
    }

    var _stubbedBenefitsAccountConfirmationCoordinator: BaseCoordinator?
    var _receivedBenefitsAccountConfirmationNavigationController: UINavigationController?
    var _receivedBenefitsAccountConfirmationViewControllerBuilder: BenefitsViewControllerBuilding?
    var _receivedBenefitsAccountConfirmationOnLinkingComplete: (() -> Void)?

    func benefitsAccountConfirmationCoordinator(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        onLinkingComplete: @escaping () -> Void
    ) -> BaseCoordinator {
        _receivedBenefitsAccountConfirmationNavigationController = navigationController
        _receivedBenefitsAccountConfirmationViewControllerBuilder = viewControllerBuilder
        _receivedBenefitsAccountConfirmationOnLinkingComplete = onLinkingComplete
        return _stubbedBenefitsAccountConfirmationCoordinator ?? MockBaseCoordinator()
    }
}

