import SwiftUI

enum BenefitCardAction {
    case paymentInformationNotAvailable
    case benefitNotShowing
    case chat
}

struct BenefitsSummaryCardView: View {
    let benefit: BenefitsSummaryCard
    let onMoreActions: (BenefitCardAction) -> Void
    let onPaymentHistory: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerSection
            Spacer().frame(height: 16)
            paymentSection
            Divider()
                .background(Color(UIColor.govUK.strokes.listDivider))
                .padding(.vertical, 14)
            paymentHistoryButton
        }
        .padding(20)
        .background(Color(UIColor.govUK.fills.surfaceCardDefault))
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
        )
    }

    private var headerSection: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(benefit.title)
                    .font(Font.govUK.title2Bold)
                    .foregroundColor(Color(UIColor.govUK.text.primary))
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )
                Text(benefit.frequency)
                    .font(Font.govUK.subheadline)
                    .foregroundColor(Color(UIColor.govUK.text.secondary))
            }
            Spacer()
            Menu {
                Button("Payment information not available") {
                    onMoreActions(.paymentInformationNotAvailable)
                }

                Button("My benefit is not showing") {
                    onMoreActions(.benefitNotShowing)
                }

                Button("Chat") {
                    onMoreActions(.chat)
                }
            } label: {
                Image(systemName: "ellipsis.circle.fill")
                    .foregroundColor(Color(UIColor.govUK.text.link))
                    .font(Font.govUK.title1)
                    .fontWeight(.bold)
            }
            .accessibilityLabel("More options for \(benefit.title)")
        }
    }

    private var paymentSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(benefit.paymentHeadline)
                .foregroundColor(Color(UIColor.govUK.text.primary))
                .font(Font.govUK.bodySemibold)

            if let paymentDetail = benefit.paymentDetail {
                Text(paymentDetail)
                    .font(Font.govUK.body)
                    .foregroundColor(Color(UIColor.govUK.text.primary))
            }
        }
    }

    private var paymentHistoryButton: some View {
        Button(action: onPaymentHistory) {
            HStack {
                Text(String(localized: .DWP.paymentHistoryTitle))
                    .foregroundColor(Color(UIColor.govUK.text.primary))
                    .font(Font.govUK.body)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(Font.govUK.bodySemibold)
                    .foregroundColor(Color(UIColor.govUK.text.iconTertiary))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            String(localized: .DWP.benefitCardPaymentHistoryAccessibilityLabel(benefit.title))
        )
    }
}
