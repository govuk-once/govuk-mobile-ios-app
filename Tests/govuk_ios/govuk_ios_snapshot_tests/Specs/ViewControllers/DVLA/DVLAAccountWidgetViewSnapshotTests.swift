import Foundation
import XCTest
import UIKit
import GovKit

@testable import govuk_ios

@MainActor class DVLAAccountWidgetViewSnapshotTests: SnapshotTestCase {
    func test_linkAccountCard_light_rendersCorrectly() {
        let viewModel = makeUnlinkedStateViewModel()
        let view = DVLAAccountWidgetView(viewModel: viewModel)
        let hostingViewController =  HostingViewController(
            rootView: view
        )
        hostingViewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .light
        )
    }

    func test_linkAccountCard_dark_rendersCorrectly() {
        let viewModel = makeUnlinkedStateViewModel()
        let view = DVLAAccountWidgetView(viewModel: viewModel)
        let hostingViewController =  HostingViewController(
            rootView: view
        )
        hostingViewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .dark
        )
    }

    func test_accountSummaryView_light_rendersCorrectly() {
        let viewModel = makeLinkedStateViewModel()
        let view = DVLAAccountWidgetView(viewModel: viewModel)
        let hostingViewController =  HostingViewController(
            rootView: view
        )
        hostingViewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .light
        )
    }

    func test_accountSummaryView_dark_rendersCorrectly() {
        let viewModel = makeLinkedStateViewModel()
        let view = DVLAAccountWidgetView(viewModel: viewModel)
        let hostingViewController =  HostingViewController(
            rootView: view
        )
        hostingViewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .dark
        )
    }

    func test_error_light_rendersCorrectly() {
        let errorViewModel = InlineActionErrorViewModel(
            title: String(localized: .DVLA.accountWidgetErrorTitle),
            markdownBody: String(
                localized: .DVLA.accountWidgetErrorBody(
                    buttonTitle: String(localized: .DVLA.accountWidgetErrorButtonTitle),
                    url: ""
                )
            ),
            openURLAction: { _ in }
        )
        let viewModel = MockDVLAAccountWidgetViewModel(viewState: .error(errorViewModel))
        let view = DVLAAccountWidgetView(viewModel: viewModel)
        let hostingViewController =  HostingViewController(
            rootView: view
        )
        hostingViewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .light
        )
    }

    func test_error_dark_rendersCorrectly() {
        let errorViewModel = InlineActionErrorViewModel(
            title: String(localized: .DVLA.accountWidgetErrorTitle),
            markdownBody: String(
                localized: .DVLA.accountWidgetErrorBody(
                    buttonTitle: String(localized: .DVLA.accountWidgetErrorButtonTitle),
                    url: ""
                )
            ),
            openURLAction: { _ in }
        )
        let viewModel = MockDVLAAccountWidgetViewModel(viewState: .error(errorViewModel))
        let view = DVLAAccountWidgetView(viewModel: viewModel)
        let hostingViewController =  HostingViewController(
            rootView: view
        )
        hostingViewController.view.backgroundColor = .govUK.fills.surfaceBackground
        VerifySnapshotInNavigationController(
            viewController: hostingViewController,
            mode: .dark
        )
    }

    private func makeUnlinkedStateViewModel() -> MockDVLAAccountWidgetViewModel {
        let linkCardViewModel = ServiceAccountLinkCardViewModel(
            title: "Add driver and vehicles account",
            subtitle: "Your tax, MOT, penalty points",
            action: {}
        )
        return MockDVLAAccountWidgetViewModel(viewState: .unlinked(linkCard: linkCardViewModel))
    }

    private func makeLinkedStateViewModel() -> MockDVLAAccountWidgetViewModel {
        let mockVehicle = CustomerVehicles.Vehicle.arrange(
            registrationNumber: "AB12 CDE",
            make: "LAND ROVER RANGE ROVER",
            model: "SPORT 2.0 TD4 HSE DYNAMIC",
            taxedUntil: .arrange("01/12/2027"),
            motExpiryDate: .arrange("01/08/2027")
        )

        let mockVehiclesViewModel = MockVehiclesViewModel(
            viewState: .loaded(
                vehicles: [
                    VehicleSummaryViewModel(
                        vehicle: mockVehicle,
                        detailAction: {},
                        openURLAction: { _ in },
                        configService: MockAppConfigService(),
                        analyticsService: MockAnalyticsService()
                    )
                ]
            )
        )
        let mockLicenceViewModel = MockDrivingLicenceViewModel(
            viewState: .loaded(
                .init(
                    licenceSummary: DrivingLicenceSummaryViewModel(
                        drivingLicence: .arrange,
                        statusBuilder: MockLicenceStatusViewModelBuilder(),
                        openURLAction: { _, _ in },
                        menuSelectionAction: { _ in },
                        copyToClipboardAction: { _ in },
                        analyticsService: MockAnalyticsService(),
                        configService: MockAppConfigService()
                    ),
                    drivingRecord: DrivingRecordViewModel(
                        dvlaURLs: nil,
                        openURLAction: { _, _ in }
                    ),
                    categories: LicenceCategoriesSectionViewModel(
                        action: { _ in }
                    )
                )
            )
        )
        let mockVehicleCheckSectionViewModel = VehicleCheckSectionViewModel(action: { _ in })
        
        let mockAccountSummaryViewModel = MockDVLAAccountSummaryViewModel(
            vehiclesViewModel: mockVehiclesViewModel,
            licenceViewModel: mockLicenceViewModel,
            vehicleCheckSectionViewModel: mockVehicleCheckSectionViewModel
        )
        return MockDVLAAccountWidgetViewModel(
            viewState: .linked(accountSummary: mockAccountSummaryViewModel)
        )
    }
}

extension DVLAAccountWidgetActions {
    static var empty: DVLAAccountWidgetActions {
        .init(
            linkAction: {},
            vehicleDetailAction: { _ in },
            openURLAction: { _ in },
            openInAppURLAction: { _ in },
            vehicleCheckAction: {},
            categoriesAction: { _ in }
        )
    }
}
