import Foundation
import UIKit
import Testing

@testable import govuk_ios

@Suite
struct HomeViewModelTests {
    @MainActor
    @Test
    func widgets_returnsArrayOfWidgets() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            userDefaultsService: MockUserDefaultsService(),
            topicAction: { _ in },
            dismissEditAction: { }
        )
        let mockConfigService = MockAppConfigService()
        mockConfigService._stubbedEmergencyBanners =
        [
            .init(
                id: "emergency",
                title: "National Emergency",
                body: "This is a Level 1 emergency",
                link: nil,
                type: "national-emergency",
                allowsDismissal: true
            ),
            .init(
                id: "bridges",
                title: "His Majesty King Henry VIII",
                body: "1621 - 1854",
                link: nil,
                type: "notable-death",
                allowsDismissal: false
            )
        ]

        mockConfigService._stubbedChatBanner = ChatBanner(
            id: "chat",
            title: "Introducing chat",
            body: "Chat is a new feature",
            link: ChatBanner.Link(
                title: "link",
                url: URL(string: "http://example.com")!
            )
        )

        mockConfigService.features.append(.chat)
        let mockChatService = MockChatService()
        mockChatService._stubbedIsEnabled = true

        let mockNotificationCentreService = MockNotificationCentreService()
        mockNotificationCentreService._stubbedCachedNotifications = []

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: mockConfigService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { } ,
            openURLAction: {_ in } ,
            openAction: {_ in }
        )

        let widgets = subject.widgets

        #expect((widgets as Any) is [HomepageWidget])
        #expect(widgets.count == 7)
    }

    @MainActor
    @Test
    func widgets_featureDisabled_doesntReturnWidget() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let configService = MockAppConfigService()
        configService.features = []

        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            userDefaultsService: MockUserDefaultsService(),
            topicAction: { _ in },
            dismissEditAction: { }
        )
        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: configService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { } ,
            openURLAction: {_ in } ,
            openAction: {_ in }
        )
        let widgets = subject.widgets

        #expect(widgets.count == 0)
    }

    @MainActor
    @Test
    func emergencyBanners_have_correct_sort_priority() async throws {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            userDefaultsService: MockUserDefaultsService(),
            topicAction: { _ in },
            dismissEditAction: { }
        )

        let mockConfigService = MockAppConfigService()
        mockConfigService._stubbedEmergencyBanners =
        [
            .init(
                id: "emergency",
                title: "National Emergency",
                body: "This is a Level 1 emergency",
                link: nil,
                type: "national-emergency",
                allowsDismissal: true
            ),
            .init(
                id: "bridges",
                title: "His Majesty King Henry VIII",
                body: "1621 - 1854",
                link: nil,
                type: "notable-death",
                allowsDismissal: false
            )
        ]

        let mockAnalyticsService = MockAnalyticsService()
        let subject = HomeViewModel(
            analyticsService: mockAnalyticsService,
            configService: mockConfigService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: {_ in },
            openAction: {_ in }
        )

        let widgets = subject.widgets
        try #require(widgets.count >= 2)
        let bannerOne = try #require(widgets[0].content as? EmergencyBannerWidgetView)
        #expect(bannerOne.viewModel.sortPriority == 20)
        let bannerTwo = try #require(widgets[1].content as? EmergencyBannerWidgetView)
        #expect(bannerTwo.viewModel.sortPriority == 10)
    }
    
    @MainActor
    @Test
    func widgets_priorityEmergencyBannerAppears_beforeUnreadMessagesBanner() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            userDefaultsService: MockUserDefaultsService(),
            topicAction: { _ in },
            dismissEditAction: { }
        )

        let mockConfigService = MockAppConfigService()
        mockConfigService._stubbedEmergencyBanners = [
            .init(
                id: "emergency",
                title: "National Emergency",
                body: "This is a national emergency",
                link: nil,
                type: "national-emergency",
                allowsDismissal: true
            )
        ]

        let unreadNotifications = [
            Notification(
                id: "1",
                title: "Message 1",
                body: "Body 1",
                date: Date(),
                status: "UNREAD",
                messageTitle: nil,
                messageBody: nil,
                metadata: .init(sender: .init(displayName: "Sender 1"))
            )
        ]

        let mockNotificationCentreService = MockNotificationCentreService()
        mockNotificationCentreService._stubbedCachedNotifications = unreadNotifications

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: mockConfigService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: {_ in },
            openAction: {_ in }
        )

        let widgets = subject.widgets
        let emergencyBannerIndex = widgets.firstIndex { $0.content is EmergencyBannerWidgetView }
        let unreadBannerIndex = widgets.firstIndex { $0.content is UnreadMessagesBannerWidgetView }

        #expect(emergencyBannerIndex != nil)
        #expect(unreadBannerIndex != nil)
        #expect(emergencyBannerIndex! < unreadBannerIndex!)
    }

    @MainActor
    @Test
    func widgets_informationEmergencyBannerAppears_afterUnreadMessagesBanner() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            userDefaultsService: MockUserDefaultsService(),
            topicAction: { _ in },
            dismissEditAction: { }
        )

        let mockConfigService = MockAppConfigService()
        mockConfigService._stubbedEmergencyBanners = [
            .init(
                id: "info",
                title: "Information Banner",
                body: "This is informational",
                link: nil,
                type: "information",
                allowsDismissal: true
            )
        ]

        let unreadNotifications = [
            Notification(
                id: "1",
                title: "Message 1",
                body: "Body 1",
                date: Date(),
                status: "UNREAD",
                messageTitle: nil,
                messageBody: nil,
                metadata: .init(sender: .init(displayName: "Sender 1"))
            )
        ]

        let mockNotificationCentreService = MockNotificationCentreService()
        mockNotificationCentreService._stubbedCachedNotifications = unreadNotifications

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: mockConfigService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: {_ in },
            openAction: {_ in }
        )

        let widgets = subject.widgets
        let emergencyBannerIndex = widgets.firstIndex { $0.content is EmergencyBannerWidgetView }
        let unreadBannerIndex = widgets.firstIndex { $0.content is UnreadMessagesBannerWidgetView }

        #expect(emergencyBannerIndex != nil)
        #expect(unreadBannerIndex != nil)
        #expect(unreadBannerIndex! < emergencyBannerIndex!)
    }

    @MainActor
    @Test
    func edit_Topics() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let configService = MockAppConfigService()
        configService.features = []

        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            userDefaultsService: MockUserDefaultsService(),
            topicAction: { _ in },
            dismissEditAction: { }
        )
        #expect(topicsViewModel.isEditingTopics == false)
        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: configService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: {_ in },
            openAction: {_ in }
        )
        subject.editTopics()

        #expect(topicsViewModel.isEditingTopics == true)
    }

    @MainActor
    @Test
    func unreadMessageBannerWidget_notShown_whenFeatureDisabled() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let configService = MockAppConfigService()
        configService.features = []

        let mockNotificationCentreService = MockNotificationCentreService()
        mockNotificationCentreService._stubbedCachedNotifications = [
            Notification(
                id: "1",
                title: "Test",
                body: "Test notification",
                date: Date(),
                status: "UNREAD",
                messageTitle: nil,
                messageBody: nil,
                metadata: .init(sender: .init(displayName: "Test Sender"))
            )
        ]

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: configService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: TopicsWidgetViewModel(
                topicsService: MockTopicsService(),
                analyticsService: MockAnalyticsService(),
                userDefaultsService: MockUserDefaultsService(),
                topicAction: { _ in },
                dismissEditAction: { }
            ),
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: {_ in },
            openAction: {_ in }
        )

        let bannerWidget = subject.widgets.first { widget in
            widget.content is UnreadMessagesBannerWidgetView
        }
        #expect(bannerWidget == nil)
    }

    @MainActor
    @Test
    func unreadMessageBannerWidget_notShown_whenNoUnreadMessages() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let configService = MockAppConfigService()

        let mockNotificationCentreService = MockNotificationCentreService()
        mockNotificationCentreService._stubbedCachedNotifications = []

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: configService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: TopicsWidgetViewModel(
                topicsService: MockTopicsService(),
                analyticsService: MockAnalyticsService(),
                userDefaultsService: MockUserDefaultsService(),
                topicAction: { _ in },
                dismissEditAction: { }
            ),
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: {_ in },
            openAction: {_ in }
        )

        let bannerWidget = subject.widgets.first { widget in
            widget.content is UnreadMessagesBannerWidgetView
        }
        #expect(bannerWidget == nil)
    }

    @MainActor
    @Test
    func unreadMessageBannerWidget_shown_whenFeatureEnabledWithUnreadMessages() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let configService = MockAppConfigService()

        let unreadNotifications = [
            Notification(
                id: "1",
                title: "Message 1",
                body: "Body 1",
                date: Date(),
                status: "UNREAD",
                messageTitle: nil,
                messageBody: nil,
                metadata: .init(sender: .init(displayName: "Sender 1"))
            ),
            Notification(
                id: "2",
                title: "Message 2",
                body: "Body 2",
                date: Date(),
                status: "UNREAD",
                messageTitle: nil,
                messageBody: nil,
                metadata: .init(sender: .init(displayName: "Sender 2"))
            ),
            Notification(
                id: "3",
                title: "Message 3",
                body: "Body 3",
                date: Date(),
                status: "READ",
                messageTitle: nil,
                messageBody: nil,
                metadata: .init(sender: .init(displayName: "Sender 3"))
            )
        ]

        let mockNotificationCentreService = MockNotificationCentreService()
        mockNotificationCentreService._stubbedCachedNotifications = unreadNotifications

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: configService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: TopicsWidgetViewModel(
                topicsService: MockTopicsService(),
                analyticsService: MockAnalyticsService(),
                userDefaultsService: MockUserDefaultsService(),
                topicAction: { _ in },
                dismissEditAction: { }
            ),
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: {_ in },
            openAction: {_ in }
        )

        let bannerWidget = subject.widgets.first { widget in
            widget.content is UnreadMessagesBannerWidgetView
        }
        #expect(bannerWidget != nil)
    }

    @MainActor
    @Test
    func widgets_analyticsAccepted_returnsQuarterlySurvey() async {
        let analyticsService = MockAnalyticsService()
        analyticsService._stubbedPermissionState = .accepted
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockConfigService = MockAppConfigService()
        mockConfigService.features.append(.quarterlySurvey)
        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            userDefaultsService: MockUserDefaultsService(),
            topicAction: { _ in },
            dismissEditAction: { }
        )

        let subject = HomeViewModel(
            analyticsService: analyticsService,
            configService: mockConfigService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { } ,
            openURLAction: {_ in } ,
            openAction: {_ in }
        )

        let widgets = subject.widgets

        let quarterlySurveyPresent = widgets.contains { item in
            item.content is QuarterlySurveyWidgetView
        }
        #expect(quarterlySurveyPresent)
    }

    @MainActor
    @Test
    func widgets_analyticsDenied_doesntReturnQuarterlySurvey() async {
        let analyticsService = MockAnalyticsService()
        analyticsService._stubbedPermissionState = .denied
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockConfigService = MockAppConfigService()
        mockConfigService.features.append(.quarterlySurvey)
        let topicsViewModel = TopicsWidgetViewModel(
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            userDefaultsService: MockUserDefaultsService(),
            topicAction: { _ in },
            dismissEditAction: { }
        )

        let subject = HomeViewModel(
            analyticsService: analyticsService,
            configService: mockConfigService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: topicsViewModel,
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: MockNotificationCentreService(),
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { } ,
            openURLAction: {_ in } ,
            openAction: {_ in }
        )

        let widgets = subject.widgets

        let quarterlySurveyPresent = widgets.contains { item in
            item.content is QuarterlySurveyWidgetView
        }
        #expect(quarterlySurveyPresent == false)
    }

    @MainActor
    @Test
    func refreshIfStale_messagesEnabled_callsServiceWithoutForceRefresh() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockNotificationCentreService = MockNotificationCentreService()

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: MockAppConfigService(),
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: TopicsWidgetViewModel(
                topicsService: MockTopicsService(),
                analyticsService: MockAnalyticsService(),
                userDefaultsService: MockUserDefaultsService(),
                topicAction: { _ in },
                dismissEditAction: { }
            ),
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: { _ in },
            openAction: { _ in }
        )

        subject.refreshIfStale()

        #expect(mockNotificationCentreService._fetchNotificationsCalled == true)
        #expect(mockNotificationCentreService._fetchNotificationsForceRefresh == false)
    }

    @MainActor
    @Test
    func refreshIfStale_messagesDisabled_skipsService() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let configService = MockAppConfigService()
        configService.features = configService.features.filter { $0 != .messages }
        let mockNotificationCentreService = MockNotificationCentreService()

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: configService,
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: TopicsWidgetViewModel(
                topicsService: MockTopicsService(),
                analyticsService: MockAnalyticsService(),
                userDefaultsService: MockUserDefaultsService(),
                topicAction: { _ in },
                dismissEditAction: { }
            ),
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: { _ in },
            openAction: { _ in }
        )

        subject.refreshIfStale()

        #expect(mockNotificationCentreService._fetchNotificationsCalled == nil)
    }

    @MainActor
    @Test
    func updateWidgets_appliesPendingUnreadCount_fromPublisher() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let mockNotificationCentreService = MockNotificationCentreService()
        mockNotificationCentreService._stubbedCachedNotifications = []

        let subject = HomeViewModel(
            analyticsService: MockAnalyticsService(),
            configService: MockAppConfigService(),
            notificationService: MockNotificationService(),
            userDefaultsService: MockUserDefaultsService(),
            topicsWidgetViewModel: TopicsWidgetViewModel(
                topicsService: MockTopicsService(),
                analyticsService: MockAnalyticsService(),
                userDefaultsService: MockUserDefaultsService(),
                topicAction: { _ in },
                dismissEditAction: { }
            ),
            urlOpener: MockURLOpener(),
            searchService: MockSearchService(),
            activityService: MockActivityService(context: coreData.viewContext),
            localAuthorityService: MockLocalAuthorityService(),
            chatService: MockChatService(),
            notificationCentreService: mockNotificationCentreService,
            localAuthorityAction: { },
            editLocalAuthorityAction: { },
            notificationsAction: {},
            notificationCentreAction: {},
            recentActivityAction: { },
            openURLAction: { _ in },
            openAction: { _ in }
        )

        let noBannerBeforeUpdate = subject.widgets.first { $0.content is UnreadMessagesBannerWidgetView }
        #expect(noBannerBeforeUpdate == nil)

        let unread = Notification(
            id: "1",
            title: "Test",
            body: "Body",
            date: Date(),
            status: "UNREAD",
            messageTitle: nil,
            messageBody: nil,
            metadata: .init(sender: .init(displayName: "Sender"))
        )
        mockNotificationCentreService._stubbedCachedNotifications = [unread]
        mockNotificationCentreService.sendNotificationsUpdated([unread])

        await Task.yield()

        subject.updateWidgets()

        let bannerAfterUpdate = subject.widgets.first { $0.content is UnreadMessagesBannerWidgetView }
        #expect(bannerAfterUpdate != nil)
    }
}
