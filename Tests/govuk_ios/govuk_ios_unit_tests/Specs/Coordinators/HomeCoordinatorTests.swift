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

    @Test
    @MainActor
    func routeForURL_topicsEdit_resolvesToEditTopics() async {
        let subject = await MockCoordinatorBuilder.mock._mockHomeCoordinator
        subject.start()

        let route = subject.route(for: URL(string: "govuk://app.gov.uk/topics/edit")!)

        #expect(route?.route.pattern == "/topics/edit")
    }

    @Test
    @MainActor
    func routeForURL_topicRef_resolvesToTopicWithRef() async {
        let subject = await MockCoordinatorBuilder.mock._mockHomeCoordinator
        subject.start()

        let route = subject.route(
            for: URL(string: "govuk://app.gov.uk/topics/driving-transport?notificationID=123")!
        )

        #expect(route?.route.pattern == "/topics/:ref")
        #expect(route?.parameters["ref"] == "driving-transport")
    }

    @Test
    @MainActor
    func routeForURL_dvlaCallback_resolvesToDVLA() async {
        let subject = await MockCoordinatorBuilder.mock._mockHomeCoordinator
        subject.start()

        let route = subject.route(
            for: URL(string: "govuk://app.gov.uk/callback/dvla/auth?token=abc")!
        )

        #expect(route?.route.pattern == "/callback/dvla/auth")
    }

    @Test
    @MainActor
    func showTopic_knownRef_startsTopicDetailOnHome() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockTopicsService = MockTopicsService()
        let navigationController = UINavigationController()
        let benefitsTopic = Topic.arrange(context: coreData.viewContext, ref: "benefits")
        let drivingTopic = Topic.arrange(context: coreData.viewContext, ref: "driving-transport")
        mockTopicsService._stubbedFetchAllTopics = [benefitsTopic, drivingTopic]
        let mockTopicDetailCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedTopicCoordinator = mockTopicDetailCoordinator

        let subject = makeShowTopicSubject(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            topicsService: mockTopicsService,
            coreData: coreData
        )
        subject.start()
        navigationController.pushViewController(UIViewController(), animated: false)
        #expect(navigationController.viewControllers.count == 2)

        let result = subject.showTopic(ref: "driving-transport")

        #expect(result)
        #expect(mockCoordinatorBuilder._receivedTopicDetailTopic == drivingTopic)
        #expect(mockTopicDetailCoordinator._startCalled)
        #expect(navigationController.viewControllers.count == 1)
    }

    @Test
    @MainActor
    func showTopic_unknownRef_returnsFalseAndLeavesScreen() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockTopicsService = MockTopicsService()
        let navigationController = UINavigationController()
        mockTopicsService._stubbedFetchAllTopics = [
            Topic.arrange(context: coreData.viewContext, ref: "driving-transport")
        ]
        let mockTopicDetailCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedTopicCoordinator = mockTopicDetailCoordinator

        let subject = makeShowTopicSubject(
            navigationController: navigationController,
            coordinatorBuilder: mockCoordinatorBuilder,
            topicsService: mockTopicsService,
            coreData: coreData
        )
        subject.start()
        navigationController.pushViewController(UIViewController(), animated: false)

        let result = subject.showTopic(ref: "universal-credit")

        #expect(!result)
        #expect(mockCoordinatorBuilder._receivedTopicDetailTopic == nil)
        #expect(!mockTopicDetailCoordinator._startCalled)
        #expect(navigationController.viewControllers.count == 2)
    }

    @Test
    @MainActor
    func showTopic_topicsDisabled_returnsFalse() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let mockTopicsService = MockTopicsService()
        mockTopicsService._stubbedFetchAllTopics = [
            Topic.arrange(context: coreData.viewContext, ref: "driving-transport")
        ]
        let mockConfigService = MockAppConfigService()
        mockConfigService.features.removeAll { $0 == .topics }
        let mockTopicDetailCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedTopicCoordinator = mockTopicDetailCoordinator

        let subject = makeShowTopicSubject(
            navigationController: UINavigationController(),
            coordinatorBuilder: mockCoordinatorBuilder,
            topicsService: mockTopicsService,
            configService: mockConfigService,
            coreData: coreData
        )
        subject.start()

        let result = subject.showTopic(ref: "driving-transport")

        #expect(!result)
        #expect(!mockTopicDetailCoordinator._startCalled)
    }

    private func makeShowTopicSubject(navigationController: UINavigationController,
                                      coordinatorBuilder: MockCoordinatorBuilder,
                                      topicsService: MockTopicsService,
                                      configService: MockAppConfigService = MockAppConfigService(),
                                      coreData: CoreDataRepository) -> HomeCoordinator {
        let mockViewControllerBuilder = MockViewControllerBuilder()
        mockViewControllerBuilder._stubbedHomeViewController = UIViewController()
        return HomeCoordinator(
            navigationController: navigationController,
            coordinatorBuilder: coordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            deeplinkStore: DeeplinkDataStore(routes: [], root: UIViewController()),
            analyticsService: MockAnalyticsService(),
            configService: configService,
            topicsService: topicsService,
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
    }
}
