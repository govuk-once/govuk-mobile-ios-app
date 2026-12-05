import Foundation
import Testing
import UIKit

@testable import govuk_ios

@Suite
@MainActor
struct BenefitsAccountLinkingCoordinatorTests {

    @Test
    func start_setsBenefitsLinkingAccountView() {
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let mockCoordinatorBuilder = MockBenefitsCoordinatorBuilder()
        let expectedViewController = UIViewController()
        let navigationController = UINavigationController()
        mockViewControllerBuilder._stubbedBenefitsLinkingVC = expectedViewController

        let subject = BenefitsAccountLinkingCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
                        coordinatorBuilder : mockCoordinatorBuilder,
            onLinkingComplete: {}
        )
        subject.start()

        #expect(navigationController.viewControllers.first == expectedViewController)
    }

    @Test
    func linkAction_startsConfirmationCoordinator() {
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let mockCoordinatorBuilder = MockBenefitsCoordinatorBuilder()
        let mockConfirmationCoordinator = MockBaseCoordinator()
        let navigationController = UINavigationController()

        mockViewControllerBuilder._stubbedBenefitsLinkingVC = UIViewController()
        mockCoordinatorBuilder._stubbedBenefitsAccountConfirmationCoordinator = mockConfirmationCoordinator

        var onLinkingCompleteCalled = false
        let subject = BenefitsAccountLinkingCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
                        coordinatorBuilder : mockCoordinatorBuilder,
            onLinkingComplete: {
                onLinkingCompleteCalled = true
            }
        )
        subject.start()

        mockViewControllerBuilder._receivedBenefitsLinkAction?()
        mockCoordinatorBuilder._receivedBenefitsAccountConfirmationOnLinkingComplete?()

        #expect(mockConfirmationCoordinator._startCalled)
        #expect(mockCoordinatorBuilder._receivedBenefitsAccountConfirmationNavigationController == navigationController)
        #expect(onLinkingCompleteCalled)
        #expect(subject.childCoordinators.contains(mockConfirmationCoordinator))
    }
}

