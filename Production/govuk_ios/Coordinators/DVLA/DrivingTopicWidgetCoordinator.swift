import UIKit
import SwiftUI
import GovKit

protocol TopicWidgetProvider {
    func makeWidget(for topic: DisplayableTopic) -> AnyView?
}

final class DrivingTopicWidgetCoordinator: BaseCoordinator,
                                           TopicWidgetProvider {
    private let dvlaService: DVLAServiceInterface
    private let userService: UserServiceInterface
    private let widgetViewBuilder: WidgetViewBuilder
    private let analyticsService: AnalyticsServiceInterface
    private let configService: AppConfigServiceInterface
    private let coordinatorBuilder: DVLACoordinatorBuilding &
                                    ServiceAccountCoordinatorBuilding &
                                    SafariCoordinatorBuilding
    private let urlOpener: URLOpener

    init(navigationController: UINavigationController,
         analyticsService: AnalyticsServiceInterface,
         configService: AppConfigServiceInterface,
         userService: UserServiceInterface,
         dvlaService: DVLAServiceInterface,
         coordinatorBuilder: DVLACoordinatorBuilding &
                            ServiceAccountCoordinatorBuilding &
                            SafariCoordinatorBuilding,
         widgetViewBuilder: WidgetViewBuilder,
         urlOpener: URLOpener) {
        self.dvlaService = dvlaService
        self.analyticsService = analyticsService
        self.configService = configService
        self.userService = userService
        self.coordinatorBuilder = coordinatorBuilder
        self.widgetViewBuilder = widgetViewBuilder
        self.urlOpener = urlOpener
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        /* do nothing */
    }

    func makeWidget(
        for topic: DisplayableTopic
    ) -> AnyView? {
        guard topic.ref == "driving-transport",
              configService.isFeatureEnabled(key: .dvla) else {
            return nil
        }
        let actions = DVLAAccountWidgetActions(
            linkAction: startLinkAccount,
            vehicleDetailAction: { [weak self] vehicleID in
                self?.startVehicleDetail(vehicleID)
            },
            openURLAction: { [weak self] url in
                self?.urlOpener.openIfPossible(url)
            },
            openInAppURLAction: { [weak self] url in
                self?.presentWebView(url: url)
            },
            vehicleCheckAction: { [weak self] in
                self?.startVehicleCheck()
            },
            categoriesAction: { [weak self] entitlements in
                self?.startLicenceCategories(entitlements: entitlements)
            }
        )
        return widgetViewBuilder.dvlaAccountWidget(
            analyticsService: analyticsService,
            userService: userService,
            dvlaService: dvlaService,
            configService: configService,
            actions: actions
        )
    }

    private func startVehicleDetail(_ vehicleId: Int) {
        let coordinator = coordinatorBuilder.vehicleDetail(
            navigationController: root,
            vehicleId: vehicleId
        )
        start(coordinator)
    }

    private func startVehicleCheck() {
        let navigationController = UINavigationController()
        navigationController.modalPresentationStyle = .overCurrentContext

        let coordinator = coordinatorBuilder.vehicleCheck(
            navigationController: navigationController
        )
        present(coordinator)
    }

    private func startLinkAccount() {
        let navigationController = BaseNavigationController()
        navigationController.modalPresentationStyle = .fullScreen
        let coordinator = coordinatorBuilder.serviceAccountLink(
            navigationController: navigationController,
            accountType: .dvla,
            completion: { _ in
                print("service account linking dismissed")
            }
        )
        present(coordinator)
    }

    private func startLicenceCategories(entitlements: [Entitlement]) {
        let coordinator = coordinatorBuilder.licenceCategories(
            navigationController: root,
            entitlements: entitlements
        )
        start(coordinator)
    }

    private func presentWebView(url: URL) {
        let coordinator = coordinatorBuilder.safari(
            navigationController: root,
            url: url,
            fullScreen: true
        )
        start(coordinator, url: url)
    }
}
