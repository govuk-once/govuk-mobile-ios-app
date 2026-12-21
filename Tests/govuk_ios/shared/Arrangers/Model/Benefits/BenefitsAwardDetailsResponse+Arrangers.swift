import Foundation

@testable import govuk_ios

extension BenefitsAwardDetailsResponse.Payment {
    static var arrange: BenefitsAwardDetailsResponse.Payment {
        .arrange()
    }

    static func arrange(benefitShortName: String = "SP",
                        benefitName: String = "State Pension",
                        amount: Decimal = 500,
                        translatedDueDate: String = "14 November 2026",
                        hasBenefitAmounts: Bool = true) -> Self {
        let benefitAmounts = [
            BenefitsAwardDetailsResponse.BenefitAmount(
                benefitShortName: benefitShortName,
                benefitName: benefitName
            )
        ]
        return .init(
            amount: amount,
            dueDate: "2026-11-14",
            translatedDueDate: translatedDueDate,
            amountsPerBenefitCode: hasBenefitAmounts ? benefitAmounts : []
        )
    }

    static var arrangeUpcoming: [Self] {
        [
            .arrange(benefitShortName: "DLA", benefitName: "Disability Living Allowance"),
            .arrange(benefitShortName: "SP", benefitName: "State Pension"),
            .arrange(benefitShortName: "ESA", benefitName: "Employment and Support Allowance"),
            .arrange(benefitShortName: "CA", benefitName: "Carer's Allowance")
        ]
    }
}

extension BenefitsAwardDetailsResponse {
    static func arrange(upcoming: [Payment] = Payment.arrangeUpcoming) -> Self {
        .init(upcoming: .init(data: upcoming))
    }
}
