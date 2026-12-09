import Foundation
import Testing
@testable import govuk_ios

@Suite
struct BenefitsLinkingAccountViewModelTests {
    @Test
    func primaryButtonViewModel_hasExpectedTitle() {
        let sut = BenefitsLinkingAccountViewModel(
            linkAction: {},
            dismissAction: {}
        )

        #expect(sut.primaryButtonViewModel.localisedTitle == "Continue")
    }

    @Test
    func primaryButtonViewModel_action_invokesLinkAction() {
        var didCallLinkAction = false
        let sut = BenefitsLinkingAccountViewModel(
            linkAction: {
                didCallLinkAction = true
            },
            dismissAction: {}
        )

        sut.primaryButtonViewModel.action()

        #expect(didCallLinkAction)
    }

    @Test
    func primaryButtonViewModel_action_doesNotRetainSelf() {
        var didCallLinkAction = false
        var sut: BenefitsLinkingAccountViewModel? = BenefitsLinkingAccountViewModel(
            linkAction: {
                didCallLinkAction = true
            },
            dismissAction: {}
        )
        weak let weakSut = sut
        let action = sut?.primaryButtonViewModel.action

        sut = nil
        action?()

        #expect(weakSut == nil)
        #expect(!didCallLinkAction)
    }
}

