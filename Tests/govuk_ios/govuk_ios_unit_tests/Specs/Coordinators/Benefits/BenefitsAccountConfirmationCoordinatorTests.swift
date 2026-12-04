import Testing
import UIKit

@testable import govuk_ios

@Suite
@MainActor
struct BenefitsAccountConfirmationCoordinatorTests {

    @Test
    func start_setsBenefitsLinkingConfirmationView() {
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let expectedViewController = UIViewController()
        let navigationController = UINavigationController()
        mockViewControllerBuilder._stubbedBenefitsConfirmationVC = expectedViewController

        let subject = BenefitsAccountConfirmationCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
            onLinkingComplete: {}
        )
        subject.start()

        #expect(navigationController.viewControllers.first == expectedViewController)
    }

    @Test
    func continueAction_completesLinkingAndDismisses() async {
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let expectedViewController = UIViewController()
        let mockNavigationController = MockNavigationController()
        let mockCoordinator = MockBaseCoordinator()

        mockViewControllerBuilder._stubbedBenefitsConfirmationVC = expectedViewController
        BenefitsLinkingState.shared.isAccountLinked = false

        var sut: BenefitsAccountConfirmationCoordinator!
        let linkingCompleted = await withCheckedContinuation { continuation in
            sut = BenefitsAccountConfirmationCoordinator(
                navigationController: mockNavigationController,
                viewControllerBuilder: mockViewControllerBuilder,
                onLinkingComplete: {
                    continuation.resume(returning: true)
                }
            )
            mockCoordinator.start(sut)
            mockViewControllerBuilder._receivedBenefitsContinueAction?()
        }

        #expect(linkingCompleted)
        #expect(BenefitsLinkingState.shared.isAccountLinked == true)
        #expect(mockCoordinator._childDidFinishReceivedChild == sut)
        #expect(sut != nil)
        #expect(mockNavigationController._dismissCalled)
        #expect(mockNavigationController._receivedDismissAnimated == true)

        BenefitsLinkingState.shared.isAccountLinked = false
    }
}

