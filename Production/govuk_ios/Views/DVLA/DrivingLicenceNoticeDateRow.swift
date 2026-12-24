import SwiftUI
import GovKit

struct DrivingLicenceNoticeDateRow: View {
    let label: String
    let formattedDate: String
    var accessibilityPrefix: LocalizedStringResource?

    var body: some View {
        (BodyText(verbatim: label).rawText
         + Text(verbatim: " ")
         + Text(verbatim: formattedDate)
            .font(.govUK.bodySemibold)
        )
        .foregroundStyle(
            Color(uiColor: .govUK.text.primary)
        )
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: Text {
        let base = Text(verbatim: "\(label) \(formattedDate)")
        guard let accessibilityPrefix else { return base }
        return Text(accessibilityPrefix) + Text(verbatim: " ") + base
    }
}

#if DEBUG
#Preview {
    DrivingLicenceNoticeDateRow(
        label: "Until",
        formattedDate: "24 April 2026",
        accessibilityPrefix: .DVLA.voiceOverPrefixDisqualified
    )
}
#endif
