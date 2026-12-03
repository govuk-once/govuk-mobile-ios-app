import SwiftUI

struct RegistrationNumberFormModal: View {
    let viewModel: RegistrationNumberFormViewModel

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { viewModel.cancel() }

            VStack {
                Spacer()
                RegistrationNumberFormContent(
                    viewModel: viewModel
                )
                .background(Color(uiColor: .govUK.fills.registrationFormBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.15), radius: 15, x: 0, y: 5)
                .padding(.horizontal, 8)
                .padding(.bottom, 8)
            }
        }
    }
}

#if DEBUG
#Preview("RegistrationNumberFormModal") {
    RegistrationNumberFormModal(
        viewModel: .init(
            lookupService: { _ in
                return .failure(.notFound(message: "nope"))
            },
         onSuccess: { _ in
             // no-op
         },
         onCancel: {
             // no-op
         })
    )
}
#endif // DEBUG
