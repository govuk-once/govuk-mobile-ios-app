import Foundation
import Testing

@testable import govuk_ios

@Suite
struct BenefitsDemoScenarioTests {
    @Test(arguments: [
        (BenefitsDemoScenario.historic, "Historic", "SCENARIO-2"),
        (.pending, "Pending", "SCENARIO-4"),
        (.historicAndPending, "Historic & pending", "SCENARIO-6"),
        (.historicFutureAndPending, "Historic, future & pending", "SCENARIO-7")
    ])
    func scenario_returnsTitleAndPathComponent(scenario: BenefitsDemoScenario,
                                               title: String,
                                               pathComponent: String) {
        #expect(scenario.title == title)
        #expect(scenario.pathComponent == pathComponent)
        #expect(scenario.id == scenario.rawValue)
    }

    @Test
    func allCases_returnsInScopeScenariosInOrder() {
        #expect(BenefitsDemoScenario.allCases.map(\.rawValue) == [2, 4, 6, 7])
    }
}
