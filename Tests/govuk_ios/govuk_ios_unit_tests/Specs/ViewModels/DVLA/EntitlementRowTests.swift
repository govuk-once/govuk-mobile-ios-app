import Foundation
import Testing

@testable import govuk_ios

@Suite
struct EntitlementRowTests {

    @Test
    func title_returnsLicenceCategoryDisplayName() {
        let sut = EntitlementRow(
            entitlement: .arrange(categoryCode: "B"),
            onSelect: nil
        )

        #expect(sut.title == "B")
    }

    @Test
    func title_lowercaseLicenceCategoryDisplayName_returnsExpectedValue() {
        let sut = EntitlementRow(
            entitlement: .arrange(categoryCode: "F"),
            onSelect: nil
        )

        #expect(sut.title == "f")
    }

    @Test
    func image_returnsLicenceCategoryImage() {
        let sut = EntitlementRow(
            entitlement: .arrange(categoryCode: "B"),
            onSelect: nil
        )

        #expect(sut.image == ImageResource.drivingCategoryB)
    }

    @Test
    func isCategoryExpired_withExpiredStatus_returnsTrue() {
        let sut = EntitlementRow(
            entitlement: .arrange(categoryStatus: .expired),
            onSelect: nil
        )

        #expect(sut.isCategoryExpired)
    }

    @Test
    func isCategoryExpired_withValidStatus_returnsFalse() {
        let sut = EntitlementRow(
            entitlement: .arrange(categoryStatus: .valid),
            onSelect: nil
        )

        #expect(!sut.isCategoryExpired)
    }

    @Test
    func accessibilityLabel_withExpiredStatus_returnsExpiredLabel() {
        let sut = EntitlementRow(
            entitlement: .arrange(categoryCode: "B", categoryStatus: .expired),
            onSelect: nil
        )

        let expected = String(
            localized: .DVLA.expiredEntitlementRowAccessibilityLabel(category: "B")
        )
        #expect(sut.accessibilityLabel == expected)
    }

    @Test
    func accessibilityLabel_withValidStatus_returnsStandardLabel() {
        let sut = EntitlementRow(
            entitlement: .arrange(categoryCode: "B", categoryStatus: .valid),
            onSelect: nil
        )

        let expected = String(
            localized: .DVLA.entitlementRowAccessibilityLabel(category: "B")
        )
        #expect(sut.accessibilityLabel == expected)
    }
}
