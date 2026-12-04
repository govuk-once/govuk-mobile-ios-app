import Foundation
import GovKitUI

class BenefitsLinkingAccountViewModel {
    let linkAction: () -> Void
    let dismissAction: () -> Void

    init(linkAction: @escaping () -> Void,
         dismissAction: @escaping () -> Void) {
        self.linkAction = linkAction
        self.dismissAction = dismissAction
    }

    var primaryButtonViewModel: GOVUKButton.ButtonViewModel {
        let buttonTitle = "Continue"
        return GOVUKButton.ButtonViewModel(
            localisedTitle: buttonTitle,
            action: { [weak self] in
                self?.linkAction()
            }
        )
    }
}
