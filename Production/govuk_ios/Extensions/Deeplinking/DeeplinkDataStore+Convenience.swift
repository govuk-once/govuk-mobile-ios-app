import Foundation
import UIKit
import GovKit

extension DeeplinkDataStore {
    static func home(coordinatorBuilder: CoordinatorBuilder,
                     analyticsService: AnalyticsServiceInterface,
                     root: UIViewController) -> DeeplinkDataStore {
        DeeplinkDataStore(
            routes: [
                HomeDeeplinkRoute(coordinatorBuilder: coordinatorBuilder),
                WebDeeplinkRoute(coordinatorBuilder: coordinatorBuilder),
                SearchDeeplinkRoute(coordinatorBuilder: coordinatorBuilder),
                EditTopicsDeeplinkRoute(coordinatorBuilder: coordinatorBuilder),
                // Must come after EditTopicsDeeplinkRoute: the first matching route wins,
                // and "/topics/:ref" also matches "/topics/edit".
                TopicDeeplinkRoute(coordinatorBuilder: coordinatorBuilder),
                RecentActivityDeeplinkRoute(coordinatorBuilder: coordinatorBuilder),
                DVLAServiceDeeplinkRoute(
                    coordinatorBuilder: coordinatorBuilder,
                    analyticsService: analyticsService
                ),
                NotificationCentreDetailDeeplinkRoute(
                    coordinatorBuilder: coordinatorBuilder
                ),
                TravelAlertsEditDeeplinkRoute(coordinatorBuilder: coordinatorBuilder)
            ],
            root: root
        )
    }

    static func settings(coordinatorBuilder: CoordinatorBuilder,
                         root: UIViewController) -> DeeplinkDataStore {
        DeeplinkDataStore(
            routes: [
                SettingsDeeplinkRoute(coordinatorBuilder: coordinatorBuilder)
            ],
            root: root
        )
    }

    static func chat(coordinatorBuilder: CoordinatorBuilder,
                     root: UIViewController) -> DeeplinkDataStore {
        DeeplinkDataStore(
            routes: [
                ChatDeeplinkRoute(coordinatorBuilder: coordinatorBuilder)
            ],
            root: root
        )
    }
}
