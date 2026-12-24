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
            viewState = .notice(licenceNotAvailableNoticeState)
            hasLoadedLicence = true
            return
        }

        switch drivingLicence.licenceStatus {
        case .valid, .expired:
            viewState = .loaded(makeLoadedState(for: drivingLicence))
        case .exchanged, .surrendered, .surrenderedVoluntarily, .surrenderedForMedicalReasons:
            viewState = .notice(licenceNotFoundNoticeState)
        case .disqualified:
            let kind = DisqualificationEvaluator.disqualificationKind(
                statusQualifier: drivingLicence.statusQualifier,
                disqualifiedUntil: drivingLicence.disqualifiedUntil,
            )
            if let kind {
                viewState = .notice(licenceDisqualifiedNoticeState(for: kind))
            } else {
                viewState = .notice(licenceNotAvailableNoticeState)
            }
        case .revoked,
             .refused,
             .refusedForMedicalReasons,
             .unknown:
            viewState = .notice(licenceNotAvailableNoticeState)
        case .revokedForMedicalReasons:
            viewState = .notice(licenceRevokedMedicalNoticeState)
        }
        hasLoadedLicence = true
    }

    private func handleFailedFetch(with error: DVLADomainError) {
        switch error {
        case .notFound:
            hasLoadedLicence = true
            viewState = .notice(licenceNotFoundNoticeState)
        case .notAvailable:
            hasLoadedLicence = true
            viewState = .notice(licenceNotAvailableNoticeState)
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
            url: url.absoluteString)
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

// MARK: - DrivingLicenceNoticeState factory methods

extension DrivingLicenceViewModel {
    private var licenceNotFoundNoticeState: DrivingLicenceNoticeState {
        let viewModel = NotFoundNoticeViewModel(
            title: String(localized: .DVLA.licenceNotFoundTitle),
            body: String(localized: .DVLA.licenceNotFoundBody)
        )

        return .notFound(viewModel)
    }

    private var licenceNotAvailableNoticeState: DrivingLicenceNoticeState {
        let buttonTitle = String(localized: .DVLA.licenceNotAvailableButtonTitle)
        let url = configService.dvlaUrls?.driverDetails ?? Constants.API.defaultDvlaDriverDetailsUrl

        let viewModel = NotAvailableNoticeViewModel(
            title: String(localized: .DVLA.licenceNotAvailableTitle),
            body: String(localized: .DVLA.licenceNotAvailableBody),
            buttonTitle: buttonTitle,
            action: { [weak self] in
                self?.handleOpenURL(url: url, buttonTitle: buttonTitle, external: false)
            }
        )

        return .notAvailable(viewModel)
    }

    private var licenceRevokedMedicalNoticeState: DrivingLicenceNoticeState {
        let buttonTitle = String(localized: .DVLA.licenceCheckIfYouCanReapplyButtonTitle)
        let url = configService.dvlaUrls?.reapplyForLicenceHealthCondition
                    ?? Constants.API.defaultLicenceHealthConditionURL
        let body = [
            String(localized: .DVLA.licenceHasBeenCancelledByDVLA),
            String(localized: .DVLA.licenceCheckWebsiteIfYouCanReapply)
        ].joined(separator: "\n\n")

        let viewModel = RevokedForMedicalReasonsNoticeViewModel(
            title: String(localized: .DVLA.revokedTitle),
            body: body,
            buttonTitle: buttonTitle,
            action: { [weak self] in
                self?.handleOpenURL(url: url, buttonTitle: buttonTitle, external: false)
            }
        )

        return .revokedForMedicalReasons(viewModel)
    }

    // swiftlint:disable function_body_length
    /// Builds a disqualified ``DrivingLicenceNoticeState`` view model for the given disqualification kind.
    ///
    /// Resolves localized copy, optional formatted end-date rows (`DateFormatter.dvlaAccount`), and
    /// footer content from `kind`:
    /// - Link footers invoke `openURLAction` using `configService.dvlaUrls` with fallbacks to
    ///   `Constants.API.defaultDvlaDisqualificationsUrl` (fixed-term, life, pending sentence) or
    ///   `Constants.API.defaultDvlaDisqualificationUntilTestUrl` (extended/standard test cases).
    /// - ``DisqualificationKind/shortPeriod(until:daysRemaining:)`` uses a status-text footer with
    ///   the remaining days instead of a link.
    ///
    /// - Parameter kind: The disqualification variant to present.
    /// - Returns: A ``DrivingLicenceNoticeState/disqualified(_:)`` state wrapping the constructed
    ///   ``DisqualifiedNoticeViewModel``.
    private func licenceDisqualifiedNoticeState(
        for kind: DisqualificationKind
    ) -> DrivingLicenceNoticeState {
        let title = String(localized: .DVLA.licenceDisqualifiedTitle)
        let dateLabel = String(localized: .DVLA.licenceDisqualifiedDateLabel)
        let buttonTitle = String(localized: .DVLA.licenceDisqualifiedButtonTitle)
        let disqualificationsUrl = configService.dvlaUrls?.disqualifications
        ?? Constants.API.defaultDvlaDisqualificationsUrl
        let disqualificationUntilTestUrl = configService.dvlaUrls?.disqualificationUntilTest
        ?? Constants.API.defaultDvlaDisqualificationUntilTestUrl

        let disqualificationsLinkFooter: DisqualifiedNoticeViewModel.Footer = .link(
            title: buttonTitle,
            action: { [weak self] in
                self?.handleOpenURL(url: disqualificationsUrl,
                                    buttonTitle: buttonTitle,
                                    external: false)
            }
        )

        let disqualificationUntilTestLinkFooter: DisqualifiedNoticeViewModel.Footer = .link(
            title: buttonTitle,
            action: { [weak self] in
                self?.handleOpenURL(url: disqualificationUntilTestUrl,
                                    buttonTitle: buttonTitle,
                                    external: false)
            }
        )

        func makeDateRow(_ date: Date) -> DisqualifiedNoticeViewModel.DateRow {
            .init(
                label: dateLabel,
                formattedDate: DateFormatter.dvlaAccount.string(from: date)
            )
        }

        let viewModel: DisqualifiedNoticeViewModel = switch kind {
        case .fixedTerm(let until):
            DisqualifiedNoticeViewModel(
                title: title,
                dateRow: makeDateRow(until),
                body: String(localized: .DVLA.licenceDisqualifiedBodyFixedTerm),
                footer: disqualificationsLinkFooter
            )
        case .untilExtendedTestPassed(let until):
            DisqualifiedNoticeViewModel(
                title: title,
                dateRow: makeDateRow(until),
                body: String(localized: .DVLA.licenceDisqualifiedBodyUETPWithDate),
                footer: disqualificationUntilTestLinkFooter
            )
        case .untilExtendedTestPassedNoDate:
            DisqualifiedNoticeViewModel(
                title: title,
                dateRow: nil,
                body: String(localized: .DVLA.licenceDisqualifiedBodyUETPNoDate),
                footer: disqualificationUntilTestLinkFooter
            )
        case .untilTestPassed(let until):
            DisqualifiedNoticeViewModel(
                title: title,
                dateRow: makeDateRow(until),
                body: String(localized: .DVLA.licenceDisqualifiedBodyUTPWithDate),
                footer: disqualificationUntilTestLinkFooter
            )
        case .untilTestPassedNoDate:
            DisqualifiedNoticeViewModel(
                title: title,
                dateRow: nil,
                body: String(localized: .DVLA.licenceDisqualifiedBodyUTPNoDate),
                footer: disqualificationUntilTestLinkFooter
            )
        case .forLife:
            DisqualifiedNoticeViewModel(
                title: title,
                dateRow: nil,
                body: String(localized: .DVLA.licenceDisqualifiedBodyForLife),
                footer: disqualificationsLinkFooter
            )
        case .shortPeriod(let until, let daysRemaining):
            DisqualifiedNoticeViewModel(
                title: title,
                dateRow: makeDateRow(until),
                body: String(localized: .DVLA.licenceDisqualifiedBodyShortPeriod),
                footer: .statusText(
                    String(localized: .DVLA.licenceDisqualifiedDaysRemaining(daysRemaining))
                )
            )
        case .pendingSentence:
            DisqualifiedNoticeViewModel(
                title: title,
                dateRow: nil,
                body: String(localized: .DVLA.licenceDisqualifiedBodyPendingSentence),
                footer: disqualificationsLinkFooter
            )
        }
        return .disqualified(viewModel)
    }
    // swiftlint:enable function_body_length
}
