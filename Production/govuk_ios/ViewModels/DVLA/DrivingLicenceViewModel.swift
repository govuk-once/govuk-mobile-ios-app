import GovKit
import SwiftUI

class DrivingLicenceViewModel: ObservableObject {
    enum ViewState {
        case loading
        case loaded(LoadedState)
        case notice(DrivingLicenceNoticeState)
        case error(InlineActionErrorViewModel)
    }

    struct LoadedState {
        let licenceSummary: DrivingLicenceSummaryViewModel
        let drivingRecord: DrivingRecordViewModel
        let categories: LicenceCategoriesSectionViewModel
    }

    @Published private(set) var viewState: ViewState

    private var hasLoadedLicence = false
    private let analyticsService: AnalyticsServiceInterface
    private let dvlaService: DVLAServiceInterface
    private let configService: AppConfigServiceInterface
    private let openURLAction: (URL) -> Void
    private let categoriesAction: ([Entitlement]) -> Void

    private var noticeStateFactory: DrivingLicenceNoticeStateFactory {
        DrivingLicenceNoticeStateFactory(
            dvlaURLs: configService.dvlaUrls,
            openURLAction: { [weak self] url, buttonTitle, external in
                self?.handleOpenURL(url: url, buttonTitle: buttonTitle, external: external)
            }
        )
    }

    init(viewState: ViewState = .loading,
         analyticsService: AnalyticsServiceInterface,
         dvlaService: DVLAServiceInterface,
         configService: AppConfigServiceInterface,
         categoriesAction: @escaping ([Entitlement]) -> Void,
         openURLAction: @escaping (URL) -> Void) {
        self.viewState = viewState
        self.analyticsService = analyticsService
        self.dvlaService = dvlaService
        self.configService = configService
        self.categoriesAction = categoriesAction
        self.openURLAction = openURLAction
    }

    @MainActor
    func viewDidAppear() async {
        if !hasLoadedLicence {
            await fetchLicence()
        }
    }

    func copyToClipboard(licenceNumber: String) {
        UIPasteboard.general.string = licenceNumber
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
        trackCopyLicenceNumberToClipboard()
    }

    @MainActor
    private func fetchLicence() async {
        viewState = .loading
        let result = await dvlaService.fetchDrivingLicence()
        switch result {
        case .success(let drivingLicence):
            handleSuccessfulFetch(of: drivingLicence)
        case .failure(let error):
            handleFailedFetch(with: error)
        }
    }

    /// Updates `viewState` for a fetched licence.
    ///
    /// 1. Checks `statusQualifier` for unavailable states (`.photoLicenceInvitationSent` or `.forReassessmentOnly`).
    /// 2. Evaluates `licenceStatus` to load the licence or display the matching notice state.
    private func handleSuccessfulFetch(of drivingLicence: DrivingLicence) {
        if hasUnavailableStatusQualifier(for: drivingLicence) {
            viewState = .notice(noticeStateFactory.notAvailable)
            hasLoadedLicence = true
            return
        }

        switch drivingLicence.licenceStatus {
        case .valid, .expired:
            viewState = .loaded(makeLoadedState(for: drivingLicence))
        case .exchanged, .surrendered, .surrenderedVoluntarily, .surrenderedForMedicalReasons:
            viewState = .notice(noticeStateFactory.notFound)
        case .disqualified:
            let kind = DisqualificationEvaluator.disqualificationKind(
                statusQualifier: drivingLicence.statusQualifier,
                disqualifiedUntil: drivingLicence.disqualifiedUntil,
            )
            if let kind {
                viewState = .notice(noticeStateFactory.disqualified(for: kind))
            } else {
                viewState = .notice(noticeStateFactory.notAvailable)
            }
        case .revoked,
             .refused,
             .refusedForMedicalReasons,
             .unknown:
            viewState = .notice(noticeStateFactory.notAvailable)
        case .revokedForMedicalReasons:
            viewState = .notice(noticeStateFactory.revokedMedical)
        }
        hasLoadedLicence = true
    }

    private func handleFailedFetch(with error: DVLADomainError) {
        switch error {
        case .notFound:
            hasLoadedLicence = true
            viewState = .notice(noticeStateFactory.notFound)
        case .notAvailable:
            hasLoadedLicence = true
            viewState = .notice(noticeStateFactory.notAvailable)
        case .networkUnavailable, .serviceUnavailable, .unrecognisedAPIError, .decodingError:
            viewState = .error(drivingLicenceErrorViewModel)
        }
    }

