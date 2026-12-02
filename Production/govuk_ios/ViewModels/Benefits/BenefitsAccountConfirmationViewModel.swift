import Foundation
import GovKitUI


final class BenefitsAccountConfirmationViewModel: ObservableObject {
    private let continueAction: () -> Void

    init(continueAction: @escaping () -> Void) {
        self.continueAction = continueAction
    }

    var primaryButtonViewModel: GOVUKButton.ButtonViewModel {
        let buttonTitle = "Continue"
        return GOVUKButton.ButtonViewModel(
            localisedTitle: buttonTitle,
            action: { [weak self] in
                self?.continueAction()
            }
        )
    }
}
