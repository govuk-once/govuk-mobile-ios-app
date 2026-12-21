import Foundation

struct BenefitsCitizenPreferenceResponse: Decodable {
    let mobileNumbers: [String]
    let emailAddresses: [String]
}
