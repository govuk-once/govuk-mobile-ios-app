import Foundation

struct UnreadMessagesBannerWidgetViewModel {
    let messageCount: Int
    let multipleMessagesAction: () -> Void
    var singleMessageAction: (() -> Void)?

    var tapAction: () -> Void {
        if messageCount == 1, let singleAction = singleMessageAction {
            return singleAction
        }
        return multipleMessagesAction
    }

    var widgetTitle: String {
        if messageCount > 1 {
            return String(localized: .Home.messagesWidgetTitleMulti(messageCount: messageCount))
        } else {
            return String(localized: .Home.messagesWidgetTitleSingle)
        }
    }
}
