import SwiftUI
import GovKit

struct DrivingLicenceNoticeDateRow: View {
    let label: String
    let formattedDate: String

    var body: some View {
        (BodyText(verbatim: label).rawText
         + Text(verbatim: " ")
         + Text(verbatim: formattedDate)
            .font(.govUK.bodySemibold)
        )
        .foregroundStyle(
            Color(uiColor: .govUK.text.primary)
        )
    }
}

#if DEBUG
#Preview {
    DrivingLicenceNoticeDateRow(
        label: "Until",
        formattedDate: "24 April 2026"
    )
}
#endif
