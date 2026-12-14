import Foundation
import UIKit
import CoreData
import GovKit

final class TravelAlertsWidgetViewModel: ObservableObject {
    enum ViewState {
        case loading
        case loaded(groupedList: [GroupedListSection])
        case empty
        case error
    }

    enum TravelAlertWidgetAnalyticsKeys {
        static let section = "Travel Abroad Notifications"
    }

    // Drives .sheet(isPresented:) in the widget view
    @Published var isShowingList = false
    /// A new view model for each opening of "Follow a country", so nothing (search
    /// text, a pending no-results search) carries over from the last visit.
    /// Kept until the sheet's onDismiss so a swipe down can still be tracked.
    @Published private(set) var countryListViewModel: CountryListViewModel?
    @Published private(set) var viewState: ViewState = .loading
    @Published var isShowingError = false
    @Published private(set) var errorViewModel: AppErrorViewModel?

    private let travelService: TravelServiceInterface
    private let analyticsService: AnalyticsServiceInterface
    private let notificationService: NotificationServiceInterface
    private let feedbackURL: URL
    private let urlOpener: URLOpener
    private let dismissAction: () -> Void
    private let editAction: () -> Void
    private let openURLAction: (URL) -> Void

    init(
        travelService: TravelServiceInterface,
        analyticsService: AnalyticsServiceInterface,
        notificationService: NotificationServiceInterface,
        feedbackURL: URL,
        urlOpener: URLOpener,
        dismissAction: @escaping () -> Void,
        editAction: @escaping () -> Void,
        openURLAction: @escaping (URL) -> Void
    ) {
        self.travelService = travelService
        self.analyticsService = analyticsService
        self.notificationService = notificationService
        self.feedbackURL = feedbackURL
        self.urlOpener = urlOpener
        self.dismissAction = dismissAction
        self.openURLAction = openURLAction
        self.editAction = editAction
    }

    private func makeCountryListViewModel() -> CountryListViewModel {
        CountryListViewModel(
            travelService: travelService,
            analyticsService: analyticsService,
            notificationService: notificationService,
            urlOpener: urlOpener,
            actions: CountryListViewModel.Actions(
                dismissAction: { [weak self] forceRefresh in
                    self?.didDismissList(forceRefresh: forceRefresh)
                },
                openFooterLinkAction: { [weak self] in
                    guard let self = self else { return }
                    self.openURLAction(self.feedbackURL)
                },
                openExternalURLAction: { [weak self] url in
                    guard let self = self else { return }
                    self.urlOpener.openIfPossible(url)
                }
            ),
            footerLinkURLString: Constants.API.helpAndFeedbackUrl.absoluteString,
            errorCallback: { [weak self] in
                self?.isShowingError = true
            }
        )
    }

    @MainActor
    func viewDidAppear() async {
        await fetchCountryList()
    }

    @MainActor
    private func fetchCountryList(forceRefresh: Bool = false) async {
        viewState = .loading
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

        guard let groups = try? groupsResult.get(),
              let countries = try? countriesResult.get() else {
            viewState = .error
            errorViewModel = AppErrorViewModel.travelAlertErrorWithoutAction()
            return
        }

        buildSections(from: groups, countries: countries)
    }

    private func buildSections(from groups: [TravelGroup], countries: [Country]) {
        let countryMap = Dictionary(uniqueKeysWithValues: countries.map {
            ($0.slug.lowercased(), $0)
        })

        let rows = groups.compactMap { group -> LinkRow? in
            guard let country = countryMap[group.group.lowercased()] else { return nil }

            let travelAdviceURLString = "\(Constants.API.defaultTravelAdviceBaseUrlString)\(country.slug.lowercased())"
            var components = URLComponents(string: "govuk://app.gov.uk/web")
            components?.queryItems = [URLQueryItem(name: "url", value: travelAdviceURLString)]
            let url = components?.url

            return LinkRow(
                id: group.group,
                title: country.name,
                body: String(localized: .Travel.travelAlertLastUpdated(
                    formattedDate: country.formattedLastUpdate
                )),
                showLinkImage: false,
                action: { [weak self] in
                    guard let self, let url else { return }
                    self.analyticsService.track(
                        event: AppEvent.widgetNavigation(
                            text: country.name,
                            external: true,
                            params: [
                                "section": TravelAlertWidgetAnalyticsKeys.section,
                                "url": travelAdviceURLString
                            ]
                        )
                    )
                    self.openURLAction(url)
                }
            )
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }

        if rows.isEmpty {
            self.viewState = .empty
        } else {
            self.viewState = .loaded(groupedList: [
                GroupedListSection(
                    heading: nil,
                    rows: rows,
                    footer: nil
                )
            ])
        }
    }

    func onFollowCountryTap(text: String) {
        let event = AppEvent.widgetNavigation(
            text: text,
            external: false,
            params: ["section": TravelAlertWidgetAnalyticsKeys.section]
        )
        analyticsService.track(event: event)
        countryListViewModel = makeCountryListViewModel()
        isShowingList = true
    }

    func openEditCountries() {
        analyticsService.track(
            event: AppEvent.widgetNavigation(
                text: String(localized: .Travel.travelAlertLoadedButtonEdit),
                external: false,
                params: ["section": TravelAlertWidgetAnalyticsKeys.section]
            )
        )
        editAction()
    }

    func openExternalURL(_ url: URL) {
        openURLAction(url)
    }

    func countryListSheetDidDismiss() {
        countryListViewModel?.sheetDidDismiss()
        countryListViewModel = nil
        didDismissList()
    }

    func didDismissList(forceRefresh: Bool = false) {
        isShowingList = false
        dismissAction()
        guard forceRefresh else { return }
        Task { @MainActor [weak self] in
            await self?.fetchCountryList(forceRefresh: true)
        }
    }
}
