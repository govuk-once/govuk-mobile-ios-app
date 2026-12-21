import Foundation

struct BenefitsResidencyResponse: Decodable {
    let addressLine1: String
    let addressLine2: String
    let postTown: String
    let postcode: String

    enum CodingKeys: String, CodingKey {
        case addressLine1 = "address_line1"
        case addressLine2 = "address_line2"
        case postTown = "post_town"
        case postcode
    }
}
