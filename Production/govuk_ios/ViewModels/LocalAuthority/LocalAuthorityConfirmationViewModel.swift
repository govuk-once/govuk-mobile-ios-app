import Foundation
import GovKit
import SwiftUI
import GovKitUI

class LocalAuthorityConfirmationViewModel {
    let analyticsService: AnalyticsServiceInterface
    private let primaryButtonTitle = String(
        localized: .LocalAuthority.localAuthorityConfirmationPrimaryButton
    )
    let localAuthorityItem: Authority
    let dismiss: () -> Void
    let unitarySuccessTitle: String = String(
        localized: .LocalAuthority.localAuthorityConfirmationUnitaryTitle
    )
    let unitarySuccessDescription: String = String(
        localized: .LocalAuthority.localAuthorityConfirmationUnitaryDescription
    )
    let twoTierSucessTitle: String = String(
        localized: .LocalAuthority.localAuthorityConfirmationTwoTierTitle
    )
    let twoTierSuccessDescriptionOne: String = String(
        localized: .LocalAuthority.localAuthorityConfirmationTwoTierDescriptionOne
    )
    let twoTierSuccessDescriptionTwo: String = String(
        localized: .LocalAuthority.localAuthorityConfirmationTwoTierDescriptionTwo
    )
    let twoTierSuccessDescriptionThree: String = String(
        localized: .LocalAuthority.localAuthorityConfirmationTwoTierDescriptionThree
    )
    init(analyticsService: AnalyticsServiceInterface,
         localAuthorityItem: Authority,
         dismiss: @escaping () -> Void) {
        self.localAuthorityItem = localAuthorityItem
        self.analyticsService = analyticsService
        self.dismiss = dismiss
    }

    var primaryButtonViewModel: GOVUKButton.ButtonViewModel {
        .init(
            localisedTitle: primaryButtonTitle,
            action: { [weak self] in
                self?.trackNavigationEvent()
                self?.dismiss()
            }
        )
    }

    func trackScreen(screen: TrackableScreen) {
        analyticsService.track(screen: screen)
    }

    private func trackNavigationEvent() {
        let event = AppEvent.buttonNavigation(
            text: primaryButtonTitle,
            external: true
        )
        analyticsService.track(event: event)
    }
}
