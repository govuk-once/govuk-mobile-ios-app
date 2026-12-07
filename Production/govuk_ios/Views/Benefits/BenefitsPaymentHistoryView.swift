import GovKit
import GovKitUI
import SwiftUI

struct BenefitsPaymentHistoryView: View {
    @StateObject private var viewModel: BenefitsPaymentHistoryViewModel
    private let accessibilityAnnouncer: AccessibilityAnnouncerServiceInterface
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let tableID = "paymentHistoryTable"

    init(viewModel: BenefitsPaymentHistoryViewModel,
         accessibilityAnnouncer: AccessibilityAnnouncerServiceInterface) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.accessibilityAnnouncer = accessibilityAnnouncer
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(viewModel.title)
                        .font(.govUK.largeTitleBold)
                        .accessibilityAddTraits(.isHeader)
                    Text(viewModel.description)
                        .font(.govUK.title3)
                        .padding(.top, 16)
                    paymentsContent
                    GroupedList(
                        content: viewModel.guidanceSection,
                        sectionBackgroundColor: .govUK.fills.surfaceListAlt
                    )
                    .padding(.top, 16)
                }
                .foregroundStyle(Color(uiColor: .govUK.text.primary))
                .transaction { $0.animation = nil }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .onChange(of: viewModel.currentPageIndex) { _ in
                proxy.scrollTo(tableID, anchor: .top)
                accessibilityAnnouncer.announce(viewModel.currentPageDescription)
            }
        }
        .background(Color(uiColor: .govUK.fills.surfaceFullscreen).ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                closeButton
            }
        }
    }

    @ViewBuilder
    private var paymentsContent: some View {
        if viewModel.hasPayments {
            paymentsTable
                .id(tableID)
                .padding(.top, 44)
            if viewModel.showsPagination {
                BenefitsPaymentHistoryPaginationView(viewModel: viewModel)
                    .padding(.top, 16)
            }
        } else {
            Text(viewModel.emptyMessage)
                .font(.govUK.title3)
                .padding(.top, 16)
                .padding(.bottom, 36)
        }
    }

    private var paymentsTable: some View {
        VStack(spacing: 0) {
            tableRow(
                date: viewModel.dateHeading,
                amount: viewModel.amountHeading,
                font: .govUK.bodySemibold,
                isHeader: true
            )
            ForEach(viewModel.rows) { row in
                tableRow(
                    date: row.date,
                    amount: row.amount,
                    font: .govUK.body,
                    isHeader: false
                )
            }
        }
    }

    private func tableRow(date: String,
                          amount: String,
                          font: Font,
                          isHeader: Bool) -> some View {
        VStack(spacing: 0) {
            rowLayout {
                Text(date)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(amount)
            }
            .font(font)
            .padding(.vertical, 16)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(isHeader ? .isHeader : [])
            Divider()
                .overlay(Color(uiColor: .govUK.strokes.listDivider))
        }
    }

    private var rowLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
        : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 16))
    }

    private var closeButton: some View {
        Button(action: viewModel.dismiss) {
            Image(systemName: "xmark")
                .applyStyle { view in
                    if #available(iOS 26.0, *) {
                        view
                    } else {
                        view
                            .foregroundStyle(Color(UIColor.govUK.text.header))
                            .font(.system(size: 19, weight: .medium))
                    }
                }
        }
        .accessibilityLabel(String.common.localized("close"))
    }
}
