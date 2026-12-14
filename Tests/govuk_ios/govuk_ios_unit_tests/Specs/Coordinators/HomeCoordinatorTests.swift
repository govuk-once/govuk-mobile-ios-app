import Foundation
import UIKit
import Testing

@testable import govuk_ios

@Suite
@MainActor
struct HomeCoordinatorTests {
    init() {
        UIView.setAnimationsEnabled(false)
    }

    @Test
    @MainActor
    func start_setsHomeViewController() async  {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedHomeViewController = expectedViewController
        let navigationController = UINavigationController()
        let subject = HomeCoordinator(
                    navigationController: navigationController,
                    coordinatorBuilder: mockCoodinatorBuilder,
                    viewControllerBuilder: mockViewControllerBuilder,
                    deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
                    analyticsService: MockAnalyticsService(),
                    configService: MockAppConfigService(),
                    topicsService: MockTopicsService(),
                    notificationService: MockNotificationService(),
                    travelService: MockTravelService(),
                    deviceInformationProvider: MockDeviceInformationProvider(),
                    searchService: MockSearchService(),
                    activityService: MockActivityService(context: coreData.viewContext),
                    localAuthorityService: MockLocalAuthorityService(),
                    userDefaultsService: MockUserDefaultsService(),
                    chatService: MockChatService(),
                    notificationCentreService: MockNotificationCentreService(),
                    versionProvider: MockAppVersionProvider()
                )
        subject.start()

        #expect(navigationController.viewControllers.first == expectedViewController)
    }
    
    @Test
    @MainActor
    func is_Enabled() async  {
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let expectedViewController = UIViewController()
        mockViewControllerBuilder._stubbedHomeViewController = expectedViewController
        let subject = await mockCoodinatorBuilder._mockHomeCoordinator
        subject.start()

        #expect(subject.isEnabled == true)
    }
    
    @Test
    @MainActor
    func edit_topics() async {
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let homeViewController = await ViewControllerBuilder.homeViewController
        let subject = await mockCoodinatorBuilder.mockHomeCoordinator(homeViewController: homeViewController)
        subject.start()
        #expect(subject._didEditTopics == false)
        #expect(homeViewController._didEditTopics == false)
        subject.editTopics()
        #expect(subject._didEditTopics == true)
        #expect(homeViewController._didEditTopics == true)
    }
    
    @Test
    @MainActor
    func open_search() async throws {
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let homeViewController = await ViewControllerBuilder.homeViewController
        let subject = await  mockCoodinatorBuilder.mockHomeCoordinator(homeViewController: homeViewController)
        subject.start()
        #expect(subject._didOpenSearch == false)
        #expect(homeViewController._didOpenSearch == false)
        let window = try #require(UIApplication.shared.window)
        window.rootViewController = homeViewController
        window.makeKeyAndVisible()
        subject.openSearch()
        #expect(subject._didOpenSearch == true)
        #expect(homeViewController._didOpenSearch == true)
    }
    
    @Test
    @MainActor
    func show_last_visited() async {
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let subject = await mockCoodinatorBuilder._mockHomeCoordinator
        subject.start()
        #expect(subject._didShowLastVisited == false)
        subject.showLastVisited()
        #expect(subject._didShowLastVisited == true)
    }
    
    @Test
    @MainActor
    func routeForURL() async {
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let subject = await  mockCoodinatorBuilder._mockHomeCoordinator
        subject.start()
        let route = subject.route(for: URL(string: "govuk://gov.uk/search")!)
        #expect(route!.route.pattern == "/search")
    }

