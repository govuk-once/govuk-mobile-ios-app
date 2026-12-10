import SwiftUI
import GovKitUI

struct RegistrationCancelButtonStyle: ButtonStyle {
    let cornerRadius: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.govUK.body)
            .lineLimit(1)
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: .infinity)
            .background(Color(uiColor: UIColor.govUK.fills.cancelButtonBackground))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}
