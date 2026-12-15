import SwiftUI
import GovKit

struct EntitlementRowContentView: View {
    private let viewModel: EntitlementRow

    init(viewModel: EntitlementRow) {
        self.viewModel = viewModel
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 16) {
                Text(viewModel.title)
                    .font(.govUK.largeTitleBold)
                    .foregroundStyle(.primary)

                Spacer()

                if let imageResource = viewModel.image {
                    Image(imageResource)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 36)
                        .foregroundStyle(.primary)
                        .accessibilityHidden(true)
                }

                Image(systemName: "info.circle")
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Color(UIColor.govUK.text.link))
                    .accessibilityHidden(true)
            }
            if viewModel.isCategoryExpired {
                expiredView
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 20)
        .contentShape(Rectangle())
    }

    private var expiredView: some View {
        HStack(spacing: 6) {
            Circle()
                .frame(width: 12, height: 12)
                .foregroundStyle(Color(uiColor: .accentPurple))
            Text(.DVLA.expired)
                .font(.govUK.body)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 16)
    }
}
