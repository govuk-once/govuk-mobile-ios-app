import SwiftUI

#if DEBUG
#Preview("Disqualified Notice Until Test Passed - with date") {
    DrivingLicenceNoticeView(
        state: .disqualified(DisqualifiedNoticeViewModel(
            title: String(localized: .DVLA.licenceDisqualifiedTitle),
            body: String(localized: .DVLA.licenceDisqualifiedBodyUTPWithDate),
            dateLabel: String(localized: .DVLA.licenceDisqualifiedDateLabel),
            formattedDate: "17 December 2026",
            buttonTitle: String(localized: .DVLA.licenceDisqualifiedButtonTitle),
            action: { /* no-op */ }
        ))
    )
}

#Preview("Disqualified Notice - without date") {
    DrivingLicenceNoticeView(
        state: .disqualified(DisqualifiedNoticeViewModel(
            title: String(localized: .DVLA.licenceDisqualifiedTitle),
            body: String(localized: .DVLA.licenceDisqualifiedBodyUTPWithDate),
            dateLabel: String(localized: .DVLA.licenceDisqualifiedDateLabel),
            formattedDate: nil,
            buttonTitle: String(localized: .DVLA.licenceDisqualifiedButtonTitle),
            action: { /* no-op */ }
        ))
    )
}
#endif
