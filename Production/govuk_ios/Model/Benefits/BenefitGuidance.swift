import Foundation

enum BenefitGuidance {
    static func url(forBenefitShortName shortName: String) -> URL? {
        links[shortName].flatMap(URL.init(string:))
    }

    static func frequency(forBenefitName name: String) -> String {
        frequencies[name] ?? ""
    }

    private static let links = [
        "AA": "https://www.gov.uk/attendance-allowance",
        "CA": "https://www.gov.uk/carers-allowance",
        "DLA": "https://www.gov.uk/dla-disability-living-allowance-benefit",
        "ESA": "https://www.gov.uk/employment-support-allowance",
        "IS": "https://www.gov.uk/income-support",
        "JSA": "https://www.gov.uk/jobseekers-allowance",
        "PC": "https://www.gov.uk/pension-credit",
        "PIP": "https://www.gov.uk/pip",
        "SP": "https://www.gov.uk/new-state-pension",
        "UC": "https://www.gov.uk/sign-in-universal-credit"
    ]

    private static let frequencies = [
        "Attendance Allowance": "Usually every 4 weeks",
        "Carer's Allowance": "Weekly in advance or every 4 weeks",
        "Disability Living Allowance": "Usually every 4 weeks",
        "Employment and Support Allowance": "Usually every 2 weeks",
        "Jobseeker's Allowance": "Usually every 2 weeks",
        "Maternity Allowance": "Every 2 or 4 weeks",
        "Pension Credit": "Usually every 4 weeks",
        "Personal Independence Payment": "Usually every 4 weeks",
        "State Pension": "Usually every 4 weeks",
        "Universal Credit": "Every month"
    ]
}
