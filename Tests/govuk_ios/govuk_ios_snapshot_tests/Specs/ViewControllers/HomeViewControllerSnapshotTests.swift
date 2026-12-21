import Foundation
import XCTest
import UIKit

@testable import govuk_ios

@MainActor
class HomeViewControllerSnapshotTests: SnapshotTestCase {
    let mockTopicService = MockTopicsService()
    let mockAnalyticsService = MockAnalyticsService()
    let mockUserDefaultsService = MockUserDefaultsService()
    var coreData: CoreDataRepository!

    override func setUp() async throws {
        try await super.setUp()
        await coreData = CoreDataRepository.arrangeAndLoad
    }

    func test_loadInNavigationController_light_rendersCorrectly() {
        mockTopicService._stubbedHasCustomisedTopics = true
        mockTopicService._stubbedFetchRemoteListResult = .success(TopicResponseItem.arrangeMultiple)
        var topics = Topic.arrangeMultipleFavourites(
            context: coreData.viewContext
        )
        mockTopicService._stubbedFetchAllTopics = topics

        topics.removeLast()
        mockTopicService._stubbedFetchFavouriteTopics = topics
        VerifySnapshotInNavigationController(
            viewController: viewController(),
            mode: .light,
            navBarHidden: true
        )
    }

    func test_loadInNavigationController_dark_rendersCorrectly() {
        mockTopicService._stubbedFetchRemoteListResult = .success(TopicResponseItem.arrangeMultiple)
        let topics = Topic.arrangeMultipleFavourites(
            context: coreData.viewContext
        )
        mockTopicService._stubbedFetchAllTopics = topics
        mockTopicService._stubbedFetchFavouriteTopics = topics

        VerifySnapshotInNavigationController(
            viewController: viewController(),
            mode: .dark,
            navBarHidden: true
        )
    }

    func test_loadInNavigationController_deselectedAllTopics_rendersCorrectly() {
        let topics = Topic.arrangeMultipleFavourites(
            context: coreData.viewContext
        )
        mockTopicService._stubbedFetchAllTopics = topics
        mockTopicService._stubbedHasCustomisedTopics = true
        mockTopicService._stubbedFetchFavouriteTopics = []
        mockTopicService._stubbedFetchRemoteListResult = .success([])

        VerifySnapshotInNavigationController(
            viewController: viewController(),
            mode: .light,
            navBarHidden: true
        )
    }

    func test_loadInNavigationController_deselectedAllTopics_dark_rendersCorrectly() {
        let topics = Topic.arrangeMultipleFavourites(
            context: coreData.viewContext
        )
        mockTopicService._stubbedFetchAllTopics = topics
        mockTopicService._stubbedHasCustomisedTopics = true
        mockTopicService._stubbedFetchFavouriteTopics = []
        mockTopicService._stubbedFetchRemoteListResult = .success([])

        VerifySnapshotInNavigationController(
            viewController: viewController(),
            mode: .dark,
            navBarHidden: true
        )
    }

    func test_loadInNavigationController_alertsAndUnreadMessages_light_rendersCorrectly() {
        arrangeFavouriteTopics()

        VerifySnapshotInNavigationController(
            viewController: alertsAndUnreadMessagesViewController(),
            mode: .light,
            navBarHidden: true
        )
    }

    func test_loadInNavigationController_alertsAndUnreadMessages_dark_rendersCorrectly() {
        arrangeFavouriteTopics()

        VerifySnapshotInNavigationController(
            viewController: alertsAndUnreadMessagesViewController(),
            mode: .dark,
            navBarHidden: true
        )
    }

    private func arrangeFavouriteTopics() {
        mockTopicService._stubbedFetchRemoteListResult = .success(TopicResponseItem.arrangeMultiple)
        let topics = Topic.arrangeMultipleFavourites(
            context: coreData.viewContext
        )
        mockTopicService._stubbedFetchAllTopics = topics
        mockTopicService._stubbedFetchFavouriteTopics = topics
    }

    // Home with a national and a local emergency alert and unread messages, to show how the
    // unread messages banner sits below the alerts. No promo banners, so it stays on screen.
    private func alertsAndUnreadMessagesViewController() -> HomeViewController {
        let notificationCentreService = MockNotificationCentreService()
        notificationCentreService._stubbedCachedNotifications = ["1", "2"].map { id in
            govuk_ios.Notification(
                id: id,
                title: "Message \(id)",
                body: "Body",
                date: Date(),
                status: "UNREAD",
                messageTitle: nil,
                messageBody: nil,
                metadata: .init(sender: .init(displayName: "Sender"))
            )
        }
        let alerts = [
            EmergencyBanner(
                id: "national",
                title: "National emergency",
                body: "Follow the advice of the emergency services",
                link: .init(title: "More information", url: URL(string: "https://www.gov.uk")!),
                type: "national-emergency",
                allowsDismissal: true
            ),
            EmergencyBanner(
                id: "local",
                title: "Local emergency",
                body: "Roads are closed in your area",
                link: nil,
                type: "local-emergency",
                allowsDismissal: false
            )
        ]
        return viewController(
            emergencyBanners: alerts,
            includePromoBanners: false,
            notificationCentreService: notificationCentreService
        )
    }

    func viewController(
        emergencyBanners: [EmergencyBanner]? = nil,
        includePromoBanners: Bool = true,
        notificationCentreService: MockNotificationCentreService = MockNotificationCentreService()
    ) -> HomeViewController {
        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: mockTopicService,
            analyticsService: mockAnalyticsService,
            userDefaultsService: mockUserDefaultsService,
            topicAction: { _ in },
            dismissEditAction: { }
        )
        let mockNotificationService = MockNotificationService()
        mockNotificationService._stubbedShouldRequestPermission = true

        let configService = MockAppConfigService()
        let promoLink1 = PromoBanner.Link(
            title: "View travel advice",
            url: URL(string: "govuk://gov.uk/chat")!
        )
        let promoLink2 = PromoBanner.Link(
            title: "View travel advice",
            url: URL(string: "https://www.gov.uk/foreign-travel-advice")!
        )
        let banners = [
            PromoBanner(
                id: UUID().uuidString,
                title: "Going on holibobs?",
                body: "Make sure you check out travel advice first",
                link: promoLink1,
                image: "going_abroad"
            ),
            PromoBanner(
                id: UUID().uuidString,
                title: "Going on holz?",
                body: "Make sure you check out travel advice first",
                link: promoLink2,
                image: nil
            ),
        ]
        configService._stubbedPromoBanners = includePromoBanners ? banners : []
        configService._stubbedEmergencyBanners = emergencyBanners
        let viewModel = HomeViewModel(
            analyticsService: mockAnalyticsService,
            configService: configService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: notificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: { },
            notificationCentreAction: { },
            recentActivityAction: { },
            openURLAction: { _ in },
            openAction: { _ in }
        )
        return HomeViewController(viewModel: viewModel)
    }
}
