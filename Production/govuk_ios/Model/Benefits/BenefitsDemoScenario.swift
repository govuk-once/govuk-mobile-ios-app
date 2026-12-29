import Foundation

enum BenefitsDemoScenario: Int, CaseIterable, Identifiable {
    case historic = 2
    case pending = 4
    case historicAndPending = 6
    case historicFutureAndPending = 7

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .historic: "Historic"
        case .pending: "Pending"
        case .historicAndPending: "Historic & pending"
        case .historicFutureAndPending: "Historic, future & pending"
        }
    }

    var pathComponent: String {
        "SCENARIO-\(rawValue)"
    }
}
