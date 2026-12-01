import SwiftUI
import GovKit
import GovKitUI

struct BenefitsContainerView<OtherContent: View>: View {
    @StateObject private var viewModel: BenefitsContainerViewModel
    @State private var isShowingSheet = false
    private let otherContent: () -> OtherContent

    init(
        viewModel: BenefitsContainerViewModel,
        @ViewBuilder otherContent: @escaping () -> OtherContent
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
        .sheet(
            isPresented: $isShowingSheet,
            onDismiss: handleDismiss
        ) {
        }
        .background(Color(uiColor: .govUK.fills.surfaceBackground))
    }

    func handleDismiss() {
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
                        onPaymentHistory: { /* Do nothing */ }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }
}

extension BenefitsContainerView where OtherContent == EmptyView {
    init(viewModel: BenefitsContainerViewModel) {
        self.init(viewModel: viewModel) {
            EmptyView()
        }
    }
}
