import SwiftUI

/// The registration number entry form: label, input field, and cancel/submit buttons. Presentation-agnostic.
struct RegistrationNumberFormContent: View {
    @ObservedObject var viewModel: RegistrationNumberFormViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            StateLabel(content: labelContent)
                .font(.system(size: 18, weight: .regular))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 16)
                .padding(.bottom, 12)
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
                .padding(.bottom, 16)
                .accessibilitySortPriority(-1)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8),
                   value: viewModel.isValidPlate)
        .padding(.horizontal, 16)
        .task {
            // VoiceOver is handled by .accessibilitySortPriority(1).
            // Only auto-open the keyboard for standard users after transition animation...
            guard !UIAccessibility.isVoiceOverRunning else { return }
            try? await Task.sleep(for: .milliseconds(150))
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
            }
        }
    }

    private var submitButton: some View {
        LoadingButton(
            viewModel: viewModel.submitButtonViewModel,
            buttonConfiguration: viewModel.submitButtonConfiguration
        )
        .frame(minHeight: 44)
        .fixedSize(horizontal: false, vertical: true)
        .disabled(!viewModel.isValidPlate || viewModel.isLoading)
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
