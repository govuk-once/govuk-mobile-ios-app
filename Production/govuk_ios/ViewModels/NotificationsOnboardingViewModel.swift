import Foundation
import GovKit
import GovKitUI

class NotificationsOnboardingViewModel: ObservableObject {
    let analyticsService: AnalyticsServiceInterface
    let completeAction: () -> Void
    let dismissAction: () -> Void
    let viewPrivacyAction: () -> Void
    let showImage: Bool

    init(analyticsService: AnalyticsServiceInterface,
         showImage: Bool,
         completeAction: @escaping () -> Void,
         dismissAction: @escaping () -> Void,
         viewPrivacyAction: @escaping () -> Void) {
        self.analyticsService = analyticsService
        self.showImage = showImage
        self.completeAction = completeAction
        self.dismissAction = dismissAction
        self.viewPrivacyAction = viewPrivacyAction
    }

    let title: String = String(localized: .Notifications.onboardingTitle)
    let body: String = String(localized: .Notifications.onboardingBody)
    let privacyPolicyLinkTitle: String = String(
        localized: .Notifications.onboardingPrivacyButtonTitle
    )

    var primaryButtonViewModel: GOVUKButton.ButtonViewModel {
        let localTitle = String(localized: .Notifications.onboardingAcceptButtonTitle)
        return .init(
            localisedTitle: localTitle,
            action: { [weak self] in
                self?.trackButtonActionEvent(title: localTitle)
                self?.completeAction()
            }
        )
    }

    var secondaryButtonViewModel: GOVUKButton.ButtonViewModel {
        let localTitle = String(localized: .Notifications.onboardingSkipButtonTitle)
        return .init(
            localisedTitle: localTitle,
            action: { [weak self] in
                self?.trackButtonActionEvent(title: localTitle)
                self?.dismissAction()
            }
        )
    }

    func openPrivacyPolicy() {
        viewPrivacyAction()
    }

    private func trackButtonActionEvent(title: String) {
        let event = AppEvent.buttonNavigation(text: title, external: false)
        analyticsService.track(event: event)
    }
}
