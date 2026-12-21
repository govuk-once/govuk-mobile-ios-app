import Foundation
import Combine

class MockNotificationCentreService: NotificationCentreServiceInterface {
    private let notificationsUpdatedSubject = PassthroughSubject<[govuk_ios.Notification], Never>()
    var notificationsUpdated: AnyPublisher<[govuk_ios.Notification], Never> {
        notificationsUpdatedSubject.eraseToAnyPublisher()
    }
    var _stubbedFetchNotificationsResult: govuk_ios.NotificationResult = .success([])
    var _fetchNotificationsCalled: Bool?
    var _fetchNotificationsForceRefresh: Bool?
    var _onFetchNotificationsCalled: (() -> Void)?
    var _clearCallCountWhenFetched: Int?
    func fetchNotifications(forceRefresh: Bool,
                            callback: @escaping (govuk_ios.NotificationResult) -> Void) {
        _fetchNotificationsCalled = true
        _clearCallCountWhenFetched = _clearCallCount
        _fetchNotificationsForceRefresh = forceRefresh
        callback(_stubbedFetchNotificationsResult)
        _onFetchNotificationsCalled?()
    }

    var _stubbedFetchNotificationResult: govuk_ios.SingleNotificationResult?
    var _fetchNotificationCalledWithId: String?
    var _onFetchNotificationCalled: (() -> Void)?
    func fetchNotification(
        with id: String,
        callback: @escaping (govuk_ios.SingleNotificationResult) -> Void) {
        _fetchNotificationCalledWithId = id
        if let result = _stubbedFetchNotificationResult {
            callback(result)
        }
        _onFetchNotificationCalled?()
    }

    var _markUnreadCalledWithId: String?
    var _onMarkUnreadCalled: (() -> Void)?
    func markUnread(with id: String) {
        _markUnreadCalledWithId = id
        _onMarkUnreadCalled?()
    }

    var _markReadCalledWithId: String?
    func markRead(with id: String) {
        _markReadCalledWithId = id
    }

    var _deleteCalledWithId: String?
    var _onDeleteCalled: (() -> Void)?
    func delete(with id: String) {
        _deleteCalledWithId = id
        _onDeleteCalled?()
    }

    var _stubbedCachedNotifications: [govuk_ios.Notification] = []
    func cachedNotifications() -> [govuk_ios.Notification] {
        _stubbedCachedNotifications
    }

    var _clearCallCount: Int = 0
    func clear() {
        _clearCallCount += 1
    }

    func sendNotificationsUpdated(_ notifications: [govuk_ios.Notification]) {
        notificationsUpdatedSubject.send(notifications)
    }
}
