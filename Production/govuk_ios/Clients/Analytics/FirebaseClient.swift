import Foundation

import GovKit
import Firebase
import FirebaseCore
import FirebaseAnalytics

class FirebaseClient: AnalyticsClient {
    private let firebaseApp: FirebaseAppInterface.Type
    private let firebaseAnalytics: FirebaseAnalyticsInterface.Type
    private let firebaseIDsService: FirebaseIDsServiceInterface

    init(
        firebaseApp: FirebaseAppInterface.Type,
        firebaseAnalytics: FirebaseAnalyticsInterface.Type,
        firebaseIDsService: FirebaseIDsServiceInterface
    ) {
        self.firebaseApp = firebaseApp
        self.firebaseAnalytics = firebaseAnalytics
        self.firebaseIDsService = firebaseIDsService
    }

    func launch() {
        firebaseApp.configure()
    }

    func setEnabled(enabled: Bool) {
        firebaseAnalytics.setAnalyticsCollectionEnabled(enabled)
    }

    func track(event: AppEvent) {
        let params: [String: Any] = [
            "fb_session_id": firebaseIDsService.sessionID,
            "fb_user_pseudo_id": firebaseIDsService.appInstanceID
        ]
            .compactMapValues({ $0 })
            .merging(
                event.params ?? [:],
                uniquingKeysWith: { param, _ in param }
            )
        checkFirebaseLimits(eventName: event.name, parameters: params)
        firebaseAnalytics.logEvent(
            event.name,
            parameters: params
        )
    }

    func track(screen: any TrackableScreen) {
        let params: [String: Any] = [
            AnalyticsParameterScreenName: screen.trackingName,
            AnalyticsParameterScreenClass: screen.trackingClass,
            "screen_title": screen.trackingTitle,
            "language": screen.trackingLanguage,
            "fb_session_id": firebaseIDsService.sessionID,
            "fb_user_pseudo_id": firebaseIDsService.appInstanceID
        ]
            .compactMapValues({ $0 })
            .merging(
                screen.additionalParameters,
                uniquingKeysWith: { param, _ in param }
            )
        checkFirebaseLimits(eventName: AnalyticsEventScreenView, parameters: params)
        firebaseAnalytics.logEvent(
            AnalyticsEventScreenView,
            parameters: params
        )
    }

    func set(userProperty: UserProperty) {
        firebaseAnalytics.setUserProperty(
            userProperty.value,
            forName: userProperty.key
        )
    }

    func track(error: Error) { /* Do Nothing */ }

    /// Firebase silently drops an event whose name or parameter names are too
    /// long, so stop Debug builds as soon as one is sent. Values depend on what
    /// the user typed, so long values are only logged. Does nothing outside Debug.
    private func checkFirebaseLimits(eventName: String, parameters: [String: Any]) {
        #if DEBUG
        let nameProblems = FirebaseLimits.nameProblems(
            eventName: eventName,
            parameters: parameters
        )
        if !nameProblems.isEmpty {
            assertionFailure(nameProblems.joined(separator: "\n"))
        }
        FirebaseLimits.valueProblems(parameters: parameters).forEach {
            print("Firebase analytics: \($0)")
        }
        #endif
    }
}

#if DEBUG
/// Firebase Analytics' collection limits:
/// https://support.google.com/analytics/answer/9267744
enum FirebaseLimits {
    static let maxNameLength = 40
    static let maxStringValueLength = 100

    /// Names Firebase would reject: the event name and parameter names.
    static func nameProblems(eventName: String, parameters: [String: Any]) -> [String] {
        var problems = [String]()
        if eventName.count > maxNameLength {
            problems.append(
                "Event name \"\(eventName)\" is \(eventName.count) characters " +
                "(Firebase's limit is \(maxNameLength))"
            )
        }
        for key in parameters.keys.sorted() where key.count > maxNameLength {
            problems.append(
                "Parameter name \"\(key)\" on \"\(eventName)\" is \(key.count) characters " +
                "(Firebase's limit is \(maxNameLength))"
            )
        }
        return problems
    }

    /// String values Firebase would cut short.
    static func valueProblems(parameters: [String: Any]) -> [String] {
        parameters.keys.sorted().compactMap { key in
            guard let value = parameters[key] as? String,
                  value.count > maxStringValueLength
            else { return nil }
            return "Parameter \"\(key)\" is \(value.count) characters " +
                "(Firebase's limit is \(maxStringValueLength))"
        }
    }
}
#endif

protocol FirebaseAppInterface {
    static func configure()
}

protocol FirebaseAnalyticsInterface {
    static func setAnalyticsCollectionEnabled(_ newValue: Bool)
    static func logEvent(_ eventName: String, parameters: [String: Any]?)
    static func setUserProperty(_ value: String?, forName name: String)
    static func appInstanceID() -> String?
    static func sessionID() async throws -> Int64
}

extension FirebaseApp: FirebaseAppInterface {}
extension Analytics: FirebaseAnalyticsInterface {}
