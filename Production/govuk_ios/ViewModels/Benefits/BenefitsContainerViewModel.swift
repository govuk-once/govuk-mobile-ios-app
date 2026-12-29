import Combine
import Foundation

@MainActor
final class BenefitsContainerViewModel: ObservableObject {
    @Published var selectedTab: BenefitsTab = .yourBenefits
    @Published var benefits: [BenefitsSummaryCard] = []
    @Published private(set) var personalDetails: BenefitsPersonalDetails?
    @Published private(set) var isLoading = true
    @Published private(set) var selectedScenario: BenefitsDemoScenario = .historicFutureAndPending
    private var payments: [BenefitsPaymentsQueryResponse.Payment] = []
    private var benefitTypes: [String: BenefitTypesResponse.BenefitType] = [:]
    private let benefitsService: BenefitsServiceInterface
    private let paymentHistoryAction: (BenefitPaymentHistory) -> Void
    private let currentTimeAndDate: () -> Date
    private let cardFormatter = BenefitsSummaryCardFormatter()

    init(
        benefitsService: BenefitsServiceInterface,
        paymentHistoryAction: @escaping (BenefitPaymentHistory) -> Void,
        now: @escaping () -> Date = Date.init) {
        self.benefitsService = benefitsService
        self.paymentHistoryAction = paymentHistoryAction
        self.currentTimeAndDate = now
    }
    var filteredBenefits: [BenefitsSummaryCard] {
        benefits.filter { $0.category == selectedTab }
    }

    func loadBenefits() async {
        async let types = try? benefitsService.fetchBenefitTypes()
        async let details = try? benefitsService.fetchPersonalDetails()
        async let paymentsLoad: Void = loadPayments(for: selectedScenario)
        benefitTypes = Dictionary(
            (await types ?? []).map { ($0.code, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        await paymentsLoad
        updateCards()
        personalDetails = await details
        isLoading = false
    }

    func selectScenario(_ scenario: BenefitsDemoScenario) async {
        guard scenario != selectedScenario else { return }
        selectedScenario = scenario
        await loadPayments(for: scenario)
        updateCards()
    }

    func showPaymentHistory(for benefit: BenefitsSummaryCard) {
        let history = cardFormatter.historicPayments(
            from: payments.filter { $0.benefitShortName == benefit.shortName },
            now: currentTimeAndDate()
        )
        paymentHistoryAction(
            BenefitPaymentHistory(
                benefitName: benefit.title,
                benefitShortName: benefit.shortName,
                frequency: benefit.frequency,
                guidanceURL: benefitTypes[benefit.shortName].flatMap { URL(string: $0.url) },
                payments: history
            )
        )
    }

    private func loadPayments(for scenario: BenefitsDemoScenario) async {
        let result = (try? await benefitsService.fetchPayments(
            scenario: scenario.pathComponent
        )) ?? []
        guard scenario == selectedScenario else { return }
        payments = result
    }

    private func updateCards() {
        benefits = cardFormatter.makeCards(
            from: payments,
            benefitTypes: benefitTypes,
            now: currentTimeAndDate()
        )
    }
}

enum BenefitsTab: String,
                  CaseIterable,
                  Identifiable,
                  Hashable {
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
