import Foundation
import Testing

@testable import govuk_ios

@Suite
struct BenefitsSummaryCardFormatterTests {
    private static let now = DWPDateFormatter.date(fromISODate: "2026-12-21")!
        .addingTimeInterval(12 * 60 * 60)
    private let sut = BenefitsSummaryCardFormatter()

    @Test
    func makeCards_futurePayment_showsToBeConfirmed() throws {
        let cards = sut.makeCards(
            from: [
                .arrange(amount: 778.4, dueDate: "2026-12-28", translatedDueDate: "28 December 2026"),
                .arrange(dueDate: "2026-12-14", translatedDueDate: "14 December 2026")
            ],
            benefitTypes: ["SP": .arrange()],
            now: Self.now
        )

        let card = try #require(cards.first)
        #expect(cards.count == 1)
        #expect(card.title == "State Pension")
        #expect(card.frequency == "Usually every 4 weeks")
        #expect(card.paymentHeadline == "To be confirmed")
        #expect(card.paymentDetail == "Your amount will show 3 working days before payment.")
        #expect(card.category == .yourBenefits)
    }

    @Test
    func makeCards_pendingPaymentOnly_showsAmountAndDate() throws {
        let cards = sut.makeCards(
            from: [.arrange(amount: 965.2, status: "PEN", dueDate: "2027-01-04",
                            translatedDueDate: "4 January 2027")],
            benefitTypes: [:],
            now: Self.now
        )

        let card = try #require(cards.first)
        #expect(card.paymentHeadline == "£965.20")
        #expect(card.paymentDetail == "4 January 2027 (in 14 days)")
        #expect(card.frequency == "")
    }

    @Test
    func makeCards_pendingBeforeFuture_showsSoonestUpcomingPayment() {
        let cards = sut.makeCards(
            from: [
                .arrange(dueDate: "2027-01-10", translatedDueDate: "10 January 2027"),
                .arrange(status: "PEN", dueDate: "2027-01-04", translatedDueDate: "4 January 2027")
            ],
            benefitTypes: [:],
            now: Self.now
        )

        #expect(cards.first?.paymentDetail == "4 January 2027 (in 14 days)")
    }

    @Test
    func makeCards_futureBeforePending_showsToBeConfirmed() {
        let cards = sut.makeCards(
            from: [
                .arrange(dueDate: "2026-12-31", translatedDueDate: "31 December 2026"),
                .arrange(status: "PEN", dueDate: "2027-01-04", translatedDueDate: "4 January 2027")
            ],
            benefitTypes: [:],
            now: Self.now
        )

        #expect(cards.first?.paymentHeadline == "To be confirmed")
    }

    @Test
    func makeCards_historicOnly_showsNoUpcomingPayments() {
        let cards = sut.makeCards(
            from: [
                .arrange(dueDate: "2026-11-14", translatedDueDate: "14 November 2026"),
                .arrange(dueDate: "2026-12-14", translatedDueDate: "14 December 2026")
            ],
            benefitTypes: [:],
            now: Self.now
        )

        #expect(cards.first?.paymentHeadline == "No upcoming payments")
        #expect(cards.first?.paymentDetail == nil)
    }

    @Test
    func makeCards_issuedPaymentDueToday_isHistoric() {
        let cards = sut.makeCards(
            from: [.arrange(dueDate: "2026-12-21", translatedDueDate: "21 December 2026")],
            benefitTypes: [:],
            now: Self.now
        )

        #expect(cards.first?.paymentHeadline == "No upcoming payments")
    }

    @Test
    func makeCards_multipleBenefits_upcomingSoonestFirstThenMostRecentHistoric() {
        let cards = sut.makeCards(
            from: [
                .arrange(benefitShortName: "AA", dueDate: "2026-09-11"),
                .arrange(benefitShortName: "PIP", dueDate: "2026-12-31"),
                .arrange(benefitShortName: "CA", dueDate: "2026-11-15"),
                .arrange(benefitShortName: "SP", status: "PEN", dueDate: "2026-12-24"),
                .arrange(benefitShortName: "ESA", dueDate: "2026-11-15")
            ],
            benefitTypes: [:],
            now: Self.now
        )

        #expect(cards.map(\.shortName) == ["SP", "PIP", "CA", "ESA", "AA"])
    }

    @Test(arguments: [
        ("2026-12-21", "21 December 2026 (today)"),
        ("2026-12-22", "22 December 2026 (in 1 day)"),
        ("2026-12-20", "20 December 2026 (1 day ago)"),
        ("2026-12-14", "14 December 2026 (7 days ago)")
    ])
    func makeCards_pendingRelativeText(dueDate: String, expected: String) {
        let cards = sut.makeCards(
            from: [.arrange(status: "PEN", dueDate: dueDate,
                            translatedDueDate: DWPDateFormatter.displayDate(fromISODate: dueDate))],
            benefitTypes: [:],
            now: Self.now
        )

        #expect(cards.first?.paymentDetail == expected)
    }

    @Test
    func makeCards_pendingUnparseableDate_omitsRelativeText() {
        let cards = sut.makeCards(
            from: [.arrange(status: "PEN", dueDate: "not-a-date", translatedDueDate: "not-a-date")],
            benefitTypes: [:],
            now: Self.now
        )

        #expect(cards.first?.paymentDetail == "not-a-date")
    }

    @Test
    func makeCards_noPayments_returnsNoCards() {
        #expect(sut.makeCards(from: [], benefitTypes: [:], now: Self.now).isEmpty)
    }

    @Test
    func historicPayments_excludesPendingAndFutureAndSortsMostRecentFirst() {
        let payments = sut.historicPayments(
            from: [
                .arrange(dueDate: "2026-11-14"),
                .arrange(dueDate: "2026-12-28"),
                .arrange(status: "PEN", dueDate: "2026-12-01"),
                .arrange(dueDate: "2026-12-14")
            ],
            now: Self.now
        )

        #expect(payments.map(\.dueDate) == ["2026-12-14", "2026-11-14"])
    }
}
