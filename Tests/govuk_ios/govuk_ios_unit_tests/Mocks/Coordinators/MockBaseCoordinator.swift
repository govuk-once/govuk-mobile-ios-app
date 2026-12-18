import UIKit
import Foundation
import Testing

@testable import govuk_ios

class MockBaseCoordinator: BaseCoordinator,
                           DeeplinkRouteProvider,
                           TabItemCoordinatorInterface,
                           PrivacyProviding {

    var _stubbedIsEnabled = true
    var isEnabled: Bool {
        _stubbedIsEnabled
    }

    convenience init() {
        self.init(navigationController: .init())
    }

    var _startCalled: Bool = false
    var _receivedStartURL: URL?
    var _startCalledContinuation: CheckedContinuation<Bool, Never>?
    var _startCalledAction: (() -> Void)?
    override func start(url: URL?) {
        _startCalled = true
        _receivedStartURL = url
        _startCalledAction?()
        _startCalledContinuation?.resume(returning: true)
    }

    var _childDidFinishHandler: ((BaseCoordinator) -> Void)?
    var _childDidFinishReceivedChild: BaseCoordinator??
    override func childDidFinish(_ child: BaseCoordinator) {
        super.childDidFinish(child)
        _childDidFinishHandler?(child)
        _childDidFinishReceivedChild = child
    }
    
    var _stubbedRoute: ResolvedDeeplinkRoute?
    func route(for: URL) -> ResolvedDeeplinkRoute? {
        _stubbedRoute
    }
    
    var _selectedTab: Int?
    var _previousTab: Int?
    func didSelectTab(_ selectedTabIndex: Int,
                      previousTabIndex: Int) {
        _selectedTab = selectedTabIndex
        _previousTab = previousTabIndex
    }
}

class MockHomeCoordinator: HomeCoordinator {

    var _didEditTopics: Bool = false
    override func editTopics() {
        super.editTopics()
        _didEditTopics = true
    }

    var _didOpenSearch: Bool = false
    override func openSearch() {
        super.openSearch()
        _didOpenSearch = true
    }

    var _didShowLastVisited:Bool = false
    override func showLastVisited() {
        super.showLastVisited()
        _didShowLastVisited = true
    }

    var _didShowEditTravelAlertCountries: Bool = false
    override func showEditTravelAlertCountries() {
        _didShowEditTravelAlertCountries = true
    }

    var _receivedShowTopicRef: String?
    var _stubbedShowTopicResult: Bool = true
    @discardableResult
    override func showTopic(ref: String) -> Bool {
        _receivedShowTopicRef = ref
        return _stubbedShowTopicResult
    }
}
