import Foundation

struct BenefitsSummaryCard: Identifiable {
    let id = UUID()
    let title: String
    let shortName: String
    let frequency: String
    let paymentHeadline: String
    let paymentDetail: String?
    let category: BenefitsTab
}
