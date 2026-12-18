import Foundation
import Testing

@testable import govuk_ios

@Suite
struct UnreadMessagesBannerWidgetViewModelTests {
    @Test
    func widgetTitle_singleMessage_returnsLocalizedSingularString() {
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 1,
            multipleMessagesAction: { }
        )

        let title = subject.widgetTitle
        #expect(title == String(localized: .Home.messagesWidgetTitleSingle))
    }

    @Test
    func widgetTitle_multipleMessages_returnsLocalizedPluralString() {
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 2,
            multipleMessagesAction: { }
        )

        let title = subject.widgetTitle
        #expect(title == String(localized: .Home.messagesWidgetTitleMulti(messageCount: 2)))
    }

    @Test
    func widgetTitle_largeCount_returnsLocalizedPluralString() {
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 99,
            multipleMessagesAction: { }
        )

        let title = subject.widgetTitle
        #expect(title == String(localized: .Home.messagesWidgetTitleMulti(messageCount: 99)))
    }

    @Test
    func action_canBeCalled() {
        var actionWasCalled = false
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 1,
            multipleMessagesAction: {
                actionWasCalled = true
            }
        )

        subject.multipleMessagesAction()
        #expect(actionWasCalled)
    }

    @Test
    func tapAction_singleMessage_withSingleAction_callsSingleAction() {
        var singleActionWasCalled = false
        var standardActionWasCalled = false
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 1,
            multipleMessagesAction: {
                standardActionWasCalled = true
            },
            singleMessageAction: {
                singleActionWasCalled = true
            }
        )

        subject.tapAction()
        #expect(singleActionWasCalled)
        #expect(!standardActionWasCalled)
    }

    @Test
    func tapAction_singleMessage_noSingleAction_callsAction() {
        var standardActionWasCalled = false
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 1,
            multipleMessagesAction: {
                standardActionWasCalled = true
            }
        )

        subject.tapAction()
        #expect(standardActionWasCalled)
    }

    @Test
    func tapAction_multipleMessages_callsAction() {
        var singleActionWasCalled = false
        var standardActionWasCalled = false
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 2,
            multipleMessagesAction: {
                standardActionWasCalled = true
            },
            singleMessageAction: {
                singleActionWasCalled = true
            }
        )

        subject.tapAction()
        #expect(standardActionWasCalled)
        #expect(!singleActionWasCalled)
    }
}
