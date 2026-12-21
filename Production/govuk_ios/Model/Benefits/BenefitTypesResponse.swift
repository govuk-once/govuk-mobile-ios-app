import Foundation

struct BenefitTypesResponse: Decodable {
    let benefitTypes: [BenefitType]

    init(benefitTypes: [BenefitType]) {
        self.benefitTypes = benefitTypes
    }

    init(from decoder: Decoder) throws {
        benefitTypes = try [BenefitType](from: decoder)
    }

    struct BenefitType: Decodable, Equatable {
        let code: String
        let name: String
        let frequency: String
        let url: String
    }
}
