import Foundation
import GovKitUI
import UIKit
import GovKit

class AppForcedUpdateContainerViewModel: ObservableObject {
    private let urlOpener: URLOpener

    let title = String(localized: .AppAvailability.forcedUpdateTitle)
    let subheading = String(localized: .AppAvailability.forcedUpdateSubheading)
    let updateButtonTitle = String(localized: .AppAvailability.updateButtonTitle)

    var updateButtonViewModel: GOVUKButton.ButtonViewModel {
        .init(
            localisedTitle: updateButtonTitle,
            action: { [weak self] in
                self?.openAppInAppStore()
            }
        )
    }

    init(urlOpener: URLOpener = UIApplication.shared) {
        self.urlOpener = urlOpener
    }

    private func openAppInAppStore() {
        urlOpener.openIfPossible(Constants.API.appStoreAppUrl)
    }
}
