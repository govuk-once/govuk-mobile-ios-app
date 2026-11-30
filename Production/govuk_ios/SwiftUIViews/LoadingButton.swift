import SwiftUI
import GovKitUI
import UIKit

/// A SwiftUI wrapper around `LoadingUIButton`.
///
/// A `UIButton` is used instead of a native SwiftUI `Button` because SwiftUI swallows
/// focus updates on buttons, preventing custom focus state styling.
/// https://govukverify.atlassian.net/browse/GOVUKAPP-4351
struct LoadingButton: UIViewRepresentable {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let viewModel: LoadingUIButton.ButtonViewModel
    let buttonConfiguration: LoadingUIButton.ButtonConfiguration
    var verticalInset: CGFloat = 10

    func makeCoordinator() -> Coordinator {
        Coordinator(action: viewModel.action)
    }

    /*
    func makeUIView(context: Context) -> LoadingUIButton {
        let button = LoadingUIButton(
            viewModel: viewModel,
            configuration: buttonConfiguration
        )
        button.addTarget(
            context.coordinator,
            action: #selector(Coordinator.buttonTapped),
            for: .primaryActionTriggered
        )
        return button
    }
     */

    func makeUIView(context: Context) -> ContainerView {
        let button = LoadingUIButton(
            viewModel: viewModel,
            configuration: buttonConfiguration
        )
        button.constraints
            .filter { $0.firstAttribute == .height }
            .forEach { $0.isActive = false }

        applyInsets(to: button)

        button.addTarget(
            context.coordinator,
            action: #selector(Coordinator.buttonTapped),
            for: .primaryActionTriggered
        )

        return ContainerView(button: button)
    }

    func updateUIView(_ uiView: ContainerView, context: Context) {
        uiView.button.viewModel = viewModel
        applyInsets(to: uiView.button)
        uiView.button.setNeedsUpdateConfiguration()
        context.coordinator.action = viewModel.action
    }

    func sizeThatFits(
        _ proposal: ProposedViewSize,
        uiView: ContainerView,
        context: Context
    ) -> CGSize? {
        let validWidth = proposal.width.flatMap { $0 > 0 && $0.isFinite ? $0 : nil }
        let targetSize = CGSize(
            width: validWidth ?? UIView.layoutFittingCompressedSize.width,
            height: UIView.layoutFittingCompressedSize.height
        )

        let fittingSize = uiView.button.systemLayoutSizeFitting(
            targetSize,
            withHorizontalFittingPriority: validWidth != nil ? .required : .fittingSizeLevel,
            verticalFittingPriority: .fittingSizeLevel
        )

        let idealHeight = max(44, fittingSize.height)
        let height: CGFloat
        if let proposedHeight = proposal.height, proposedHeight > 0, proposedHeight.isFinite {
            height = max(idealHeight, proposedHeight)
        } else {
            height = idealHeight
        }

        return CGSize(width: validWidth ?? fittingSize.width, height: height)
    }

    private func applyInsets(to button: LoadingUIButton) {
        guard var config = button.configuration else { return }
        config.contentInsets.top = verticalInset
        config.contentInsets.bottom = verticalInset
        config.titleLineBreakMode = .byTruncatingTail
        button.configuration = config
    }

    final class ContainerView: UIView {
        let button: LoadingUIButton
        private var lastBoundsSize: CGSize = .zero

        init(button: LoadingUIButton) {
            self.button = button
            super.init(frame: .zero)
            addSubview(button)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            button.frame = bounds

            // Re-run UIButton.Configuration whenever SwiftUI changes the final frame
            if bounds.size != lastBoundsSize {
                lastBoundsSize = bounds.size
                button.updateConfiguration()
            }
        }
    }

    final class Coordinator: NSObject {
        var action: () -> Void

        init(action: @escaping () -> Void) {
            self.action = action
        }

        @objc func buttonTapped() {
            action()
        }
    }
}
