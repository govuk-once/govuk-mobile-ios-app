import SwiftUI
import GovKitUI

struct BenefitsAccountConfirmationView: View {
    @StateObject var viewModel: BenefitsAccountConfirmationViewModel

    private let backgroundGreen = Color(
        uiColor: .govUK.fills.surfaceCardLinkAccount
    )

    var body: some View {
        ZStack {
            backgroundGreen
                .ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer()
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 72, height: 72)
                        Image(systemName: "checkmark")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(Color(uiColor: .govUK.text.primary))
                    }
                    .accessibilityHidden(true)
                    Text("Benefits payment\ninformation linked")
                        .font(.govUK.largeTitleBold)
                        .foregroundColor(Color(uiColor: .govUK.text.linkAccountButton))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                SwiftUIButton(
                    .blackPrimaryButton,
                    viewModel: viewModel.primaryButtonViewModel
                )
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 16)
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}
