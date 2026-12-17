import SwiftUI

struct EntitlementRow {
    private let entitlement: Entitlement
    private let metadata: LicenceCategoryDisplayMetadata

    var showsHighlight: Bool
    var onSelect: (() -> Void)?

    var title: String {
        metadata.displayName
    }

    var image: ImageResource? {
        metadata.image
    }

    var isCategoryExpired: Bool {
        entitlement.categoryStatus == .expired
    }

    var accessibilityLabel: String {
        if entitlement.categoryStatus == .expired {
            return String(
                localized: .DVLA.expiredEntitlementRowAccessibilityLabel(
                    category: metadata.displayName
                )
            )
        } else {
            return String(
                localized: .DVLA.entitlementRowAccessibilityLabel(
                    category: metadata.displayName
                )
            )
        }
    }

    init(entitlement: Entitlement, showsHighlight: Bool = true, onSelect: (() -> Void)?) {
        self.entitlement = entitlement
        self.metadata = .init(categoryCode: entitlement.categoryCode)
        self.showsHighlight = showsHighlight
        self.onSelect = onSelect
    }
}
