import SwiftUI
import GovKitUI

struct UnreadMessagesBannerWidgetView: View {
    let viewModel: UnreadMessagesBannerWidgetViewModel

    var body: some View {
        Button(action: viewModel.action) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "tray.fill")
                    .foregroundColor(Color(UIColor.govUK.text.primary))
                    .accessibilityHidden(true)
                    .overlay(alignment: .topTrailing) {
                        Circle()
                            .fill(Color(UIColor.govUK.fills.msgUnread))
                            .frame(width: 6, height: 6)
                            .overlay(
                                Circle()
                                    .stroke(
                                        Color(uiColor: UIColor.govUK.fills.surfaceList),
                                        lineWidth: 1
                                    )
                            )
                            .offset(x: -4, y: -1)
                    }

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
                viewModel: UnreadMessagesBannerWidgetViewModel(messageCount: 1, action: {})
            )
            UnreadMessagesBannerWidgetView(
                viewModel: UnreadMessagesBannerWidgetViewModel(messageCount: 3, action: {})
            )
        }.padding(24)
    }
}
#endif // DEBUG
