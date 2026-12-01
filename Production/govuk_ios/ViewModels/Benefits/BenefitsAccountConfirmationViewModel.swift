import Foundation


final class BenefitsAccountConfirmationViewModel: ObservableObject {
    private let continueAction: () -> Void

    init(continueAction: @escaping () -> Void) {
        self.continueAction = continueAction
    }

    func didTapContinue() {
        continueAction()
    }
}