    /// Checks `statusQualifier` for values that require the "Not available" notice
    /// (`.photoLicenceInvitationSent` or `.forReassessmentOnly`).
    private func hasUnavailableStatusQualifier(for drivingLicence: DrivingLicence) -> Bool {
        guard let statusQualifier = drivingLicence.statusQualifier else {
            return false
        }

        switch statusQualifier {
        case .photoLicenceInvitationSent, .forReassessmentOnly:
            return true
        case .shortPeriodDisqualification,
                .untilTestPassed,
                .untilExtendedTestPassed,
                .pendingSentence,
                .forLife,
                .unknown:
            return false
        }
    }

    private func handleOpenURL(url: URL, buttonTitle: String, external: Bool) {
        trackOpenURLAction(url: url, buttonTitle: buttonTitle, external: external)
        openURLAction(url)
    }

    private func handleCategoriesAction(
        buttonTitle: String,
        entitlements: [Entitlement]
    ) {
        trackCategoriesNavigation(buttonTitle: buttonTitle)
        categoriesAction(entitlements)
    }

    private func trackOpenURLAction(url: URL, buttonTitle: String, external: Bool) {
        let event = AppEvent.buttonNavigation(
            text: buttonTitle,
            external: external,
            url: url.absoluteString,
            section: "Driving"
        )
        analyticsService.track(event: event)
    }

    private func trackCopyLicenceNumberToClipboard() {
        let event = AppEvent.buttonFunction(
            text: "Copy to clipboard",
            section: "Driving",
            action: "Copy"
        )
        analyticsService.track(event: event)
    }

    private func trackCategoriesNavigation(buttonTitle: String) {
        let event = AppEvent.buttonNavigation(
            text: buttonTitle,
            external: false,
            section: "Driving"
        )
        analyticsService.track(event: event)
    }

    private func makeLoadedState(for drivingLicence: DrivingLicence) -> LoadedState {
        let licenceSummaryViewModel = makeLicenceSummaryViewModel(for: drivingLicence)
        let drivingRecordViewModel = DrivingRecordViewModel(
            dvlaURLs: configService.dvlaUrls,
            openURLAction: { [weak self] url, buttonTitle in
                self?.handleOpenURL(url: url, buttonTitle: buttonTitle, external: true)
            }
        )
        let licenceCategoriesSectionViewModel = LicenceCategoriesSectionViewModel(
            action: { [weak self] buttonTitle in
                self?.handleCategoriesAction(
                    buttonTitle: buttonTitle,
                    entitlements: drivingLicence.entitlements
                )
            }
        )
        return LoadedState(
            licenceSummary: licenceSummaryViewModel,
            drivingRecord: drivingRecordViewModel,
            categories: licenceCategoriesSectionViewModel
        )
    }

    private func makeLicenceSummaryViewModel(
        for drivingLicence: DrivingLicence
    ) -> DrivingLicenceSummaryViewModel {
        DrivingLicenceSummaryViewModel(
            drivingLicence: drivingLicence,
            statusBuilder: LicenceStatusViewModelBuilder(urls: configService.dvlaUrls),
            openURLAction: { [weak self] url, buttonTitle in
                self?.handleOpenURL(url: url, buttonTitle: buttonTitle, external: true)
            },
            menuSelectionAction: { [weak self] url in
                self?.openURLAction(url)
            },
            copyToClipboardAction: { [weak self] licenceNumber in
                self?.copyToClipboard(licenceNumber: licenceNumber)
            },
            analyticsService: analyticsService,
            configService: configService
        )
    }

    private var drivingLicenceErrorViewModel: InlineActionErrorViewModel {
        let url = configService.dvlaUrls?.driverDetails ?? Constants.API.defaultDvlaDriverDetailsUrl
        let buttonTitle = String(localized: .DVLA.licenceSummaryErrorButtonTitle)
        let errorBody = String(
            localized: .DVLA.licenceSummaryErrorBody(
                buttonTitle: buttonTitle,
                url: url.absoluteString
            )
        )
        return InlineActionErrorViewModel(
            title: String(localized: .DVLA.licenceSummaryErrorTitle),
            markdownBody: errorBody,
            openURLAction: { [weak self] url in
                self?.handleOpenURL(url: url, buttonTitle: buttonTitle, external: true)
            }
        )
    }
}
