import Foundation
import GovKit

struct DrivingLicenceNoticeStateFactory {
    private let dvlaURLs: DvlaURLs?
    private let openURLAction: (URL, String, Bool) -> Void

    init(
        dvlaURLs: DvlaURLs?,
        openURLAction: @escaping (URL, String, Bool) -> Void
    ) {
        self.dvlaURLs = dvlaURLs
        self.openURLAction = openURLAction
    }

    var notFound: DrivingLicenceNoticeState {
        let viewModel = NotFoundNoticeViewModel(
            title: String(localized: .DVLA.licenceNotFoundTitle),
            body: String(localized: .DVLA.licenceNotFoundBody)
        )
        return .notFound(viewModel)
    }

    var notAvailable: DrivingLicenceNoticeState {
        let buttonTitle = String(localized: .DVLA.licenceNotAvailableButtonTitle)
        let url = dvlaURLs?.driverDetails ?? Constants.API.defaultDvlaDriverDetailsUrl

        let viewModel = NotAvailableNoticeViewModel(
            title: String(localized: .DVLA.licenceNotAvailableTitle),
            body: String(localized: .DVLA.licenceNotAvailableBody),
            buttonTitle: buttonTitle,
            action: {
                openURLAction(url, buttonTitle, false)
            }
        )
        return .notAvailable(viewModel)
    }

    var revokedMedical: DrivingLicenceNoticeState {
        let buttonTitle = String(localized: .DVLA.licenceCheckIfYouCanReapplyButtonTitle)
        let url = dvlaURLs?.reapplyForLicenceHealthCondition
            ?? Constants.API.defaultLicenceHealthConditionURL
        let body = [
            String(localized: .DVLA.licenceHasBeenCancelledByDVLA),
            String(localized: .DVLA.licenceCheckWebsiteIfYouCanReapply)
        ].joined(separator: "\n\n")

        let viewModel = RevokedForMedicalReasonsNoticeViewModel(
            title: String(localized: .DVLA.revokedTitle),
            body: body,
            buttonTitle: buttonTitle,
            action: {
                openURLAction(url, buttonTitle, false)
            }
        )
        return .revokedForMedicalReasons(viewModel)
    }

    // swiftlint:disable function_body_length
    /// Builds a disqualified ``DrivingLicenceNoticeState`` view model for the given disqualification kind.
    ///
    /// Resolves localized copy, optional formatted end-date rows (`DateFormatter.dvlaAccount`), and
    /// footer content from `kind`:
    /// - Link footers invoke `openURLAction` using `dvlaURLs` with fallbacks to
    ///   `Constants.API.defaultDvlaDisqualificationsUrl` (fixed-term, life, pending sentence) or
    ///   `Constants.API.defaultDvlaDisqualificationUntilTestUrl` (extended/standard test cases).
    /// - ``DisqualificationKind/shortPeriod(until:daysRemaining:)`` uses a status-text footer with
    ///   the remaining days instead of a link.
    ///
    /// - Parameter kind: The disqualification variant to present.
    /// - Returns: A ``DrivingLicenceNoticeState/disqualified(_:)`` state wrapping the constructed
    ///   ``DisqualifiedNoticeViewModel``.
    func disqualified(for kind: DisqualificationKind) -> DrivingLicenceNoticeState {
        let title = String(localized: .DVLA.licenceDisqualifiedTitle)
        let dateLabel = String(localized: .DVLA.licenceDisqualifiedDateLabel)
        let buttonTitle = String(localized: .DVLA.licenceDisqualifiedButtonTitle)
        let disqualificationsUrl = dvlaURLs?.disqualifications
            ?? Constants.API.defaultDvlaDisqualificationsUrl
        let disqualificationUntilTestUrl = dvlaURLs?.disqualificationUntilTest
            ?? Constants.API.defaultDvlaDisqualificationUntilTestUrl

        let disqualificationsLinkFooter = linkFooter(title: buttonTitle, url: disqualificationsUrl)
        let disqualificationUntilTestLinkFooter = linkFooter(
            title: buttonTitle,
            url: disqualificationUntilTestUrl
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

    private func linkFooter(title: String, url: URL) -> DisqualifiedNoticeViewModel.Footer {
        .link(title: title) {
            openURLAction(url, title, false)
        }
    }
}
