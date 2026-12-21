import Combine
import Foundation

@MainActor
final class BenefitsContainerViewModel: ObservableObject {
    @Published var selectedTab: BenefitsTab = .yourBenefits
    @Published var benefits: [BenefitsSummaryCard] = []
    @Published private(set) var personalDetails: BenefitsPersonalDetails?
    @Published private(set) var isLoading = true
    private var paymentHistory: [BenefitsPaymentsQueryResponse.Payment] = []
    private var benefitTypes: [String: BenefitTypesResponse.BenefitType] = [:]
    private let benefitsService: BenefitsServiceInterface
    private let paymentHistoryAction: (BenefitPaymentHistory) -> Void
    private let currentTimeAndDate: () -> Date
    private static let isoDateFormatter = DateFormatter.dwpISODate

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
        async let upcoming = benefitsService.fetchUpcomingPayments()
        async let history = benefitsService.fetchPaymentHistory()
        benefitTypes = Dictionary(
            (await types ?? []).map { ($0.code, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let historicalPayments = (try? await history) ?? []
        let upcomingCards = ((try? await upcoming) ?? []).compactMap(makeSummaryCard)
        benefits = upcomingCards + makeLastPaymentCards(
            from: historicalPayments,
            excluding: Set(upcomingCards.map(\.shortName))
        )
        paymentHistory = historicalPayments
        personalDetails = await details
        isLoading = false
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
                guidanceURL: benefitTypes[benefit.shortName].flatMap { URL(string: $0.url) },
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
            frequency: frequency(forShortName: benefit.benefitShortName),
            amount: payment.amount.poundsAndPenceString,
            nextPaymentText: formatNextPayment(
                dueDateString: payment.dueDate,
                translatedDueDate: payment.translatedDueDate
            ),
            category: .yourBenefits
        )
    }

    private func frequency(forShortName shortName: String) -> String {
        benefitTypes[shortName]?.frequency ?? ""
    }

    private func makeLastPaymentCards(
        from payments: [BenefitsPaymentsQueryResponse.Payment],
        excluding shortNames: Set<String>
    ) -> [BenefitsSummaryCard] {
        var shownShortNames = shortNames
        let today = Self.isoDateFormatter.string(from: currentTimeAndDate())
        return payments
            .filter { $0.dueDate <= today }
            .sorted { $0.dueDate > $1.dueDate }
            .filter { shownShortNames.insert($0.benefitShortName).inserted }
            .map { payment in
                BenefitsSummaryCard(
                    title: payment.benefitName,
                    shortName: payment.benefitShortName,
                    frequency: frequency(forShortName: payment.benefitShortName),
                    amount: payment.amount.poundsAndPenceString,
                    nextPaymentText: "Last payment " + formatNextPayment(
                        dueDateString: payment.dueDate,
                        translatedDueDate: payment.translatedDueDate
                    ),
                    category: .yourBenefits
                )
            }
    }

    private func formatNextPayment(
        dueDateString: String,
        translatedDueDate: String
    ) -> String {
        guard let dueDate = Self.isoDateFormatter.date(
            from: dueDateString
        ) else {
            return translatedDueDate
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let startOfToday = calendar.startOfDay(
            for: currentTimeAndDate()
        )
        let startOfDue = calendar.startOfDay(for: dueDate)
        let days = calendar.dateComponents(
            [.day], from: startOfToday,
            to: startOfDue
        ).day ?? 0
        let relativeText: String
        switch days {
        case ...(-2):
            relativeText = "\(-days) days ago"
        case -1:
            relativeText = "1 day ago"
        case 0:
            relativeText = "today"
        case 1:
            relativeText = "in 1 day"
        default:
            relativeText = "in \(days) days"
        }
        return "\(translatedDueDate) (\(relativeText))"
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
