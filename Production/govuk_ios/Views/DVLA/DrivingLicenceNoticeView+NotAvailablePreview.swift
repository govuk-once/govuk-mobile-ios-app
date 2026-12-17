import SwiftUI

#if DEBUG
#Preview("Not Available Notice") {
    DrivingLicenceNoticeView(
        state: .notAvailable(NotAvailableNoticeViewModel(
            title: String(localized: .DVLA.licenceNotAvailableTitle),
            body: String(localized: .DVLA.licenceNotAvailableBody),
            buttonTitle: String(localized: .DVLA.licenceNotAvailableButtonTitle),
            action: { /* no-op */ }
        ))
    )
}
#endif
