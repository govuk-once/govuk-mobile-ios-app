import Foundation
import UIKit
import GovKit

// swiftlint:disable:next type_body_length
class HomeCoordinator: TabItemCoordinator {
    private let coordinatorBuilder: CoordinatorBuilder
    private let viewControllerBuilder: ViewControllerBuilder
    private let deeplinkStore: DeeplinkDataStore
    private let analyticsService: AnalyticsServiceInterface
    private let configService: AppConfigServiceInterface
    private let topicsService: TopicsServiceInterface
    private let notificationService: NotificationServiceInterface
    private let travelService: TravelServiceInterface

    private let deviceInformationProvider: DeviceInformationProviderInterface
    private let searchService: SearchServiceInterface
    private let activityService: ActivityServiceInterface
    private let localAuthorityService: LocalAuthorityServiceInterface
    private let userDefaultsService: UserDefaultsServiceInterface
    private let chatService: ChatServiceInterface
    private let notificationCentreService: NotificationCentreServiceInterface
    private let versionProvider: AppVersionProvider
    private let settingsNotificationCentreAction: (() -> Void)?
    private let settingsNotificationCentreDetailAction: ((String) -> Void)?

    var isEnabled: Bool {
        true
    }

    init(navigationController: UINavigationController,
         coordinatorBuilder: CoordinatorBuilder,
         viewControllerBuilder: ViewControllerBuilder,
         deeplinkStore: DeeplinkDataStore,
         analyticsService: AnalyticsServiceInterface,
         configService: AppConfigServiceInterface,
         topicsService: TopicsServiceInterface,
         notificationService: NotificationServiceInterface,
         travelService: TravelServiceInterface,
         deviceInformationProvider: DeviceInformationProviderInterface,
         searchService: SearchServiceInterface,
         activityService: ActivityServiceInterface,
         localAuthorityService: LocalAuthorityServiceInterface,
         userDefaultsService: UserDefaultsServiceInterface,
         chatService: ChatServiceInterface,
         notificationCentreService: NotificationCentreServiceInterface,
         versionProvider: AppVersionProvider,
         settingsNotificationCentreAction: (() -> Void)? = nil,
         settingsNotificationCentreDetailAction: ((String) -> Void)? = nil
    ) {
        self.coordinatorBuilder = coordinatorBuilder
        self.viewControllerBuilder = viewControllerBuilder
        self.deeplinkStore = deeplinkStore
        self.analyticsService = analyticsService
        self.configService = configService
        self.topicsService = topicsService
        self.notificationService = notificationService
        self.travelService = travelService
        self.deviceInformationProvider = deviceInformationProvider
        self.searchService = searchService
        self.activityService = activityService
        self.localAuthorityService = localAuthorityService
        self.userDefaultsService = userDefaultsService
        self.chatService = chatService
        self.notificationCentreService = notificationCentreService
        self.versionProvider = versionProvider
        self.settingsNotificationCentreAction = settingsNotificationCentreAction
        self.settingsNotificationCentreDetailAction = settingsNotificationCentreDetailAction
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        let dependencies = ViewControllerBuilder.HomeDependencies(
            analyticsService: analyticsService,
            configService: configService,
            notificationService: notificationService,
            userDefaultsService: userDefaultsService,
            searchService: searchService,
            activityService: activityService,
            topicsWidgetViewModel: topicWidgetViewModel,
            localAuthorityService: localAuthorityService,
            chatService: chatService,
            notificationCentreService: notificationCentreService
        )

        let actions = ViewControllerBuilder.HomeActions(
            notificationsAction: notificationsAction,
            notificationCentreAction: startNotificationCentreCoordinator,
            notificationCentreDetailAction: startNotificationCentreDetailCoordinator,
            recentActivityAction: startRecentActivityCoordinator,
            localAuthorityAction: presentLocalAuthorityCoordinator,
            editLocalAuthorityAction: presentEditLocalAuthorityCoordinator,
            openURLAction: { [weak self] url in
                self?.presentWebView(url: url)
            },
            openSearchAction: { [weak self] item in
                self?.presentWebView(url: item.link)
            }
        )

        let viewController = viewControllerBuilder.home(
            dependencies: dependencies,
            actions: actions
        )
        set([viewController], animated: false)
    }

    func editTopics() {
        if let homeViewController = root.children.first as? HomeViewController {
            homeViewController.editTopics()
        }
    }

    func openSearch() {
        if let homeViewController = root.children.first as? HomeViewController {
            homeViewController.openSearch()
        }
    }

    func showLastVisited() {
        startRecentActivityCoordinator()
    }

