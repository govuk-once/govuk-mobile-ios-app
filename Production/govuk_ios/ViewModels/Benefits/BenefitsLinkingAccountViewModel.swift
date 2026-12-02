import Foundation
import GovKitUI

class BenefitsLinkingAccountViewModel {
    let linkAction: () -> Void

    init(linkAction: @escaping () -> Void) {
        self.linkAction = linkAction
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
