import UIKit
import Foundation
import FactoryKit

@testable import govuk_ios

final class MockDVLACoordinatorBuilder: DVLACoordinatorBuilding, ServiceAccountCoordinatorBuilding, SafariCoordinatorBuilding {
    var _stubbedVehicleDetailCoordinator: BaseCoordinator?
    var _receivedVehicleDetailNavigationController: UINavigationController?
    var _receivedVehicleDetailId: Int?

    func vehicleCheck(navigationController: UINavigationController) -> BaseCoordinator {
        MockBaseCoordinator()
    }

    func vehicleDetail(navigationController: UINavigationController, vehicleId: Int) -> BaseCoordinator {
        _receivedVehicleDetailNavigationController = navigationController
        _receivedVehicleDetailId = vehicleId
        return _stubbedVehicleDetailCoordinator ?? MockBaseCoordinator()
    }

    var _stubbedServiceAccountLinkCoordinator: MockBaseCoordinator?
    var _receivedServiceAccountLinkCompletion: ((Bool) -> Void)?
    func serviceAccountLink(navigationController: UINavigationController,
                                     accountType: ServiceAccountType,
                                     completion: @escaping (Bool) -> Void) -> BaseCoordinator {
        _receivedServiceAccountLinkCompletion = completion
        return _stubbedServiceAccountLinkCoordinator ?? MockBaseCoordinator()
    }

    var _stubbedServiceAccountUnlinkCoordinator: MockBaseCoordinator?
    func serviceAccountUnlink(navigationController: UINavigationController,
                                       accountType: ServiceAccountType,
                                       completion: @escaping () -> Void) -> BaseCoordinator {
          return _stubbedServiceAccountUnlinkCoordinator ?? MockBaseCoordinator()
    }

    var _stubbedLicenceCategoriesCoordinator: MockBaseCoordinator?
    var _receivedLicenceCategoriesEntitlements: [Entitlement]?
    func licenceCategories(navigationController: UINavigationController,
                                      entitlements: [Entitlement]) -> BaseCoordinator {
        _receivedLicenceCategoriesEntitlements = entitlements
        return _stubbedLicenceCategoriesCoordinator ?? MockBaseCoordinator()
    }

    var _stubbedSafariCoordinator: MockBaseCoordinator?
    var _receivedSafariURL: URL?
    var _receivedSafariFullScreen: Bool?
    func safari(navigationController: UINavigationController,
                url: URL,
                fullScreen: Bool) -> BaseCoordinator {
        _receivedSafariURL = url
        _receivedSafariFullScreen = fullScreen
        return _stubbedSafariCoordinator ?? MockBaseCoordinator()
    }
}
