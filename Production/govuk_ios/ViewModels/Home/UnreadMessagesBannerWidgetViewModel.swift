import Foundation

struct UnreadMessagesBannerWidgetViewModel {
    let messageCount: Int
    let action: () -> Void

    var widgetTitle: String {
        if messageCount > 1 {
            return String(localized: .Home.messagesWidgetTitleMulti(messageCount: messageCount))
        } else {
            return String(localized: .Home.messagesWidgetTitleSingle)
        }
    }
}
