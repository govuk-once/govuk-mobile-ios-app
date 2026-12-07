import Foundation
import GovKit
import GovKitUI
import SwiftUI

final class SignInErrorViewModel: InfoViewModelInterface {
    private let error: AuthenticationError
    private let feedbackAction: (AuthenticationError) -> Void
    private let retryAction: () -> Void

    init(error: AuthenticationError,
         feedbackAction: @escaping (AuthenticationError) -> Void,
         retryAction: @escaping () -> Void) {
        self.error = error
        self.feedbackAction = feedbackAction
        self.retryAction = retryAction
    }

    var analyticsService: AnalyticsServiceInterface? { nil }
    var trackingName: String { "" }
    var trackingTitle: String { "" }

    var errorCode: String {
        switch error {
        case .loginFlow(let loginErrorV2):
            return loginErrorV2.govukErrorCode
        case .returningUserService(let returningUserServiceError):
            return returningUserServiceError.govukErrorCode
        case .attestation(let error):
            return error.govukErrorCode
        case .unknown:
            return "1"
        case .missingIdToken, .missingRefreshToken:
            return "-"
        case .emptyIdToken, .emptyAccessToken, .emptyRefreshToken:
            return "-"
        }
    }

    var title: String {
        String(localized: .SignOut.signInErrorTitle)
    }

    var subtitle: String {
        switch error {
        case .unknown:
            return String(localized: .SignOut.signInErrorUnknownSubtitle)
        default:
            return String(localized: .SignOut.signInErrorSubtitle)
        }
    }

    var primaryButtonTitle: String {
        switch error {
        case .unknown:
            return String(localized: .SignOut.signInReportButtonTitle)
        default:
            return String(localized: .SignOut.signInRetryButtonTitle)
        }
    }

    var primaryButtonViewModel: GOVUKButton.ButtonViewModel {
        GOVUKButton.ButtonViewModel(
            localisedTitle: primaryButtonTitle,
            action: { [weak self] in
                self?.primaryButtonAction()
            }
        )
    }

    var secondaryButtonViewModel: GOVUKButton.ButtonViewModel? {
        guard case .unknown = error
        else { return nil }
        return GOVUKButton.ButtonViewModel(
            localisedTitle: String(localized: .SignOut.signInSecondaryButtonTitle),
            action: { [weak self] in
                self?.retryAction()
            }
        )
    }

    private func primaryButtonAction() {
        if case .unknown = error {
            feedbackAction(error)
        } else {
            retryAction()
        }
    }

    var visualAssetContent: VisualAssetContent {
        .systemImage("exclamationmark.circle")
    }
}
