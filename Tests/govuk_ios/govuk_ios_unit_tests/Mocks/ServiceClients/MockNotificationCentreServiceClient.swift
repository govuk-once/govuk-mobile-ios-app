@testable import govuk_ios

class MockNotificationCentreServiceClient: NotificationCentreServiceClientInterface {
    var _fetchNotificationsResult: govuk_ios.NotificationResult!
    // Set to hold the callback, so a test can finish the fetch later
    var _holdFetchNotificationsCallback = false
    var _heldFetchNotificationsCallback: ((govuk_ios.NotificationResult) -> Void)?
    func fetchNotifications(callback: @escaping (govuk_ios.NotificationResult) -> Void) {
        if _holdFetchNotificationsCallback {
            _heldFetchNotificationsCallback = callback
            return
        }
        callback(_fetchNotificationsResult)
    }

    var _fetchNotificationResult: govuk_ios.SingleNotificationResult!
    func fetchNotification(with id: String, callback: @escaping (govuk_ios.SingleNotificationResult) -> Void) {
        callback(_fetchNotificationResult)
    }

    var _didUpdateNotificationStatus: govuk_ios.GOVRequest.UpdateBody.Status?
    var _didUpdateNotificationID: String?
    func updateNotification(status: govuk_ios.GOVRequest.UpdateBody.Status, for id: String, with callback: @escaping () -> Void) {
        _didUpdateNotificationStatus = status
        _didUpdateNotificationID = id
        callback()
    }

    var _didDeleteNotificationId: String?
    func deleteNotification(with id: String, callback: @escaping () -> Void) {
        _didDeleteNotificationId = id
        callback()
    }
}
