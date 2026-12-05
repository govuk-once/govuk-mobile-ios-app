import Foundation
import GovKit
import UIKit

@MainActor
final class BenefitsAccountLinkingCoordinator: BaseCoordinator {
    private let viewControllerBuilder: BenefitsViewControllerBuilding
    private let coordinatorBuilder: BenefitsCoordinatorBuilding
    private let onLinkingComplete: () -> Void

    init(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        coordinatorBuilder: BenefitsCoordinatorBuilding,
        onLinkingComplete: @escaping () -> Void
    ) {
        self.viewControllerBuilder = viewControllerBuilder
        self.coordinatorBuilder = coordinatorBuilder
        self.onLinkingComplete = onLinkingComplete
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        let viewController = viewControllerBuilder
            .makeBenefitsLinkingAccountView(
                linkAction: { [weak self] in
                    self?.navigateToConfirmationView()
                }, dismissAction: { [weak self ] in
                    self?.dismissAction()
                }
            )
        set(viewController)
    }

    private func navigateToConfirmationView() {
        let coordinator = coordinatorBuilder .benefitsAccountConfirmation(
            navigationController: root,
            viewControllerBuilder: viewControllerBuilder,
            onLinkingComplete: onLinkingComplete
        )
        start(coordinator)
    }

    private func dismissAction() {
        self.root.dismiss(animated: true)
    }
}
