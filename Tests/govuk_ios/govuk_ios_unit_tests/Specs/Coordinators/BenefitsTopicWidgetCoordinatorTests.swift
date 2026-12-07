import UIKit
import SwiftUI
import Testing

@testable import govuk_ios

@Suite
@MainActor
struct BenefitsTopicWidgetCoordinatorTests {

    let mockAnalyticsService = MockAnalyticsService()
    let mockConfigService = MockAppConfigService()
    let mockNavigationController = MockNavigationController()
    let mockWidgetViewBuilder = MockWidgetViewBuilder()
    let mockCoordinatorBuilder = MockBenefitsCoordinatorBuilder()
    let coreDataRepository: CoreDataRepository

    init() async {
        coreDataRepository = await CoreDataRepository.arrangeAndLoad
    }

    @Test
    func makeWidget_forBenefitsTopic_whenFeatureSwitchIsEnabled_returnsWidget() {
        let benefitsTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "benefits"
        )
        mockConfigService.features = [.dwp]

        let sut = BenefitsTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            viewControllerBuilder: MockViewControllerBuilder()
        )
        let widgetView = sut.makeWidget(for: benefitsTopic)
        #expect(widgetView != nil)
    }

    @Test
    func makeWidget_forBenefitsTopic_whenFeatureSwitchIsDisabled_returnsNil() {
        let benefitsTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "benefits"
        )
        mockConfigService.features = []

        let sut = BenefitsTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            viewControllerBuilder: MockViewControllerBuilder()
        )
        let widgetView = sut.makeWidget(for: benefitsTopic)

        #expect(widgetView == nil)
    }

    @Test
    func makeWidget_forNonBenefitsTopic_returnsNil() {
        let otherTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "driving"
        )
        mockConfigService.features = [.dwp]

        let sut = BenefitsTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            viewControllerBuilder: MockViewControllerBuilder()
        )
        let widgetView = sut.makeWidget(for: otherTopic)

        #expect(widgetView == nil)
    }
    
    @Test
    func start_presentsBenefitsAccountLinkingCoordinator() {
        let navigationController = BaseNavigationController()
        let mockLinkingCoordinator = MockBaseCoordinator(navigationController: navigationController)
        mockCoordinatorBuilder._stubbedBenefitsAccountLinkingCoordinator = mockLinkingCoordinator

        let sut = BenefitsTopicWidgetCoordinator(
            navigationController: mockNavigationController,
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            viewControllerBuilder: MockViewControllerBuilder()
        )

        sut.start(url: nil)

        #expect(mockLinkingCoordinator._startCalled)
        #expect(mockNavigationController._presentedViewController === navigationController)
        let configuredNav = mockCoordinatorBuilder._receivedBenefitsAccountLinkingNavigationController as? BaseNavigationController
        #expect(configuredNav != nil)
        #expect(configuredNav?.navigationBar.prefersLargeTitles == true)
        #expect(configuredNav?.navigationItem.backButtonDisplayMode == .minimal)
    }

    @Test
    func widgetLinkAction_presentsBenefitsAccountLinkingCoordinator() {
        let benefitsTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "benefits"
        )
        mockConfigService.features = [.dwp]

        let navigationController = BaseNavigationController()
        let mockLinkingCoordinator = MockBaseCoordinator(navigationController: navigationController)
        mockCoordinatorBuilder._stubbedBenefitsAccountLinkingCoordinator = mockLinkingCoordinator

        let sut = BenefitsTopicWidgetCoordinator(
            navigationController: mockNavigationController,
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            viewControllerBuilder: MockViewControllerBuilder()
        )

        _ = sut.makeWidget(for: benefitsTopic)
        mockWidgetViewBuilder._receivedBenefitsWidgetLinkAction?()

        #expect(mockLinkingCoordinator._startCalled)
        #expect(mockNavigationController._presentedViewController === navigationController)
    }

    
    @Test
    func onLinkingComplete_whenCurrentTopicExists_startsBenefitsContainerCoordinator() {
        let benefitsTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "benefits"
        )
        mockConfigService.features = [.dwp]

        let mockContainerCoordinator = MockBaseCoordinator(
            navigationController: mockNavigationController
        )
        mockCoordinatorBuilder._stubbedBenefitsContainerCoordinator = mockContainerCoordinator

        let sut = BenefitsTopicWidgetCoordinator(
            navigationController: mockNavigationController,
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            viewControllerBuilder: MockViewControllerBuilder()
        )

        _ = sut.makeWidget(for: benefitsTopic)
        sut.start(url: nil)
        mockCoordinatorBuilder._receivedBenefitsAccountLinkingOnLinkingComplete?()

        #expect(mockNavigationController._popCalled)
        #expect(mockNavigationController.delegate === mockContainerCoordinator)
        #expect(mockContainerCoordinator._startCalled)
        #expect(sut.childCoordinators.contains { $0 === mockContainerCoordinator })
    }

    @Test
    func onLinkingComplete_whenCurrentTopicIsNil_doesNotStartBenefitsContainerCoordinator() {
        let mockContainerCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedBenefitsContainerCoordinator = mockContainerCoordinator

        let sut = BenefitsTopicWidgetCoordinator(
            navigationController: mockNavigationController,
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            viewControllerBuilder: MockViewControllerBuilder()
        )

        sut.start(url: nil)
        mockCoordinatorBuilder._receivedBenefitsAccountLinkingOnLinkingComplete?()

        #expect(!mockNavigationController._popCalled)
        #expect(!mockContainerCoordinator._startCalled)
    }
}

