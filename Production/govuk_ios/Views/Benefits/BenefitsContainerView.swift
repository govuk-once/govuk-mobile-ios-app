import SwiftUI
import GovKit
import GovKitUI

struct BenefitsContainerView<OtherBenefits: View>: View {
    @StateObject private var viewModel: BenefitsContainerViewModel
    @State private var isShowingPersonalDetails = false
    private let otherContent: () -> OtherBenefits

    init(
        viewModel: BenefitsContainerViewModel,
        @ViewBuilder otherContent: @escaping () -> OtherBenefits) {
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
        .background(Color(UIColor.govUK.fills.surfaceBackground))
        .task {
            await viewModel.loadBenefits()
        }
        .sheet(isPresented: $isShowingPersonalDetails) {
            if let personalDetails = viewModel.personalDetails {
                PersonalDetailsSheetView(
                    details: personalDetails,
                    onDismiss: {
                        isShowingPersonalDetails = false
                    }
                )
            }
        }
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
                if viewModel.isLoading {
                    loadingView
                } else {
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
                    UniversalCreditSignInCardView { }
                    if let personalDetails = viewModel.personalDetails {
                        PersonalDetailsCardView(
                            fullName: personalDetails.fullName,
                            onViewPersonalDetails: {
                                isShowingPersonalDetails = true
                            }
                        )
                    }
                    BenefitsDemoScenarioPickerView(
                        selectedScenario: viewModel.selectedScenario,
                        selectAction: { scenario in
                            Task { await viewModel.selectScenario(scenario) }
                        }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    private var loadingView: some View {
        ProgressView()
            .controlSize(.large)
            .accessibilityLabel("Loading your benefits")
            .frame(maxWidth: .infinity)
            .padding(.vertical, 86)
    }

    private func handleAction(
        _ action: BenefitCardAction,
        for benefit: BenefitsSummaryCard) {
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

extension BenefitsContainerView where OtherBenefits == EmptyView {
    init(viewModel: BenefitsContainerViewModel) {
        self.init(viewModel: viewModel) {
            EmptyView()
        }
    }
}
