import Foundation

struct BenefitsAwardDetailsResponse: Decodable {
    let data: AwardData

    struct AwardData: Decodable {
        let upcoming: PaymentList

        enum CodingKeys: String, CodingKey {
            case upcoming = "ame_upcoming"
        }
    }

    struct PaymentList: Decodable {
        let data: [Payment]
    }

    struct Payment: Decodable {
        let amount: Decimal
        let dueDate: String
        let translatedDueDate: String
        let amountsPerBenefitCode: [BenefitAmount]
    }

    struct BenefitAmount: Decodable {
        let benefitShortName: String
        let benefitName: String
    }
}
