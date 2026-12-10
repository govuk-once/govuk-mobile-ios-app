import Foundation
import UIKit
import GovKit
import Testing

@testable import govuk_ios

@Suite
@MainActor
struct ChatCoordinatorTests {
    init() {
        UIView.setAnimationsEnabled(false)
    }

    @Test
    func start_setsChatViewController() throws {
        let mockChatService = MockChatService()
        let mockCoordinatorBuilder = MockCoordinatorBuilder(container: .init())
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedChatController = expectedViewController
        let navigationController = UINavigationController()
        let sut = ChatCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )

        sut.start()
        let firstViewController = navigationController.viewControllers.first
        #expect(firstViewController == expectedViewController)
    }

    @Test
    func openChatURL_showsSafariWebView() throws {
        let mockChatService = MockChatService()
        let mockCoordinatorBuilder = MockCoordinatorBuilder(container: .init())
        let mockSafariCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedSafariCoordinator = mockSafariCoordinator

        let mockViewControllerBuilder = MockViewControllerBuilder()
        let expectedChatViewController = UIViewController()
        mockViewControllerBuilder._stubbedChatController = expectedChatViewController

        let navigationController = UINavigationController()
        let sut = ChatCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )

        sut.start(url: nil)
        mockViewControllerBuilder._receivedChatOpenURLAction?(URL(string: "https://example.com")!)
        #expect(mockSafariCoordinator._startCalled)
    }

    @Test
    func networkUnavailable_showsInfoView() throws {
        let mockChatService = MockChatService()
        let mockCoordinatorBuilder = MockCoordinatorBuilder(container: .init())
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedErrorController = expectedViewController
        let navigationController = UINavigationController()
        let sut = ChatCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )

        sut.start(url: nil)
        mockViewControllerBuilder._receivedChatHandleError?(ChatError.networkUnavailable)
        let firstViewController = navigationController.viewControllers.first
        #expect(firstViewController == expectedViewController)
    }

    @Test
    func handleNetworkUnavailableError_showsChatView() throws {
        let mockChatService = MockChatService()
        let mockCoordinatorBuilder = MockCoordinatorBuilder(container: .init())
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let expectedChatViewController = UIViewController()
        let expectedInfoViewController = UIViewController()
        mockViewControllerBuilder._stubbedChatController = expectedChatViewController
        mockViewControllerBuilder._stubbedErrorController = expectedInfoViewController
        let navigationController = UINavigationController()
        let sut = ChatCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )

        sut.start(url: nil)
        mockViewControllerBuilder._receivedChatHandleError?(ChatError.networkUnavailable)
        let firstViewController = navigationController.viewControllers.first
        #expect(firstViewController == expectedInfoViewController)
        mockViewControllerBuilder._receivedErrorViewModel?.primaryButtonViewModel.action()
        let nextViewController = navigationController.viewControllers.first
        #expect(nextViewController == expectedChatViewController)
    }

    @Test
    func handlePageNotFoundError_clearsHistory_and_showsChatView() throws {
        let mockChatService = MockChatService()
        mockChatService._clearHistoryCalled = false
        let mockCoordinatorBuilder = MockCoordinatorBuilder(container: .init())
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let expectedChatViewController = UIViewController()
        let expectedInfoViewController = UIViewController()
        mockViewControllerBuilder._stubbedChatController = expectedChatViewController
        mockViewControllerBuilder._stubbedErrorController = expectedInfoViewController
        let navigationController = UINavigationController()
        let sut = ChatCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )

        sut.start(url: nil)
        mockViewControllerBuilder._receivedChatHandleError?(ChatError.pageNotFound)
        let firstViewController = navigationController.viewControllers.first
        #expect(firstViewController == expectedInfoViewController)
        mockViewControllerBuilder._receivedErrorViewModel?.primaryButtonViewModel.action()
        let nextViewController = navigationController.viewControllers.first
        #expect(nextViewController == expectedChatViewController)
        #expect(mockChatService._clearHistoryCalled)
    }

    @Test
    func handleAuthenticationError_signsOutUser() throws {
        let mockChatService = MockChatService()
        let mockCoordinatorBuilder = MockCoordinatorBuilder(container: .init())
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let mockPeriAuthCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedPeriAuthCoordinator = mockPeriAuthCoordinator

        let mockAuthenticationService = MockAuthenticationService()

        let navigationController = UINavigationController()
        let sut = ChatCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: mockAuthenticationService,
            configService: MockAppConfigService()
        )

        mockChatService._stubbedRetryAction = {
            mockChatService._stubbedIsRetryAction = true
        }
        mockChatService._stubbedIsRetryAction = true
        sut.start(url: nil)
        mockViewControllerBuilder._receivedChatHandleError?(ChatError.authenticationError)
        #expect(mockAuthenticationService._tokenRefreshRequestCalled == false)
        #expect(mockAuthenticationService._receivedSignOutReason == .tokenRefreshFailure)
        #expect(mockAuthenticationService._stubbedIsSignedIn == false)
    }

    @Test
    func didSelectTab_isShowingError_setsChatViewController() {
        let mockChatService = MockChatService()
        let mockCoordinatorBuilder = MockCoordinatorBuilder(container: .init())
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedChatController = expectedViewController
        let navigationController = UINavigationController()
        let sut = ChatCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )
        sut.isShowingError = true

        sut.didSelectTab(1, previousTabIndex: 0)
        let firstViewController = navigationController.viewControllers.first
        #expect(firstViewController == expectedViewController)
        #expect(!sut.isShowingError)
        #expect(mockChatService._markChatBannerSeenCalled)
    }

    @Test
    func didSelectTab_marksChatBannerSeen() {
        let mockChatService = MockChatService()
        let sut = ChatCoordinator(
            navigationController: UINavigationController(),
            coordinatorBuilder: MockCoordinatorBuilder(container: .init()),
            viewControllerBuilder: MockViewControllerBuilder(),
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )

        sut.didSelectTab(1, previousTabIndex: 0)

        #expect(mockChatService._markChatBannerSeenCalled)
        #expect(!sut.isShowingError)
    }

    @Test
    func chatOpened_marksChatBannerSeen() {
        let mockChatService = MockChatService()
        let sut = ChatCoordinator(
            navigationController: UINavigationController(),
            coordinatorBuilder: MockCoordinatorBuilder(container: .init()),
            viewControllerBuilder: MockViewControllerBuilder(),
            deepLinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )

        sut.chatOpened()

        #expect(mockChatService._markChatBannerSeenCalled)
    }

    @Test
    @MainActor
    func routeForURL() async {
        let mockChatService = MockChatService()
        let mockCoordinatorBuilder = MockCoordinatorBuilder(container: .init())
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let navigationController = UINavigationController()

        let sut = ChatCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deepLinkStore: DeeplinkDataStore.chat(
                coordinatorBuilder: mockCoordinatorBuilder,
                root: navigationController
            ),
            analyticsService: MockAnalyticsService(),
            chatService: mockChatService,
            authenticationService: MockAuthenticationService(),
            configService: MockAppConfigService()
        )

        let route = sut.route(for: URL(string: "govuk://gov.uk/chat")!)
        #expect(route!.route.pattern == "/chat")
    }

}
