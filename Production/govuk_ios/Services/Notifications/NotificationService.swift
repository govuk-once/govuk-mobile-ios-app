import Foundation
import UIKit
import UserNotifications

import OneSignalFramework

protocol NotificationServiceInterface {
    func appDidFinishLaunching(launchOptions: [UIApplication.LaunchOptionsKey: Any]?)
    func requestPermissions(completion: ((Bool) -> Void)?)
    func addClickListener(onClickAction: @escaping (URL) -> Void)
    func acceptConsent()
    func rejectConsent()
    func toggleHasGivenConsent()
    var shouldRequestPermission: Bool { get async }
    var permissionState: NotificationPermissionState { get async }
    var isFeatureEnabled: Bool { get }
    func fetchConsentAlignment() async -> NotificationConsentResult
    func register(pushId: String)
    func unregisterPushId()
    var hasGivenConsent: Bool { get }
    func addConsentChangedListener(action: @escaping (Bool) -> Void)
}

extension NotificationServiceInterface {
    var needsTravelAlertsPermissionFlow: Bool {
        get async {
            let isConsented = hasGivenConsent
            let isAuthorized = await permissionState == .authorized
            return !(isConsented && isAuthorized)
        }
    }
}

class NotificationService: NSObject,
                           NotificationServiceInterface,
                           OSNotificationClickListener {
    private var environmentService: AppEnvironmentServiceInterface
    private let notificationCenter: UserNotificationCenterInterface
    private let configService: AppConfigServiceInterface
    private let userDefaultsService: UserDefaultsServiceInterface
    private let oneSignalServiceClient: OneSignalServiceClient.Type
    private let notificationCentreService: () -> NotificationCentreServiceInterface
    private var onConsentChangedAction: ((Bool) -> Void)?
    var onClickAction: ((URL) -> Void)?

    init(environmentService: AppEnvironmentServiceInterface,
         notificationCenter: UserNotificationCenterInterface,
         configService: AppConfigServiceInterface,
         userDefaultsService: UserDefaultsServiceInterface,
         oneSignalServiceClient: OneSignalServiceClient.Type,
         notificationCentreService: @escaping () -> NotificationCentreServiceInterface) {
        self.environmentService = environmentService
        self.notificationCenter = notificationCenter
        self.configService = configService
        self.userDefaultsService = userDefaultsService
        self.oneSignalServiceClient = oneSignalServiceClient
        self.notificationCentreService = notificationCentreService
    }

    func appDidFinishLaunching(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        oneSignalServiceClient.setConsentRequired(true)
        oneSignalServiceClient.initialize(
            appId: environmentService.oneSignalAppId,
            launchOptions: launchOptions
        )
        if hasGivenConsent {
            oneSignalServiceClient.setConsentGiven(true)
        }
    }

    var permissionState: NotificationPermissionState {
        get async {
            let localStatus = await notificationCenter.authorizationStatus
            switch localStatus {
            case .authorized:
                return .authorized
            case .denied:
                return .denied
            case .notDetermined, .ephemeral, .provisional:
                return .notDetermined
            @unknown default:
                return .notDetermined
            }
        }
    }

    var shouldRequestPermission: Bool {
        get async {
            let switches = (
                isFeatureEnabled,
                await permissionState == .notDetermined
            )
            return switches.0 && switches.1
        }
    }

    var isFeatureEnabled: Bool {
        configService.isFeatureEnabled(key: .notifications)
    }

    var hasGivenConsent: Bool {
        userDefaultsService.bool(forKey: .notificationsConsentGranted)
    }

    func acceptConsent() {
        updateConsent(given: true)
    }

    func rejectConsent() {
        updateConsent(given: false)
    }

    func toggleHasGivenConsent() {
        var permission = hasGivenConsent
        permission.toggle()
        updateConsent(given: permission)
    }

    private func updateConsent(given: Bool) {
        let previousConsent = userDefaultsService.bool(forKey: .notificationsConsentGranted)
        userDefaultsService.set(bool: given, forKey: .notificationsConsentGranted)
        oneSignalServiceClient.setConsentGiven(given)
        if previousConsent != given {
            onConsentChangedAction?(given)
        }
    }

    func requestPermissions(completion: ((Bool) -> Void)?) {
        updateConsent(given: true)
        oneSignalServiceClient.Notifications.requestPermission({ [weak self] accepted in
            self?.updateConsent(given: accepted)
            completion?(accepted)
        }, fallbackToSettings: false)
    }

    func addClickListener(onClickAction: @escaping (URL) -> Void) {
        oneSignalServiceClient.Notifications.addClickListener(self)
        self.onClickAction = onClickAction
    }

    func addConsentChangedListener(action: @escaping (Bool) -> Void) {
        self.onConsentChangedAction = action
    }

    func onClick(event: OSNotificationClickEvent) {
        handleAdditionalData(event.notification.additionalData)
    }

    func handleAdditionalData(_ additionalData: [AnyHashable: Any]?) {
        guard let additionalData,
              let deeplinkStr = additionalData["deeplink"] as? String,
              !deeplinkStr.isEmpty,
              let components = URLComponents(string: deeplinkStr),
              let url = components.url else {
            return
        }

        onClickAction?(url)

        if let notificationId = components.queryItems?.first(
            where: { $0.name == "notificationID" }
        )?.value {
            notificationCentreService().markRead(with: notificationId)
        }
    }

    func fetchConsentAlignment() async -> NotificationConsentResult {
        let isSubscribed = await permissionState == .authorized
        switch (hasGivenConsent, isSubscribed) {
        case (true, false):
            return .misaligned(.consentGrantedNotificationsOff)
        case (false, true):
            return .misaligned(.consentNotGrantedNotificationsOn)
        default:
            return .aligned
        }
    }

    func register(pushId: String) {
        guard hasGivenConsent else { return }
        oneSignalServiceClient.login(pushId)
    }

    func unregisterPushId() {
        oneSignalServiceClient.logout()
    }
}

enum NotificationConsentResult: Equatable {
    case aligned
    case misaligned(NotificationConsentMisalignment)
}

enum NotificationConsentMisalignment: Equatable {
    case consentNotGrantedNotificationsOn
    case consentGrantedNotificationsOff
}
