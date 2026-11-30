import GovKit

extension AppErrorViewModel {
    static func serviceAccountUnlinkingErrorWithAction(
        _ action: @escaping () -> Void
    ) -> AppErrorViewModel {
        AppErrorViewModel(
            title: String.common.localized("genericErrorTitle"),
            body: String(localized: .ServiceAccount.accountUnlinkingErrorBody),
            buttonTitle: String(localized: .DVLA.dvlaAccountErrorButtonTitle),
            buttonAccessibilityLabel: String(
                localized: .ServiceAccount.accountLinkingErrorButtonTitle
            ),
            isWebLink: false,
            action: action
        )
    }
}
