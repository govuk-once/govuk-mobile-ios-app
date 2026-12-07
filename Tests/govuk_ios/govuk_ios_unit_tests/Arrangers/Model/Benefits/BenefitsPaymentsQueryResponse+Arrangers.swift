import Foundation

@testable import govuk_ios

extension BenefitsPaymentsQueryResponse.Payment {
    static var arrange: BenefitsPaymentsQueryResponse.Payment {
        .arrange()
    }

    static func arrange(benefitShortName: String = "SP",
                        benefitName: String = "State Pension",
                        awardAmount: Decimal = 500,
                        dueDate: String = "2026-10-11",
                        translatedDueDate: String = "11 October 2026") -> Self {
        .init(
            benefitShortName: benefitShortName,
            benefitName: benefitName,
            awardAmount: awardAmount,
            dueDate: dueDate,
            translatedDueDate: translatedDueDate
        )
    }
}
