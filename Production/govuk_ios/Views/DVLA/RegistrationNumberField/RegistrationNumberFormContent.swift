import SwiftUI

/// The registration number entry form: label, input field, and cancel/submit buttons. Presentation-agnostic.
struct RegistrationNumberFormContent: View {
    @ObservedObject var viewModel: RegistrationNumberFormViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: 4) { // Tightened inner vertical spacing
            StateLabel(content: labelContent)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, labelContent.isError ? 0 : 4)

            RegistrationNumberField(
                text: $viewModel.numberPlate,
                maxCharacters: viewModel.maxCharacters
            )
            .focused($isFieldFocused)
            .padding(.top, 4) // Added a small visual separation for label

            actionButtons
                .padding(.top, 12) // Keep spacing with action buttons balanced
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16) // Reset top inset back to compact normal state
        .animation(.spring(response: 0.3, dampingFraction: 0.8),
                   value: viewModel.isValidPlate)
        .onAppear { isFieldFocused = true }
    }
}

extension RegistrationNumberFormContent {
    @ViewBuilder
    private var actionButtons: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                cancelButton
                if viewModel.isValidPlate {
                    submitButton
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .fixedSize(horizontal: false, vertical: true)

            // Fallback: Vertical when larger dynamic type sizes are used...
            VStack(spacing: 8) {
                if viewModel.isValidPlate {
                    submitButton
                        .frame(maxWidth: .infinity)
                }
                cancelButton
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var cancelButton: some View {
        Button("Cancel", action: viewModel.cancel)
            .buttonStyle(RegistrationCancelButtonStyle())
    }

    private var submitButton: some View {
        LoadingButton(
            viewModel: viewModel.submitButtonViewModel,
            buttonConfiguration: viewModel.submitButtonConfiguration
        )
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
