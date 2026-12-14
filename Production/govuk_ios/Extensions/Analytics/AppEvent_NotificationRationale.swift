import Foundation
import GovKit

/// The button the user tapped on the "Turn on notifications" message
enum NotificationRationaleSettingsAction: String {
    /// Opens the phone's Settings app
    case openSettings = "continue"
    case cancel
}

extension AppEvent {
    static func notificationRationaleView(origin: String) -> AppEvent {
        return .init(
            name: "notifications_rationale_view",
            params: ["origin": origin]
        )
    }

    static func notificationRationaleSettings(action: NotificationRationaleSettingsAction,
                                              origin: String) -> AppEvent {
        return .init(
            name: "notifications_rationale_settings",
            params: [
                "action": action.rawValue,
                "origin": origin
            ]
        )
    }
}
