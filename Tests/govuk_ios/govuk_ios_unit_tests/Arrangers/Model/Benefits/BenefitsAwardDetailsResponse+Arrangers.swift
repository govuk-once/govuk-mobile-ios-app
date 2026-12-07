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
}
