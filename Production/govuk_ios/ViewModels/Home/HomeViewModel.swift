import Foundation
import UIKit
import GovKit
import GovKitUI
import SwiftUI
import Combine

class HomeViewModel: ObservableObject {
    let analyticsService: AnalyticsServiceInterface
    let configService: AppConfigServiceInterface
    let notificationService: NotificationServiceInterface
    let userDefaultsService: UserDefaultsServiceInterface
    let topicsWidgetViewModel: TopicsWidgetViewModel
    let localAuthorityAction: () -> Void
    let editLocalAuthorityAction: () -> Void
    let notificationsAction: () -> Void
    let notificationCentreAction: () -> Void
    let notificationCentreDetailAction: ((String) -> Void)?
    let recentActivityAction: () -> Void
    let openURLAction: (URL) -> Void
    let openAction: (SearchItem) -> Void
    let urlOpener: URLOpener
    let searchService: SearchServiceInterface
    let activityService: ActivityServiceInterface
    let localAuthorityService: LocalAuthorityServiceInterface
    let chatService: ChatServiceInterface
    private let notificationCentreService: NotificationCentreServiceInterface

    @Published var homeContentScrollToTop: Bool = false
    @Published var widgets: [HomepageWidget] = []
    @Published private var unreadMessageCount: Int = 0

    private var pendingUnreadCount: Int?
    private var cancellables = Set<AnyCancellable>()

    private var bannersECommerceItems = [HomeCommerceItem]()
    private lazy var bannerBuilder: BannerBuilder = BannerBuilder(
        userDefaultsService: userDefaultsService,
        configService: configService,
        analyticsService: analyticsService,
        urlOpener: urlOpener,
        chatEnabled: chatService.isEnabled,
        openURLAction: openURLAction,
        updateWidgetsAction: { [weak self] in
            self?.updateWidgets()
        }
    )

    init(analyticsService: AnalyticsServiceInterface,
         configService: AppConfigServiceInterface,
         notificationService: NotificationServiceInterface,
         userDefaultsService: UserDefaultsServiceInterface,
         topicsWidgetViewModel: TopicsWidgetViewModel,
         urlOpener: URLOpener,
         searchService: SearchServiceInterface,
         activityService: ActivityServiceInterface,
         localAuthorityService: LocalAuthorityServiceInterface,
         chatService: ChatServiceInterface,
         notificationCentreService: NotificationCentreServiceInterface,
         localAuthorityAction: @escaping () -> Void,
         editLocalAuthorityAction: @escaping () -> Void,
         notificationsAction: @escaping () -> Void,
         notificationCentreAction: @escaping () -> Void,
         notificationCentreDetailAction: ((String) -> Void)? = nil,
         recentActivityAction: @escaping () -> Void,
         openURLAction: @escaping (URL) -> Void,
         openAction: @escaping (SearchItem) -> Void) {
        self.analyticsService = analyticsService
        self.configService = configService
        self.notificationService = notificationService
        self.userDefaultsService = userDefaultsService
        self.topicsWidgetViewModel = topicsWidgetViewModel
        self.localAuthorityAction = localAuthorityAction
        self.editLocalAuthorityAction = editLocalAuthorityAction
        self.notificationsAction = notificationsAction
        self.notificationCentreAction = notificationCentreAction
        self.notificationCentreDetailAction = notificationCentreDetailAction
        self.recentActivityAction = recentActivityAction
        self.openURLAction = openURLAction
        self.openAction = openAction
        self.urlOpener = urlOpener
        self.searchService = searchService
        self.activityService = activityService
        self.localAuthorityService = localAuthorityService
        self.chatService = chatService
        self.notificationCentreService = notificationCentreService

        setupUnreadCount()
        updateWidgets()
    }

    private func setupUnreadCount() {
        guard configService.isFeatureEnabled(key: .messages) else { return }

        unreadMessageCount = notificationCentreService.cachedNotifications()
            .count(where: { $0.isUnread })

        notificationCentreService.notificationsUpdated
            .sink { [weak self] notifications in
                let count = notifications.count(where: { $0.isUnread })
                Task { @MainActor [weak self] in
                    self?.pendingUnreadCount = count
                }
            }
            .store(in: &cancellables)
    }

    func refreshIfStale() {
        guard configService.isFeatureEnabled(key: .messages) else { return }
        notificationCentreService.fetchNotificationsInBackground()
    }

    // Counts from notificationsUpdated are held in pendingUnreadCount, so the banner doesn't
    // change while Home is on screen, even when dismissing a banner rebuilds the widgets.
    // Home calls this as it appears, to show the latest count.
    func updateWidgetsOnAppear() {
        if let pending = pendingUnreadCount {
            unreadMessageCount = pending
            pendingUnreadCount = nil
        }
        updateWidgets()
    }

