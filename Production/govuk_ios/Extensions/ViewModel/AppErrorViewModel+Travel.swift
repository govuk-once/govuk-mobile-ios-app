import GovKit

extension AppErrorViewModel {
    static func travelAlertErrorWithoutAction() -> AppErrorViewModel {
        AppErrorViewModel(
            title: String.common.localized("genericErrorTitle"),
            body: String(localized: .Travel.countryListErrorDescription),
            buttonTitle: nil,
            buttonAccessibilityLabel: nil,
            isWebLink: false,
            action: nil
        )
    }

    static func travelGenericError(retryAction: @escaping () -> Void) -> AppErrorViewModel {
        AppErrorViewModel(
            title: String.common.localized("genericErrorTitle"),
            body: String(localized: .Travel.travelGenericErrorMessage),
            buttonTitle: String(localized: .Travel.travelGenericErrorButtonTitle),
            buttonAccessibilityLabel: nil,
            isWebLink: false,
            action: retryAction
        )
    }
}
