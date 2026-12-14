import SwiftUI

#if DEBUG
#Preview("Not Available Notice") {
    DrivingLicenceNoticeView(
        viewModel: DrivingLicenceNoticeViewModel(
            title: String(localized: .DVLA.licenceNotAvailableTitle),
            titleStyle: .normal,
            body: String(localized: .DVLA.licenceNotAvailableBody),
            action: .init(
                buttonTitle: String(localized: .DVLA.licenceNotAvailableButtonTitle),
                handler: {
                    /* no-op */
                }
            )
        )
    )
}
#endif
