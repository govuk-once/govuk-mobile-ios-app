import Foundation
import GovKit
import SwiftUI
import UIKit

@MainActor
final class BenefitsAccountConfirmationCoordinator: BaseCoordinator {
    private let viewControllerBuilder: BenefitsViewControllerBuilding
    private let onLinkingComplete: () -> Void

    init(
        navigationController: UINavigationController,
        viewControllerBuilder: BenefitsViewControllerBuilding,
        onLinkingComplete: @escaping () -> Void
    ) {
        self.viewControllerBuilder = viewControllerBuilder
        self.onLinkingComplete = onLinkingComplete
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        let viewController = viewControllerBuilder
            .makeBenefitsLinkingAccountConfirmation(
                continueAction: { [weak self] in
                    self?.handleContinue()
                }
            )
        set(viewController)
    }
    private func handleContinue() {
        BenefitsLinkingState.shared.isAccountLinked = true
        let completion = onLinkingComplete
        completion()
        let presenter = root.presentingViewController ?? root
        presenter.dismiss(animated: true) { [weak self] in
            self?.finish()
        }
    }
}
