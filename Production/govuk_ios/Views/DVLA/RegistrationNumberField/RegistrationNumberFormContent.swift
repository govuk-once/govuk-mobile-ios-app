import SwiftUI

/// The registration number entry form: label, input field, and cancel/submit buttons. Presentation-agnostic.
struct RegistrationNumberFormContent: View {
    @ObservedObject var viewModel: RegistrationNumberFormViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            StateLabel(content: labelContent)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, labelContent.isError ? 0 : 4)
                .accessibilitySortPriority(0)

            RegistrationNumberField(
                text: $viewModel.numberPlate,
                maxCharacters: viewModel.maxCharacters,
                accessibilityLabel: String(localized: .DVLA.enterNumberPlateLabel)
            )
            .focused($isFieldFocused)
            .accessibilitySortPriority(1)
            .padding(.top, 18)
            .padding(.bottom, 20)

            actionButtons
                .accessibilitySortPriority(-1)
        }
        .padding(.horizontal, 16)
        .padding(.top, 17)      // match Figmas deeper top inset above label
        .padding(.bottom, 16)  // more compact bottom inset below buttons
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
