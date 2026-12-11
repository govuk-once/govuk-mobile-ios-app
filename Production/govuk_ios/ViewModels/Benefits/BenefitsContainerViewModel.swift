import Combine
import Foundation

@MainActor
final class BenefitsContainerViewModel: ObservableObject {
    @Published var selectedTab: BenefitsTab = .yourBenefits
    @Published var benefits: [BenefitsSummaryCard] = []
    @Published var personalDetails: BenefitsPersonalDetails
    private var paymentHistory: [BenefitsPaymentsQueryResponse.Payment] = []
    private let paymentsService: BenefitsPaymentsServiceInterface
    private let paymentHistoryAction: (BenefitPaymentHistory) -> Void
    private let currentTimeAndDate: () -> Date
    private static let isoDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()

    init(
        paymentsService: BenefitsPaymentsServiceInterface,
        personalDetails: BenefitsPersonalDetails = .mock,
        paymentHistoryAction: @escaping (BenefitPaymentHistory) -> Void,
        now: @escaping () -> Date = Date.init) {
        self.paymentsService = paymentsService
        self.personalDetails = personalDetails
        self.paymentHistoryAction = paymentHistoryAction
        self.currentTimeAndDate = now
    }
    var fullName: String {
        personalDetails.fullName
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
            frequency: BenefitGuidance.frequency(
                forBenefitName: benefit.benefitName
            ),
            amount: payment.amount.poundsAndPenceString,
            nextPaymentText: formatNextPayment(
                dueDateString: payment.dueDate,
                translatedDueDate: payment.translatedDueDate
            ),
            category: .yourBenefits
        )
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
