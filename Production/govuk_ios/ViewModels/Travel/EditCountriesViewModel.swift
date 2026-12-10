import Foundation
import UIKit
import GovKit
import GovKitUI

// swiftlint:disable:next type_body_length
class EditCountriesViewModel: ObservableObject {
    enum ViewState {
        case loading
        case loaded
        case error
    }

    enum NotificationsRationaleFlowOutcome {
        case none
        case success
        case error
        case declined
    }

    struct SelectedCountry {
        let country: Country
        let subgroup: String
    }

    enum EditCountriesAnalyticsKeys {
        static let section = "Travel Abroad Notifications"
        static let unfollowAction = "Remove"
    }

    @Published private(set) var viewState: ViewState = .loading
    @Published private(set) var countriesSection = [GroupedListSection]()
    @Published private(set) var footerSection = [GroupedListSection]()
    @Published private(set) var errorViewModel: AppErrorViewModel?
    @Published var isShowingList = false
    /// A new view model for each opening of "Follow a country", so nothing (search
    /// text, a pending no-results search) carries over from the last visit.
    /// Kept until the sheet's onDismiss so a swipe down can still be tracked.
    @Published var countryListViewModel: CountryListViewModel?
    @Published var isShowingCountryDetails = false
    @Published var selectedCountry: SelectedCountry?
    @Published var selectedCountryNotificationEnabled = false
    @Published var isToggleLoading = false
    @Published var isUnfollowing = false
    @Published var displayToggleError: Bool = false
    @Published var displayUnfollowError: Bool = false
    @Published var isShowingFollowError = false
    @Published var showNotificationsRationale = false

    private let travelService: TravelServiceInterface
    private let notificationService: NotificationServiceInterface
    private let urlOpener: URLOpener
    let analyticsService: AnalyticsServiceInterface
    private let openCountryListFooterAction: () -> Void
    private let navigateBackAction: () -> Void
    private var allCountries: [Country] = []
    private var notificationStateCache: [String: Bool] = [:]
    private var rationaleFlowSlug: String?
    private var rationaleFlowOutcome: NotificationsRationaleFlowOutcome = .none
    private var rationaleViewModel: NotificationsRationaleViewModel?

    let title = String(
        localized: .Travel.editCountriesTitle
    )
    let description = String(
        localized: .Travel.editCountriesDescription
    )
    let followAnotherTitle = String(
        localized: .Travel.editCountriesFollowAnother
    )

    init(
        travelService: TravelServiceInterface,
        analyticsService: AnalyticsServiceInterface,
        notificationService: NotificationServiceInterface,
        urlOpener: URLOpener,
        openCountryListFooterAction: @escaping () -> Void,
        navigateBackAction: @escaping () -> Void
    ) {
        self.travelService = travelService
        self.analyticsService = analyticsService
        self.notificationService = notificationService
        self.urlOpener = urlOpener
        self.openCountryListFooterAction = openCountryListFooterAction
        self.navigateBackAction = navigateBackAction
    }

    func makeCountryListViewModel() -> CountryListViewModel {
        let actions = CountryListViewModel.Actions(
            dismissAction: { [weak self] forceRefresh in
                Task {
                    self?.didDismissList(forceRefresh: forceRefresh)
                }
            },
            openFooterLinkAction: { [weak self] in
                self?.openCountryListFooterAction()
            },
            openExternalURLAction: { [weak self] url in
                self?.urlOpener.openIfPossible(url)
            }
        )

        return CountryListViewModel(
            travelService: travelService,
            analyticsService: analyticsService,
            notificationService: notificationService,
            urlOpener: urlOpener,
            actions: actions,
            footerLinkURLString: Constants.API.helpAndFeedbackUrl.absoluteString,
            errorCallback: { [weak self] in
                self?.isShowingFollowError = true
            }
        )
    }

    @MainActor
    func viewDidAppear() async {
        await fetchCountryList()
    }

    func trackScreen(screen: TrackableScreen) {
        analyticsService.track(screen: screen)
    }

