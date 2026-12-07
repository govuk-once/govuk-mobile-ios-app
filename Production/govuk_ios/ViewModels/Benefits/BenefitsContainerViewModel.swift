import Combine
import Foundation

@MainActor
final class BenefitsContainerViewModel: ObservableObject {
    @Published var selectedTab: BenefitsTab = .yourBenefits
    @Published private(set) var benefits: [BenefitsSummaryCard] = []

    private let fetchPayments: () throws -> AwardDetailsResponse
    private let fetchFrequencies: () -> [String: String]
    private let now: () -> Date

    private static let gbpFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "GBP"
        formatter.locale = Locale(identifier: "en_GB")
        return formatter
    }()

    private static let isoDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    init(
        fetchPayments: @escaping () throws -> AwardDetailsResponse = latestUpcomingPayments,
        fetchFrequencies: @escaping () -> [String: String] = benefitFrequencyContentItem,
        now: @escaping () -> Date = Date.init
    ) {
        self.fetchPayments = fetchPayments
        self.fetchFrequencies = fetchFrequencies
        self.now = now
        loadBenefits()
    }

    var filteredBenefits: [BenefitsSummaryCard] {
        benefits.filter { $0.category == selectedTab }
    }

    func loadBenefits() {
        do {
            let response = try fetchPayments()
            let frequencies = fetchFrequencies()
            let combined = response.data.ameUpcoming.data + response.data.ameLastIssued.data

            var seenShortNames = Set<String>()
            let uniquePayments = combined.filter { payment in
                let key = payment.amountsPerBenefitCode.first?.benefitShortName
                    ?? "\(payment.benefitCodes.first ?? 0)"
                return seenShortNames.insert(key).inserted
            }

            benefits = uniquePayments.map {
                mapPaymentToCard($0, frequencies: frequencies, category: .yourBenefits)
            }
        } catch {
            benefits = []
        }
    }

    // MARK: - Mapping & Formatting

    private func mapPaymentToCard(
        _ payment: PaymentItem,
        frequencies: [String: String],
        category: BenefitsTab
    ) -> BenefitsSummaryCard {
        let title = payment.amountsPerBenefitCode.first?.benefitName ?? "Benefit Payment"

        return BenefitsSummaryCard(
            title: title,
            frequency: formatFrequency(for: title, in: frequencies),
            amount: formatGBP(payment.amount),
            nextPaymentText: formatNextPayment(
                dueDateString: payment.dueDate,
                translatedDueDate: payment.translatedDueDate
            ),
            category: category
        )
    }

    private func formatFrequency(
        for benefitName: String,
        in frequencies: [String: String]
    ) -> String {
        let normalizedName = benefitName.replacingOccurrences(of: "’", with: "'")
        let normalizedFrequencies = Dictionary(
            uniqueKeysWithValues: frequencies.map {
                ($0.key.replacingOccurrences(of: "’", with: "'"), $0.value)
            }
        )

        guard let rawFrequency = normalizedFrequencies[normalizedName] else {
            return "Paid every 4 weeks"
        }

        if rawFrequency.hasPrefix("Usually ") {
            return "Paid " + rawFrequency.dropFirst("Usually ".count)
        }

        return rawFrequency
    }

    private func formatGBP(_ value: Double) -> String {
        Self.gbpFormatter.string(from: NSNumber(value: value))
            ?? String(format: "£%.2f", value)
    }

    private func formatNextPayment(dueDateString: String, translatedDueDate: String) -> String {
        guard let dueDate = Self.isoDateFormatter.date(from: dueDateString) else {
            return translatedDueDate
        }

        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: now())
        let startOfDue = calendar.startOfDay(for: dueDate)

        guard let days = calendar.dateComponents(
            [.day],
            from: startOfToday,
            to: startOfDue
        ).day else {
            return translatedDueDate
        }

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
