import SwiftUI
import GovKitUI

/// The privacy message under the example questions on a new chat.
struct ChatPrivacyNoticeView: View {
    let text: AttributedString
    let openPrivacyNotice: () -> Void

    var body: some View {
        Text(text)
            .font(.govUK.footnote)
            .foregroundStyle(Color(UIColor.govUK.text.secondary))
            .tint(Color(UIColor.govUK.text.link))
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .accessibilityHint(String.common.localized("openWebLinkHint"))
            .environment(\.openURL, OpenURLAction { _ in
                openPrivacyNotice()
                return .handled
            })
    }
}