    @MainActor
    func retryFetchCountryList() async {
        await fetchCountryList()
    }

    @MainActor
    func requestToggle(slug: String, enabled: Bool) async {
        trackNotificationsToggle(slug: slug, enabled: enabled)
        guard enabled else {
            await toggleNotifications(slug: slug, enabled: false)
            return
        }
        if await notificationService.needsTravelAlertsPermissionFlow {
            selectedCountryNotificationEnabled = true
            rationaleFlowSlug = slug
            // Stays .none until the permission screen finishes the flow, so a
            // dismissal while it's still .none means the user swiped it away.
            rationaleFlowOutcome = .none
            showNotificationsRationale = true
        } else {
            await toggleNotifications(slug: slug, enabled: true)
        }
    }

    @MainActor
    func toggleNotifications(slug: String, enabled: Bool) async {
        isToggleLoading = true
        selectedCountryNotificationEnabled = enabled
        notificationStateCache[slug] = enabled
        travelService.toggleNotifications(slug: slug, enabled: enabled) { [weak self] result in
            Task { @MainActor in
                switch result {
                case .success:
                    self?.isToggleLoading = false
                case .failure:
                    let previousValue = !(enabled)
                    self?.selectedCountryNotificationEnabled = previousValue
                    self?.notificationStateCache[slug] = previousValue
                    self?.isToggleLoading = false
                    self?.displayToggleError = true
                }
            }
        }
    }

    @MainActor
    func unfollowCountry(slug: String, enabled: Bool) async {
        if let countryName = allCountries.first(where: { $0.slug == slug })?.name {
            analyticsService.track(
                event: AppEvent.toggleAction(
                    text: countryName,
                    section: EditCountriesAnalyticsKeys.section,
                    action: EditCountriesAnalyticsKeys.unfollowAction
                )
            )
        }

        isUnfollowing = true
        travelService.unfollowCountry(
            slug: slug,
            currentNotificationsEnabled: enabled
        ) { [weak self] result in
            Task { @MainActor in
                switch result {
                case .success:
                    self?.notificationStateCache.removeValue(forKey: slug)
                    await self?.fetchCountryList(forceRefresh: true)
                    self?.isUnfollowing = false
                    self?.isShowingCountryDetails = false
                case .failure:
                    self?.isUnfollowing = false
                    self?.displayUnfollowError = true
                }
            }
        }
    }

    @MainActor
    private func fetchCountryList(forceRefresh: Bool = false) async {
        viewState = .loading
        countriesSection = []
        let service = travelService

        async let groupsFetch: Result<[TravelGroup], TravelError> =
            withCheckedContinuation { continuation in
                service.getGroups(forceRefresh: forceRefresh) {
                    continuation.resume(returning: $0)
                }
            }
        async let countriesFetch: Result<[Country], TravelError> =
            withCheckedContinuation { continuation in
                service.getCountries(forceRefresh: forceRefresh) {
                    continuation.resume(returning: $0)
                }
            }

        let (groupsResult, countriesResult) = await (groupsFetch, countriesFetch)

        switch (groupsResult, countriesResult) {
        case (.success(let groups), .success(let countries)):
            buildRows(from: groups, countries: countries)
            buildFooterRow()
        case (.failure(let error), _), (_, .failure(let error)):
            handleCountryFetchError(error)
        }
    }

    @MainActor
    private func handleCountryFetchError(_ error: TravelError) {
        let retryAction: () -> Void = { [weak self] in
            Task { await self?.retryFetchCountryList() }
        }

        errorViewModel = switch error {
        case .networkUnavailable:
            AppErrorViewModel.networkUnavailable(action: retryAction)
        default:
            AppErrorViewModel.travelGenericError(retryAction: retryAction)
        }

        viewState = .error
    }

