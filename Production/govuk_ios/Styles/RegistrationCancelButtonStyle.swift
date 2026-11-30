import SwiftUI
import GovKitUI

struct RegistrationCancelButtonStyle: ButtonStyle {
    let cornerRadius: CGFloat = 15 // 12

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: .infinity)
            .background(Color(uiColor: UIColor.govUK.fills.cancelButtonBackground))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}
