import Foundation

@testable import govuk_ios

class MockDeeplinkRoute: DeeplinkRoute {

    let pattern: URLPattern

    init(pattern: URLPattern) {
        self.pattern = pattern
    }

    var _actionCalled: Bool = false
    var _stubbedError: Error?
    func action(parent: BaseCoordinator,
                params: [String : String]) throws {
        _actionCalled = true
        if let error = _stubbedError { throw error }
    }
}
