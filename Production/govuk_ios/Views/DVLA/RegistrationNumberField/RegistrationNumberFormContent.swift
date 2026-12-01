import SwiftUI

/// The registration number entry form: label, input field, and cancel/submit buttons. Presentation-agnostic.
struct RegistrationNumberFormContent: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ObservedObject var viewModel: RegistrationNumberFormViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: 4) { // Tightened inner vertical spacing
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
            .padding(.bottom, 12)
            .padding(.trailing, 8)

            actionButtons
                .accessibilitySortPriority(-1)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16) // Reset top inset back to compact normal state
        .padding(.bottom, 16)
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
    private var buttonsLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
    }

    @ViewBuilder
    private var actionButtons: some View {
        buttonsLayout {
            if dynamicTypeSize.isAccessibilitySize {
                if viewModel.isValidPlate {
                    submitButton
                        .frame(maxWidth: .infinity)
                }
                cancelButton
            } else {
                cancelButton
                if viewModel.isValidPlate {
                    submitButton
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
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
