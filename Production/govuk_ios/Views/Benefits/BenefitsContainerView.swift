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
                        onToggleVisibility: { /* Do nothing */ },
                        onMoreActions: { /* Do nothing */ },
                        onPaymentHistory: {
                            viewModel.showPaymentHistory(for: benefit)
                        }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .task {
            await viewModel.loadBenefits()
        }
    }
}

extension BenefitsContainerView where OtherBenefits == EmptyView {
    init(viewModel: BenefitsContainerViewModel) {
        self.init(viewModel: viewModel) {
            EmptyView()
        }
    }
}
