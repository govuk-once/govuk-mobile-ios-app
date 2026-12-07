import Foundation
import GovKitUI
import UIKit
import GovKit

class AnalyticsConsentContainerViewModel: ObservableObject {
    private let analyticsService: AnalyticsServiceInterface?
    private let completion: () -> Void
    private let viewPrivacyAction: () -> Void

    let title = String(localized: .Onboarding.analyticsConsentTitle)
    let descriptionTop = String(localized: .Onboarding.analyticsConsentDescriptionTop)
    let descriptionBullets: [String] = [String(localized: .Onboarding.analyticsConsentBulletOne),
                                        String(localized: .Onboarding.analyticsConsentBulletTwo),
                                        String(localized: .Onboarding.analyticsConsentBulletThree),
                                        String(localized: .Onboarding.analyticsConsentBulletFour)]
    let descriptionBottom = String(localized: .Onboarding.analyticsConsentDescriptionBottom)
    let privacyPolicyLinkTitle = String(localized: .Onboarding.privacyPolicyLinkTitle)
    let privacyPolicyLinkAccessibilityTitle =
    String(localized: .Onboarding.privacyPolicyLinkAccessibilityTitle)
    let privacyPolicyLinkHint = String.common.localized("openWebLinkHint")
    let privacyPolicyLinkUrl = Constants.API.privacyPolicyUrl
    let allowButtonTitle = String(localized: .Onboarding.allowAnalyticsButtonTitle)
    let dontAllowButtonTitle = String(localized: .Onboarding.dontAllowAnalyticsButtonTitle)

    var allowButtonViewModel: GOVUKButton.ButtonViewModel {
        .init(
            localisedTitle: allowButtonTitle,
            action: { [weak self] in
                self?.analyticsService?.setAcceptedAnalytics(accepted: true)
                self?.finishAnalyticsConsent()
            }
        )
    }

    var dontAllowButtonViewModel: GOVUKButton.ButtonViewModel {
        .init(
            localisedTitle: dontAllowButtonTitle,
            action: { [weak self] in
                self?.analyticsService?.setAcceptedAnalytics(accepted: false)
                self?.finishAnalyticsConsent()
            }
        )
    }

    init(analyticsService: AnalyticsServiceInterface?,
         urlOpener: URLOpener = UIApplication.shared,
         completion: @escaping () -> Void,
         viewPrivacyAction: @escaping () -> Void) {
        self.analyticsService = analyticsService
        self.completion = completion
        self.viewPrivacyAction = viewPrivacyAction
    }

    func openPrivacyPolicy() {
        viewPrivacyAction()
    }

    private func finishAnalyticsConsent() {
        completion()
    }
}
