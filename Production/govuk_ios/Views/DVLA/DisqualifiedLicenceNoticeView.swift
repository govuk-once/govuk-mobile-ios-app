import SwiftUI
import GovKit

private enum Layout {
    static let horizontalPadding: CGFloat = 16
}

struct DisqualifiedLicenceNoticeView: View {
    let viewModel: DisqualifiedNoticeViewModel
    @ScaledMetric(relativeTo: .body) private var paragraphSpacing: CGFloat = 20

    var body: some View {
        VStack(spacing: 0) {
            DrivingLicenceNoticeHeader(title: viewModel.title, style: .inverted)
            VStack(alignment: .leading, spacing: paragraphSpacing) {
                if let dateRow = viewModel.dateRow {
                    DrivingLicenceNoticeDateRow(
                        label: dateRow.label,
                        formattedDate: dateRow.formattedDate,
                        accessibilityPrefix: .DVLA.voiceOverPrefixDisqualified
                    )
                }
                BodyText(viewModel.body)
                    .foregroundStyle(Color(uiColor: .govUK.text.primary))
            }
            .padding(.vertical, 24)
            .padding(.horizontal, Layout.horizontalPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            Divider()
                .padding(.horizontal, Layout.horizontalPadding)
            footerView
        }
    }

    @ViewBuilder
    private var footerView: some View {
        switch viewModel.footer {
        case .link(let title, let action):
            DrivingLicenceNoticeActionButton(
                title: title,
                action: action
            )
        case .statusText(let text):
            BodyText(text)
                .foregroundStyle(Color(uiColor: .govUK.text.primary))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Layout.horizontalPadding)
                .padding(.vertical, 18)
        }
    }
}

#if DEBUG
import SwiftUI

#Preview("With date row & action link") {
    DisqualifiedLicenceNoticeView(
        viewModel: DisqualifiedNoticeViewModel(
            title: "Disqualified from driving",
            dateRow: .init(
                label: "Until",
                formattedDate: "14 October 2027"
            ),
            body: """
                  You cannot drive while disqualified. Check when your \
                  disqualification ends before reapplying for a licence.
                  """,
            footer: .link(
                title: "Check your disqualification details",
                action: {}
            )
        )
    )
    .padding(.vertical)
}

#Preview("Without date row & status text") {
    DisqualifiedLicenceNoticeView(
        viewModel: DisqualifiedNoticeViewModel(
            title: "Disqualified from driving",
            dateRow: nil,
            body: """
            Your driving licence has been disqualified by a court. \
            A return date is not currently available.
            """,
            footer: .statusText("No further action is required online at this time.")
        )
    )
    .padding(.vertical)
}
#endif
