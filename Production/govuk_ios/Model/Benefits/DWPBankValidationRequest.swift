import Foundation

struct DWPBankValidationRequest: Codable, Equatable {
    let sortCode: String
    let accountNumber: String
    let rollNumber: String?
}
