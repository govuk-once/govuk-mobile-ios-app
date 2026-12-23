import SwiftUI
import GovKitUI

struct DrivingLicenceSummaryView: View {
    let viewModel: DrivingLicenceSummaryViewModel
    private static let standardPadding: CGFloat = 16.0
    private static let iconSize: CGFloat = 36.0

    var body: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                headerView
                Text(viewModel.licenceNumber)
                    .font(.govUK.title1Bold)
                    .multilineTextAlignment(.leading)
                    .padding(.vertical, Self.standardPadding)
                    .padding(.horizontal, Self.standardPadding)
                    .accessibilityLabel(
                        Text(viewModel.licenceNumberAccessibilityLabelPrefix) +
                        Text(viewModel.licenceNumber.lowercased())
                            .speechSpellsOutCharacters()
                    )
                    .background(Color(uiColor: .govUK.fills.surfaceList))
                    .roundedBorder(borderColor: .clear)
                    .contextMenu {
                        Button {
                            viewModel.copyToClipboardAction(viewModel.licenceNumber)
                        } label: {
                            Text(viewModel.copyToClipboardButtonTitle)
                            Image(systemName: "doc.on.doc.fill")
                        }
                    }
                addressView
                Divider()
                    .overlay(Color(uiColor: .govUK.strokes.listDivider))
                    .padding(.horizontal, Self.standardPadding)
                    .padding(.top, 8)
                ValidityStatusView(viewModel: viewModel.licenceStatusViewModel)
            }
            .background(Color(UIColor.govUK.fills.surfaceList))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            footerView
        }
    }

    var headerView: some View {
        HStack(alignment: .center) {
            Text(viewModel.licenceType)
                .accessibilityLabel(viewModel.licenceTypeAccessibilityLabel)
            Spacer()
            Menu {
                Button {
                    viewModel.copyToClipboard()
                } label: {
                    Text(viewModel.copyLicenceButtonTitle)
                }
                Button {
                    viewModel.openUrl(options: .changeAddress)
                } label: {
                    Text(viewModel.changeAddressMenuTitle)
                }.accessibilityLabel(viewModel.changeAddressAccessibilityLabel)
                Button {
                    viewModel.openUrl(options: .changeNameAndGender)
                } label: {
                    Text(viewModel.changeNameAndGender)
                }.accessibilityLabel(viewModel.changeNameOrGenderAccessibilityLabel)
                Button {
                    viewModel.openUrl(options: .replaceLicence)
                } label: {
                    Text(viewModel.replaceLicenceMenuTitle)
                }
            } label: {
                Image(systemName: "ellipsis.circle.fill")
                    .font(.govUK.title1Bold)
                    .frame(
                        width: Self.iconSize,
                        height: Self.iconSize
                    )
                    .foregroundColor(Color(UIColor.govUK.text.link))
            }

            .accessibilityLabel(viewModel.moreOptionsButtonAccessibilityLabel)
        }
        .padding(.top, Self.standardPadding)
        .padding(.bottom, 8)
        .padding(.horizontal, Self.standardPadding)
    }

    @ViewBuilder
    var addressView: some View {
        if !viewModel.address.isEmpty || !viewModel.fullName.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Divider()
                    .overlay(Color(uiColor: .govUK.strokes.listDivider))
                    .padding(.bottom, 8)
                Text(viewModel.fullName)
                    .font(.govUK.bodySemibold)
                    .multilineTextAlignment(.leading)
                    .padding(.top, Self.standardPadding)
                    .padding(.bottom, 4)
                    .accessibilityLabel(viewModel.fullNameAccessibilityLabel)
                if !viewModel.address.isEmpty {
                    Text(viewModel.address)
                        .font(.govUK.body)
                        .padding(.top, 4)
                        .accessibilityLabel(viewModel.addressAccessibilityLabel)
                }
            }
            .padding(.horizontal, Self.standardPadding)
            .padding(.bottom, Self.standardPadding)
        }
    }

    private var footerView: some View {
        Text(.DVLA.notValidFormOfIdNotice)
            .multilineTextAlignment(.center)
            .foregroundStyle(Color(uiColor: .govUK.text.primary))
            .font(.govUK.footnote)
    }
}

#if DEBUG
#Preview {
    DrivingLicenceSummaryView(viewModel: DrivingLicenceSummaryViewModel(
        drivingLicence: DrivingLicence.arrange,
        statusBuilder: LicenceStatusViewModelBuilder(urls: nil),
        openURLAction: { _, _ in
            /* no-op */
        },
        menuSelectionAction: { _ in
            /* no-op */
        },
        copyToClipboardAction: { _ in
            /* no-op */
        },
        analyticsService: MockAnalyticsService(),
        pasteboard: UIPasteboard(),
        configService: MockAppConfigService()
    ))
}
#endif // DEBUG
