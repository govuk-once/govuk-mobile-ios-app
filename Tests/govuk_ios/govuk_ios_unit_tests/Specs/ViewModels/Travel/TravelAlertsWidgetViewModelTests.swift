import Foundation
import Testing
import Combine
import XCTest

@testable import govuk_ios
@testable import GovKit

@Suite
@MainActor
struct TravelAlertsWidgetViewModelTests {

    @Test
    func initialState_isLoadingAndSheetClosed() {
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        if case .loading = sut.viewState {
            // expected
        } else {
            Issue.record("Expected initial state to be .loading")
        }
        #expect(sut.isShowingList == false)
    }

    @Test
    func initialState_errorShowingFalse() {
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        #expect(sut.isShowingError == false)
    }

    @Test
    func viewDidAppear_whenFetchSucceeds_setsLoadedState() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .success([
            TravelGroup(namespace: "travel-advice", group: "france", subgroup: "travel-subgroup")
        ])
        mockTravelService._stubbedGetCountriesResult = .success([
            Country(name: "France", slug: "france", rawLastUpdate: "2024-08-05", synonyms: [])
        ])
        let mockAnalyticsService = MockAnalyticsService()
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: mockAnalyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .loaded = state { return true }
            return false
        }

        #expect(mockTravelService._getGroupsCalled)
        #expect(mockTravelService._getCountriesCalled)
    }

    @Test
    func viewDidAppear_loadsData() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .success([
            TravelGroup(namespace: "travel-advice", group: "france", subgroup: "travel-subgroup")
        ])
        mockTravelService._stubbedGetCountriesResult = .success([
            Country(name: "France", slug: "france", rawLastUpdate: "2024-08-05", synonyms: [])
        ])
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .loaded = state { return true }
            return false
        }

        #expect(mockTravelService._getGroupsCalled)
        #expect(mockTravelService._getCountriesCalled)
    }

    @Test
    func viewDidAppear_whenFetchFails_setsErrorState() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .failure(.apiUnavailable)
        let mockAnalyticsService = MockAnalyticsService()
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: mockAnalyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .error = state { return true }
            return false
        }

        #expect(mockTravelService._getGroupsCalled)
    }

    @Test
    func openCountryList_setsSheetVisible_sendsAnalytic() {
        let mockAnalyticsService = MockAnalyticsService()
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: mockAnalyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.onFollowCountryTap(text: "Follow countries for updates")

        let widgetEvent = mockAnalyticsService._trackedEvents.first

        #expect(widgetEvent?.params?["text"] as? String == "Follow countries for updates")
        #expect(widgetEvent?.params?["section"] as? String == "Travel Abroad Notifications")
        #expect(widgetEvent?.params?["type"] as? String == "Widget")
        #expect(widgetEvent?.params?["external"] as? Bool == false)
        #expect(widgetEvent?.name == "Navigation")

        #expect(sut.isShowingList == true)
    }

    @Test
    func didDismissList_hidesSheet_andCallsDismissAction() {
        var dismissCalled = false
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { dismissCalled = true },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.onFollowCountryTap(text: "Follow countries for updates")
        sut.didDismissList()

        #expect(sut.isShowingList == false)
        #expect(dismissCalled == true)
    }

    @Test
    func openExternalURL_callsOpenURLAction() {
        var openedURL: URL? = nil
        let testURL = URL(string: "https://www.gov.uk/test")!
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { url in openedURL = url }
        )

        sut.openExternalURL(testURL)

        #expect(openedURL == testURL)
    }

    @Test
    func viewDidAppear_whenGroupsAreEmpty_setsEmptyState() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .success([])
        mockTravelService._stubbedGetCountriesResult = .success([])
        let mockAnalyticsService = MockAnalyticsService()
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: mockAnalyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .empty = state { return true }
            return false
        }

        #expect(mockTravelService._getGroupsCalled)
    }

    @Test
    func viewDidAppear_whenCountriesFetchFails_setsErrorState() async throws {
        let mockTravelService = MockTravelService()
        let testGroups = [
            TravelGroup(namespace: "travel-advice", group: "france", subgroup: "travel-subgroup")
        ]
        mockTravelService._stubbedGetGroupsResult = .success(testGroups)
        mockTravelService._stubbedGetCountriesResult = .failure(.networkUnavailable)
        let mockAnalyticsService = MockAnalyticsService()
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: mockAnalyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .error = state { return true }
            return false
        }

        #expect(mockTravelService._getCountriesCalled)
    }

    @Test
    func buildSections_createsCorrectSectionCount() async throws {
        let mockTravelService = MockTravelService()
        let testGroups = [
            TravelGroup(namespace: "travel-advice", group: "france", subgroup: "travel-subgroup"),
            TravelGroup(namespace: "travel-advice", group: "spain", subgroup: "travel-subgroup")
        ]
        let testCountries = [
            Country(name: "France", slug: "france", rawLastUpdate: "5 August 2024", synonyms: []),
            Country(name: "Spain", slug: "spain", rawLastUpdate: "10 August 2024", synonyms: [])
        ]
        mockTravelService._stubbedGetGroupsResult = .success(testGroups)
        mockTravelService._stubbedGetCountriesResult = .success(testCountries)
        let mockAnalyticsService = MockAnalyticsService()
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: mockAnalyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .loaded(let sections) = state {
                return sections.count == 1
            }
            return false
        }
    }

    @Test
    func dismissAction_isCalledOnDismiss() {
        var dismissActionCalled = false
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { dismissActionCalled = true },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.didDismissList()

        #expect(dismissActionCalled)
    }

    @Test
    func openCountryList_setsIsShowingListToTrue() {
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        #expect(sut.isShowingList == false)
        sut.onFollowCountryTap(text: "Follow countries for updates")
        #expect(sut.isShowingList == true)
    }

    @Test
    func countryListViewModel_hasErrorCallback() throws {
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.onFollowCountryTap(text: "Follow countries for updates")
        let viewModel = try #require(sut.countryListViewModel)

        // Calling errorCallback should set isShowingError
        viewModel.errorCallback?()
        #expect(sut.isShowingError == true)
    }

    @Test
    func openEditCountries_callsEditAction() {
        var editActionCalled = false
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { editActionCalled = true },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.openEditCountries()

        #expect(editActionCalled == true)
    }

    @Test
    func didDismissList_withForceRefresh_refetchesCountryList() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .success([
            TravelGroup(namespace: "travel-advice", group: "france", subgroup: "travel-subgroup")
        ])
        mockTravelService._stubbedGetCountriesResult = .success([
            Country(name: "France", slug: "france", rawLastUpdate: "2024-08-05", synonyms: [])
        ])
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.didDismissList(forceRefresh: true)

        try await waitForViewState(of: sut) { state in
            if case .loaded = state { return true }
            return false
        }

        #expect(mockTravelService._getGroupsCalled)
        #expect(mockTravelService._getCountriesCalled)
    }

    @Test
    func didDismissList_withoutForceRefresh_doesNotRefetch() async throws {
        let mockTravelService = MockTravelService()
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.didDismissList()

        #expect(mockTravelService._getGroupsCalled == false)
    }

    @Test
    func countryListViewModel_onSuccessfulSubscribe_triggersWidgetRefresh() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .success([
            TravelGroup(namespace: "travel-advice", group: "france", subgroup: "travel-subgroup")
        ])
        mockTravelService._stubbedGetCountriesResult = .success([
            Country(name: "France", slug: "france", rawLastUpdate: "2024-08-05", synonyms: [])
        ])
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        // Simulate successful subscription via countryListViewModel's dismiss action
        sut.onFollowCountryTap(text: "Follow countries for updates")
        try #require(sut.countryListViewModel).dismiss(true)

        try await waitForViewState(of: sut) { state in
            if case .loaded = state { return true }
            return false
        }

        #expect(mockTravelService._getGroupsCalled)
    }

    @Test
    func countryListViewModel_openFooterLinkAction_callsOpenURLActionWithFeedbackURL() throws {
        var openedURL: URL? = nil
        let feedbackURL = URL(string: "https://example.com/feedback")!
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: feedbackURL,
            urlOpener: MockURLOpener(),

            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { url in openedURL = url }
        )

        sut.onFollowCountryTap(text: "Follow countries for updates")
        let countryListVM = try #require(sut.countryListViewModel)
        countryListVM.openFooterLink(text: "Follow countries for updates")

        #expect(openedURL == feedbackURL)
    }

    @Test
    func rowAction_tracksWidgetNavigationEvent() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .success([
            TravelGroup(namespace: "travel-advice", group: "france", subgroup: "travel-subgroup")
        ])
        mockTravelService._stubbedGetCountriesResult = .success([
            Country(name: "France", slug: "france", rawLastUpdate: "2024-08-05", synonyms: [])
        ])
        let mockAnalyticsService = MockAnalyticsService()
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: mockAnalyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .loaded = state { return true }
            return false
        }

        guard case let .loaded(groupedList) = sut.viewState,
              let row = groupedList.first?.rows.first as? LinkRow else {
            Issue.record("no row"); return
        }
        row.action()

        let navEvent = mockAnalyticsService._trackedEvents.first(where: {
            $0.name == "Navigation" && $0.params?["type"] as? String == "Widget"
        })
        #expect(navEvent != nil)
        #expect(navEvent?.params?["text"] as? String == "France")
        #expect(navEvent?.params?["external"] as? Bool == true)
        #expect(navEvent?.params?["url"] as? String == "https://www.gov.uk/foreign-travel-advice/france")
        #expect(navEvent?.params?["section"] as? String == "Travel Abroad Notifications")
    }

    @Test
    func rowAction_opensDeepLinkURL() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .success([
            TravelGroup(namespace: "travel-advice", group: "france", subgroup: "travel-subgroup")
        ])
        mockTravelService._stubbedGetCountriesResult = .success([
            Country(name: "France", slug: "france", rawLastUpdate: "2024-08-05", synonyms: [])
        ])
        var openedURL: URL?
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { url in openedURL = url }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .loaded = state { return true }
            return false
        }

        guard case let .loaded(groupedList) = sut.viewState,
              let row = groupedList.first?.rows.first as? LinkRow else {
            Issue.record("no row"); return
        }
        row.action()

        #expect(openedURL == URL(string: "govuk://app.gov.uk/web?url=https://www.gov.uk/foreign-travel-advice/france"))
    }

    @Test
    func rowAction_encodesURLInDeepLinkWithSpecialCharacters() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetGroupsResult = .success([
            TravelGroup(namespace: "travel-advice", group: "test&country", subgroup: "travel-subgroup")
        ])
        mockTravelService._stubbedGetCountriesResult = .success([
            Country(name: "Test & Country", slug: "test&country", rawLastUpdate: "2024-08-05", synonyms: [])
        ])

        var openedURL: URL?
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { },
            editAction: { },
            openURLAction: { url in openedURL = url }
        )

        await sut.viewDidAppear()
        try await waitForViewState(of: sut) { state in
            if case .loaded = state { return true }
            return false
        }

        guard case let .loaded(groupedList) = sut.viewState,
              let row = groupedList.first?.rows.first as? LinkRow else {
            Issue.record("no row")
            return
        }

        row.action()

        #expect(openedURL?.absoluteString == "govuk://app.gov.uk/web?url=https://www.gov.uk/foreign-travel-advice/test%26country")

        // OR 2. If checking query items:
        let components = openedURL.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false) }
        #expect(components?.percentEncodedQuery?.contains("test%26country") == true)
    }

    @Test
    func countryListViewModel_openFooterLink_tracksStaticHelpAndFeedbackURL() throws {
        let mockAnalyticsService = MockAnalyticsService()
        let feedbackURL = URL(string: "https://example.com/feedback?app_version=1.0")!
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: mockAnalyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: feedbackURL,
            urlOpener: MockURLOpener(),
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.onFollowCountryTap(text: "Follow countries for updates")
        try #require(sut.countryListViewModel)
            .openFooterLink(text: "Tell us the country you're looking for")

        let event = mockAnalyticsService._trackedEvents.last(where: { $0.name == "Navigation" })
        #expect(event?.params?["url"] as? String == "https://www.gov.uk/contact/govuk-app")
    }

    @Test
    func countryListViewModel_createPermissionViewModel_passesOpenExternalURLActionCorrectly() async throws {
        let mockTravelService = MockTravelService()
        mockTravelService._stubbedGetCountriesResult = .success([
            Country(name: "France", slug: "france", rawLastUpdate: "2024-08-05", synonyms: [])
        ])
        let mockURLOpener = MockURLOpener()
        let testURL = URL(string: "https://www.gov.uk/foreign-travel-advice/france")!
        let sut = TravelAlertsWidgetViewModel(
            travelService: mockTravelService,
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: mockURLOpener,
            dismissAction: { /*Empty For Tests*/ },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.onFollowCountryTap(text: "Follow countries for updates")
        let countryListVM = try #require(sut.countryListViewModel)
        let france = Country(name: "France", slug: "france", rawLastUpdate: "2024-08-05", synonyms: [])
        countryListVM.onGetNotificationAlertTap(
            france,
            text: "Get Notifications"
        )

        try await Task.sleep(for: .seconds(1))
        // Create rationale view model which receives the openExternalURLAction
        guard let rationaleVM = countryListVM.createNotificationsRationaleViewModel() else {
            Issue.record("Expected rationale view model to be created")
            return
        }

        // action passed to view model
        rationaleVM.openExternalURLAction(testURL)

        #expect(mockURLOpener._receivedOpenIfPossibleUrl == testURL)
    }

    @Test
    func countryListViewModel_dismiss_callsDismissActionWithForceRefresh() throws {
        var dismissCalled = false
        let sut = TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: MockAnalyticsService(),
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: { dismissCalled = true },
            editAction: { /*Empty For Tests*/ },
            openURLAction: { _ in /*Empty For Tests*/ }
        )

        sut.onFollowCountryTap(text: "Follow countries for updates")
        let countryListVM = try #require(sut.countryListViewModel)
        countryListVM.dismiss(true)

        #expect(dismissCalled == true)
    }

    // MARK: - A new country list view model for each opening

    @Test
    func countryListViewModel_isNilUntilListOpened() {
        let sut = makeSut(analyticsService: MockAnalyticsService())

        #expect(sut.countryListViewModel == nil)
        sut.onFollowCountryTap(text: "Follow countries for updates")
        #expect(sut.countryListViewModel != nil)
    }

    @Test
    func onFollowCountryTap_eachOpening_getsNewCountryListViewModel() throws {
        let sut = makeSut(analyticsService: MockAnalyticsService())

        sut.onFollowCountryTap(text: "Follow countries for updates")
        let first = try #require(sut.countryListViewModel)
        first.searchText = "Narnia"
        sut.countryListSheetDidDismiss()
        sut.onFollowCountryTap(text: "Follow countries for updates")
        let second = try #require(sut.countryListViewModel)

        #expect(first !== second)
        #expect(second.searchText == "")
    }

    private func waitForViewState(
        of viewModel: TravelAlertsWidgetViewModel,
        matching predicate: @escaping (TravelAlertsWidgetViewModel.ViewState) -> Bool,
        timeout: TimeInterval = 2.0
    ) async throws {
        for await state in viewModel.$viewState.values {
            if predicate(state) { return }
        }
    }

    // MARK: - Analytics

    private func makeSut(
        analyticsService: MockAnalyticsService,
        editAction: @escaping () -> Void = { /*Empty For Tests*/ },
        dismissAction: @escaping () -> Void = { /*Empty For Tests*/ }
    ) -> TravelAlertsWidgetViewModel {
        TravelAlertsWidgetViewModel(
            travelService: MockTravelService(),
            analyticsService: analyticsService,
            notificationService: MockNotificationService(),
            feedbackURL: URL(string: "https://example.com/feedback")!,
            urlOpener: MockURLOpener(),
            dismissAction: dismissAction,
            editAction: editAction,
            openURLAction: { _ in /*Empty For Tests*/ }
        )
    }

    private func closeEvents(_ analyticsService: MockAnalyticsService) -> [AppEvent] {
        analyticsService._trackedEvents.filter {
            $0.name == "Navigation" && $0.params?["text"] as? String == "Close"
        }
    }

    @Test
    func openEditCountries_tracksEditWidgetNavigation() {
        let mockAnalyticsService = MockAnalyticsService()
        var editActionCalled = false
        let sut = makeSut(
            analyticsService: mockAnalyticsService,
            editAction: { editActionCalled = true }
        )

        sut.openEditCountries()

        #expect(editActionCalled)
        #expect(mockAnalyticsService._trackedEvents.count == 1)
        let event = mockAnalyticsService._trackedEvents.first
        #expect(event?.name == "Navigation")
        #expect(event?.params?["text"] as? String == "Edit")
        #expect(event?.params?["type"] as? String == "Widget")
        #expect(event?.params?["external"] as? Bool == false)
        #expect(event?.params?["section"] as? String == "Travel Abroad Notifications")
    }

    @Test
    func countryListSheetDidDismiss_whenSwipedAway_tracksCloseAndHidesSheet() throws {
        let mockAnalyticsService = MockAnalyticsService()
        var dismissActionCalled = false
        let sut = makeSut(
            analyticsService: mockAnalyticsService,
            dismissAction: { dismissActionCalled = true }
        )
        sut.onFollowCountryTap(text: "Follow a country")
        try #require(sut.countryListViewModel).sheetDidAppear()

        sut.countryListSheetDidDismiss()

        let events = closeEvents(mockAnalyticsService)
        #expect(events.count == 1)
        #expect(events.first?.params?["type"] as? String == "Button")
        #expect(events.first?.params?["section"] as? String == "Travel Abroad Notifications")
        #expect(sut.isShowingList == false)
        #expect(sut.countryListViewModel == nil)
        #expect(dismissActionCalled)
    }

    @Test
    func countryListSheetDidDismiss_afterCloseButton_tracksCloseOnce() throws {
        let mockAnalyticsService = MockAnalyticsService()
        let sut = makeSut(analyticsService: mockAnalyticsService)
        sut.onFollowCountryTap(text: "Follow a country")
        let countryListViewModel = try #require(sut.countryListViewModel)
        countryListViewModel.sheetDidAppear()

        countryListViewModel.closeButtonTapped()
        sut.countryListSheetDidDismiss()

        #expect(closeEvents(mockAnalyticsService).count == 1)
    }

    @Test
    func countryListSheetDidDismiss_afterFollow_doesNotTrackClose() throws {
        let mockAnalyticsService = MockAnalyticsService()
        let sut = makeSut(analyticsService: mockAnalyticsService)
        sut.onFollowCountryTap(text: "Follow a country")
        let countryListViewModel = try #require(sut.countryListViewModel)
        countryListViewModel.sheetDidAppear()

        countryListViewModel.dismiss(true)
        sut.countryListSheetDidDismiss()

        #expect(closeEvents(mockAnalyticsService).isEmpty)
    }
}
