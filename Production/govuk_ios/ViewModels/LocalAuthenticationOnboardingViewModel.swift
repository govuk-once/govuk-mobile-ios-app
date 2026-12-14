import SwiftUI
import GovKit
import GovKitUI
import LocalAuthentication

class LocalAuthenticationOnboardingViewModel: ObservableObject {
    @Published var iconName: String = ""
    @Published var title: String = ""
    @Published var message: String = ""
    @Published var enrolButtonTitle: String = ""
    private let userDefaultsService: UserDefaultsServiceInterface
    private let localAuthenticationService: LocalAuthenticationServiceInterface
    private let authenticationService: AuthenticationServiceInterface
    private var biometryType: LocalAuthenticationType = .none
    private let completionAction: (() -> Void)
    init(userDefaultsService: UserDefaultsServiceInterface,
         localAuthenticationService: LocalAuthenticationServiceInterface,
         authenticationService: AuthenticationServiceInterface,
         completionAction: @escaping () -> Void) {
        self.userDefaultsService = userDefaultsService
        self.localAuthenticationService = localAuthenticationService
        self.authenticationService = authenticationService
        self.completionAction = completionAction
        updateAuthType()
    }

    var enrolButtonViewModel: GOVUKButton.ButtonViewModel {
        .init(localisedTitle: enrolButtonTitle) { [weak self] in
            self?.localAuthenticationService.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                reason: "Unlock to proceed"
            ) { [weak self] success, _ in
                if success {
                    self?.authenticationService.encryptRefreshToken()
                    if self?.localAuthenticationService.availableAuthType == .touchID {
                        self?.localAuthenticationService.setTouchId(enabled: true)
                    }
                }

                self?.localAuthenticationService.setLocalAuthenticationOnboarded()
                self?.completionAction()
            }
        }
    }

    var skipButtonViewModel: GOVUKButton.ButtonViewModel {
        .init(localisedTitle: "Skip") { [weak self] in
            if self?.localAuthenticationService.availableAuthType == .touchID {
                self?.localAuthenticationService.setTouchId(enabled: false)
            } else if self?.localAuthenticationService.availableAuthType == .faceID {
                self?.localAuthenticationService.setFaceIdSkipped(true)
            }
            self?.localAuthenticationService.setLocalAuthenticationOnboarded()
            self?.completionAction()
        }
    }

    private func updateAuthType() {
        let authType = localAuthenticationService.availableAuthType
        switch authType {
        case .touchID:
            iconName = "onboarding_touchid"
            title = String(localized: .Onboarding.touchIdEnrolmentTitle)
            message = String(localized: .Onboarding.touchIdEnrolmentMessage)
            enrolButtonTitle = String(localized: .Onboarding.touchIdEnrolmentButtonTitle)
        case .faceID:
            iconName = "onboarding_faceid"
            title = String(localized: .Onboarding.faceIdEnrolmentTitle)
            message = String(localized: .Onboarding.faceIdEnrolmentMessage)
            enrolButtonTitle = String(localized: .Onboarding.faceIdEnrolmentButtonTitle)
        default:
            // should never happen as we only load view model if faceid or touchid enabled
            fatalError("Incompatible auth type: \(authType)")
        }
    }
}
