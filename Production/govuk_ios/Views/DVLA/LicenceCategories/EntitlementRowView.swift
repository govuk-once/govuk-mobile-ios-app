import SwiftUI

struct EntitlementRowView: View {
    let entitlement: Entitlement
    var showsHighlight: Bool = true
    var onSelect: (() -> Void)?

    private var metadata: LicenceCategoryDisplayMetadata {
        LicenceCategoryDisplayMetadata(categoryCode: entitlement.categoryCode)
    }

    var body: some View {
        Group {
            if let onSelect {
                Button(action: onSelect) {
                    EntitlementRowContentView(entitlement: entitlement)
                }
                .buttonStyle(RowHighlightButtonStyle(showsHighlight: showsHighlight))
            } else {
                EntitlementRowContentView(entitlement: entitlement)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Category \(metadata.displayName)")
    }
}
