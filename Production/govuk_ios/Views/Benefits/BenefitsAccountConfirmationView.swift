import SwiftUI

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
                            .foregroundColor(backgroundGreen)
                    }
                    .accessibilityHidden(true)

                    Text("Benefits payment\ninformation linked")
                        .font(.govUK.largeTitleBold)
                        .foregroundColor(Color(uiColor: .govUK.text.linkAccountButton))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Button {
                    viewModel.didTapContinue()
                } label: {
                    Text("Continue")
                        .font(.govUK.bodySemibold)
                        .foregroundColor(Color(uiColor: .govUK.text.linkAccountButton))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.black)
                        .cornerRadius(12)
                }
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 16)
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}
