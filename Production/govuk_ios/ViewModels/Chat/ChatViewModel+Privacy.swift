import SwiftUI
import GovKit

extension ChatViewModel {
    /// The words in `introPrivacy` that link to the privacy notice.
    static let privacyNoticeLinkText = "privacy notice"

    /// The privacy message shown under the example questions, with "privacy notice"
    /// linking to the chat privacy notice.
    var introPrivacyText: AttributedString {
        var text = AttributedString(String(localized: .Chat.introPrivacy))
        if let range = text.range(of: Self.privacyNoticeLinkText) {
            text[range].link = chatService.privacyNotice
            text[range].underlineStyle = .single
        }
        return text
    }

    func openPrivacyNoticeLink() {
        // Matches the event the onboarding privacy notice link sent.
        let event = AppEvent.chatTermsLinkNavigation(
            text: Self.privacyNoticeLinkText,
            url: chatService.privacyNotice.absoluteString
        )
        analyticsService.track(event: event)
        openURLAction(chatService.privacyNotice)
    }
}
