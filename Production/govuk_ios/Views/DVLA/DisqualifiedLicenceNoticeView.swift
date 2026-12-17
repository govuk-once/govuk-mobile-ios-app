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
            VStack(alignment: .leading,
                   spacing: paragraphSpacing) {
                if let formattedDate = viewModel.formattedDate {
                    DrivingLicenceNoticeDateRow(
                        label: viewModel.dateLabel,
                        formattedDate: formattedDate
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
            DrivingLicenceNoticeActionButton(
                title: viewModel.buttonTitle,
                action: viewModel.action
            )
        }
    }
}

#if DEBUG
#Preview("Disqualified - with date") {
    DisqualifiedLicenceNoticeView(
        viewModel: DisqualifiedNoticeViewModel(
            title: "Disqualified",
            body: """
                You cannot drive until your ban ends. \
                When it does, you must get a new \
                provisional licence then pass a \
                driving test to get a full licence.

                You can apply for a provisional licence \
                8 weeks or less before your ban ends.
                """,
            dateLabel: "Until",
            formattedDate: "24 April 2026",
            buttonTitle: "Driving disqualifications",
            action: {}
        )
    )
}

#Preview("Disqualified - without date") {
    DisqualifiedLicenceNoticeView(
        viewModel: DisqualifiedNoticeViewModel(
            title: "Disqualified",
            body: """
                You cannot drive until you get a new \
                provisional licence. You must then \
                pass a driving test to get a \
                full licence.
                """,
            dateLabel: "Disqualified until",
            formattedDate: nil,
            buttonTitle: "Driving disqualifications",
            action: {}
        )
    )
}
#endif
