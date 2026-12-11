import Foundation

struct BenefitsPersonalDetails: Equatable {
    let fullName: String
    let dateOfBirth: String
    let nationalInsuranceNumber: String
    let homeAddress: [String]
    let mobilePhone: String
    let emailAddress: String

    static let mock = BenefitsPersonalDetails(
        fullName: "Sarah Philips",
        dateOfBirth: "5 January 1978",
        nationalInsuranceNumber: "AB 12 34 56 C",
        homeAddress: [
            "72 Guild Street",
            "London",
            "SE23 6FH"
        ],
        mobilePhone: "07700900457",
        emailAddress: "sarah.philips@example.com"
    )
}
