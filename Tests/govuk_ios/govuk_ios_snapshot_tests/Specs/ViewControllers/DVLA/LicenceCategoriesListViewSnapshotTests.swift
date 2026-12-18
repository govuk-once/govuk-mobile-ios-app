import Foundation
import XCTest
import UIKit
import GovKit

@testable import govuk_ios

@MainActor
class LicenceCategoriesListViewSnapshotTests: SnapshotTestCase {

    // MARK: - Full list (both sections + links)

    func test_fullList_light_rendersCorrectly() {
        let hostingViewController = HostingViewController(rootView: LicenceCategoriesView(viewModel: .mixedCategories))
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .light,
            prefersLargeTitles: true
        )
    }

    func test_fullList_dark_rendersCorrectly() {
        let hostingViewController = HostingViewController(rootView: LicenceCategoriesView(viewModel: .mixedCategories))
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .dark,
            prefersLargeTitles: true
        )
    }

    // MARK: - Only "you can drive" section (exercises provisional empty guard)

    func test_entitledOnlySection_light_rendersCorrectly() {
        let viewModel = LicenceCategoriesViewModel(
            entitledToDrive: [
                EntitlementGroup(group: .cars, entitlements: [
                    .arrange(categoryCode: "B"),
                    .arrange(categoryCode: "BE")
                ])
            ],
            provisionallyEntitledToDrive: [],
            actions: .empty,
            links: [
                CategoryLink(text: "Check penalty points", url: URL(string: "https://www.gov.uk/penalty-points-endorsements")!)
            ],
            analyticsService: MockAnalyticsService()
        )
        let hostingViewController = HostingViewController(rootView: LicenceCategoriesView(viewModel: viewModel))
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .light,
            prefersLargeTitles: true
        )
    }

    // MARK: - Non-tappable rows (exercises EntitlementRowView without button, RowHighlightButtonStyle showsHighlight:false)

    func test_nonTappableRows_light_rendersCorrectly() {
        let viewModel = LicenceCategoriesViewModel(
            entitledToDrive: [
                EntitlementGroup(group: .cars, entitlements: [.arrange(categoryCode: "B")])
            ],
            provisionallyEntitledToDrive: [],
            showsRowHighlight: false,
            actions: .empty,
            links: [],
            analyticsService: MockAnalyticsService()
        )
        let hostingViewController = HostingViewController(rootView: LicenceCategoriesView(viewModel: viewModel))
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .light,
            prefersLargeTitles: true
        )
    }

    func test_expiredCategories_light_rendersCorrectly() {
        let viewModel = LicenceCategoriesViewModel.someExpiredCategories
        let view = LicenceCategoriesView(viewModel: viewModel)
        let viewController = HostingViewController(rootView: view)
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .light
        )
    }

    func test_expiredCategories_dark_rendersCorrectly() {
        let viewModel = LicenceCategoriesViewModel.someExpiredCategories
        let view = LicenceCategoriesView(viewModel: viewModel)
        let viewController = HostingViewController(rootView: view)
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .dark
        )
    }

    func test_emptyView_light_rendersCorrectly() {
        let viewModel = LicenceCategoriesViewModel.withoutCategories
        let view = LicenceCategoriesView(viewModel: viewModel)
        let viewController = HostingViewController(rootView: view)
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .light
        )
    }

    func test_emptyView_dark_rendersCorrectly() {
        let viewModel = LicenceCategoriesViewModel.withoutCategories
        let view = LicenceCategoriesView(viewModel: viewModel)
        let viewController = HostingViewController(rootView: view)
        VerifySnapshotInNavigationController(
            viewController: viewController,
            mode: .dark
        )
    }
}

// MARK: - Helpers

extension LicenceCategoriesViewModel {
    static var mixedCategories: LicenceCategoriesViewModel {
        .init(
            entitledToDrive: [
                EntitlementGroup(group: .cars, entitlements: [
                    .arrange(categoryCode: "B"),
                    .arrange(categoryCode: "BE")
                ]),
                EntitlementGroup(group: .otherVehicles, entitlements: [
                    .arrange(categoryCode: "l")
                ])
            ],
            provisionallyEntitledToDrive: [
                EntitlementGroup(group: .motorcycles, entitlements: [
                    .arrange(categoryCode: "A", categoryType: .provisional)
                ])
            ],
            actions: .empty,
            links: [
                CategoryLink(
                    text: "Check penalty points",
                    url: URL(string: "https://www.gov.uk/penalty-points-endorsements")!
                ),
                CategoryLink(
                    text: "Driving theory test",
                    url: URL(string: "https://www.gov.uk/theory-test")!
                )
            ],
            analyticsService: MockAnalyticsService()
        )
    }

    static var someExpiredCategories: LicenceCategoriesViewModel {
        .init(
            entitledToDrive: [
                EntitlementGroup(group: .cars, entitlements: [
                    .arrange(categoryCode: "B"),
                    .arrange(categoryCode: "BE", categoryStatus: .expired)
                ]),
            ],
            provisionallyEntitledToDrive: [
                EntitlementGroup(group: .motorcycles, entitlements: [
                    .arrange(categoryCode: "A", categoryType: .provisional, categoryStatus: .expired)
                ])
            ],
            actions: .empty,
            links: [
                CategoryLink(
                    text: "Check penalty points",
                    url: URL(string: "https://www.gov.uk/penalty-points-endorsements")!
                ),
                CategoryLink(
                    text: "Driving theory test",
                    url: URL(string: "https://www.gov.uk/theory-test")!
                )
            ],
            analyticsService: MockAnalyticsService()
        )
    }

    static var withoutCategories: LicenceCategoriesViewModel {
        .init(
            entitledToDrive: [],
            provisionallyEntitledToDrive: [],
            actions: .empty,
            links: [
                CategoryLink(
                    text: "Check penalty points",
                    url: URL(string: "https://www.gov.uk/penalty-points-endorsements")!
                )
            ],
            analyticsService: MockAnalyticsService()
        )
    }
}

extension CategoriesActions {
    static var empty: CategoriesActions {
        .init(
            didSelectAction: { _ in },
            openURLAction: { _ in },
            dismissAction: {}
        )
    }
}
