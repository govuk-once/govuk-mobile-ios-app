import Combine
import Foundation
import GovKit

final class BenefitsPaymentHistoryViewModel: ObservableObject {
    static let pageSize = 6

    @Published private(set) var currentPageIndex = 0
    private let paymentHistory: BenefitPaymentHistory
    private let pages: [[BenefitsPaymentsQueryResponse.Payment]]
    private let openURLAction: (URL) -> Void
    private let dismissAction: () -> Void

    init(paymentHistory: BenefitPaymentHistory,
         openURLAction: @escaping (URL) -> Void,
         dismissAction: @escaping () -> Void) {
        self.paymentHistory = paymentHistory
        self.pages = Self.paginate(paymentHistory.payments)
        self.openURLAction = openURLAction
        self.dismissAction = dismissAction
    }

    var title: String {
        String(localized: .DWP.paymentHistoryTitle)
    }

    var description: String {
        guard !paymentHistory.frequency.isEmpty else {
            return String(
                localized: .DWP.paymentHistoryDescriptionWithoutFrequency(
                    benefitName: paymentHistory.benefitName,
                    shortName: paymentHistory.benefitShortName
                )
            )
        }
        return String(
            localized: .DWP.paymentHistoryDescription(
                benefitName: paymentHistory.benefitName,
                shortName: paymentHistory.benefitShortName,
                frequency: paymentHistory.frequency
            )
        )
    }

    var emptyMessage: String {
        String(localized: .DWP.paymentHistoryEmpty)
    }

    var dateHeading: String {
        String(localized: .DWP.paymentHistoryDateHeading)
    }

    var amountHeading: String {
        String(localized: .DWP.paymentHistoryAmountHeading)
    }

    var previousTitle: String {
        String(localized: .DWP.paymentHistoryPrevious)
    }

    var nextTitle: String {
        String(localized: .DWP.paymentHistoryNext)
    }

    var previousAccessibilityLabel: String {
        String(localized: .DWP.paymentHistoryPreviousPage)
    }

    var nextAccessibilityLabel: String {
        String(localized: .DWP.paymentHistoryNextPage)
    }

    var hasPayments: Bool {
        !pages.isEmpty
    }

    var rows: [PaymentRow] {
        guard pages.indices.contains(currentPageIndex) else { return [] }
        return pages[currentPageIndex].enumerated().map { index, payment in
            PaymentRow(
                id: "\(currentPageIndex)-\(index)",
                date: payment.translatedDueDate,
                amount: payment.awardAmount.poundsAndPenceString
            )
        }
    }

    var showsPagination: Bool {
        pages.count > 1
    }

    var paginationItems: [PaginationItem] {
        Self.paginationItems(currentPage: currentPageNumber, pageCount: pages.count)
    }

    var currentPageNumber: Int {
        currentPageIndex + 1
    }

    var canGoToPreviousPage: Bool {
        currentPageIndex > 0
    }

    var canGoToNextPage: Bool {
        currentPageIndex < pages.count - 1
    }

    var currentPageDescription: String {
        pageDescription(for: currentPageNumber)
    }

    func pageDescription(for pageNumber: Int) -> String {
        String(
            localized: .DWP.paymentHistoryPage(
                page: pageNumber,
                pageCount: pages.count
            )
        )
    }

    @MainActor
    func goToPage(_ pageNumber: Int) {
        let index = pageNumber - 1
        guard pages.indices.contains(index) else { return }
        currentPageIndex = index
    }

    @MainActor
    func goToPreviousPage() {
        goToPage(currentPageNumber - 1)
    }

    @MainActor
    func goToNextPage() {
        goToPage(currentPageNumber + 1)
    }

    var guidanceSection: [GroupedListSection] {
        guard let url = BenefitGuidance.url(
            forBenefitShortName: paymentHistory.benefitShortName
        ) else { return [] }
        let title = String(
            localized: .DWP.paymentHistoryGuidance(
                benefitName: paymentHistory.benefitName,
                shortName: paymentHistory.benefitShortName
            )
        )
        let row = LinkRow(
            id: paymentHistory.benefitShortName,
            title: title,
            action: { [weak self] in
                self?.openURLAction(url)
            }
        )
        return [GroupedListSection(heading: nil, rows: [row], footer: nil)]
    }

    func dismiss() {
        dismissAction()
    }

    private static func paginationItems(currentPage: Int,
                                        pageCount: Int) -> [PaginationItem] {
        guard pageCount > 0 else { return [] }
        let anchors: Set<Int> = [1, currentPage - 1, currentPage, currentPage + 1, pageCount]
        let visiblePages = anchors.filter { (1...pageCount).contains($0) }.sorted()
        var items: [PaginationItem] = []
        var previousPage: Int?
        for page in visiblePages {
            if let previousPage {
                if page - previousPage == 2 {
                    items.append(.page(previousPage + 1))
                } else if page - previousPage > 2 {
                    items.append(.ellipsis(after: previousPage))
                }
            }
            items.append(.page(page))
            previousPage = page
        }
        return items
    }

    private static func paginate(
        _ payments: [BenefitsPaymentsQueryResponse.Payment]
    ) -> [[BenefitsPaymentsQueryResponse.Payment]] {
        stride(from: 0, to: payments.count, by: pageSize).map { start in
            Array(payments[start..<min(start + pageSize, payments.count)])
        }
    }

    enum PaginationItem: Hashable, Identifiable {
        case page(Int)
        case ellipsis(after: Int)

        var id: String {
            switch self {
            case .page(let number):
                return "page-\(number)"
            case .ellipsis(let after):
                return "ellipsis-\(after)"
            }
        }
    }

    struct PaymentRow: Identifiable, Equatable {
        let id: String
        let date: String
        let amount: String
    }
}
