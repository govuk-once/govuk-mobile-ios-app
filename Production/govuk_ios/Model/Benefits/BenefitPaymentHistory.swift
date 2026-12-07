import Foundation

struct BenefitPaymentHistory: Equatable {
    let benefitName: String
    let benefitShortName: String
    let frequency: String
    let payments: [BenefitsPaymentsQueryResponse.Payment]
}
