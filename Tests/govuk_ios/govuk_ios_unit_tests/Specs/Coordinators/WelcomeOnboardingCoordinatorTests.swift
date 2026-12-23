import Foundation
import Testing
import UIKit

@testable import govuk_ios

@Suite
@MainActor
class WelcomeOnboardingCoordinatorTests {

    // MARK: start signed in
    @Test
    func start_signedIn_userStateRequestSuccess_finishesCoordination() async {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        mockUserService._stubbedFetchUserStateResult = .success(UserState.arrange)
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockAuthenticationService._stubbedIsSignedIn = true
        let completion = await withCheckedContinuation { continuation in
            let sut = WelcomeOnboardingCoordinator(
                navigationController: mockNavigationController,
                authenticationService: mockAuthenticationService,
                appConfigService: MockAppConfigService(),
                userService: mockUserService,
                notificationService: mockNotificationService,
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: mockCoordinatorBuilder,
                viewControllerBuilder: MockViewControllerBuilder(),
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: MockNotificationCentreService(),
                completionAction: { continuation.resume(returning: true) }
            )
            sut.start(url: nil)
        }

        #expect(completion)
        #expect(mockNavigationController._setViewControllers?.count == .none)
    }

    @Test
    func start_signedIn_userStateRequestSuccess_setsNotificationPushId() async {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        mockUserService._stubbedFetchUserStateResult = .success(UserState.arrange)
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockAuthenticationService._stubbedIsSignedIn = true
        let completion = await withCheckedContinuation { continuation in
            let sut = WelcomeOnboardingCoordinator(
                navigationController: mockNavigationController,
                authenticationService: mockAuthenticationService,
                appConfigService: MockAppConfigService(),
                userService: mockUserService,
                notificationService: mockNotificationService,
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: mockCoordinatorBuilder,
                viewControllerBuilder: MockViewControllerBuilder(),
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: MockNotificationCentreService(),
                completionAction: { continuation.resume(returning: true) }
            )
            sut.start(url: nil)
        }

        #expect(completion)
        #expect(mockNotificationService._stubbedPushId == "push_id")
    }

    @Test
    func start_signedIn_userStateRequestSuccess_dvlaFeatureFlagEnabled_fetchesLinkedAccounts() async {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        let mockAppConfigService = MockAppConfigService()
        mockAppConfigService.features = [.dvla]
        mockUserService._stubbedFetchUserStateResult = .success(UserState.arrange)
        mockUserService._stubbedFetchLinkedAccountsResult = .success([])
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockAuthenticationService._stubbedIsSignedIn = true
        let sut = WelcomeOnboardingCoordinator(
            navigationController: mockNavigationController,
            authenticationService: mockAuthenticationService,
            appConfigService: mockAppConfigService,
            userService: mockUserService,
            notificationService: mockNotificationService,
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: MockViewControllerBuilder(),
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: {}
        )
        await withCheckedContinuation { continuation in
            mockUserService._fetchLinkedAccountsCalledContinuation = continuation
            sut.start(url: nil)
        }

        #expect(mockUserService._fetchLinkedAccountsCalled == true)
    }

    @Test
    func start_signedIn_userStateRequestFailure_logsCrashlyticsError() async {
        let mockAuthenticationService = MockAuthenticationService()
        let mockUserService = MockUserService()
        mockUserService._stubbedFetchUserStateResult = .failure(UserStateError.apiUnavailable)
        let mockAnalyticsService = MockAnalyticsService()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockAuthenticationService._stubbedIsSignedIn = true
        var didComplete = false
        await withCheckedContinuation { continuation in
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: mockAuthenticationService,
                appConfigService: MockAppConfigService(),
                userService: mockUserService,
                notificationService: MockNotificationService(),
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: mockCoordinatorBuilder,
                viewControllerBuilder: MockViewControllerBuilder(),
                analyticsService: mockAnalyticsService,
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: MockNotificationCentreService(),
                completionAction: { didComplete = true }
            )
            mockUserService._fetchUserStateCompletionBlock = {
                continuation.resume()
            }
            sut.start(url: nil)
        }