    private func buildRows(from groups: [TravelGroup], countries: [Country]) {
        self.allCountries = countries
        let countryMap = Dictionary(uniqueKeysWithValues: countries.map {
            ($0.slug.lowercased(), $0)
        })

        let rows = groups.compactMap { group -> SelectableRow? in
            guard let country = countryMap[group.group.lowercased()] else { return nil }

            return SelectableRow(
                id: group.group,
                title: country.name,
                trailingIconName: "ellipsis",
                action: {
                    self.showCountryDetails(country: country, subgroup: group.subgroup)
                }
            )
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }

        if rows.count > 0 {
            countriesSection = [GroupedListSection(
                heading: nil,
                rows: rows,
                footer: nil
            )]
        } else if !groups.isEmpty {
            self.navigateBackAction()
            return
        }

        self.viewState = .loaded
    }

    private func buildFooterRow() {
        let footerRow = [SelectableRow(
            id: "follow",
            title: self.followAnotherTitle,
            trailingIconName: "plus.circle",
            action: { [weak self] in
                self?.openCountryList()
            }
        )]

        footerSection = [GroupedListSection(
            heading: nil, rows: footerRow, footer: nil)
        ]
    }

    func didDismissList(forceRefresh: Bool) {
        isShowingList = false
        if forceRefresh {
            Task {
                await fetchCountryList(forceRefresh: true)
            }
        }
    }

    func clearToggleError() {
        displayToggleError = false
    }

    func clearUnfollowError() {
        isShowingCountryDetails = false
        displayUnfollowError = false
    }

    func clearFollowError() {
        isShowingFollowError = false
    }

    func createNotificationsRationaleViewModel() -> NotificationsRationaleViewModel? {
        guard let slug = rationaleFlowSlug else { return nil }
        return NotificationsRationaleViewModel(
            notificationService: notificationService,
            analyticsService: analyticsService,
            urlOpener: urlOpener,
            showImage: true,
            saveAction: { [travelService] enabled, completion in
                travelService.toggleNotifications(
                    slug: slug,
                    enabled: enabled,
                    completion: completion
                )
            },
            declineBehaviour: .report({ [weak self] in
                self?.finishRationaleFlow(.declined)
            }),
            dismissSheetAction: { [weak self] in
                self?.finishRationaleFlow(.declined)
            },
            openExternalURLAction: { [weak self] url in
                self?.urlOpener.openIfPossible(url)
            },
            dismissAfterSuccessAction: { [weak self] in
                self?.finishRationaleFlow(.success)
            },
            dismissAfterErrorAction: { [weak self] in
                self?.finishRationaleFlow(.error)
            },
            origin: .EDIT
        )
    }

    private func finishRationaleFlow(_ outcome: NotificationsRationaleFlowOutcome) {
        rationaleFlowOutcome = outcome
        showNotificationsRationale = false
    }

    @MainActor
    func rationaleFlowDidDismiss() {
        guard let slug = rationaleFlowSlug else { return }
        switch rationaleFlowOutcome {
        case .success:
            notificationStateCache[slug] = true
            selectedCountryNotificationEnabled = true
        case .error:
            selectedCountryNotificationEnabled = false
            displayToggleError = true
        case .declined:
            selectedCountryNotificationEnabled = false
        case .none:
            // Swiping the permission screen away declines, the same as "Not now"
            analyticsService.track(event: NotificationsRationaleViewModel.notNowEvent)
            selectedCountryNotificationEnabled = false
        }
        rationaleFlowSlug = nil
        rationaleFlowOutcome = .none
        rationaleViewModel = nil
    }

    private func trackNotificationsToggle(slug: String, enabled: Bool) {
        guard let countryName = allCountries.first(where: { $0.slug == slug })?.name
        else { return }
        analyticsService.track(
            event: AppEvent.toggle(
                text: countryName,
                section: EditCountriesAnalyticsKeys.section,
                isOn: enabled
            )
        )
    }

    private func showCountryDetails(country: Country, subgroup: String) {
        selectedCountry = SelectedCountry(country: country, subgroup: subgroup)
        if let cachedState = notificationStateCache[country.slug] {
            selectedCountryNotificationEnabled = cachedState
        } else {
            selectedCountryNotificationEnabled = subgroup.lowercased() == "instant"
        }
        isShowingCountryDetails = true
    }
}
