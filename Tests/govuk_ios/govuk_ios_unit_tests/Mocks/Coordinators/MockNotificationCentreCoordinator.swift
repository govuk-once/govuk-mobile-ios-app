import Foundation

@testable import govuk_ios

class MockNotificationCentreCoordinator: NotificationCentreCoordinator {
    var _stubbedDidShowDetail = false

    override func showDetail(for notificationId: String) {
        _stubbedDidShowDetail = true
    }

    var _startCalled: Bool = false
    override func start(url _: URL?) {
        _startCalled = true
    }

    var _navigateToDetailCalled = false
    var _receivedNavigateToDetailId: String?
    override func navigateToDetail(for notificationId: String) {
        _navigateToDetailCalled = true
        _receivedNavigateToDetailId = notificationId
    }

    var _popToListCalled = false
    override func popToList() {
        _popToListCalled = true
    }
}
