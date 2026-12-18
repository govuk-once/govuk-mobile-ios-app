import SwiftUI

struct EntitlementRowView: View {
    private let viewModel: EntitlementRow

    init(viewModel: EntitlementRow) {
        self.viewModel = viewModel
    }

    var body: some View {
        Group {
            if let onSelect = viewModel.onSelect {
                Button(action: onSelect) {
                    EntitlementRowContentView(viewModel: viewModel)
                }
                .buttonStyle(RowHighlightButtonStyle(showsHighlight: viewModel.showsHighlight))
            } else {
                EntitlementRowContentView(viewModel: viewModel)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(viewModel.accessibilityLabel)
    }
}
