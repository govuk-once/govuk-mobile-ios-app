import UIKit
import Foundation
import GovKit

typealias LaunchCoordinatorCompletion = (sending AppLaunchResponse) -> Void
class LaunchCoordinator: BaseCoordinator {
    private let viewControllerBuilder: ViewControllerBuilder
    private let appLaunchService: AppLaunchServiceInterface
    private let notificationCentreService: NotificationCentreServiceInterface
    private let completion: LaunchCoordinatorCompletion
    private var launchResponse: AppLaunchResponse?
    private let analyticsService: AnalyticsServiceInterface

    private let dispatchGroup = DispatchGroup()

    init(navigationController: UINavigationController,
         viewControllerBuilder: ViewControllerBuilder,
         appLaunchService: AppLaunchServiceInterface,
         anayticsService: AnalyticsServiceInterface,
         notificationCentreService: NotificationCentreServiceInterface,
         completion: @escaping LaunchCoordinatorCompletion) {
        self.viewControllerBuilder = viewControllerBuilder
        self.appLaunchService = appLaunchService
        self.analyticsService = anayticsService
        self.notificationCentreService = notificationCentreService
        self.completion = completion
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        fetchLaunchResponse()
        fetchUnreadNotifications()
        setLaunchViewController()

        dispatchGroup.notify(
            queue: .main,
            execute: { [weak self] in
                self?.handleResponse()
            }
        )
    }

    private func handleResponse() {
        guard let launchResponse
        else { return }
        completion(launchResponse)
    }

    private func fetchLaunchResponse() {
        dispatchGroup.enter()
        appLaunchService.fetch(
            completion: { [weak self] response in
                self?.launchResponse = response
                self?.dispatchGroup.leave()
            }
        )
    }

    private func fetchUnreadNotifications() {
        dispatchGroup.enter()
        notificationCentreService.fetchNotifications(forceRefresh: true) { [weak self] _ in
            self?.dispatchGroup.leave()
        }
    }

    private func setLaunchViewController() {
        dispatchGroup.enter()
        let viewController = viewControllerBuilder.launch(
            analyticsService: analyticsService,
            completion: { [weak self] in
                self?.dispatchGroup.leave()
            }
        )
        set(viewController, animated: false)
    }
}
