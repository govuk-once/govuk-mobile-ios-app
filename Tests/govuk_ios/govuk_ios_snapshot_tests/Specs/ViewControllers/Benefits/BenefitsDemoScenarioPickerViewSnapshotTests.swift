import Foundation
import SwiftUI
import XCTest
import GovKit

@testable import govuk_ios

@MainActor
class BenefitsDemoScenarioPickerViewSnapshotTests: SnapshotTestCase {
    func test_demoScenarioPicker_light_rendersCorrectly() {
        VerifySnapshotInNavigationController(
            view: makeView(),
            mode: .light
        )
    }

    func test_demoScenarioPicker_dark_rendersCorrectly() {
        VerifySnapshotInNavigationController(
            view: makeView(),
            mode: .dark
        )
    }

    private func makeView() -> some View {
        BenefitsDemoScenarioPickerView(
            selectedScenario: .historicFutureAndPending,
            selectAction: { _ in }
        )
        .padding(16)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(UIColor.govUK.fills.surfaceBackground))
    }
}
