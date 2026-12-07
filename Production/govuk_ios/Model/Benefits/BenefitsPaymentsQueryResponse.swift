import Foundation

struct BenefitsPaymentsQueryResponse: Decodable {
    let data: [Payment]

    struct Payment: Decodable, Equatable {
        let benefitShortName: String
        let benefitName: String
        let awardAmount: Decimal
        let dueDate: String
        let translatedDueDate: String

        enum CodingKeys: String, CodingKey {
            case benefitShortName
            case benefitName
            case awardAmount = "awardamount"
            case dueDate
            case translatedDueDate
        }
    }
}
