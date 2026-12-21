import Foundation
import UIKit
import SwiftUI
import GovKit

class WelcomeOnboardingCoordinator: BaseCoordinator {
    private let navigationController: UINavigationController
    private let authenticationService: AuthenticationServiceInterface
    private let appConfigService: AppConfigServiceInterface
    private let userService: UserServiceInterface
    private let notificationService: NotificationServiceInterface
    private let termsAndConditionsService: TermsAndConditionsServiceInterface
    private let coordinatorBuilder: CoordinatorBuilder
    private let viewControllerBuilder: ViewControllerBuilder
    private let analyticsService: AnalyticsServiceInterface
    private var pendingAuthenticationCoordinator: BaseCoordinator?
    private let deviceInformationProvider: DeviceInformationProviderInterface
    private let versionProvider: AppVersionProvider
    private let completionAction: () -> Void
    private let notificationCentreService: NotificationCentreServiceInterface

    private lazy var welcomeOnboardingViewModel: WelcomeOnboardingViewModel = {
        WelcomeOnboardingViewModel(
            completeAction: { [weak self] in
                self?.startAuthentication()
            },
            openURLAction: { [weak self] url in
                self?.presentWebView(url: url)
            },
            termsURL: termsAndConditionsService.termsAndConditionsURL
        )
    }()

    init(navigationController: UINavigationController,
         authenticationService: AuthenticationServiceInterface,
         appConfigService: AppConfigServiceInterface,
         userService: UserServiceInterface,
         notificationService: NotificationServiceInterface,
         termsAndConditionsService: TermsAndConditionsServiceInterface,
         coordinatorBuilder: CoordinatorBuilder,
         viewControllerBuilder: ViewControllerBuilder,
         analyticsService: AnalyticsServiceInterface,
         deviceInformationProvider: DeviceInformationProviderInterface,
         versionProvider: AppVersionProvider,
         notificationCentreService: NotificationCentreServiceInterface,
         completionAction: @escaping () -> Void) {
        self.navigationController = navigationController
        self.authenticationService = authenticationService
        self.appConfigService = appConfigService
        self.userService = userService
        self.notificationService = notificationService
        self.termsAndConditionsService = termsAndConditionsService
        self.coordinatorBuilder = coordinatorBuilder
        self.viewControllerBuilder = viewControllerBuilder
        self.analyticsService = analyticsService
        self.deviceInformationProvider = deviceInformationProvider
        self.versionProvider = versionProvider
        self.notificationCentreService = notificationCentreService
        self.completionAction = completionAction
        super.init(navigationController: navigationController)
    }

    override func start(url: URL?) {
        if shouldSkipOnboarding {
            fetchUserState()
        } else {
            setWelcomeOnboardingViewController()
        }
    }

    private func setWelcomeOnboardingViewController(_ animated: Bool = true) {
        let viewController = viewControllerBuilder.welcomeOnboarding(
            viewModel: welcomeOnboardingViewModel
        )
        set(viewController)
    }

    private func startAuthentication() {
        guard pendingAuthenticationCoordinator == nil else { return }
        let authenticationCoordinator = coordinatorBuilder.authentication(
            navigationController: navigationController,
            completionAction: { [weak self] in
                self?.fetchUserState()
            },
            errorAction: { [weak self] error in
                self?.showAuthenticationError(error)
            }
        )
        start(authenticationCoordinator)
        pendingAuthenticationCoordinator = authenticationCoordinator
    }

    private func showAuthenticationError(_ error: AuthenticationError) {
        pendingAuthenticationCoordinator = nil
        welcomeOnboardingViewModel.showProgressView = false
        guard case .loginFlow(let loginError) = error,
              loginError.reason == .userCancelled else {
            analyticsService.track(error: error)
            setSignInError(error)
            return
        }
    }

    private func setSignInError(_ error: AuthenticationError) {
        let viewController = viewControllerBuilder.signInError(
            error: error,
            feedbackAction: { [weak self, root] error in
                self?.openFeedback(error: error)
                root.popToRootViewController(animated: true)
            },
            retryAction: { [root] in
                root.popToRootViewController(animated: true)
            }
        )
        push(viewController)
    }

    private var shouldSkipOnboarding: Bool {
        authenticationService.isSignedIn
    }

    private func openFeedback(error: AuthenticationError) {
        let url = self.deviceInformationProvider
            .reportProblem(
                versionProvider: self.versionProvider,
                error: error,
            )
        let coordinator = coordinatorBuilder.safari(
            navigationController: root,
            url: url,
            fullScreen: false
        )
        start(coordinator)
    }

    func fetchUserState() {
        guard userService.isEnabled else {
            fetchNotifications()
            return
        }
        userService.fetchUserState(completion: { [weak self] result in
            switch result {
            case .success(let userState):
                self?.notificationService.register(pushId: userState.notifications.pushId)
                self?.handleUserStateFetched()
            case .failure(let error):
                self?.handleUserStateFailure(error)
            }
        })
        fetchNotifications()
    }

    private func fetchNotifications() {
        guard appConfigService.isFeatureEnabled(key: .messages) else {
            completionAction()
            return
        }
        // Start from nothing, as Android does, so if this fetch fails Home shows no banner
        // rather than the count from before re-authentication (NOT-664 AC04)
        notificationCentreService.clear()
        notificationCentreService.fetchNotifications(forceRefresh: true) { [weak self] _ in
            self?.completionAction()
        }
    }

    private func handleUserStateFetched() {
        fetchLinkedAccounts()
    }

    private func fetchLinkedAccounts() {
        guard appConfigService.isFeatureEnabled(key: .dvla) else {
            return
        }
        Task {
            await userService.fetchLinkedAccounts()
        }
    }

    private func handleUserStateFailure(_ error: any Error) {
        analyticsService.track(error: error)
    }

    private func startAppUnavailable(error: AppUnavailableError) {
        let coordinator = coordinatorBuilder.appUnavailable(
            navigationController: root,
            error: error,
            retryAction: { [weak self] completion in
                self?.userService.fetchUserState { result in
                    switch result {
                    case .success(let userState):
                        self?.notificationService.register(pushId:
                                                            userState.notifications.pushId)
                        completion(true)
                    case .failure:
                        completion(false)
                    }
                }
            },
            dismissAction: { [weak self] in
                self?.completionAction()
            }
        )
        start(coordinator)
    }

    private func presentWebView(url: URL) {
        let coordinator = coordinatorBuilder.safari(
            navigationController: root,
            url: url,
            fullScreen: true
        )
        start(coordinator, url: url)
    }
}
