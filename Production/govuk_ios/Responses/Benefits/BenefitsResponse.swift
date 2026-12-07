import Foundation

func benefitFrequencyContentItem() -> [String: String] {
    guard
        let data = benefitFrequencyJSON.data(using: .utf8),
        let contentItem = try? JSONDecoder().decode(
            BenefitFrequencyContentItem.self,
            from: data
        )
    else {
        return [:]
    }

    let body = contentItem.details.body
    let pattern = #"<th scope="row">(.+?)</th>\s*<td>(.*?)</td>"#

    guard
        let rowRegex = try? NSRegularExpression(
            pattern: pattern,
            options: [.dotMatchesLineSeparators]
        )
    else {
        return [:]
    }

    let nsBody = body as NSString
    let matches = rowRegex.matches(
        in: body,
        range: NSRange(location: 0, length: nsBody.length)
    )

    var frequencies: [String: String] = [:]
    for match in matches {
        let rawName = nsBody.substring(with: match.range(at: 1))
        let rawFrequency = nsBody.substring(with: match.range(at: 2))

        let name = rawName
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let frequency = rawFrequency
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        frequencies[name] = frequency
    }

    return frequencies
}

private let benefitFrequencyJSON =
    "{\"details\":{\"body\":\"" +
    "<table><tbody>" +
    "<tr><th scope=\\\"row\\\">Attendance Allowance</th><td>Usually every 4 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Carer's Allowance</th>" +
    "<td>Weekly in advance or every 4 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Child Benefit</th><td>Usually every 4 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Disability Living Allowance</th>" +
    "<td>Usually every 4 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Employment and Support Allowance</th>" +
    "<td>Usually every 2 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Jobseeker's Allowance</th>" +
    "<td>Usually every 2 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Maternity Allowance</th><td>Every 2 or 4 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Pension Credit</th><td>Usually every 4 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Personal Independence Payment</th>" +
    "<td>Usually every 4 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">State Pension</th><td>Usually every 4 weeks</td></tr>" +
    "<tr><th scope=\\\"row\\\">Universal Credit</th><td>Every month</td></tr>" +
    "</tbody></table>\"}}"

private struct BenefitFrequencyContentItem: Decodable {
    let details: Details

    struct Details: Decodable {
        let body: String
    }
}

// MARK: - Upcoming & Last Issued Payments

