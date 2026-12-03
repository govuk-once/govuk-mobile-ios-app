import Foundation
import UIKit

import GovKit

struct NotificationCentreDetailDeeplinkRoute: DeeplinkRoute {
    private let coordinatorBuilder: CoordinatorBuilder
    private let analyticsService: AnalyticsServiceInterface

    init(coordinatorBuilder: CoordinatorBuilder,
         analyticsService: AnalyticsServiceInterface) {
        self.coordinatorBuilder = coordinatorBuilder
        self.analyticsService = analyticsService
    }

    var pattern: URLPattern {
        "/notificationcentre/detail"
    }

    @MainActor
    func action(parent: BaseCoordinator, params: [String: String]) {
        guard let id = params["id"] else {
            analyticsService.track(error: NotificationCentreDeeplinkError.missingId)
            parent.root.present(UIAlertController.deeplinkNotFoundAlert, animated: true)
            return
        }

        guard let coordinator = coordinatorBuilder
            .notificationCentre(navigationController: parent.root)
                as? NotificationCentreCoordinator else { return }

        parent.root.popToRootViewController(animated: false)
        coordinator.showDetail(for: id)
    }

    enum NotificationCentreDeeplinkError: LocalizedError {
        case missingId

        var errorDescription: String? {
            "NotificationCentre deeplink missing required id parameter"
        }
    }
}
