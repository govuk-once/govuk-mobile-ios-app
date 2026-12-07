import GovKit
import SwiftUI

struct BenefitsPaymentHistoryPaginationView: View {
    @ObservedObject var viewModel: BenefitsPaymentHistoryViewModel

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                previousButton
                pageItems
                nextButton
            }
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 0) {
                    pageItems
                }
                HStack(spacing: 16) {
                    previousButton
                    nextButton
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var pageItems: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.paginationItems) { item in
                switch item {
                case .page(let pageNumber):
                    pageButton(pageNumber)
                case .ellipsis:
                    Text(verbatim: "…")
                        .font(.govUK.body)
                        .frame(minWidth: 28, minHeight: 44)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    @ViewBuilder
    private func pageButton(_ pageNumber: Int) -> some View {
        if pageNumber == viewModel.currentPageNumber {
            Text("\(pageNumber)")
                .font(.govUK.bodySemibold)
                .foregroundStyle(Color(uiColor: .govUK.text.listSelected))
                .frame(minWidth: 44, minHeight: 44)
                .background(Color(uiColor: .govUK.fills.surfaceListSelected))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(viewModel.pageDescription(for: pageNumber))
                .accessibilityAddTraits(.isSelected)
        } else {
            Button {
                viewModel.goToPage(pageNumber)
            } label: {
                Text("\(pageNumber)")
                    .font(.govUK.body)
                    .underline()
                    .foregroundStyle(Color(uiColor: .govUK.text.link))
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.pageDescription(for: pageNumber))
        }
    }

    @ViewBuilder
    private var previousButton: some View {
        if viewModel.canGoToPreviousPage {
            Button(action: viewModel.goToPreviousPage) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .accessibilityHidden(true)
                    Text(viewModel.previousTitle)
                        .underline()
                }
                .stepLinkStyle()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.previousAccessibilityLabel)
        }
    }

    @ViewBuilder
    private var nextButton: some View {
        if viewModel.canGoToNextPage {
            Button(action: viewModel.goToNextPage) {
                HStack(spacing: 6) {
                    Text(viewModel.nextTitle)
                        .underline()
                    Image(systemName: "chevron.right")
                        .accessibilityHidden(true)
                }
                .stepLinkStyle()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.nextAccessibilityLabel)
        }
    }
}

private extension View {
    func stepLinkStyle() -> some View {
        font(.govUK.body)
            .foregroundStyle(Color(uiColor: .govUK.text.link))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}
