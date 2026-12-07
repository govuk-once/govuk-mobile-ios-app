import Foundation
import Combine

@MainActor
final class BenefitsContainerViewModel: ObservableObject {
    @Published var selectedTab: BenefitsTab = .yourBenefits
    @Published var benefits: [BenefitsSummaryCard] = []
    private var paymentHistory: [BenefitsPaymentsQueryResponse.Payment] = []
    private let paymentsService: BenefitsPaymentsServiceInterface
    private let paymentHistoryAction: (BenefitPaymentHistory) -> Void

    init(paymentsService: BenefitsPaymentsServiceInterface,
         paymentHistoryAction: @escaping (BenefitPaymentHistory) -> Void) {
        self.paymentsService = paymentsService
        self.paymentHistoryAction = paymentHistoryAction
    }

    var filteredBenefits: [BenefitsSummaryCard] {
        benefits.filter { $0.category == selectedTab }
    }

    func loadBenefits() async {
        do {
            async let upcoming = paymentsService.fetchUpcomingPayments()
            async let history = paymentsService.fetchPaymentHistory()
            let (upcomingPayments, historicalPayments) = try await (upcoming, history)
            benefits = upcomingPayments.compactMap(makeSummaryCard)
            paymentHistory = historicalPayments
        } catch {
            benefits = []
            paymentHistory = []
        }
    }

    func showPaymentHistory(for benefit: BenefitsSummaryCard) {
        let payments = paymentHistory
            .filter { $0.benefitShortName == benefit.shortName }
            .sorted { $0.dueDate > $1.dueDate }
        paymentHistoryAction(
            BenefitPaymentHistory(
                benefitName: benefit.title,
                benefitShortName: benefit.shortName,
                frequency: benefit.frequency,
                payments: payments
            )
        )
    }

    private func makeSummaryCard(
        from payment: BenefitsAwardDetailsResponse.Payment
    ) -> BenefitsSummaryCard? {
        guard let benefit = payment.amountsPerBenefitCode.first else { return nil }
        return BenefitsSummaryCard(
            title: benefit.benefitName,
            shortName: benefit.benefitShortName,
            frequency: BenefitGuidance.frequency(forBenefitName: benefit.benefitName),
            amount: payment.amount.poundsAndPenceString,
            nextPaymentText: payment.translatedDueDate,
            category: .yourBenefits
        )
    }
}

enum BenefitsTab: String, CaseIterable, Identifiable, Hashable {
    case yourBenefits
    case otherBenefits

    var id: String { rawValue }

    var title: String {
        switch self {
        case .yourBenefits:
            return "Your Benefits"
        case .otherBenefits:
            return "Other Benefits"
        }
    }
}
