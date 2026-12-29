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
        let next = payments
            .filter { !Self.isHistoric($0, today: today) }
            .min { $0.dueDate < $1.dueDate }
        let card = BenefitsSummaryCard(
            title: first.benefitName,
            shortName: first.benefitShortName,
            frequency: benefitTypes[first.benefitShortName]?.frequency ?? "",
            paymentHeadline: headline(for: next),
            paymentDetail: detail(for: next, now: now),
            category: .yourBenefits
        )
        let lastDueDate = payments.map(\.dueDate).max() ?? ""
        return RankedCard(card: card,
                          isUpcoming: next != nil,
                          dueDate: next?.dueDate ?? lastDueDate)
    }

    private func headline(for next: BenefitsPaymentsQueryResponse.Payment?) -> String {
        guard let next else { return String(localized: .DWP.benefitCardNoUpcomingPayments) }
        guard next.isPending else { return String(localized: .DWP.benefitCardToBeConfirmed) }
        return next.amount.poundsAndPenceString
    }

    private func detail(for next: BenefitsPaymentsQueryResponse.Payment?,
                        now: Date) -> String? {
        guard let next else { return nil }
        guard next.isPending else { return String(localized: .DWP.benefitCardToBeConfirmedDetail) }
        guard let relative = relativeText(for: next, now: now) else {
            return next.translatedDueDate
        }
        return "\(next.translatedDueDate) (\(relative))"
    }

    private func relativeText(for payment: BenefitsPaymentsQueryResponse.Payment,
                              now: Date) -> String? {
        guard let dueDate = DWPDateFormatter.date(fromISODate: payment.dueDate) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: now),
            to: calendar.startOfDay(for: dueDate)
        ).day ?? 0
        switch days {
        case ...(-2): return "\(-days) days ago"
        case -1: return "1 day ago"
        case 0: return "today"
        case 1: return "in 1 day"
        default: return "in \(days) days"
        }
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
