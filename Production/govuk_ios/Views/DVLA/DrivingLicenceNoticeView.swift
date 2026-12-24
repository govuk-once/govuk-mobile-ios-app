import SwiftUI
import GovKit

/// Given a `DrivingLicenceNoticeState` displays an appropriate notice view
struct DrivingLicenceNoticeView: View {
    let state: DrivingLicenceNoticeState

    var body: some View {
        switch state {
        case .notFound(let viewModel):
            NotFoundLicenceNoticeView(viewModel: viewModel)
        case .notAvailable(let viewModel):
            NotAvailableLicenceNoticeView(viewModel: viewModel)
        case .revokedForMedicalReasons(let viewModel):
            RevokedMedicalLicenceNoticeView(viewModel: viewModel)
        case .disqualified(let viewModel):
            DisqualifiedLicenceNoticeView(viewModel: viewModel)
        }
    }
}

// MARK: - Per-state views

private enum Layout {
    static let horizontalPadding: CGFloat = 16
}

private struct NotFoundLicenceNoticeView: View {
    let viewModel: NotFoundNoticeViewModel

    var body: some View {
        VStack(spacing: 0) {
            DrivingLicenceNoticeHeader(title: viewModel.title, style: .normal)
            BodyText(viewModel.body)
                .foregroundStyle(Color(uiColor: .govUK.text.primary))
                .padding(.vertical, 24)
                .padding(.horizontal, Layout.horizontalPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct NotAvailableLicenceNoticeView: View {
    let viewModel: NotAvailableNoticeViewModel

    var body: some View {
        VStack(spacing: 0) {
            DrivingLicenceNoticeHeader(title: viewModel.title, style: .normal)
            BodyText(viewModel.body)
                .foregroundStyle(Color(uiColor: .govUK.text.primary))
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

private struct RevokedMedicalLicenceNoticeView: View {
    let viewModel: RevokedForMedicalReasonsNoticeViewModel

    var body: some View {
        VStack(spacing: 0) {
            DrivingLicenceNoticeHeader(title: viewModel.title, style: .inverted)
            BodyText(viewModel.body)
                .foregroundStyle(Color(uiColor: .govUK.text.primary))
                .padding(.vertical, 24)
                .padding(.horizontal, Layout.horizontalPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
            DrivingLicenceNoticeActionButton(
                title: viewModel.buttonTitle,
                action: viewModel.action
            )
        }
    }
}

// MARK: - Shared components

struct DrivingLicenceNoticeHeader: View {
    let title: String
    let style: Style

    enum Style {
        case normal
        case inverted
    }

    static let invertedBackground: UIColor = {
        .init(light: .black, dark: .white)
    }()

    static let invertedForeground: UIColor = {
        .init(light: .white, dark: .black)
    }()

    var foregroundColor: Color {
        switch style {
        case .normal: Color(uiColor: .govUK.text.primary)
        case .inverted: Color(uiColor: Self.invertedForeground)
        }
    }

    var backgroundColor: Color {
        switch style {
        case .normal: .clear
        case .inverted: Color(uiColor: Self.invertedBackground)
        }
    }

    var body: some View {
        HeaderText(title)
            .foregroundStyle(foregroundColor)
            .padding(.top, 64)
            .padding(.horizontal, Layout.horizontalPadding)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(backgroundColor)
            .accessibilityAddTraits(.isHeader)
        if style == .normal {
            Divider()
                .padding(.horizontal, Layout.horizontalPadding)
        }
    }
}

struct DrivingLicenceNoticeActionButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                BodyText(title)
                    .foregroundStyle(Color(uiColor: .govUK.text.link))
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .contentShape(Rectangle())
            .padding(.horizontal, Layout.horizontalPadding)
            .padding(.vertical, 18)
        }
        .accessibilityLabel(
            Text(title) +
            Text(verbatim: ", ") +
            Text(.DVLA.voiceOverOpensInWebBrowser)
        )
        .accessibilityRemoveTraits(.isButton)
        .accessibilityAddTraits(.isLink)
    }
}

// MARK: - Previews

#if DEBUG
#Preview("Notice - Not Found") {
    DrivingLicenceNoticeView(
        state: .notFound(NotFoundNoticeViewModel(
            title: "No licence",
            body: "You do not hold a driving licence issued in England, Scotland or Wales"
        ))
    )
}

#Preview("Notice - Not Available") {
    DrivingLicenceNoticeView(
        state: .notAvailable(NotAvailableNoticeViewModel(
            title: "Not available",
            body: """
                Check your account to see your licence status \
                and restrictions that apply to you
                """,
            buttonTitle: "Driver and vehicles account",
            action: {}
        ))
    )
}

#Preview("Notice - Revoked") {
    DrivingLicenceNoticeView(
        state: .revokedForMedicalReasons(RevokedForMedicalReasonsNoticeViewModel(
            title: "Revoked",
            body: """
                Your licence has been cancelled by DVLA.\n\nCheck the website for more \
                information on whether you can apply for a new licence.
                """,
            buttonTitle: "Check if you can reapply",
            action: {}
        ))
    )
}

#Preview("Header - Normal") {
    DrivingLicenceNoticeHeader(title: "Normal Style", style: .normal)
}

#Preview("Header - Inverted") {
    DrivingLicenceNoticeHeader(title: "Revoked Style", style: .inverted)
}
#endif
