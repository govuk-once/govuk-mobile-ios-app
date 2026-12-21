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
            benefitsService: MockBenefitsService(),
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
            benefitsService: MockBenefitsService(),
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
            benefitsService: MockBenefitsService(),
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
            benefitsService: MockBenefitsService(),
            topic: benefitsTopic
        )
        subject.start()

        mockViewControllerBuilder._receivedBenefitsStepByStepAction?([])

        #expect(navigationController.viewControllers.count == 1)
        #expect(navigationController.viewControllers.first == expectedViewController)
    }

    @Test
    @MainActor
    func paymentHistoryAction_presentsPaymentHistorySheet() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedBenefitsPaymentHistoryVC = expectedViewController
        let navigationController = MockNavigationController()
        let mockPaymentsService = MockBenefitsService()
        let paymentHistory = BenefitPaymentHistory(
            benefitName: "State Pension",
            benefitShortName: "SP",
            frequency: "Usually every 4 weeks",
            guidanceURL: nil,
            payments: [.arrange]
        )

        let subject = BenefitsContainerCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
            coordinatorBuilder: MockCoordinatorBuilder.mock,
            analyticsService: MockAnalyticsService(),
            topicsService: MockTopicsService(),
            activityService: MockActivityService(context: coreData.viewContext),
            benefitsService: mockPaymentsService,
            topic: Topic.arrange(context: coreData.viewContext, ref: "benefits")
        )
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        subject.start()

        #expect(mockViewControllerBuilder._receivedBenefitsService
                as? MockBenefitsService === mockPaymentsService)

        mockViewControllerBuilder._receivedBenefitsPaymentHistoryAction?(paymentHistory)

        let presented = navigationController._presentedViewController as? UINavigationController
        #expect(mockViewControllerBuilder._receivedPaymentHistory == paymentHistory)
        #expect(presented?.viewControllers.first == expectedViewController)
        #expect(presented?.sheetPresentationController?.prefersGrabberVisible == true)
    }

    @Test
    @MainActor
    func paymentHistoryOpenURLAction_presentsSafariCoordinator() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockSafariCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedSafariCoordinator = mockSafariCoordinator
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let expectedURL = URL(string: "https://www.gov.uk/new-state-pension")!

        let subject = BenefitsContainerCoordinator(
            navigationController: MockNavigationController(),
            viewControllerBuilder: mockViewControllerBuilder,
            coordinatorBuilder: mockCoordinatorBuilder,
            analyticsService: MockAnalyticsService(),
            topicsService: MockTopicsService(),
            activityService: MockActivityService(context: coreData.viewContext),
            benefitsService: MockBenefitsService(),
            topic: Topic.arrange(context: coreData.viewContext, ref: "benefits")
        )
        subject.start()
        mockViewControllerBuilder._receivedBenefitsPaymentHistoryAction?(
            BenefitPaymentHistory(
                benefitName: "State Pension",
                benefitShortName: "SP",
                frequency: "",
                guidanceURL: nil,
                payments: []
            )
        )

        mockViewControllerBuilder._receivedPaymentHistoryOpenURLAction?(expectedURL)

        #expect(mockSafariCoordinator._startCalled)
        #expect(mockSafariCoordinator._receivedStartURL == expectedURL)
    }

    @Test
    @MainActor
    func paymentHistoryDismissAction_dismissesSheet() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockViewControllerBuilder = MockBenefitsViewControllerBuilder()
        let navigationController = MockNavigationController()

        let subject = BenefitsContainerCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
            coordinatorBuilder: MockCoordinatorBuilder.mock,
            analyticsService: MockAnalyticsService(),
            topicsService: MockTopicsService(),
            activityService: MockActivityService(context: coreData.viewContext),
            benefitsService: MockBenefitsService(),
            topic: Topic.arrange(context: coreData.viewContext, ref: "benefits")
        )
        subject.start()
        mockViewControllerBuilder._receivedBenefitsPaymentHistoryAction?(
            BenefitPaymentHistory(
                benefitName: "State Pension",
                benefitShortName: "SP",
                frequency: "",
                guidanceURL: nil,
                payments: []
            )
        )

        mockViewControllerBuilder._receivedPaymentHistoryDismissAction?()

        #expect(navigationController._dismissCalled)
        #expect(navigationController._receivedDismissAnimated == true)
    }
}