        #expect(didComplete)
        #expect(mockAnalyticsService._trackErrorReceivedErrors.count == 1)
        #expect(mockAnalyticsService._trackErrorReceivedErrors.first as? UserStateError == UserStateError.apiUnavailable)
    }

    @Test
    func start_signedIn_userServiceDisabled_doesNotFetchUserState() async {
        let mockAuthenticationService = MockAuthenticationService()
        let mockUserService = MockUserService()
        mockUserService._stubbedIsEnabled = false
        let mockNotificationService = MockNotificationService()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockAuthenticationService._stubbedIsSignedIn = true
        var didComplete = false
        let sut = WelcomeOnboardingCoordinator(
            navigationController: MockNavigationController(),
            authenticationService: mockAuthenticationService,
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: MockNotificationService(),
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: MockViewControllerBuilder(),
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: { didComplete = true }
        )

        sut.start(url: nil)

        #expect(didComplete)
        #expect(mockNotificationService._stubbedPushId == nil)
    }

    // MARK: start not signed in

    @Test
    func start_notSignedIn_setsOnboarding() {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockAuthenticationService._stubbedIsSignedIn = false
        let sut = WelcomeOnboardingCoordinator(
            navigationController: mockNavigationController,
            authenticationService: mockAuthenticationService,
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: mockNotificationService,
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: MockViewControllerBuilder(),
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: { }
        )
        sut.start(url: nil)

        #expect(mockNavigationController._setViewControllers?.count == .some(1))
    }

    @Test
    func authenticationSuccess_userStateRequestSuccess_startsSignInSuccessCoordinator() async {
        let mockUserService = MockUserService()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockUserService._stubbedFetchUserStateResult = .success(UserState.arrange)

        let mockViewControllerBuilder = MockViewControllerBuilder()
        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let completion = await withCheckedContinuation { continuation in
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: MockAuthenticationService(),
                appConfigService: MockAppConfigService(),
                userService: mockUserService,
                notificationService: MockNotificationService(),
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: mockCoordinatorBuilder,
                viewControllerBuilder: mockViewControllerBuilder,
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: MockNotificationCentreService(),
                completionAction: {
                    continuation.resume(returning: true)
                }
            )
            sut.start(url: nil)

            mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
            mockCoordinatorBuilder._receivedAuthenticationCompletion?()
        }
        #expect(completion)
    }

    @Test
    func authenticationSuccess_userStateRequestSuccess_dvlaFeatureFlagEnabled_fetchesLinkedAccounts() async {
        let mockUserService = MockUserService()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockAppConfigService = MockAppConfigService()
        mockAppConfigService.features = [.dvla]
        mockUserService._stubbedFetchUserStateResult = .success(UserState.arrange)
        mockUserService._stubbedFetchLinkedAccountsResult = .success([])

        let mockViewControllerBuilder = MockViewControllerBuilder()
        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let sut = WelcomeOnboardingCoordinator(
            navigationController: MockNavigationController(),
            authenticationService: MockAuthenticationService(),
            appConfigService: mockAppConfigService,
            userService: mockUserService,
            notificationService: MockNotificationService(),
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: {}
        )
        await withCheckedContinuation { continuation in
            mockUserService._fetchLinkedAccountsCalledContinuation = continuation
            sut.start(url: nil)
            mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
            mockCoordinatorBuilder._receivedAuthenticationCompletion?()
        }

        #expect(mockUserService._fetchLinkedAccountsCalled == true)
    }

    @Test(.disabled("GOVUKAPP-3485: For the time being, we don’t want to link FLEX and OneSignal with the notification id. "))
    func authenticationSuccess_userStateRequestSuccess_setNotificationExternalId() async {
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockUserService._stubbedFetchUserStateResult = .success(UserState.arrange)

        let mockViewControllerBuilder = MockViewControllerBuilder()
        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let completion = await withCheckedContinuation { continuation in
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: MockAuthenticationService(),
                appConfigService: MockAppConfigService(),
                userService: mockUserService,
                notificationService: mockNotificationService,
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: mockCoordinatorBuilder,
                viewControllerBuilder: mockViewControllerBuilder,
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: MockNotificationCentreService(),
                completionAction: {
                    continuation.resume(returning: true)
                }
            )
            sut.start(url: nil)

            mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
            mockCoordinatorBuilder._receivedAuthenticationCompletion?()
        }

        #expect(completion)
        #expect(mockNotificationService._stubbedPushId == "push_id")
    }

    @Test(.disabled("GOVUKAPP-3484: For now, fail silently if UDP request fails"))
    func authenticationSuccess_userStateRequestFailure_startsAppUnavailableCoordinator() async {
        let mockUserService = MockUserService()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockAppUnavailableCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedAppUnavailableCoordinator = mockAppUnavailableCoordinator
        mockUserService._stubbedFetchUserStateResult = .failure(UserStateError.apiUnavailable)

        let mockViewControllerBuilder = MockViewControllerBuilder()
        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        await withCheckedContinuation { continuation in
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: MockAuthenticationService(),
                appConfigService: MockAppConfigService(),
                userService: mockUserService,
                notificationService: MockNotificationService(),
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: mockCoordinatorBuilder,
                viewControllerBuilder: mockViewControllerBuilder,
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: MockNotificationCentreService(),
                completionAction: { }
            )
            mockUserService._fetchUserStateCompletionBlock = {
                continuation.resume()
            }
            sut.start(url: nil)

            mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
            mockCoordinatorBuilder._receivedAuthenticationCompletion?()
        }

        #expect(mockAppUnavailableCoordinator._startCalled == true)
    }

    func appUnavailable_retrySuccess_returnsExpectedResult() async {
        let mockUserService = MockUserService()
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        mockUserService._stubbedFetchUserStateResult = .failure(UserStateError.apiUnavailable)

        let mockViewControllerBuilder = MockViewControllerBuilder()
        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let sut = WelcomeOnboardingCoordinator(
            navigationController: mockNavigationController,
            authenticationService: MockAuthenticationService(),
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: MockNotificationService(),
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: { }
        )
        sut.start(url: nil)
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
        mockCoordinatorBuilder._receivedAuthenticationCompletion?()
        mockUserService._stubbedFetchUserStateResult = .success(UserState.arrange)

        let completion = await withCheckedContinuation { continuation in
            mockCoordinatorBuilder._receivedAppUnavailableRetryAction? { wasSuccessful in
                continuation.resume(returning: wasSuccessful)
            }
        }

        #expect(completion)
    }

    @Test
    func authenticationError_startsSignInErrorCoordinator() {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()

        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let stubbedSignInErrorViewController = UIViewController()
        mockViewControllerBuilder._stubbedSignInErrorViewController = stubbedSignInErrorViewController

        let sut = WelcomeOnboardingCoordinator(
            navigationController: mockNavigationController,
            authenticationService: mockAuthenticationService,
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: mockNotificationService,
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: { }
        )

        sut.start(url: nil)

        mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
        mockCoordinatorBuilder._receivedAuthenticationErrorAction?(.loginFlow(.init(reason: .authorizationAccessDenied)))

        #expect(mockNavigationController._pushedViewController == stubbedSignInErrorViewController)
    }

    @Test
    func authenticationError_tracksError() {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()

        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let stubbedSignInErrorViewController = UIViewController()
        mockViewControllerBuilder._stubbedSignInErrorViewController = stubbedSignInErrorViewController

        let mockAnalyticsService = MockAnalyticsService()
        let sut = WelcomeOnboardingCoordinator(
            navigationController: mockNavigationController,
            authenticationService: mockAuthenticationService,
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: mockNotificationService,
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            analyticsService: mockAnalyticsService,
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: { }
        )

        sut.start(url: nil)

        let expectedError = AuthenticationError.loginFlow(.init(reason: .authorizationAccessDenied))
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
        mockCoordinatorBuilder._receivedAuthenticationErrorAction?(expectedError)

        #expect((mockAnalyticsService._trackErrorReceivedErrors.first as? AuthenticationError) == expectedError)
    }

    @Test
    func userCancelledError_does_not_start_SignInErrorCoordinator() {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()

        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let stubbedSignInErrorViewController = UIViewController()
        mockViewControllerBuilder._stubbedSignInErrorViewController = stubbedSignInErrorViewController

        let sut = WelcomeOnboardingCoordinator(
            navigationController: mockNavigationController,
            authenticationService: mockAuthenticationService,
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: mockNotificationService,
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: { }
        )

        sut.start(url: nil)

        mockCoordinatorBuilder._receivedAuthenticationErrorAction?(.loginFlow(.init(reason: .userCancelled)))

        #expect(mockNavigationController._setViewControllers?.first == stubbedWelcomeOnboardingViewController)
    }

    @Test
    func signInErrorCompletion_setsWelcomOnboarding() {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()

        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let stubbedSignInErrorViewController = UIViewController()
        mockViewControllerBuilder._stubbedSignInErrorViewController = stubbedSignInErrorViewController

        let sut = WelcomeOnboardingCoordinator(
            navigationController: mockNavigationController,
            authenticationService: mockAuthenticationService,
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: mockNotificationService,
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: { }
        )

        sut.start(url: nil)

        mockCoordinatorBuilder._receivedAuthenticationErrorAction?(.loginFlow(.init(reason: .authorizationAccessDenied)))
        mockViewControllerBuilder._receivedSignInErrorRetryAction?()

        #expect(mockNavigationController._setViewControllers?.first == stubbedWelcomeOnboardingViewController)
    }

    @Test
    func signInErrorCompletion_feedbackAction_setsWelcomOnboarding() {
        let mockAuthenticationService = MockAuthenticationService()
        let mockNotificationService = MockNotificationService()
        let mockUserService = MockUserService()
        let mockNavigationController = MockNavigationController()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()

        let mockSafariCoordinator = MockBaseCoordinator()
        mockCoordinatorBuilder._stubbedSafariCoordinator = mockSafariCoordinator

        let stubbedWelcomeOnboardingViewController = UIViewController()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = stubbedWelcomeOnboardingViewController

        let stubbedSignInErrorViewController = UIViewController()
        mockViewControllerBuilder._stubbedSignInErrorViewController = stubbedSignInErrorViewController

        let sut = WelcomeOnboardingCoordinator(
            navigationController: mockNavigationController,
            authenticationService: mockAuthenticationService,
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: mockNotificationService,
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: mockCoordinatorBuilder,
            viewControllerBuilder: mockViewControllerBuilder,
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: MockNotificationCentreService(),
            completionAction: { }
        )

        sut.start(url: nil)

        let expectedError = AuthenticationError.unknown(TestError.anyError)
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
        mockCoordinatorBuilder._receivedAuthenticationErrorAction?(expectedError)
        mockViewControllerBuilder._receivedSignInErrorFeedbackAction?(expectedError)

        #expect(mockNavigationController._setViewControllers?.first == stubbedWelcomeOnboardingViewController)
        #expect(mockSafariCoordinator._startCalled)
    }

    @Test
    func start_signedIn_messagesEnabled_fetchesNotificationsWithForceRefresh() async {
        let mockNotificationCentreService = MockNotificationCentreService()
        let mockAuthenticationService = MockAuthenticationService()
        mockAuthenticationService._stubbedIsSignedIn = true

        await withCheckedContinuation { continuation in
            mockNotificationCentreService._onFetchNotificationsCalled = {
                continuation.resume()
            }
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: mockAuthenticationService,
                appConfigService: MockAppConfigService(),
                userService: MockUserService(),
                notificationService: MockNotificationService(),
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: CoordinatorBuilder.mock,
                viewControllerBuilder: MockViewControllerBuilder(),
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: mockNotificationCentreService,
                completionAction: {}
            )
            sut.start(url: nil)
        }

        #expect(mockNotificationCentreService._fetchNotificationsCalled == true)
        #expect(mockNotificationCentreService._fetchNotificationsForceRefresh == true)
    }

    @Test
    func start_signedIn_messagesEnabled_clearsNotificationsBeforeFetching() async {
        let mockNotificationCentreService = MockNotificationCentreService()
        let mockAuthenticationService = MockAuthenticationService()
        mockAuthenticationService._stubbedIsSignedIn = true

        await withCheckedContinuation { continuation in
            mockNotificationCentreService._onFetchNotificationsCalled = {
                continuation.resume()
            }
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: mockAuthenticationService,
                appConfigService: MockAppConfigService(),
                userService: MockUserService(),
                notificationService: MockNotificationService(),
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: CoordinatorBuilder.mock,
                viewControllerBuilder: MockViewControllerBuilder(),
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: mockNotificationCentreService,
                completionAction: {}
            )
            sut.start(url: nil)
        }

        // Cleared before the fetch, so a failed fetch leaves nothing for Home to show
        #expect(mockNotificationCentreService._clearCallCountWhenFetched == 1)
        #expect(mockNotificationCentreService._clearCallCount == 1)
    }

    @Test
    func start_signedIn_messagesEnabled_completionCalledAfterFetch() async {
        let mockNotificationCentreService = MockNotificationCentreService()
        let mockAuthenticationService = MockAuthenticationService()
        mockAuthenticationService._stubbedIsSignedIn = true
        var fetchCalledBeforeCompletion = false

        let didComplete = await withCheckedContinuation { continuation in
            mockNotificationCentreService._onFetchNotificationsCalled = {
                fetchCalledBeforeCompletion = true
            }
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: mockAuthenticationService,
                appConfigService: MockAppConfigService(),
                userService: MockUserService(),
                notificationService: MockNotificationService(),
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: CoordinatorBuilder.mock,
                viewControllerBuilder: MockViewControllerBuilder(),
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: mockNotificationCentreService,
                completionAction: { continuation.resume(returning: true) }
            )
            sut.start(url: nil)
        }

        #expect(didComplete)
        #expect(fetchCalledBeforeCompletion)
    }

    @Test
    func start_signedIn_messagesDisabled_completionCalledWithoutFetch() {
        let mockNotificationCentreService = MockNotificationCentreService()
        let mockAuthenticationService = MockAuthenticationService()
        mockAuthenticationService._stubbedIsSignedIn = true
        let mockAppConfigService = MockAppConfigService()
        mockAppConfigService.features = []
        var didComplete = false

        let sut = WelcomeOnboardingCoordinator(
            navigationController: MockNavigationController(),
            authenticationService: mockAuthenticationService,
            appConfigService: mockAppConfigService,
            userService: MockUserService(),
            notificationService: MockNotificationService(),
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: CoordinatorBuilder.mock,
            viewControllerBuilder: MockViewControllerBuilder(),
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: mockNotificationCentreService,
            completionAction: { didComplete = true }
        )
        sut.start(url: nil)

        #expect(didComplete)
        #expect(mockNotificationCentreService._fetchNotificationsCalled == nil)
        #expect(mockNotificationCentreService._clearCallCount == 0)
    }

    @Test
    func start_signedIn_userServiceDisabled_messagesEnabled_fetchesNotifications() {
        let mockNotificationCentreService = MockNotificationCentreService()
        let mockAuthenticationService = MockAuthenticationService()
        mockAuthenticationService._stubbedIsSignedIn = true
        let mockUserService = MockUserService()
        mockUserService._stubbedIsEnabled = false

        let sut = WelcomeOnboardingCoordinator(
            navigationController: MockNavigationController(),
            authenticationService: mockAuthenticationService,
            appConfigService: MockAppConfigService(),
            userService: mockUserService,
            notificationService: MockNotificationService(),
            termsAndConditionsService: MockTermsAndConditionsService(),
            coordinatorBuilder: CoordinatorBuilder.mock,
            viewControllerBuilder: MockViewControllerBuilder(),
            analyticsService: MockAnalyticsService(),
            deviceInformationProvider: MockDeviceInformationProvider(),
            versionProvider: MockAppVersionProvider(),
            notificationCentreService: mockNotificationCentreService,
            completionAction: {}
        )
        sut.start(url: nil)

        #expect(mockNotificationCentreService._fetchNotificationsCalled == true)
        #expect(mockNotificationCentreService._fetchNotificationsForceRefresh == true)
    }

    @Test
    func authenticationSuccess_messagesEnabled_fetchesNotificationsBeforeCompletion() async {
        let mockNotificationCentreService = MockNotificationCentreService()
        let mockCoordinatorBuilder = CoordinatorBuilder.mock
        let mockViewControllerBuilder = MockViewControllerBuilder()
        mockViewControllerBuilder._stubbedWelcomeOnboardingViewController = UIViewController()
        var fetchCalledBeforeCompletion = false

        let didComplete = await withCheckedContinuation { continuation in
            mockNotificationCentreService._onFetchNotificationsCalled = {
                fetchCalledBeforeCompletion = true
            }
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: MockAuthenticationService(),
                appConfigService: MockAppConfigService(),
                userService: MockUserService(),
                notificationService: MockNotificationService(),
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: mockCoordinatorBuilder,
                viewControllerBuilder: mockViewControllerBuilder,
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: mockNotificationCentreService,
                completionAction: { continuation.resume(returning: true) }
            )
            sut.start(url: nil)
            mockViewControllerBuilder._stubbedWelcomeOnboardingViewModel?.completeAction()
            mockCoordinatorBuilder._receivedAuthenticationCompletion?()
        }

        #expect(didComplete)
        #expect(fetchCalledBeforeCompletion)
    }

    @Test
    func start_signedIn_notificationFetchFailure_stillCallsCompletion() async {
        let mockNotificationCentreService = MockNotificationCentreService()
        mockNotificationCentreService._stubbedFetchNotificationsResult = .failure(.apiUnavailable)
        let mockAuthenticationService = MockAuthenticationService()
        mockAuthenticationService._stubbedIsSignedIn = true

        let didComplete = await withCheckedContinuation { continuation in
            let sut = WelcomeOnboardingCoordinator(
                navigationController: MockNavigationController(),
                authenticationService: mockAuthenticationService,
                appConfigService: MockAppConfigService(),
                userService: MockUserService(),
                notificationService: MockNotificationService(),
                termsAndConditionsService: MockTermsAndConditionsService(),
                coordinatorBuilder: CoordinatorBuilder.mock,
                viewControllerBuilder: MockViewControllerBuilder(),
                analyticsService: MockAnalyticsService(),
                deviceInformationProvider: MockDeviceInformationProvider(),
                versionProvider: MockAppVersionProvider(),
                notificationCentreService: mockNotificationCentreService,
                completionAction: { continuation.resume(returning: true) }
            )
            sut.start(url: nil)
        }

        #expect(didComplete)
    }
}
