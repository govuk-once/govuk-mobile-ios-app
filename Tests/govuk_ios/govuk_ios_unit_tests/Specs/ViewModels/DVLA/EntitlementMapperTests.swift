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
    }

    // MARK: - Category Type Splitting

    @Test
    func map_splitsFullAndProvisionalEntitlementsCorrectly() {
        let fullCar = Entitlement.arrange(categoryCode: "B", categoryType: .full)
        let provisionalMotorcycle = Entitlement.arrange(categoryCode: "A", categoryType: .provisional)

        let result = sut.map(entitlements: [fullCar, provisionalMotorcycle])

        #expect(result.entitledToDrive == [
            EntitlementGroup(group: .cars, entitlements: [fullCar])
        ])
        #expect(result.provisionallyEntitledToDrive == [
            EntitlementGroup(group: .motorcycles, entitlements: [provisionalMotorcycle])
        ])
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

    @Test(arguments: [
        CategoryStatus.revoked,
        .revokedUntilTestPass,
        .revokedForMedicalReasons,
        .surrendered,
        .disqualified,
        .disqualifiedUntilTestPass,
        .disqualifiedUntilExtendedTestPass,
        .suspended,
        .lapsed,
        .refused,
        .refusedForMedicalReasons
    ])
    func map_withNonValidAndNonExpiredStatus_excludesFromAllGroups(status: CategoryStatus) {
        let full = Entitlement.arrange(categoryCode: "B", categoryType: .full, categoryStatus: status)
        let provisional = Entitlement.arrange(categoryCode: "A", categoryType: .provisional, categoryStatus: status)

        let result = sut.map(entitlements: [full, provisional])

        #expect(result.entitledToDrive.isEmpty)
        #expect(result.provisionallyEntitledToDrive.isEmpty)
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
        let entitlement = Entitlement.arrange(categoryCode:inputCode, categoryType: .full)

        let result = sut.map(entitlements: [entitlement])

        #expect(result.entitledToDrive == [
            EntitlementGroup(group: .otherVehicles, entitlements: [entitlement])
        ])
    }

}
