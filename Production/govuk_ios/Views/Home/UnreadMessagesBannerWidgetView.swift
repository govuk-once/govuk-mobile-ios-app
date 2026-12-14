import SwiftUI
import GovKitUI

struct UnreadMessagesBannerWidgetView: View {
    let viewModel: UnreadMessagesBannerWidgetViewModel

    var body: some View {
        let badgeColour = Color(UIColor.govUK.fills.msgUnread)
        let iconColour = Color(UIColor.govUK.text.primary)
        Button(action: viewModel.tapAction) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: "tray.badge.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(badgeColour, iconColour)
                    .accessibilityHidden(true)

                Text(viewModel.widgetTitle)
                    .font(.govUK.bodySemibold)
                    .foregroundColor(Color(UIColor.govUK.text.primary))
                    .multilineTextAlignment(.leading)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(Font.govUK.bodySemibold)
                    .foregroundColor(Color(UIColor.govUK.text.iconTertiary))
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 16)
        }
        .accessibilityLabel(viewModel.widgetTitle)
        .accessibilityElement(children: .contain)
        .background(Color(uiColor: UIColor.govUK.fills.surfaceList))
        .roundedBorder(borderColor: Color(UIColor.govUK.strokes.listDivider))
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
                    multipleMessagesAction: {}
                )
            )
            UnreadMessagesBannerWidgetView(
                viewModel: UnreadMessagesBannerWidgetViewModel(
                    messageCount: 3,
                    multipleMessagesAction: {}
                )
            )
        }.padding(24)
    }
}
#endif // DEBUG
