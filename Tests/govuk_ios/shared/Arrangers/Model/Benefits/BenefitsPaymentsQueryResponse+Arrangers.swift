import Foundation

@testable import govuk_ios

extension BenefitsPaymentsQueryResponse.Payment {
    static var arrange: BenefitsPaymentsQueryResponse.Payment {
        .arrange()
    }

    static func arrange(benefitShortName: String = "SP",
                        benefitName: String = "State Pension",
                        amount: Decimal = 500,
                        status: String = "ISS",
                        dueDate: String = "2026-10-11",
                        translatedDueDate: String = "11 October 2026") -> Self {
        .init(
            benefitShortName: benefitShortName,
            benefitName: benefitName,
            amount: amount,
            status: status,
            dueDate: dueDate,
            translatedDueDate: translatedDueDate
        )
    }

    static var arrangeHistory: [Self] {
        let other: [Self] = [
            .arrange(benefitShortName: "DLA", benefitName: "Disability Living Allowance",
                     dueDate: "2026-10-12", translatedDueDate: "12 October 2026"),
            .arrange(dueDate: "2026-10-11", translatedDueDate: "11 October 2026"),
            .arrange(benefitShortName: "DLA", benefitName: "Disability Living Allowance",
                     dueDate: "2026-09-22", translatedDueDate: "22 September 2026"),
            .arrange(dueDate: "2026-09-12", translatedDueDate: "12 September 2026"),
            .arrange(benefitShortName: "AA", benefitName: "Attendance Allowance",
                     dueDate: "2026-09-11", translatedDueDate: "11 September 2026"),
            .arrange(benefitShortName: "CA", benefitName: "Carer's Allowance",
                     dueDate: "2026-08-15", translatedDueDate: "15 August 2026"),
            .arrange(benefitShortName: "IB", benefitName: "Incapacity Benefit",
                     dueDate: "2026-08-13", translatedDueDate: "13 August 2026"),
            .arrange(benefitShortName: "AA", benefitName: "Attendance Allowance",
                     dueDate: "2026-08-12", translatedDueDate: "12 August 2026")
        ]
        let statePension: [Self] = [
            ("2026-08-15", "15 August 2026"), ("2026-07-18", "18 July 2026"),
            ("2026-06-20", "20 June 2026"), ("2026-05-23", "23 May 2026"),
            ("2026-04-25", "25 April 2026"), ("2026-03-28", "28 March 2026"),
            ("2026-02-28", "28 February 2026"), ("2026-01-31", "31 January 2026"),
            ("2026-01-03", "3 January 2026"), ("2025-12-06", "6 December 2025"),
            ("2025-11-08", "8 November 2025"), ("2025-10-11", "11 October 2025")
        ].map { .arrange(dueDate: $0.0, translatedDueDate: $0.1) }
        return other + statePension
    }
}

extension BenefitsPaymentsQueryResponse.Payment {
    static var arrangeUpcoming: [Self] {
        [
            .arrange(benefitShortName: "DLA", benefitName: "Disability Living Allowance",
                     dueDate: "2026-12-14", translatedDueDate: "14 December 2026"),
            .arrange(status: "PEN", dueDate: "2026-12-20", translatedDueDate: "20 December 2026"),
            .arrange(benefitShortName: "ESA", benefitName: "Employment and Support Allowance",
                     dueDate: "2027-01-05", translatedDueDate: "5 January 2027")
        ]
    }
}

extension BenefitsPaymentsQueryResponse {
    static func arrange(payments: [Payment] = Payment.arrangeHistory + Payment.arrangeUpcoming) -> Self {
        .init(payments: payments)
    }
}
