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
