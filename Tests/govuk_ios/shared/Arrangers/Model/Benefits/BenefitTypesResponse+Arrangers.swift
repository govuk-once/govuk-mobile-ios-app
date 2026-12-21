import Foundation

@testable import govuk_ios

extension BenefitTypesResponse {
    static func arrange(benefitTypes: [BenefitType] = BenefitType.arrangeAll) -> Self {
        .init(benefitTypes: benefitTypes)
    }
}

extension BenefitTypesResponse.BenefitType {
    static func arrange(code: String = "SP",
                        name: String = "State Pension",
                        frequency: String = "Usually every 4 weeks",
                        url: String = "https://www.gov.uk/new-state-pension") -> Self {
        .init(code: code, name: name, frequency: frequency, url: url)
    }

    static var arrangeAll: [Self] {
        [
            .arrange(code: "AA", name: "Attendance Allowance",
                     url: "https://www.gov.uk/attendance-allowance"),
            .arrange(code: "CA", name: "Carer's Allowance",
                     frequency: "Weekly in advance or every 4 weeks",
                     url: "https://www.gov.uk/carers-allowance"),
            .arrange(code: "DLA", name: "Disability Living Allowance",
                     url: "https://www.gov.uk/dla-disability-living-allowance-benefit"),
            .arrange(code: "ESA", name: "Employment and Support Allowance",
                     frequency: "Usually every 2 weeks",
                     url: "https://www.gov.uk/employment-support-allowance"),
            .arrange(code: "JSA", name: "Jobseeker's Allowance",
                     frequency: "Usually every 2 weeks",
                     url: "https://www.gov.uk/jobseekers-allowance"),
            .arrange(code: "MA", name: "Maternity Allowance",
                     frequency: "Every 2 or 4 weeks",
                     url: "https://www.gov.uk/maternity-allowance"),
            .arrange(code: "PC", name: "Pension Credit",
                     url: "https://www.gov.uk/pension-credit"),
            .arrange(code: "PIP", name: "Personal Independence Payment",
                     url: "https://www.gov.uk/pip"),
            .arrange(),
            .arrange(code: "UC", name: "Universal Credit",
                     frequency: "Every month",
                     url: "https://www.gov.uk/sign-in-universal-credit")
        ]
    }
}
