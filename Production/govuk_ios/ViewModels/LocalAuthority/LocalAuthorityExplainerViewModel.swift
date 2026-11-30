import Foundation
import GovKitUI
import GovKit

class LocalAuthorityExplainerViewModel {
    private let explainerPrimaryButtonTitle: String = String(
        localized: .LocalAuthority.localAuthorityExplainerViewPrimaryButtonTitle
    )
    let explainerViewTitle: String = String(
        localized: .LocalAuthority.localServicesTitle
    )
    let explainerViewDescription: String = String(
        localized: .LocalAuthority.localAuthorityExplainerViewDesciption
    )
    let navigationTitle: String = String(
        localized: .LocalAuthority.localAuthorityNavigationTitle
    )
    private let analyticsService: AnalyticsServiceInterface
    private let navigateToPostcodeEntry: () -> Void
    let dismissAction: () -> Void


    init(analyticsService: AnalyticsServiceInterface,
         navigateToPostcodeEntry: @escaping () -> Void,
         dismissAction: @escaping () -> Void) {
        self.analyticsService = analyticsService
        self.navigateToPostcodeEntry = navigateToPostcodeEntry
        self.dismissAction = dismissAction
    }

    func trackScreen(screen: TrackableScreen) {
        analyticsService.track(screen: screen)
    }

    private func trackNavigationEvent(_ title: String) {
        let event = AppEvent.buttonNavigation(
            text: title,
            external: true
        )
        analyticsService.track(event: event)
    }

    var primaryButtonViewModel: GOVUKButton.ButtonViewModel {
        .init(
            localisedTitle: explainerPrimaryButtonTitle,
            action: { [weak self] in
                guard let self = self else { return }
                let buttonTitle = self.explainerPrimaryButtonTitle
                self.trackNavigationEvent(buttonTitle)
                navigateToPostcodeEntry()
            }
        )
    }
}
