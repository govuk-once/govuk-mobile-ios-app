import SwiftUI
import GovKit
import GovKitUI

struct PersonalDetailsSheetView: View {
    let details: BenefitsPersonalDetails
    let onDismiss: () -> Void
    let onTellUsAboutChange: () -> Void

    init(
        details: BenefitsPersonalDetails,
        onDismiss: @escaping () -> Void,
        onTellUsAboutChange: @escaping () -> Void = {}
    ) {
        self.details = details
        self.onDismiss = onDismiss
        self.onTellUsAboutChange = onTellUsAboutChange
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            closeButton
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 12)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Personal details")
                        .font(Font.govUK.largeTitleBold)
                        .foregroundColor(Color(UIColor.govUK.text.primary))
                        .accessibilityAddTraits(.isHeader)
                        .padding(.bottom, 24)

                    detailRow(title: "Full name", value: details.fullName)
                    divider
                    detailRow(title: "Date of birth", value: details.dateOfBirth)
                    divider
                    detailRow(
                        title: "National Insurance number",
                        value: details.nationalInsuranceNumber
                    )
                    divider
                    detailRow(
                        title: "Home address",
                        value: details.homeAddress.joined(separator: "\n")
                    )
                    divider
                    detailRow(title: "Mobile phone", value: details.mobilePhone)
                    divider
                    detailRow(title: "Email address", value: details.emailAddress)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Divider()
                    .background(Color(UIColor.govUK.strokes.listDivider))
//                SwiftUIButton(
//                    .primary, viewModel: <#GOVUKButton.ButtonViewModel#>,
//                    title: "Tell us about a change",
//                    action: onTellUsAboutChange
//                )
//                .padding(.horizontal, 16)
//                .padding(.top, 12)
//                .padding(.bottom, 16)
            }
            .background(Color(UIColor.govUK.fills.surfaceModal))
        }
        .background(Color(UIColor.govUK.fills.surfaceModal))
        .presentationDragIndicator(.visible)
    }

    private var closeButton: some View {
        Button(action: onDismiss) {
            Image(systemName: "xmark")
                .font(Font.govUK.bodySemibold)
                .foregroundColor(Color(UIColor.govUK.text.primary))
                .frame(width: 36, height: 36)
                .background(Color(UIColor.govUK.fills.surfaceBackground))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Close")
    }

    private var divider: some View {
        Divider()
            .background(Color(UIColor.govUK.strokes.listDivider))
            .padding(.vertical, 16)
    }

    private func detailRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Font.govUK.bodySemibold)
                .foregroundColor(Color(UIColor.govUK.text.primary))

            Text(value)
                .font(Font.govUK.body)
                .foregroundColor(Color(UIColor.govUK.text.primary))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
