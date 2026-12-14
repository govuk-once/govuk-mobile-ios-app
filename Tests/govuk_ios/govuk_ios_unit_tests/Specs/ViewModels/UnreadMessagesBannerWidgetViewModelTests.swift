import Foundation
import Testing

@testable import govuk_ios

@Suite
struct UnreadMessagesBannerWidgetViewModelTests {
    @Test
    func widgetTitle_singleMessage_returnsLocalizedSingularString() {
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 1,
            action: { }
        )

        let title = subject.widgetTitle
        #expect(title == String(localized: .Home.messagesWidgetTitleSingle))
    }

    @Test
    func widgetTitle_multipleMessages_returnsLocalizedPluralString() {
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 2,
            action: { }
        )

        let title = subject.widgetTitle
        #expect(title == String(localized: .Home.messagesWidgetTitleMulti(messageCount: 2)))
    }

    @Test
    func widgetTitle_largeCount_returnsLocalizedPluralString() {
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 99,
            action: { }
        )

        let title = subject.widgetTitle
        #expect(title == String(localized: .Home.messagesWidgetTitleMulti(messageCount: 99)))
    }

    @Test
    func action_canBeCalled() {
        var actionWasCalled = false
        let subject = UnreadMessagesBannerWidgetViewModel(
            messageCount: 1,
            action: {
                actionWasCalled = true
            }
        )

        subject.action()
        #expect(actionWasCalled)
    }
}
