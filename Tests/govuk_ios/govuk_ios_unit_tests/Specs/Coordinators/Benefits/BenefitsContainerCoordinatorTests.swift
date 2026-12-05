import Foundation
import GovKit
import UIKit
import Testing

@testable import govuk_ios

@Suite
@MainActor
struct BenefitsContainerCoordinatorTests {
    init() {
        UIView.setAnimationsEnabled(false)
    }

    @Test
    @MainActor
    func start_setsBenefitsContainerViewController() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedBenefitsContainerVC = expectedViewController
        let navigationController = UINavigationController()
        let benefitsTopic = Topic.arrange(
            context: coreData.viewContext,
            ref: "benefits"
        )

        let subject = BenefitsContainerCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
            coordinatorBuilder: mockCoordinatorBuilder,
            analyticsService: MockAnalyticsService(),
            topicsService: MockTopicsService(),
            activityService: MockActivityService(context: coreData.viewContext),
            topic: benefitsTopic
        )
        subject.start()

        #expect(navigationController.navigationBar.prefersLargeTitles == true)
        #expect(navigationController.viewControllers.first == expectedViewController)
    }

    @Test
    @MainActor
    func openAction_presentsSafariCoordinator() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        mockViewControllerBuilder._stubbedBenefitsContainerVC = UIViewController()
        let navigationController = MockNavigationController()
        let expectedURL = URL(string: "https://www.gov.uk")!
        let mockSafariCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedSafariCoordinator = mockSafariCoordinator
        let benefitsTopic = Topic.arrange(
            context: coreData.viewContext,
            ref: "benefits"
        )

        let subject = BenefitsContainerCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
            coordinatorBuilder: mockCoordinatorBuilder,
            analyticsService: MockAnalyticsService(),
            topicsService: MockTopicsService(),
            activityService: MockActivityService(context: coreData.viewContext),
            topic: benefitsTopic
        )
        subject.start()

        mockViewControllerBuilder._receivedBenefitsOpenAction?(expectedURL)

        #expect(mockSafariCoordinator._startCalled)
        #expect(mockSafariCoordinator._receivedStartURL == expectedURL)
    }

    @Test
    @MainActor
    func subtopicAction_whenBuilderIsNotViewControllerBuilder_doesNotPush() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedBenefitsContainerVC = expectedViewController
        let navigationController = UINavigationController()
        let benefitsTopic = Topic.arrange(
            context: coreData.viewContext,
            ref: "benefits"
        )
        let subtopic = Topic.arrange(
            context: coreData.viewContext,
            ref: "universal-credit"
        )

        let subject = BenefitsContainerCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
            coordinatorBuilder: mockCoordinatorBuilder,
            analyticsService: MockAnalyticsService(),
            topicsService: MockTopicsService(),
            activityService: MockActivityService(context: coreData.viewContext),
            topic: benefitsTopic
        )
        subject.start()

        mockViewControllerBuilder._receivedBenefitsSubtopicAction?(subtopic)

        #expect(navigationController.viewControllers.count == 1)
        #expect(navigationController.viewControllers.first == expectedViewController)
    }

    @Test
    @MainActor
    func stepByStepAction_whenBuilderIsNotViewControllerBuilder_doesNotPush() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedBenefitsContainerVC = expectedViewController
        let navigationController = UINavigationController()
        let benefitsTopic = Topic.arrange(
            context: coreData.viewContext,
            ref: "benefits"
        )

        let subject = BenefitsContainerCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
            coordinatorBuilder: mockCoordinatorBuilder,
            analyticsService: MockAnalyticsService(),
            topicsService: MockTopicsService(),
            activityService: MockActivityService(context: coreData.viewContext),
            topic: benefitsTopic
        )
        subject.start()

        mockViewControllerBuilder._receivedBenefitsStepByStepAction?([])

        #expect(navigationController.viewControllers.count == 1)
        #expect(navigationController.viewControllers.first == expectedViewController)
    }
}

