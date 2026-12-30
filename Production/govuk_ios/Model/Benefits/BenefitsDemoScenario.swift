import Foundation

enum BenefitsDemoScenario: Int, CaseIterable, Identifiable {
    case historic = 2
    case pending = 4
    case historicAndPending = 6
    case historicFutureAndPending = 7

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .historic: String(localized: .BenefitsDemo.demoScenarioHistoric)
        case .pending: String(localized: .BenefitsDemo.demoScenarioPending)
        case .historicAndPending:
            String(localized: .BenefitsDemo.demoScenarioHistoricAndPending)
        case .historicFutureAndPending:
            String(localized: .BenefitsDemo.demoScenarioHistoricFutureAndPending)
        }
    }

    var pathComponent: String {
        "SCENARIO-\(rawValue)"
    }
}
