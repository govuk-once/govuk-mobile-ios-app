import SwiftUI

extension Text {
    static func vehicleRegistrationAccessibilityLabel(
        _ registrationNumber: String
    ) -> Text {
        let normalisedReg = registrationNumber
            .lowercased()
            .filter { !$0.isWhitespace }
        let spelledOutReg = Text(normalisedReg).speechSpellsOutCharacters()
        return Text(.DVLA.registrationNumberAccessibilityLabelPrefix)
        + spelledOutReg
    }
}
