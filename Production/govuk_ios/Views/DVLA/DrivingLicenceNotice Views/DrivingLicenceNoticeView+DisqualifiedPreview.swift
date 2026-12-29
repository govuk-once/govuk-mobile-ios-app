import SwiftUI

// DisqualifiedNoticeViewModel State Matrix:
//
// | State | dateRow  | footer      | Meaning
// |-------|----------|-------------|----------
// | 1     | DateRow  | .link       | Dated note + tappable action
// | 2     | DateRow  | .statusText | Dated note + read-only status label
// | 3     | nil      | .link       | Undated note + a tappable action
// | 4     | nil      | .statusText | Undated note + a read-only status label

#if DEBUG

#Preview("State Matrix") {
    ScrollView {
        VStack {
            DisqualifiedLicenceNoticeView(
                viewModel: DisqualifiedNoticeViewModel(
                    title: "Disqualified from driving",
                    dateRow: .init(
                        label: "Until",
                        formattedDate: "14 October 2027"
                    ),
                    body: """
                  Dated note \
                  \n
                  Tappable action in footer.
                  """,
                    footer: .link(
                        title: "Check your disqualification details",
                        action: {
                            /* no-op */
                        }
                    )
                )
            )
            .padding(.vertical)

            DisqualifiedLicenceNoticeView(
                viewModel: DisqualifiedNoticeViewModel(
                    title: "Disqualified from driving",
                    dateRow: .init(
                        label: "Until",
                        formattedDate: "14 October 2027"
                    ),
                    body: """
                  Dated note \
                  \n
                  Read only status text in footer.
                  """,
                    footer: .statusText("Some status text.")
                )
            )
            .padding(.vertical)

            DisqualifiedLicenceNoticeView(
                viewModel: DisqualifiedNoticeViewModel(
                    title: "Disqualified from driving",
                    dateRow: nil,
                    body: """
                    Undated note \
                    \n
                    Tappable action in footer.
                    """,
                    footer: .link(
                        title: "Check your disqualification details",
                        action: {
                            /* no-op */
                        }
                    )
                )
            )
            .padding(.vertical)

            DisqualifiedLicenceNoticeView(
                viewModel: DisqualifiedNoticeViewModel(
                    title: "Disqualified from driving",
                    dateRow: nil,
                    body: """
                            Undated note \
                            \n
                            Read only status text in footer.
                            """,
                    footer: .statusText("Some status text.")
                )
            )
            .padding(.vertical)
        }
    }
}

#Preview("dateRow: date footer: .link") {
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
                action: {
                    /* no-op */
                }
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
