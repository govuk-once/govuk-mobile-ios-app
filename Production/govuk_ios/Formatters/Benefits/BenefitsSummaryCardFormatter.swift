import Foundation

struct BenefitsSummaryCardFormatter {
    func makeCards(from payments: [BenefitsPaymentsQueryResponse.Payment],
                   benefitTypes: [String: BenefitTypesResponse.BenefitType],
                   now: Date) -> [BenefitsSummaryCard] {
        let today = DWPDateFormatter.isoDate(from: now)
        return Dictionary(grouping: payments, by: \.benefitShortName).values
            .compactMap { makeCard(from: $0, benefitTypes: benefitTypes, today: today, now: now) }
            .sorted(by: Self.displayOrder)
            .map(\.card)
    }

    func historicPayments(
        from payments: [BenefitsPaymentsQueryResponse.Payment],
        now: Date
    ) -> [BenefitsPaymentsQueryResponse.Payment] {
        let today = DWPDateFormatter.isoDate(from: now)
        return payments
            .filter { Self.isHistoric($0, today: today) }
            .sorted { $0.dueDate > $1.dueDate }
    }

    private func makeCard(from payments: [BenefitsPaymentsQueryResponse.Payment],
                          benefitTypes: [String: BenefitTypesResponse.BenefitType],
                          today: String,
                          now: Date) -> RankedCard? {
        guard let first = payments.first else { return nil }
        let nextPayment = payments
            .filter { !Self.isHistoric($0, today: today) }
            .min { $0.dueDate < $1.dueDate }
        let card = BenefitsSummaryCard(
            title: first.benefitName,
            shortName: first.benefitShortName,
            frequency: benefitTypes[first.benefitShortName]?.frequency ?? "",
            paymentHeadline: headline(for: nextPayment),
            paymentDetail: detail(for: nextPayment, now: now),
            category: .yourBenefits
        )
        let lastDueDate = payments.map(\.dueDate).max() ?? ""
        return RankedCard(card: card,
                          isUpcoming: nextPayment != nil,
                          dueDate: nextPayment?.dueDate ?? lastDueDate)
    }

    private func headline(for payment: BenefitsPaymentsQueryResponse.Payment?) -> String {
        guard let payment else { return String(localized: .DWP.benefitCardNoUpcomingPayments) }
        guard payment.isPending else { return String(localized: .DWP.benefitCardToBeConfirmed) }
        return payment.amount.poundsAndPenceString
    }

    private func detail(for payment: BenefitsPaymentsQueryResponse.Payment?,
                        now: Date) -> String? {
        guard let payment else { return nil }
        guard payment.isPending else {
            return String(localized: .DWP.benefitCardToBeConfirmedDetail)
        }
        guard let relative = DWPDateFormatter.relativeDays(fromISODate: payment.dueDate,
                                                           now: now) else {
            return payment.translatedDueDate
        }
        return "\(payment.translatedDueDate) (\(relative))"
    }

    private static func isHistoric(_ payment: BenefitsPaymentsQueryResponse.Payment,
                                   today: String) -> Bool {
        !payment.isPending && payment.dueDate <= today
    }

    private static func displayOrder(_ lhs: RankedCard, _ rhs: RankedCard) -> Bool {
        if lhs.isUpcoming != rhs.isUpcoming { return lhs.isUpcoming }
        if lhs.dueDate != rhs.dueDate {
            return lhs.isUpcoming ? lhs.dueDate < rhs.dueDate : lhs.dueDate > rhs.dueDate
        }
        return lhs.card.shortName < rhs.card.shortName
    }

    private struct RankedCard {
        let card: BenefitsSummaryCard
        let isUpcoming: Bool
        let dueDate: String
    }
}
