import Foundation
import UIKit
import Testing
import GovKit

@testable import govuk_ios

@Suite
@MainActor
struct NotificationCentreCoordinatorTests {
    let navigationController = UINavigationController()
    var mockViewControllerBuilder: MockViewControllerBuilder!
    var mockCoordinatorBuilder: MockCoordinatorBuilder!
    var SUT: NotificationCentreCoordinator!

    init() {
        UIView.setAnimationsEnabled(false)
        mockViewControllerBuilder = MockViewControllerBuilder()
        mockCoordinatorBuilder = CoordinatorBuilder.mock

        SUT = NotificationCentreCoordinator(
            navigationController: navigationController,
            viewControllerBuilder: mockViewControllerBuilder,
            notificationCentreService: MockNotificationCentreService(),
            analyticsService: MockAnalyticsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            urlOpener: MockURLOpener())
    }

    @Test
    func start_setsNotificationCentreViewController() {
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedNotificationCentreViewController = expectedViewController

        SUT.start()

        #expect(navigationController.viewControllers.first == expectedViewController)
    }

    @Test
    func showDetail_setsNotificationCentreDetailViewController() throws {
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedNotificationCentreDetailViewController = expectedViewController

        SUT.showDetail(for: "1")

        #expect(navigationController.viewControllers.first == expectedViewController)
    }

    @Test
    func showDetail_govukUrl_startsSafariCoordinator() {
        let govukUrl = URL(string: "govuk://app.gov.uk/travelalerts/edit")
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedNotificationCentreDetailViewController = expectedViewController
        let mockSafariCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedSafariCoordinator = mockSafariCoordinator

        SUT.showDetail(for: "1")

        guard let actions = mockViewControllerBuilder._capturedNotificationCentreDetailActions else {
            Issue.record("Expected actions to be set")
            return
        }

        actions.showUrlAction(govukUrl!)

        #expect(SUT.childCoordinators.contains(mockSafariCoordinator))
    }

    @Test
    func showDetail_httpUrl_startsSafariCoordinator() {
        let httpUrl = URL(string: "https://www.example.com")!
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedNotificationCentreDetailViewController = expectedViewController
        let mockSafariCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedSafariCoordinator = mockSafariCoordinator

        SUT.showDetail(for: "1")

        guard let actions = mockViewControllerBuilder._capturedNotificationCentreDetailActions else {
            Issue.record("Expected actions to be set")
            return
        }

        actions.showUrlAction(httpUrl)

        #expect(SUT.childCoordinators.contains(mockSafariCoordinator))
    }

    @Test
    func popToList_callsPopToViewControllerWithListViewController() {
        let listViewController = UIViewController()
        mockViewControllerBuilder._stubbedNotificationCentreViewController = listViewController

        SUT.start()

        SUT.popToList()

        #expect(navigationController.viewControllers.contains(listViewController))
    }

    @Test
    func popToList_withoutListViewController_processesWithoutFailure() {
        SUT.popToList()

        #expect(navigationController.viewControllers.count == 0)
    }

    @Test
    func navigateToDetail_showsDetailViewController() {
        let detailViewController = UIViewController()
        mockViewControllerBuilder._stubbedNotificationCentreDetailViewController = detailViewController

        SUT.navigateToDetail(for: "123")

        #expect(navigationController.viewControllers.contains(detailViewController))
    }

    @Test
    func navigateToDetail_withListAndDetailViewController_popsAndShows() {
        let listViewController = UIViewController()
        mockViewControllerBuilder._stubbedNotificationCentreViewController = listViewController
        let detailViewController = UIViewController()
        mockViewControllerBuilder._stubbedNotificationCentreDetailViewController = detailViewController

        SUT.start()

        SUT.navigateToDetail(for: "test-notification-123")

        #expect(navigationController.viewControllers.contains(listViewController))
        #expect(navigationController.viewControllers.contains(detailViewController))
    }
}
