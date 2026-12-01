import SwiftUI

struct BenefitsLinkingAccountView: View {
    let viewModel: BenefitsLinkingAccountViewModel
    private let backgroundGreen = Color(
        uiColor: .govUK.fills.surfaceCardLinkAccount
    )
    private let benefitsList = [
        "Attendance allowance",
        "DLA for adults",
        "ESA",
        "IS",
        "JSA",
        "Pension Credit",
        "PIP",
        "State pension payments."
    ]

    var body: some View {
        ZStack {
            backgroundGreen
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Button(action: viewModel.linkAction) {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(width: 40, height: 40)
                                .background(Color.white.opacity(0.45))
                                .clipShape(Circle())
                        }
                        .padding(.top, 16)

                        Text("Add your benefits and state pension payment information")
                            .font(.govUK.largeTitleBold)
                            .foregroundColor(Color(uiColor: .govUK.text.linkAccountButton))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 24)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("You can see information for:")
                                .font(.govUK.body)
                                .foregroundColor(Color(uiColor: .govUK.text.linkAccountButton))
                                .padding(.bottom, 2)
                            ForEach(benefitsList, id: \.self) { item in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("•")
                                        .font(.govUK.body)
                                        .foregroundColor(
                                            Color(
                                                uiColor: .govUK.text.linkAccountButton
                                            )
                                        )
                                    Text(item)
                                        .font(.govUK.body)
                                        .foregroundColor(
                                            Color(
                                                uiColor: .govUK.text.linkAccountButton
                                            )
                                        )
                                        .fixedSize(
                                            horizontal: false,
                                            vertical: true
                                        )
                                }
                                .padding(.leading, 8)
                            }
                        }
                        .padding(.top, 16)

                        Text("We'll take you to your web browser to sign in.")
                            .font(.govUK.body)
                            .foregroundColor(Color(uiColor: .govUK.text.linkAccountButton))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 16)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 16)
                }

                Button(action: viewModel.linkAction) {
                    Text("Continue")
                        .font(.govUK.bodySemibold)
                        .foregroundColor(Color(uiColor: .govUK.text.linkAccountButton))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.black)
                        .cornerRadius(12)
                }
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .toolbar(.hidden, for: .navigationBar)
            .padding(.horizontal, 16)
        }
        .preferredColorScheme(.dark)
    }
}
