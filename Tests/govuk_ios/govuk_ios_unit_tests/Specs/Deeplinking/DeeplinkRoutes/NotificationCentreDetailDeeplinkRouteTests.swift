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
            coordinatorBuilder: mockCoordinatorBuilder)

        #expect(subject.pattern == "/notificationcentre/detail")
    }

    @Test
    func open_detail() async throws {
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
            coordinatorBuilder: mockCoordinatorBuilder)

        #expect(mockNotificationCentreCoordinator._stubbedDidShowDetail == false)
        try await subject.action(parent: mockCoordinatorBuilder._mockHomeCoordinator, params: ["id":"test"])
        #expect(mockNotificationCentreCoordinator._stubbedDidShowDetail == true)
    }

    @Test
    func action_missingId_throwsError() async {
        let subject = NotificationCentreDetailDeeplinkRoute(
            coordinatorBuilder: MockCoordinatorBuilder.mock)

        await #expect(throws: NotificationCentreDetailDeeplinkRoute.NotificationCentreDeeplinkError.missingId) {
            try await subject.action(
                parent: MockCoordinatorBuilder.mock._mockHomeCoordinator,
                params: [:]
            )
        }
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
            coordinatorBuilder: mockCoordinatorBuilder)

        try? await subject.action(
            parent: mockCoordinatorBuilder._mockHomeCoordinator,
            params: [:]
        )

        #expect(mockNotificationCentreCoordinator._stubbedDidShowDetail == false)
    }
}
