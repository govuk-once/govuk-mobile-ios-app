import UIKit
import SwiftUI
import Testing

@testable import govuk_ios

@Suite
@MainActor
struct DrivingTopicWidgetCoordinatorTests {

    let mockAnalyticsService = MockAnalyticsService()
    let mockConfigService = MockAppConfigService()
    let mockUserService = MockUserService()
    let mockDvlaService = MockDVLAService()
    let mockNavigationController = MockNavigationController()
    let mockWidgetViewBuilder = MockWidgetViewBuilder()
    let coreDataRepository: CoreDataRepository

    init() async {
        coreDataRepository = await CoreDataRepository.arrangeAndLoad
    }

    @Test
    func makeWidget_forDrivingTopic_whenFeatureSwitchIsEnabled_returnsWidget() {
        let drivingTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "driving-transport"
        )
        mockConfigService.features = [.dvla]

        let sut = DrivingTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            userService: mockUserService,
            dvlaService: mockDvlaService,
            coordinatorBuilder: CoordinatorBuilder.mock,
            widgetViewBuilder: mockWidgetViewBuilder,
            urlOpener: MockURLOpener()
        )
        let widgetView = sut.makeWidget(for: drivingTopic)
        #expect(widgetView != nil)
    }

    @Test
    func makeWidget_forDrivingTopic_whenFeatureSwitchIsDisabled_returnsNil() {
        let drivingTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "driving-transport"
        )
        mockConfigService.features = []

        let sut = DrivingTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            userService: mockUserService,
            dvlaService: mockDvlaService,
            coordinatorBuilder: CoordinatorBuilder.mock,
            widgetViewBuilder: mockWidgetViewBuilder,
            urlOpener: MockURLOpener()
        )
        let widgetView = sut.makeWidget(for: drivingTopic)
        #expect(widgetView == nil)
    }

    @Test
    func makeWidget_forNonDrivingTopic_returnsNil() {
        let drivingTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "business"
        )

        let sut = DrivingTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            userService: mockUserService,
            dvlaService: mockDvlaService,
            coordinatorBuilder: CoordinatorBuilder.mock,
            widgetViewBuilder: mockWidgetViewBuilder,
            urlOpener: MockURLOpener()
        )
        let widgetView = sut.makeWidget(for: drivingTopic)
        #expect(widgetView == nil)
    }

    @Test
    func makeWidget_linkAction_startsLinkAccount() {
        let drivingTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "driving-transport"
        )
        mockConfigService.features = [.dvla]
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockServiceAccountLinkCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedServiceAccountLinkCoordinator = mockServiceAccountLinkCoordinator

        let sut = DrivingTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            userService: mockUserService,
            dvlaService: mockDvlaService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            urlOpener: MockURLOpener()
        )
        let _ = sut.makeWidget(for: drivingTopic)
        mockWidgetViewBuilder._receivedDvlaAccountWidgetLinkAction?()
        #expect(mockServiceAccountLinkCoordinator._startCalled == true)
    }

    @Test
    func makeWidget_categoriesAction_startsLicenceCategories() {
        let drivingTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "driving-transport"
        )
        mockConfigService.features = [.dvla]
        let mockCoordinatorBuilder = MockDVLACoordinatorBuilder()
        let mockLicenceCategoriesCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedLicenceCategoriesCoordinator = mockLicenceCategoriesCoordinator
        let expectedEntitlements: [Entitlement] = [.arrange]

        let sut = DrivingTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            userService: mockUserService,
            dvlaService: mockDvlaService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            urlOpener: MockURLOpener()
        )
        let _ = sut.makeWidget(for: drivingTopic)
        mockWidgetViewBuilder._receivedCategoriesAction?(expectedEntitlements)

        #expect(mockLicenceCategoriesCoordinator._startCalled == true)
        #expect(mockCoordinatorBuilder._receivedLicenceCategoriesEntitlements == expectedEntitlements)
    }

    @Test
    func makeWidget_vehicleDetailActions_startsVehicleDetail() {
        let drivingTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "driving-transport"
        )
        mockConfigService.features = [.dvla]
        let mockCoordinatorBuilder = MockDVLACoordinatorBuilder()
        let mockVehicleDetailCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedVehicleDetailCoordinator = mockVehicleDetailCoordinator

        let sut = DrivingTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            userService: mockUserService,
            dvlaService: mockDvlaService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            urlOpener: MockURLOpener()
        )
        let _ = sut.makeWidget(for: drivingTopic)
        mockWidgetViewBuilder._receivedVehicleDetailAction?(1)
        #expect(mockVehicleDetailCoordinator._startCalled == true)
    }

    @Test
    func makeWidget_openInAppURLAction_startsSafariCoordinator() throws {
        let drivingTopic = Topic.arrange(
            context: coreDataRepository.viewContext,
            ref: "driving-transport"
        )
        mockConfigService.features = [.dvla]
        let mockCoordinatorBuilder = MockDVLACoordinatorBuilder()
        let mockSafariCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedSafariCoordinator = mockSafariCoordinator
        let expectedURL = try #require(URL(string: "https://dvla.gov.uk/disqualifications"))

        let sut = DrivingTopicWidgetCoordinator(
            navigationController: UINavigationController(),
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            userService: mockUserService,
            dvlaService: mockDvlaService,
            coordinatorBuilder: mockCoordinatorBuilder,
            widgetViewBuilder: mockWidgetViewBuilder,
            urlOpener: MockURLOpener()
        )
        let _ = sut.makeWidget(for: drivingTopic)
        mockWidgetViewBuilder._receivedOpenInAppURLAction?(expectedURL)

        #expect(mockSafariCoordinator._startCalled == true)
        #expect(mockCoordinatorBuilder._receivedSafariURL == expectedURL)
        #expect(mockCoordinatorBuilder._receivedSafariFullScreen == true)
    }
}