    @Test
    @MainActor
    func startRecentActivity_startsCoordinatorAndTrackEvent() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        mockViewControllerBuilder._stubbedHomeViewController = UIViewController()
        let mockAnalyticsService = MockAnalyticsService()
        let navigationController = UINavigationController()
        let subject = HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoodinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: mockAnalyticsService,
            configService: MockAppConfigService(),
            topicsService: MockTopicsService(),
            notificationService: MockNotificationService(),
            travelService: MockTravelService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            userDefaultsService: MockUserDefaultsService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            versionProvider: MockAppVersionProvider()
        )
        subject.start()

        mockViewControllerBuilder._receivedHomeRecentActivityAction?()

        let navigationEvent = mockAnalyticsService._trackedEvents.first

        #expect(navigationEvent?.params?["text"] as? String == "Pages you’ve visited")
        #expect(navigationEvent?.params?["type"] as? String == "Widget")
        #expect(navigationEvent?.name == "Navigation")
    }

    @Test
    @MainActor
    func startEditLocalAuthority_startsCoordinatorAndTrackEvent() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        mockViewControllerBuilder._stubbedHomeViewController = UIViewController()
        let mockAnalyticsService = MockAnalyticsService()
        let navigationController = UINavigationController()
        let subject = HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoodinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: mockAnalyticsService,
            configService: MockAppConfigService(),
            topicsService: MockTopicsService(),
            notificationService: MockNotificationService(),
            travelService: MockTravelService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            userDefaultsService: MockUserDefaultsService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            versionProvider: MockAppVersionProvider()
        )
        subject.start()

        mockViewControllerBuilder._receivedEditLocalAuthorityAction?()

        let navigationEvent = mockAnalyticsService._trackedEvents.first
        #expect(navigationEvent?.params?["text"] as? String == "Edit your local services")
        #expect(navigationEvent?.params?["type"] as? String == "Widget")
        #expect(navigationEvent?.name == "Navigation")
    }

    @Test
    @MainActor
    func topicAction_startsCoordinatorAndTracksEvent() async throws {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        mockViewControllerBuilder._stubbedHomeViewController = UIViewController()
        let mockAnalyticsService = MockAnalyticsService()
        let navigationController = UINavigationController()
        let subject = HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoodinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: mockAnalyticsService,
            configService: MockAppConfigService(),
            topicsService: MockTopicsService(),
            notificationService: MockNotificationService(),
            travelService: MockTravelService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            userDefaultsService: MockUserDefaultsService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            versionProvider: MockAppVersionProvider()
        )
        subject.start()

        let topic = Topic(context: coreData.viewContext)
        topic.ref = "123"
        topic.title = "test_title"
        mockViewControllerBuilder._receivedTopicWidgetViewModel?.topicAction(topic)

        let navigationEvent = mockAnalyticsService._trackedEvents.first

        #expect(navigationEvent?.params?["text"] as? String == "test_title")
        #expect(navigationEvent?.params?["type"] as? String == "Widget")
        #expect(navigationEvent?.name == "Navigation")
    }

    @Test
    @MainActor
    func didReselectTab_resetsToDefaultState_whenOnHomeScreen() async  {
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let homeViewController = await ViewControllerBuilder.homeViewController
        let subject = await mockCoodinatorBuilder.mockHomeCoordinator(homeViewController: homeViewController)

        subject.start()
        subject.didSelectTab(0, previousTabIndex: 0)

        #expect(homeViewController._hasResetState)
    }

    @Test
    @MainActor
    func didReselectTab_doesNotResetToDefaultState_whenOnChildScreen() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let navigationController = UINavigationController()

        let homeViewController = await ViewControllerBuilder.homeViewController
        mockViewControllerBuilder._stubbedHomeViewController = homeViewController

        let subject = HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoodinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            configService: MockAppConfigService(),
            topicsService: MockTopicsService(),
            notificationService: MockNotificationService(),
            travelService: MockTravelService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            userDefaultsService: MockUserDefaultsService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            versionProvider: MockAppVersionProvider()
        )

        subject.start()
        subject.start(MockBaseCoordinator())
        subject.didSelectTab(0, previousTabIndex: 0)

        #expect(homeViewController._hasResetState == false)
    }

    @Test
    @MainActor
    func openSearchAction_presentsWebView() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let navigationController = UINavigationController()
        let homeViewController = await ViewControllerBuilder.homeViewController
        mockViewControllerBuilder._stubbedHomeViewController = homeViewController

        let subject = HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoodinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            configService: MockAppConfigService(),
            topicsService: MockTopicsService(),
            notificationService: MockNotificationService(),
            travelService: MockTravelService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            userDefaultsService: MockUserDefaultsService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            versionProvider: MockAppVersionProvider()
        )

        let mockSafariCoordinator = MockBaseCoordinator()
        mockCoodinatorBuilder._stubbedSafariCoordinator = mockSafariCoordinator

        subject.start()
        let expectedSearchItem = SearchItem.arrange
        mockViewControllerBuilder._receivedHomeSearchAction?(expectedSearchItem)

        #expect(mockSafariCoordinator._startCalled)
        #expect(mockCoodinatorBuilder._receivedSafariCoordinatorURL == expectedSearchItem.link)
    }

    @Test
    @MainActor
    func showEditTravelAlertCountries_startsTopicDetailThenEditCountries() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        mockViewControllerBuilder._stubbedHomeViewController = UIViewController()
        let mockTopicsService = MockTopicsService()
        let navigationController = UINavigationController()

        let travelTopic = Topic(context: coreData.viewContext)
        travelTopic.ref = "travel-abroad"
        travelTopic.title = "Travel Abroad"

        mockTopicsService._stubbedFetchTravelTopic = travelTopic

        let subject = HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoodinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            configService: MockAppConfigService(),
            topicsService: mockTopicsService,
            notificationService: MockNotificationService(),
            travelService: MockTravelService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            userDefaultsService: MockUserDefaultsService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            versionProvider: MockAppVersionProvider()
        )

        let mockTopicDetailCoordinator = MockBaseCoordinator()
        mockCoodinatorBuilder._stubbedTopicCoordinator = mockTopicDetailCoordinator

        subject.start()
        subject.showEditTravelAlertCountries()

        #expect(mockTopicDetailCoordinator._startCalled)
        #expect(mockViewControllerBuilder._editCountriesWasCalled == true)
    }

    @Test
    @MainActor
    func editCountries_callsNavigateBackAction_popsViewController() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let navigationController = UINavigationController()
        let homeViewController = UIViewController()
        mockViewControllerBuilder._stubbedHomeViewController = homeViewController
        let mockTopicsService = MockTopicsService()
        let travelTopic = Topic(context: coreData.viewContext)
        travelTopic.ref = "travel-abroad"
        travelTopic.title = "Travel Abroad"
        mockTopicsService._stubbedFetchTravelTopic = travelTopic

        let subject = HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoodinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            configService: MockAppConfigService(),
            topicsService: mockTopicsService,
            notificationService: MockNotificationService(),
            travelService: MockTravelService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            userDefaultsService: MockUserDefaultsService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            versionProvider: MockAppVersionProvider()
        )

        subject.start()
        #expect(navigationController.viewControllers.count == 1)

        subject.showEditTravelAlertCountries()
        #expect(navigationController.viewControllers.count >= 2)

        mockViewControllerBuilder._receivedEditCountriesNavigateBackAction?()

        #expect(navigationController.viewControllers.count == 1)
    }

    @Test
    @MainActor
    func editCountries_capturesOpenURLAction_andCallsURLOpener() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoodinatorBuilder = MockCoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        let navigationController = UINavigationController()
        let homeViewController = UIViewController()
        mockViewControllerBuilder._stubbedHomeViewController = homeViewController
        let mockTopicsService = MockTopicsService()
        let travelTopic = Topic(context: coreData.viewContext)
        travelTopic.ref = "travel-abroad"
        travelTopic.title = "Travel Abroad"
        mockTopicsService._stubbedFetchTravelTopic = travelTopic

        let subject = HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: mockCoodinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            configService: MockAppConfigService(),
            topicsService: mockTopicsService,
            notificationService: MockNotificationService(),
            travelService: MockTravelService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            userDefaultsService: MockUserDefaultsService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            versionProvider: MockAppVersionProvider()
        )

        subject.start()
        subject.showEditTravelAlertCountries()

        #expect(mockViewControllerBuilder._receivedEditCountriesOpenURLAction != nil)

        let testURL = URL(string: "https://example.com")!
        mockViewControllerBuilder._receivedEditCountriesOpenURLAction?(testURL)
    }
}
