import Foundation
import GovKit
import SwiftUI

struct DVLAAccountWidgetActions {
    let linkAction: () -> Void
    let vehicleDetailAction: (Int) -> Void
    let openURLAction: (URL) -> Void
    let openInAppURLAction: (URL) -> Void
    let vehicleCheckAction: () -> Void
    let categoriesAction: ([Entitlement]) -> Void
}

class DVLAAccountWidgetViewModel: ObservableObject {
    enum ViewState {
        case loading
        case linked(accountSummary: DVLAAccountSummaryViewModel)
        case unlinked(linkCard: ServiceAccountLinkCardViewModel)
        case error(InlineActionErrorViewModel)
    }

    @Published private(set) var viewState: ViewState
    private var linkedAccountsObserverToken: Any?

    private let dateFormatter = DateFormatter.dvlaAccount
    private let analyticsService: AnalyticsServiceInterface
    private let userService: UserServiceInterface
    private let dvlaService: DVLAServiceInterface
    private let configService: AppConfigServiceInterface
    private let notificationCenter: NotificationCenter
    private let actions: DVLAAccountWidgetActions

    var vehicleCheckSectionViewModel: VehicleCheckSectionViewModel {
        .init(
            action: { [weak self] buttonTitle in
                self?.trackVehicleCheckNavigation(buttonTitle: buttonTitle)
                self?.actions.vehicleCheckAction()
            }
        )
    }

    init(viewState: ViewState = .loading,
         analyticsService: AnalyticsServiceInterface,
         userService: UserServiceInterface,
         dvlaService: DVLAServiceInterface,
         configService: AppConfigServiceInterface,
         notificationCenter: NotificationCenter,
         actions: DVLAAccountWidgetActions) {
        self.viewState = viewState
        self.analyticsService = analyticsService
        self.userService = userService
        self.dvlaService = dvlaService
        self.configService = configService
        self.notificationCenter = notificationCenter
        self.actions = actions
        observeLinkedAccountChanges()
    }

    @MainActor
    func viewDidAppear() async {
        if let isAccountLinked = userService.linkedAccounts?.contains(.dvla) {
            update(isAccountLinked: isAccountLinked)
        } else {
            await fetchLinkedAccounts()
        }
    }

    @MainActor
    func fetchLinkedAccounts() async {
        viewState = .loading
        let result = await userService.fetchLinkedAccounts()
        switch result {
        case .success(let linkedAccounts):
            let isDVLAAccountLinked = linkedAccounts.contains(.dvla)
            update(isAccountLinked: isDVLAAccountLinked)
        case .failure:
            viewState = .error(linkedAccountsErrorViewModel)
        }
    }

    private func update(isAccountLinked: Bool) {
        if isAccountLinked {
            let vehiclesViewModel = VehiclesViewModel(
                analyticsService: analyticsService,
                dvlaService: dvlaService,
                configService: configService,
                detailAction: actions.vehicleDetailAction,
                openURLAction: actions.openURLAction
            )
            let licenceViewModel = DrivingLicenceViewModel(
                analyticsService: analyticsService,
                dvlaService: dvlaService,
                configService: configService,
                categoriesAction: actions.categoriesAction,
                // TODO: GOVUKAPP-4520 - Confirm whether notice-state links should open in-app or externally;
                // swap openInAppURLAction for openURLAction here to revert to external browser.
                openURLAction: actions.openInAppURLAction
            )
            let accountSummaryViewModel = DVLAAccountSummaryViewModel(
                vehiclesViewModel: vehiclesViewModel,
                licenceViewModel: licenceViewModel,
                vehicleCheckSectionViewModel: vehicleCheckSectionViewModel
            )
            viewState = .linked(
                accountSummary: accountSummaryViewModel
            )
        } else {
            viewState = .unlinked(linkCard: linkCardViewModel)
        }
    }

    private func observeLinkedAccountChanges() {
        linkedAccountsObserverToken = notificationCenter.addObserver(
            forName: .linkedAccountsDidChange,
            object: nil,
            queue: .main,
            using: { [weak self] _ in
                if let isAccountLinked = self?.userService.linkedAccounts?.contains(.dvla) {
                    self?.update(isAccountLinked: isAccountLinked)
                }
            }
        )
    }

    private var linkCardViewModel: ServiceAccountLinkCardViewModel {
        let linkCardTitle = String(localized: .DVLA.dvlaAccountLinkCardTitle)
        return ServiceAccountLinkCardViewModel(
            title: linkCardTitle,
            subtitle: String(localized: .DVLA.dvlaAccountLinkCardSubtitle),
            action: { [weak self] in
                self?.trackLinkAccountNavigationEvent(title: linkCardTitle)
                self?.actions.linkAction()
            }
        )
    }

    private var linkedAccountsErrorViewModel: InlineActionErrorViewModel {
        let url = configService.dvlaUrls?.account ?? Constants.API.defaultDvlaAccountUrl
        let buttonTitle = String(localized: .DVLA.accountWidgetErrorButtonTitle)
        let markdownBody = String(
            localized: .DVLA.accountWidgetErrorBody(
                buttonTitle: buttonTitle,
                url: url.absoluteString
            )
        )
        return InlineActionErrorViewModel(
            title: String(localized: .DVLA.accountWidgetErrorTitle),
            markdownBody: markdownBody,
            openURLAction: { [weak self] url in
                self?.trackOpenURLAction(url: url, buttonTitle: buttonTitle)
                self?.actions.openURLAction(url)
            }
        )
    }

    private func trackLinkAccountNavigationEvent(title: String) {
        let event = AppEvent.linkServiceAccountNavigation(
            title: title
        )
        analyticsService.track(event: event)
    }

    private func trackOpenURLAction(url: URL, buttonTitle: String) {
        let event = AppEvent.buttonNavigation(
            text: buttonTitle,
            external: true,
            url: url.absoluteString,
            section: "Driving"
        )
        analyticsService.track(event: event)
    }

    private func trackVehicleCheckNavigation(buttonTitle: String) {
        let event = AppEvent.buttonNavigation(
            text: buttonTitle,
            external: false,
            section: "Driving"
        )
        analyticsService.track(event: event)
    }
}