    func showEditTravelAlertCountries() {
        guard let travelTopic = topicsService.fetchTravelTopic() else { return }
        let topicCoordinator = coordinatorBuilder.topicDetail(
            travelTopic,
            navigationController: root
        )
        start(topicCoordinator)

        root.navigationBar.prefersLargeTitles = true
        let viewController = viewControllerBuilder.editCountries(
            travelService: travelService,
            analyticsService: analyticsService,
            notificationService: notificationService,
            deviceInfo: deviceInformationProvider,
            versionProvider: versionProvider,
            openURLAction: { url in
                let urlOpener: URLOpener = UIApplication.shared
                urlOpener.openIfPossible(url)
            },
            navigateBackAction: { [weak self] in
                self?.root.popViewController(animated: true)
            }
        )
        root.pushViewController(viewController, animated: true)
    }

    /// Opens the page for a top-level topic, on top of Home.
    /// Returns false, leaving the current screen as it is, if topics are switched off
    /// or `ref` isn't one of the stored top-level topics.
    @discardableResult
    func showTopic(ref: String) -> Bool {
        guard configService.isFeatureEnabled(key: .topics),
              let topic = topicsService.fetchAll().first(where: { $0.ref == ref })
        else { return false }

        root.popToRootViewController(animated: false)
        let coordinator = coordinatorBuilder.topicDetail(
            topic,
            navigationController: root
        )
        start(coordinator)
        return true
    }

    private func presentWebView(url: URL) {
        let coordinator = coordinatorBuilder.safari(
            navigationController: root,
            url: url,
            fullScreen: true
        )
        start(coordinator, url: url)
    }

    func route(for url: URL) -> ResolvedDeeplinkRoute? {
        deeplinkStore.route(
            for: url,
            parent: self
        )
    }

    func didSelectTab(_ selectedTabIndex: Int,
                      previousTabIndex: Int) {
        if selectedTabIndex == previousTabIndex {
            guard let homeViewController = root.viewControllers.first as? ResetsToDefault
            else { return }
            if childCoordinators.isEmpty {
                homeViewController.resetState()
            }
        }
    }


    private var notificationsAction: () -> Void {
        return { [weak self] in
            guard let self = self else { return }
            self.trackWidgetNavigation(
                text: String(localized: .Home.notificationWidgetTitle)
            )
            self.notificationService.requestPermissions { _ in self.start(url: nil) }
        }
    }

    private var startNotificationCentreCoordinator: () -> Void {
        return { [weak self] in
            self?.trackWidgetNavigation(text: String(localized: .Settings.messagesTitle))
            self?.settingsNotificationCentreAction?()
        }
    }

    private var startNotificationCentreDetailCoordinator: (String) -> Void {
        return { [weak self] id in
            self?.trackWidgetNavigation(text: String(localized: .Settings.messagesTitle))
            self?.settingsNotificationCentreDetailAction?(id)
        }
    }

    private var startRecentActivityCoordinator: () -> Void {
        return { [weak self] in
            self?.trackWidgetNavigation(text: "Pages you’ve visited")
            guard let self = self else { return }
            let coordinator = self.coordinatorBuilder.recentActivity(
                navigationController: self.root
            )
            start(coordinator)
        }
    }

    private var startTopicDetailCoordinator: (Topic) -> Void {
        return { [weak self] topic in
            self?.trackWidgetNavigation(text: topic.title)
            guard let self = self else { return }
            let coordinator = self.coordinatorBuilder.topicDetail(
                topic,
                navigationController: self.root
            )
            start(coordinator)
        }
    }

    private var presentLocalAuthorityCoordinator: () -> Void {
        return { [weak self] in
            self?.trackWidgetNavigation(text: "Your local services")
            guard let self = self else { return }
            let navigationController = UINavigationController()
            let coordinator = self.coordinatorBuilder.localAuthority(
                navigationController: navigationController,
                dismissAction: {
                    self.root.viewWillReAppear()
                }
            )
            present(coordinator)
        }
    }

    private var presentEditLocalAuthorityCoordinator: () -> Void {
        return { [weak self] in
            self?.trackWidgetNavigation(text: "Edit your local services")
            guard let self = self else { return }
            let navigationController = UINavigationController()
            let coordinator = self.coordinatorBuilder.editLocalAuthority(
                navigationController: navigationController,
                dismissAction: {
                    self.root.viewWillReAppear()
                }
            )
            present(coordinator)
        }
    }

    private lazy var topicWidgetViewModel: TopicsWidgetViewModel = {
        TopicsWidgetViewModel(
            topicsService: topicsService,
            analyticsService: analyticsService,
            userDefaultsService: userDefaultsService,
            topicAction: startTopicDetailCoordinator,
            dismissEditAction: { [weak self] in
                self?.root.viewWillReAppear()
            }
        )
    }()

    private func trackWidgetNavigation(text: String,
                                       external: Bool = false) {
        let event = AppEvent.widgetNavigation(
            text: text,
            external: external
        )
        analyticsService.track(event: event)
    }
}
