import Foundation
import GovKit
import SwiftUI
import UIKit

@MainActor
final class BenefitsAccountLinkingCoordinator: BaseCoordinator {
    private let viewControllerBuilder: BenefitsViewControllerBuilding
    private let coordinatiorBuilder: BenefitsCoordinatorBuilding
    private let onLinkingComplete: () -> Void

    init(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        coordinatiorBuilder: BenefitsCoordinatorBuilding,
        onLinkingComplete: @escaping () -> Void
    ) {
        self.viewControllerBuilder = viewControllerBuilder
        self.coordinatiorBuilder = coordinatiorBuilder
        self.onLinkingComplete = onLinkingComplete
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        let viewController = viewControllerBuilder
            .makeBenefitsLinkingAccountView(
                linkAction: { [weak self] in
                    self?.navigateToConfirmationView()
                }
            )
        set(viewController)
    }

    func navigateToConfirmationView() {
        let coordinator = coordinatiorBuilder.benefitsAccountConfirmationCoordinator(
            navigationController: root,
            viewControllerBuilder: viewControllerBuilder,
            onLinkingComplete: onLinkingComplete
        )
        start(coordinator)
    }
}
