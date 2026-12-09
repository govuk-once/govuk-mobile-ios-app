import SwiftUI
import GovKit
import GovKitUI

struct BenefitsContainerView<OtherBenefits: View>: View {
    @StateObject private var viewModel: BenefitsContainerViewModel
    private let otherContent: () -> OtherBenefits

    init(
        viewModel: BenefitsContainerViewModel,
        @ViewBuilder otherContent: @escaping () -> OtherBenefits
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.otherContent = otherContent
    }

    var body: some View {
        VStack(spacing: 0) {
            viewPicker
                .padding(.bottom, 16)
            if viewModel.selectedTab == .otherBenefits {
                otherContent()
            } else {
                benefitsList
            }
        }
        .background(Color(uiColor: .govUK.fills.surfaceBackground))
    }

    private var viewPicker: some View {
        Picker("Benefits", selection: $viewModel.selectedTab) {
            ForEach(BenefitsTab.allCases) { tab in
                Text(tab.title)
                    .foregroundColor(Color(UIColor.govUK.text.primary))
                    .tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
    }

    private var benefitsList: some View {
        ScrollView {
            LazyVStack(spacing: 24) {
                ForEach(viewModel.filteredBenefits) { benefit in
                    BenefitsSummaryCardView(
                        benefit: benefit,
                        onMoreActions: { action in
                            handleAction(action, for: benefit)
                        },
                        onPaymentHistory: {
                            viewModel.showPaymentHistory(for: benefit)
                        }
                    )
                }

                UniversalCreditSignInCardView {
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .task {
            await viewModel.loadBenefits()
        }
    }

    private func handleAction(_ action: BenefitCardAction, for benefit: BenefitsSummaryCard) {
        switch action {
        case .paymentInformationNotAvailable:
            break
        case .benefitNotShowing:
            break
        case .chat:
            break
        }
    }
}

private struct UniversalCreditSignInCardView: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 12) {
                    Text("Sign in to your Universal Credit account")
                        .font(Font.govUK.body)
                        .foregroundColor(Color(UIColor.govUK.text.link))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer()

                    Image(systemName: "arrow.up.right")
                        .font(Font.govUK.bodySemibold)
                        .foregroundColor(Color(UIColor.govUK.text.link))
                }

                Text("We can't show this payment information in the app yet.")
                    .font(Font.govUK.subheadline)
                    .foregroundColor(Color(UIColor.govUK.text.secondary))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.govUK.fills.surfaceCardDefault))
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 16,
                    style: .continuous
                )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isLink)
        .accessibilityHint("Opens in external browser")
    }
}

extension BenefitsContainerView where OtherBenefits == EmptyView {
    init(viewModel: BenefitsContainerViewModel) {
        self.init(viewModel: viewModel) {
            EmptyView()
        }
    }
}
