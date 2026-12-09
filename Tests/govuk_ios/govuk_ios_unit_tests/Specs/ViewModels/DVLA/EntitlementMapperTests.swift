import Foundation
import Testing

@testable import govuk_ios

@Suite
struct EntitlementMapperTests {

    private let sut = EntitlementMapper()

    // MARK: - Empty States

    @Test
    func map_withEmptyEntitlements_returnsEmptyCollections() {
        let result = sut.map(entitlements: [])

        #expect(result.entitledToDrive.isEmpty)
        #expect(result.provisionallyEntitledToDrive.isEmpty)
        #expect(result.expired.isEmpty)
    }

    // MARK: - Category Type Splitting

    @Test
    func map_splitsFullAndProvisionalEntitlementsCorrectly() {
        let fullB = Entitlement.arrange(
            categoryCode: "B",
            categoryType: .full,
            categoryStatus: .valid
        )
        let provisionalA = Entitlement.arrange(
            categoryCode: "A",
            categoryType: .provisional,
            categoryStatus: .valid
        )

        let result = sut.map(entitlements: [fullB, provisionalA])

        #expect(result.entitledToDrive == [
            EntitlementGroup(group: .cars, entitlements: [fullB])
        ])
        #expect(result.provisionallyEntitledToDrive == [
            EntitlementGroup(group: .motorcycles, entitlements: [provisionalA])
        ])
    }

    @Test
    func map_groupsExpiredEntitlements() {
        let validB = Entitlement.arrange(
            categoryCode: "B",
            categoryType: .full,
            categoryStatus: .valid
        )
        let expiredC1 = Entitlement.arrange(
            categoryCode: "C1",
            categoryType: .full,
            categoryStatus: .expired
        )
        let expiredD1 = Entitlement.arrange(
            categoryCode: "D1",
            categoryType: .provisional,
            categoryStatus: .expired
        )
        let result = sut.map(
            entitlements: [
                validB,
                expiredD1,
                expiredC1
            ]
        )

        let expectedEntitledToDrive = [
            EntitlementGroup(group: .cars, entitlements: [validB])
        ]
        let expectedExpired = [
            EntitlementGroup(group: .mediumSizedVehicles, entitlements: [expiredC1]),
            EntitlementGroup(group: .minibuses, entitlements: [expiredD1])
        ]
        #expect(result.entitledToDrive == expectedEntitledToDrive)
        #expect(result.expired == expectedExpired)
        #expect(result.provisionallyEntitledToDrive.isEmpty)
    }

    @Test
    func map_excludesNonValidAndNonExpiredEntitlements() {
        let validB = Entitlement.arrange(
            categoryCode: "B",
            categoryType: .full,
            categoryStatus: .valid
        )
        let revokedC1 = Entitlement.arrange(
            categoryCode: "C1",
            categoryType: .full,
            categoryStatus: .revoked
        )
        let disqualifiedD1 = Entitlement.arrange(
            categoryCode: "D1",
            categoryType: .full,
            categoryStatus: .disqualified
        )
        let refusedA = Entitlement.arrange(
            categoryCode: "A",
            categoryType: .provisional,
            categoryStatus: .refused
        )

        let result = sut.map(
            entitlements: [
                validB,
                revokedC1,
                disqualifiedD1,
                refusedA
            ]
        )

        let expected = [
            EntitlementGroup(group: .cars, entitlements: [validB])
        ]
        #expect(result.entitledToDrive == expected)
        #expect(result.provisionallyEntitledToDrive.isEmpty)
        #expect(result.expired.isEmpty)
    }

    // MARK: - Ordering (GOVUKAPP-4152)

    @Test
    func map_ordersGroupsAccordingToCatalogSpecificationRegardlessOfInputOrder() {
        let entitlements = [
            Entitlement.arrange(categoryCode: "n", categoryType: .full),
            .arrange(categoryCode: "D", categoryType: .full),
            .arrange(categoryCode: "D1", categoryType: .full),
            .arrange(categoryCode: "C", categoryType: .full),
            .arrange(categoryCode: "C1", categoryType: .full),
            .arrange(categoryCode: "B", categoryType: .full),
            .arrange(categoryCode: "B1", categoryType: .full),
            .arrange(categoryCode: "A", categoryType: .full),
            .arrange(categoryCode: "AM", categoryType: .full)
        ]

        let result = sut.map(entitlements: entitlements)
        let groups = result.entitledToDrive.map(\.group)

        #expect(groups == [
            .mopeds,
            .motorcycles,
            .lightVehicles,
            .cars,
            .mediumSizedVehicles,
            .largeVehicles,
            .minibuses,
            .buses,
            .otherVehicles
        ])
    }

    @Test
    func map_ordersCodesWithinGroupAccordingToCatalogOrder() {
        let be = Entitlement.arrange(categoryCode: "BE", categoryType: .full)
        let b = Entitlement.arrange(categoryCode: "B", categoryType: .full)

        let result = sut.map(entitlements: [be, b])
        let carGroup = result.entitledToDrive.first

        #expect(carGroup?.group == .cars)
        #expect(carGroup?.entitlements == [b, be])
    }

    @Test
    func map_omitsGroupsWhenNoMatchingEntitlementsAreHeld() {
        let b = Entitlement.arrange(categoryCode: "B", categoryType: .full)

        let result = sut.map(entitlements: [b])

        #expect(result.entitledToDrive.count == 1)
        #expect(result.entitledToDrive.first?.group == .cars)
        #expect(result.entitledToDrive.first?.id == .cars)
    }

    @Test
    func map_omitsUnrecognisedCategoryCodes() {
        let known = Entitlement.arrange(categoryCode: "B", categoryType: .full)
        let unknown = Entitlement.arrange(categoryCode: "Z99", categoryType: .full)

        let result = sut.map(entitlements: [known, unknown])

        #expect(result.entitledToDrive == [
            EntitlementGroup(group: .cars, entitlements: [known])
        ])
    }

    @Test
    func map_withExpiredFullAndProvisionalOfSameCategoryCode_includesBothInExpiredGroup() {
        let firstB = Entitlement.arrange(categoryCode: "B", categoryType: .full, categoryStatus: .expired)
        let secondB = Entitlement.arrange(categoryCode: "B", categoryType: .provisional, categoryStatus: .expired)
        let result = sut.map(entitlements: [firstB, secondB])
        #expect(result.expired == [
            EntitlementGroup(group: .cars, entitlements: [firstB, secondB])
        ])
    }

    // MARK: - Case Insensitivity

    @Test
    func map_categoryCodeMatchingIsCaseInsensitive() {
        let lowercaseB = Entitlement.arrange(categoryCode: "b", categoryType: .full)
        let lowercaseAM = Entitlement.arrange(categoryCode: "am", categoryType: .full)

        let result = sut.map(entitlements: [lowercaseB, lowercaseAM])

        #expect(result.entitledToDrive == [
            EntitlementGroup(group: .mopeds, entitlements: [lowercaseAM]),
            EntitlementGroup(group: .cars, entitlements: [lowercaseB])
        ])
    }

    @Test(arguments: ["F", "f", "K", "k", "L", "l", "N", "n"])
    func map_forLowercaseCatalogCategories_matchesRegardlessOfInputCasing(inputCode: String) {
        let entitlement = Entitlement.arrange(categoryCode: inputCode, categoryType: .full)

        let result = sut.map(entitlements: [entitlement])

        #expect(result.entitledToDrive == [
            EntitlementGroup(group: .otherVehicles, entitlements: [entitlement])
        ])
    }

}
