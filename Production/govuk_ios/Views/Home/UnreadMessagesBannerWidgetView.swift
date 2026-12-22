import SwiftUI
import GovKitUI

struct UnreadMessagesBannerWidgetView: View {
    let viewModel: UnreadMessagesBannerWidgetViewModel

    var body: some View {
        let badgeColour = Color(UIColor.govUK.fills.msgUnread)
        let iconColour = Color(UIColor.govUK.text.primary)
        Button(action: viewModel.tapAction) {
            HStack(alignment: .center, spacing: 0) {
                Image(systemName: "tray.badge.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(badgeColour, iconColour)
                    // Stays the default size as text gets larger, as on Android, leaving the room for the text
                    .dynamicTypeSize(.large)
                    .accessibilityHidden(true)
                    .padding(.trailing, 16)

                Text(viewModel.widgetTitle)
                    .font(.govUK.bodySemibold)
                    .foregroundColor(Color(UIColor.govUK.text.primary))
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(Font.govUK.bodySemibold)
                    .foregroundColor(Color(UIColor.govUK.text.iconTertiary))
                    .accessibilityHidden(true)
            }
            // Figma: 16 all round, 16 from icon to text, at least 8 from text to chevron (as on Android)
            .padding(16)
        }
        .accessibilityLabel(viewModel.widgetTitle)
        .accessibilityElement(children: .contain)
        .background(Color(uiColor: UIColor.govUK.fills.surfaceList))
        .roundedBorder(borderColor: .clear)
    }
}

#if DEBUG
#Preview {
    ZStack {
        Color(UIColor.govUK.fills.surfaceBackground)
        VStack {
            UnreadMessagesBannerWidgetView(
                viewModel: UnreadMessagesBannerWidgetViewModel(
                    messageCount: 1,
                    multipleMessagesAction: { /* no-op */ }
                )
            )
            UnreadMessagesBannerWidgetView(
                viewModel: UnreadMessagesBannerWidgetViewModel(
                    messageCount: 3,
                    multipleMessagesAction: { /* no-op */ }
                )
            )
        }.padding(24)
    }
}
#endif // DEBUG
