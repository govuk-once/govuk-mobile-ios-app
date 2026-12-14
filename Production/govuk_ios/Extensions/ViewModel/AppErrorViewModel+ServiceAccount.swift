import GovKit

extension AppErrorViewModel {
    static func serviceAccountUnlinkingErrorWithAction(
        _ action: @escaping () -> Void
    ) -> AppErrorViewModel {
        AppErrorViewModel(
            title: String.common.localized("genericErrorTitle"),
            body: String(localized: .ServiceAccount.accountUnlinkingErrorBody),
            buttonTitle: String(localized: .DVLA.dvlaAccountErrorButtonTitle),
            isWebLink: false,
            action: action
        )
    }
}
