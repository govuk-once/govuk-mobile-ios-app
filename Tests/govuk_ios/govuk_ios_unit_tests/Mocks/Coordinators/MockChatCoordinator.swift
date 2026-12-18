import Foundation

@testable import govuk_ios

class MockChatCoordinator: ChatCoordinator {
    var _chatOpenedCalled = false
    override func chatOpened() {
        _chatOpenedCalled = true
    }
}
