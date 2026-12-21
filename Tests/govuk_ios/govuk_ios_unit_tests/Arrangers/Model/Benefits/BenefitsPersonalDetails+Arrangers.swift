import Foundation

@testable import govuk_ios

extension BenefitsPersonalDetails {
    static var arrange: BenefitsPersonalDetails {
        .arrange()
    }

    static func arrange(fullName: String = "Sarah Philips",
                        dateOfBirth: String = "5 January 1978",
                        nationalInsuranceNumber: String = "AB 12 34 56 C",
                        homeAddress: [String] = ["72 Guild Street", "London", "SE23 6FH"],
                        mobilePhone: String = "07700900457",
                        emailAddress: String = "sarah.philips@example.com") -> Self {
        .init(
            fullName: fullName,
            dateOfBirth: dateOfBirth,
            nationalInsuranceNumber: nationalInsuranceNumber,
            homeAddress: homeAddress,
            mobilePhone: mobilePhone,
            emailAddress: emailAddress
        )
    }
}
