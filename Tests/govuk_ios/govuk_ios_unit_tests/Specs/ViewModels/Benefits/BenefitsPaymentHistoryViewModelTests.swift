import Foundation
import Testing

@testable import govuk_ios
@testable import GovKit

@Suite
@MainActor
struct BenefitsPaymentHistoryViewModelTests {
    @Test
    func init_withPayments_returnsExpectedContent() {
        let sut = makeSubject(paymentCount: 2)

        #expect(sut.title == "Payment history")
        #expect(sut.description == "Your past State Pension (SP) payments. Usually every 4 weeks.")
        #expect(sut.dateHeading == "Date")
        #expect(sut.amountHeading == "Amount")
        #expect(sut.previousTitle == "Previous")
        #expect(sut.nextTitle == "Next")
        #expect(sut.previousAccessibilityLabel == "Previous page")
        #expect(sut.nextAccessibilityLabel == "Next page")
        #expect(sut.hasPayments)
        #expect(sut.showsPagination == false)
        #expect(sut.rows == [
            .init(id: "0-0", date: "Payment 1", amount: "£114.60"),
            .init(id: "0-1", date: "Payment 2", amount: "£114.60")
        ])
    }

    @Test
    func description_withoutFrequency_omitsFrequency() {
        let sut = makeSubject(paymentCount: 1, frequency: "")

        #expect(sut.description == "Your past State Pension (SP) payments.")
    }

    @Test
    func init_noPayments_returnsEmptyState() {
        let sut = makeSubject(paymentCount: 0)

        #expect(sut.hasPayments == false)
        #expect(sut.rows.isEmpty)
        #expect(sut.showsPagination == false)
        #expect(sut.paginationItems.isEmpty)
        #expect(sut.emptyMessage == "Once you start receiving this benefit, past payments will show here.")
    }

    @Test
    func init_moreThanOnePage_splitsIntoPagesOfSix() {
        let sut = makeSubject(paymentCount: 14)

        #expect(BenefitsPaymentHistoryViewModel.pageSize == 6)
        #expect(sut.showsPagination)
        #expect(sut.paginationItems == [.page(1), .page(2), .page(3)])
        #expect(sut.currentPageNumber == 1)
        #expect(sut.rows.map(\.date) == (1...6).map { "Payment \($0)" })
        #expect(sut.canGoToPreviousPage == false)
        #expect(sut.canGoToNextPage)
        #expect(sut.currentPageDescription == "Page 1 of 3")
        #expect(sut.pageDescription(for: 2) == "Page 2 of 3")
    }

    @Test(arguments: [
        (1, [1, 2, -2, 18]),
        (3, [1, 2, 3, 4, -4, 18]),
        (4, [1, 2, 3, 4, 5, -5, 18]),
        (7, [1, -1, 6, 7, 8, -8, 18]),
        (17, [1, -1, 16, 17, 18]),
        (18, [1, -1, 17, 18])
    ])
    func paginationItems_manyPages_collapsesWithEllipses(currentPage: Int,
                                                         expected: [Int]) {
        let sut = makeSubject(paymentCount: 18 * 6)

        sut.goToPage(currentPage)

        let expectedItems: [BenefitsPaymentHistoryViewModel.PaginationItem] = expected.map {
            $0 > 0 ? .page($0) : .ellipsis(after: -$0)
        }
        #expect(sut.paginationItems == expectedItems)
    }

    @Test
    func paginationItem_id_isUniquePerItem() {
        #expect(BenefitsPaymentHistoryViewModel.PaginationItem.page(2).id == "page-2")
        #expect(BenefitsPaymentHistoryViewModel.PaginationItem.ellipsis(after: 2).id == "ellipsis-2")
    }

    @Test
    func goToNextPage_movesThroughPagesUntilLast() {
        let sut = makeSubject(paymentCount: 14)

        sut.goToNextPage()
        #expect(sut.currentPageNumber == 2)
        #expect(sut.rows.map(\.date) == (7...12).map { "Payment \($0)" })
        #expect(sut.canGoToPreviousPage)
        #expect(sut.canGoToNextPage)

        sut.goToNextPage()
        #expect(sut.currentPageNumber == 3)
        #expect(sut.rows.map(\.date) == ["Payment 13", "Payment 14"])
        #expect(sut.rows.first?.id == "2-0")
        #expect(sut.canGoToNextPage == false)

        sut.goToNextPage()
        #expect(sut.currentPageNumber == 3)
    }

    @Test
    func goToPreviousPage_onFirstPage_staysOnFirstPage() {
        let sut = makeSubject(paymentCount: 14)

        sut.goToPage(3)
        sut.goToPreviousPage()
        #expect(sut.currentPageNumber == 2)

        sut.goToPreviousPage()
        sut.goToPreviousPage()
        #expect(sut.currentPageNumber == 1)
    }

    @Test(arguments: [0, 4])
    func goToPage_outOfRange_keepsCurrentPage(pageNumber: Int) {
        let sut = makeSubject(paymentCount: 14)

        sut.goToPage(pageNumber)

        #expect(sut.currentPageNumber == 1)
    }

    @Test
    func guidanceSection_knownBenefit_opensGuidanceURL() throws {
        var receivedURL: URL?
        let sut = makeSubject(paymentCount: 1, openURLAction: { receivedURL = $0 })

        let row = try #require(sut.guidanceSection.first?.rows.first as? LinkRow)
        #expect(row.title == "State Pension (SP) guidance")

        row.action()

        #expect(receivedURL == URL(string: "https://www.gov.uk/new-state-pension"))
    }

    @Test
    func guidanceSection_noGuidanceURL_isEmpty() {
        let sut = makeSubject(paymentCount: 1, shortName: "IB", guidanceURL: nil)

        #expect(sut.guidanceSection.isEmpty)
    }

    @Test
    func dismiss_callsDismissAction() {
        var dismissCalled = false
        let sut = makeSubject(paymentCount: 1, dismissAction: { dismissCalled = true })

        sut.dismiss()

        #expect(dismissCalled)
    }

    private func makeSubject(
        paymentCount: Int,
        shortName: String = "SP",
        frequency: String = "Usually every 4 weeks",
        guidanceURL: URL? = URL(string: "https://www.gov.uk/new-state-pension"),
        openURLAction: @escaping (URL) -> Void = { _ in },
        dismissAction: @escaping () -> Void = { }
    ) -> BenefitsPaymentHistoryViewModel {
        let payments = (0..<paymentCount).map {
            BenefitsPaymentsQueryResponse.Payment.arrange(
                benefitShortName: shortName,
                amount: 114.6,
                translatedDueDate: "Payment \($0 + 1)"
            )
        }
        return BenefitsPaymentHistoryViewModel(
            paymentHistory: BenefitPaymentHistory(
                benefitName: "State Pension",
                benefitShortName: shortName,
                frequency: frequency,
                guidanceURL: guidanceURL,
                payments: payments
            ),
            openURLAction: openURLAction,
            dismissAction: dismissAction
        )
    }
}
