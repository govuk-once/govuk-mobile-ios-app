import SwiftUI

/// The registration number entry form: label, input field, and cancel/submit buttons. Presentation-agnostic.
struct RegistrationNumberFormContent: View {
    @ObservedObject var viewModel: RegistrationNumberFormViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: 12) {
            StateLabel(content: labelContent)
                .font(.system(size: 18, weight: .regular))
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilitySortPriority(0)

            RegistrationNumberField(
                text: $viewModel.numberPlate,
                maxCharacters: viewModel.maxCharacters,
                accessibilityLabel: String(localized: .DVLA.enterNumberPlateLabel)
            )
            .focused($isFieldFocused)
            .accessibilitySortPriority(1)
            .padding(.bottom, 12)
            .padding(.trailing, 8)

            actionButtons
                .accessibilitySortPriority(-1)
        }
        .padding(16)
        .animation(.spring(response: 0.3, dampingFraction: 0.8),
                   value: viewModel.isValidPlate)
        .task {
            // VoiceOver is handled by .accessibilitySortPriority(1).
            // Only auto-open the keyboard for standard users after transition animation...
            guard !UIAccessibility.isVoiceOverRunning else { return }
            isFieldFocused = true
        }
    }
}

extension RegistrationNumberFormContent {
    @ViewBuilder
    private var actionButtons: some View {
        HStack(spacing: 8) {
            Button("Cancel", action: viewModel.cancel)
                .buttonStyle(RegistrationCancelButtonStyle())

            if viewModel.isValidPlate {
                submitButton
                    .frame(maxHeight: .infinity)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
    private var submitButton: some View {
        LoadingButton(
            viewModel: viewModel.submitButtonViewModel,
            buttonConfiguration: viewModel.submitButtonConfiguration
        )
        .fixedSize(horizontal: false, vertical: true)
        .transition(.opacity.combined(with:
                .move(edge: .trailing))
        )
    }

    private var labelContent: StateLabelContent {
        if let error = viewModel.error {
            return .error(viewModel.errorMessage
                          ?? "\(error)")
        }

        // suppress the format error while the user is actively typing
        if isFieldFocused
            || viewModel.numberPlate.isEmpty
            || viewModel.isValidPlate {
            return .normal(String(
                    localized: .DVLA.enterNumberPlateLabel
                )
            )
        }

        return .error(String(localized: .DVLA.plateMustBe2To7Characters))
    }
}