    func updateWidgets() {
        widgets =
        bannerWidgets() +
        serviceWidgets()
    }

    private func bannerWidgets() -> [HomepageWidget] {
        bannerBuilder.bannerWidgets()
    }

    private func serviceWidgets() -> [HomepageWidget] {
        [
            notificationBannerWidget,
            topicsWidget,
            addLocalAuthorityWidget,
            storedLocalAuthorityWidget,
            recentActivityWidget,
            quarterlySurveyWidget
        ].compactMap { $0 }
    }

    private var notificationBannerWidget: HomepageWidget? {
        guard configService.isFeatureEnabled(key: .messages) else { return nil }
        guard unreadMessageCount > 0 else { return nil }

        let singleMessageAction: (() -> Void)?
        if unreadMessageCount == 1,
           let id = notificationCentreService.cachedNotifications()
               .first(where: { $0.isUnread })?.id {
            singleMessageAction = { [weak self] in
                self?.notificationCentreDetailAction?(id)
            }
        } else {
            singleMessageAction = nil
        }

        let viewModel = UnreadMessagesBannerWidgetViewModel(
            messageCount: unreadMessageCount,
            multipleMessagesAction: notificationCentreAction,
            singleMessageAction: singleMessageAction
        )
        return HomepageWidget(
            content: UnreadMessagesBannerWidgetView(viewModel: viewModel)
        )
    }

    private var topicsWidget: HomepageWidget? {
        guard featureEnabled(.topics)
        else { return nil }
        return HomepageWidget(
            content: TopicsWidgetView(
                viewModel: self.topicsWidgetViewModel
            )
        )
    }

    private var storedLocalAuthorityWidget: HomepageWidget? {
        guard featureEnabled(.localServices) else { return nil }
        let localAuthorities = localAuthorityService.fetchSavedLocalAuthority()
        guard localAuthorities.count > 0 else { return nil }

        let viewModel = StoredLocalAuthorityWidgetViewModel(
            analyticsService: analyticsService,
            localAuthorityService: localAuthorityService,
            localAuthorities: localAuthorities,
            openURLAction: openURLAction,
            openEditViewAction: editLocalAuthorityAction,
            deleteCompletion: { [weak self] in
                self?.updateWidgets()
            }
        )
        let view = StoredLocalAuthorityWidgetView(
            viewModel: viewModel
        )
        return HomepageWidget(
            content: view
        )
    }

    private var quarterlySurveyWidget: HomepageWidget? {
        guard featureEnabled(.quarterlySurvey) else { return nil }
        guard analyticsService.permissionState == .accepted else { return nil }

        let viewModel = QuarterlySurveyWidgetViewModel(
            analyticsService: analyticsService
        )
        let view = QuarterlySurveyWidgetView(
            viewModel: viewModel
        )
        return HomepageWidget(
            content: view
        )
    }

    private var recentActivityWidget: HomepageWidget? {
        guard featureEnabled(.recentActivity)
        else { return nil }
        let viewModel = RecentActivityHomepageWidgetViewModel(
            analyticsService: analyticsService,
            activityService: activityService,
            seeAllAction: { [weak self] in
                self?.recentActivityAction()
            },
            openURLAction: openURLAction
        )
        let view = RecentActivityWidgetView(viewModel: viewModel)
        return HomepageWidget(
            content: view
        )
    }

    private var addLocalAuthorityWidget: HomepageWidget? {
        guard featureEnabled(.localServices),
              localAuthorityService.fetchSavedLocalAuthority().isEmpty
        else { return nil }
        let viewModel = LocalAuthorityWidgetViewModel { [weak self] in
            self?.localAuthorityAction()
        }
        let view = LocalAuthorityWidget(
            viewModel: viewModel
        )
        return HomepageWidget(
            content: view
        )
    }

    lazy var searchEnabled = featureEnabled(.search)
    lazy var searchViewModel: SearchViewModel = SearchViewModel(
        analyticsService: analyticsService,
        searchService: searchService,
        activityService: activityService,
        urlOpener: urlOpener,
        openAction: openAction
    )

    private func featureEnabled(_ feature: Feature) -> Bool {
        configService.isFeatureEnabled(key: feature)
    }

    func trackECommerce() {
        topicsWidgetViewModel.trackECommerce()
        bannerBuilder.trackBannersEcommerceEvent()
    }

    func editTopics() {
        topicsWidgetViewModel.isEditingTopics = true
    }
}
