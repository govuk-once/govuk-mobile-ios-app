import Foundation
import UIKit

struct NotificationCentreDetailDeeplinkRoute: DeeplinkRoute {
    private let coordinatorBuilder: CoordinatorBuilder

    init(coordinatorBuilder: CoordinatorBuilder) {
        self.coordinatorBuilder = coordinatorBuilder
    }

    var pattern: URLPattern {
        "/notificationcentre/detail"
    }

    @MainActor
    func action(parent: BaseCoordinator, params: [String: String]) throws {
        guard let id = params["id"] else {
            throw NotificationCentreDeeplinkError.missingId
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
