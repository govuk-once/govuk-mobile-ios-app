import FactoryKit
import Foundation
import Testing
import UIKit

@testable import govuk_ios

@Suite
@MainActor
struct NotificationCentreDetailDeeplinkRouteTests {
    @Test
    func pattern_returnsExpectedValue() {
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let subject = NotificationCentreDetailDeeplinkRoute(
            coordinatorBuilder: mockCoordinatorBuilder,
            analyticsService: MockAnalyticsService())

        #expect(subject.pattern == "/notificationcentre/detail")
    }

    @Test
    func open_detail() async {
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockNotificationCentreCoordinator = MockNotificationCentreCoordinator(
            navigationController: UINavigationController(),
            viewControllerBuilder: MockViewControllerBuilder(),
            notificationCentreService: MockNotificationCentreService(),
            analyticsService: MockAnalyticsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            urlOpener: MockURLOpener()
        )
        mockCoordinatorBuilder._stubbedNotificationCentreCoordinator = mockNotificationCentreCoordinator

        let subject = NotificationCentreDetailDeeplinkRoute(
            coordinatorBuilder: mockCoordinatorBuilder,
            analyticsService: MockAnalyticsService())

        #expect(mockNotificationCentreCoordinator._stubbedDidShowDetail == false)
        await subject.action(parent: mockCoordinatorBuilder._mockHomeCoordinator, params: ["id":"test"])
        #expect(mockNotificationCentreCoordinator._stubbedDidShowDetail == true)
    }

    @Test
    func action_missingId_tracksError() async {
        let mockAnalyticsService = MockAnalyticsService()
        let subject = NotificationCentreDetailDeeplinkRoute(
            coordinatorBuilder: MockCoordinatorBuilder.mock,
            analyticsService: mockAnalyticsService)

        await subject.action(
            parent: MockCoordinatorBuilder.mock._mockHomeCoordinator,
            params: [:]
        )

        #expect(mockAnalyticsService._trackErrorReceivedErrors.count == 1)
        #expect(
            mockAnalyticsService._trackErrorReceivedErrors.first
                as? NotificationCentreDetailDeeplinkRoute.NotificationCentreDeeplinkError
                == .missingId
        )
    }

    @Test
    func action_missingId_doesNotShowDetail() async {
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockNotificationCentreCoordinator = MockNotificationCentreCoordinator(
            navigationController: UINavigationController(),
            viewControllerBuilder: MockViewControllerBuilder(),
            notificationCentreService: MockNotificationCentreService(),
            analyticsService: MockAnalyticsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            urlOpener: MockURLOpener()
        )
        mockCoordinatorBuilder._stubbedNotificationCentreCoordinator = mockNotificationCentreCoordinator

        let subject = NotificationCentreDetailDeeplinkRoute(
            coordinatorBuilder: mockCoordinatorBuilder,
            analyticsService: MockAnalyticsService())

        await subject.action(
            parent: mockCoordinatorBuilder._mockHomeCoordinator,
            params: [:]
        )

        #expect(mockNotificationCentreCoordinator._stubbedDidShowDetail == false)
    }
}