// swiftlint:disable:next function_body_length
func latestUpcomingPayments() throws -> AwardDetailsResponse {
    let json = """
    {
        "statusCode": 200,
        "status": "success",
        "data": {
            "ame_last_issued": {
                "statusCode": 200,
                "status": "success",
                "data": [
                    {
                        "status": "ISS",
                        "statusCode": 1,
                        "statusDescription": "Issued",
                        "amountsPerBenefitCode": [
                            {
                                "benefitShortName": "PIP",
                                "benefitName": "Personal Independence Payment",
                                "amount": 1000.5,
                                "benefitCode": 5100
                            },
                            {
                                "benefitShortName": "PIP",
                                "benefitName": "Personal Independence Payment",
                                "amount": 999.5,
                                "benefitCode": 5100
                            }
                        ],
                        "issueDate": "2026-11-14",
                        "dueDate": "2026-11-14",
                        "netAmount": 3088,
                        "deductionValue": 0.5,
                        "benefitCodes": [
                            5100
                        ],
                        "amount": 2000,
                        "translatedDueDate": "14 November 2026"
                    },
                    {
                        "status": "ISS",
                        "statusCode": 1,
                        "statusDescription": "Issued",
                        "amountsPerBenefitCode": [
                            {
                                "benefitCode": 4100,
                                "benefitShortName": "AA",
                                "benefitName": "Attendance Allowance",
                                "amount": 500
                            }
                        ],
                        "issueDate": "2026-11-14",
                        "dueDate": "2026-11-14",
                        "netAmount": 4909,
                        "deductionValue": 100,
                        "benefitCodes": [
                            4100
                        ],
                        "amount": 500,
                        "translatedDueDate": "14 November 2026"
                    },
                    {
                        "status": "ISS",
                        "statusCode": 1,
                        "statusDescription": "Issued",
                        "amountsPerBenefitCode": [
                            {
                                "benefitCode": 5500,
                                "benefitShortName": "PC",
                                "benefitName": "Pension Credit",
                                "amount": 500
                            }
                        ],
                        "issueDate": "2026-11-14",
                        "dueDate": "2026-11-14",
                        "netAmount": 1239,
                        "deductionValue": 100,
                        "benefitCodes": [
                            5500
                        ],
                        "amount": 500,
                        "translatedDueDate": "14 November 2026"
                    },
                    {
                        "status": "ISS",
                        "statusCode": 1,
                        "statusDescription": "Issued",
                        "amountsPerBenefitCode": [
                            {
                                "benefitCode": 2300,
                                "benefitShortName": "IS",
                                "benefitName": "Income Support",
                                "amount": 500
                            }
                        ],
                        "issueDate": "2026-11-14",
                        "dueDate": "2026-11-14",
                        "netAmount": 3211,
                        "deductionValue": 100,
                        "benefitCodes": [
                            2300
                        ],
                        "amount": 500,
                        "translatedDueDate": "14 November 2026"
                    },
                    {
                        "status": "ISS",
                        "statusCode": 1,
                        "statusDescription": "Issued",
                        "amountsPerBenefitCode": [
                            {
                                "benefitCode": 4300,
                                "benefitShortName": "JSA",
                                "benefitName": "Jobseeker's Allowance",
                                "amount": 500
                            }
                        ],
                        "issueDate": "2026-11-14",
                        "dueDate": "2026-11-14",
                        "netAmount": 8909,
                        "deductionValue": 100,
                        "benefitCodes": [
                            4300
                        ],
                        "amount": 500,
                        "translatedDueDate": "14 November 2026"
                    },
                    {
                        "status": "ISS",
                        "statusCode": 1,
                        "statusDescription": "Issued",
                        "amountsPerBenefitCode": [
                            {
                                "benefitCode": 4300,
                                "benefitShortName": "IB",
                                "benefitName": "Incapacity Benefit",
                                "amount": 500
                            }
                        ],
                        "issueDate": "2026-11-14",
                        "dueDate": "2026-11-14",
                        "netAmount": 8909,
                        "deductionValue": 100,
                        "benefitCodes": [
                            4300
                        ],
                        "amount": 500,
                        "translatedDueDate": "14 November 2026"
                    }
                ]
            },
            "ame_upcoming": {
                "statusCode": 200,
                "status": "success",
                "data": [
                    {
                        "status": "ISS",
                        "statusCode": 1,
                        "statusDescription": "Issued",
                        "amountsPerBenefitCode": [
                            {
                                "benefitCode": 4000,
                                "benefitShortName": "DLA",
                                "benefitName": "Disability Living Allowance",
                                "amount": 500
                            }
                        ],
                        "issueDate": "2026-11-14",
                        "dueDate": "2026-11-14",
                        "netAmount": 4000,
                        "deductionValue": 100,
                        "benefitCodes": [
                            4000
                        ],
                        "amount": 500,
                        "translatedDueDate": "14 November 2026"
                    }
                ]
            }
        }
    }
    """

    let data = Data(json.utf8)
    return try JSONDecoder().decode(AwardDetailsResponse.self, from: data)
}

// MARK: - Models

struct AwardDetailsResponse: Codable {
    let statusCode: Int
    let status: String
    let data: AwardDetailsData
}

struct AwardDetailsData: Codable {
    let ameLastIssued: PaymentSection
    let ameUpcoming: PaymentSection

    enum CodingKeys: String, CodingKey {
        case ameLastIssued = "ame_last_issued"
        case ameUpcoming = "ame_upcoming"
    }
}

struct PaymentSection: Codable {
    let statusCode: Int
    let status: String
    let data: [PaymentItem]
}

struct PaymentItem: Codable {
    let status: String
    let statusCode: Int
    let statusDescription: String
    let amountsPerBenefitCode: [BenefitAmount]
    let issueDate: String
    let dueDate: String
    let netAmount: Double
    let deductionValue: Double
    let benefitCodes: [Int]
    let amount: Double
    let translatedDueDate: String
}

struct BenefitAmount: Codable {
    let benefitCode: Int
    let benefitShortName: String
    let benefitName: String
    let amount: Double
}
