//import Foundation
//import Testing
//
//@testable import govuk_ios
//
//@MainActor
//struct BenefitsContainerViewModelTests {
//
//    @Test
//    func init_setsDefaultTab_and_loadsBenefits() {
//        let sut = BenefitsContainerViewModel()
//
//        #expect(sut.selectedTab == .yourBenefits)
//        #expect(sut.benefits.count == 7)
//    }
//
//    @Test
//    func loadBenefits_mapsExpectedBenefitsFromResponse() {
//        let sut = BenefitsContainerViewModel()
//
//        let dla = sut.benefits.first { $0.title == "Disability Living Allowance" }
//        #expect(dla?.frequency == "Paid every 4 weeks")
//        #expect(dla?.amount == "£500.00")
//        #expect(dla?.nextPaymentText == "14 November 2026")
//        #expect(dla?.category == .yourBenefits)
//
//        let pip = sut.benefits.first { $0.title == "Personal Independence Payment" }
//        #expect(pip?.frequency == "Paid every 4 weeks")
//        #expect(pip?.amount == "£2,000.00")
//        #expect(pip?.nextPaymentText == "14 November 2026")
//        #expect(pip?.category == .yourBenefits)
//
//        let pensionCredit = sut.benefits.first { $0.title == "Pension Credit" }
//        #expect(pensionCredit?.frequency == "Paid every 2 weeks")
//        #expect(pensionCredit?.amount == "£500.00")
//        #expect(pensionCredit?.category == .yourBenefits)
//    }
//    
//    @Test
//    func loadBenefits_deduplicatesBenefits_and_formatsUpcomingDays() {
//        let calendar = Calendar.current
//        let twoDaysFromNow = calendar.date(byAdding: .day, value: 2, to: calendar.startOfDay(for: Date()))!
//        let isoFormatter = DateFormatter()
//        isoFormatter.dateFormat = "yyyy-MM-dd"
//        isoFormatter.locale = Locale(identifier: "en_US_POSIX")
//        let futureDateString = isoFormatter.string(from: twoDaysFromNow)
//
//        let upcomingPip = PaymentItem(
//            status: "ISS",
//            statusCode: 1,
//            statusDescription: "Issued",
//            amountsPerBenefitCode: [
//                BenefitAmount(
//                    benefitCode: 5100,
//                    benefitShortName: "PIP",
//                    benefitName: "Personal Independence Payment",
//                    amount: 737.20
//                )
//            ],
//            issueDate: futureDateString,
//            dueDate: futureDateString,
//            netAmount: 737.20,
//            deductionValue: 0,
//            benefitCodes: <#[Int]#>,
//            benefitCodes:,
//            amount: 737.20,
//            translatedDueDate: "9 December 2026"
//        )
//
//        let previousPip = PaymentItem(
//            status: "ISS",
//            statusCode: 1,
//            statusDescription: "Issued",
//            amountsPerBenefitCode: [
//                BenefitAmount(
//                    benefitCode: 5100,
//                    benefitShortName: "PIP",
//                    benefitName: "Personal Independence Payment",
//                    amount: 500.00
//                )
//            ],
//            issueDate: "2026-11-11",
//            dueDate: "2026-11-11",
//            netAmount: 500.00,
//            deductionValue: 0,
//            benefitCodes:,
//            amount: 500.00,
//            translatedDueDate: "11 November 2026"
//        )
//
//        let stubResponse = AwardDetailsResponse(
//            statusCode: 200,
//            status: "success",
//            data: AwardDetailsData(
//                ameLastIssued: PaymentSection(statusCode: 200, status: "success", data: [previousPip]),
//                ameUpcoming: PaymentSection(statusCode: 200, status: "success", data: [upcomingPip])
//            )
//        )
//
//        let sut = BenefitsContainerViewModel(fetchPayments: { stubResponse })
//
//        #expect(sut.benefits.count == 1)
//        #expect(sut.benefits.first?.amount == "£737.20")
//        #expect(sut.benefits.first?.nextPaymentText == "9 December 2026 (in 2 days)")
//    }
//
//
//    @Test
//    func loadBenefits_whenFetchThrows_setsEmptyBenefits() {
//        struct StubError: Error {}
//
//        let sut = BenefitsContainerViewModel(fetchPayments: { throw StubError() })
//
//        #expect(sut.benefits.isEmpty)
//    }
//
//    @Test
//    func filteredBenefits_whenYourBenefitsSelected_returnsOnlyYourBenefits() {
//        let sut = BenefitsContainerViewModel()
//        sut.selectedTab = .yourBenefits
//
//        let filtered = sut.filteredBenefits
//
//        #expect(filtered.count == 7)
//        #expect(filtered.allSatisfy { $0.category == .yourBenefits })
//    }
//
//    @Test
//    func filteredBenefits_whenOtherBenefitsSelected_returnsEmpty() {
//        let sut = BenefitsContainerViewModel()
//        sut.selectedTab = .otherBenefits
//
//        let filtered = sut.filteredBenefits
//
//        #expect(filtered.isEmpty)
//    }
//
//    @Test
//    func benefitsTab_properties_returnExpectedValues() {
//        #expect(BenefitsTab.allCases == [.yourBenefits, .otherBenefits])
//
//        #expect(BenefitsTab.yourBenefits.id == "yourBenefits")
//        #expect(BenefitsTab.yourBenefits.title == "Your Benefits")
//
//        #expect(BenefitsTab.otherBenefits.id == "otherBenefits")
//        #expect(BenefitsTab.otherBenefits.title == "Other Benefits")
//    }
//    
//    @Test
//    func loadBenefits_mapsExpectedBenefitsFromResponse() {
//        let sut = BenefitsContainerViewModel()
//
//        let dla = sut.benefits.first { $0.title == "Disability Living Allowance" }
//        #expect(dla?.frequency == "Paid every 4 weeks")
//        #expect(dla?.amount == "£500.00")
//        #expect(dla?.nextPaymentText == "14 November 2026")
//        #expect(dla?.category == .yourBenefits)
//
//        let pip = sut.benefits.first { $0.title == "Personal Independence Payment" }
//        #expect(pip?.frequency == "Paid every 4 weeks")
//        #expect(pip?.amount == "£2,000.00")
//        #expect(pip?.nextPaymentText == "14 November 2026")
//        #expect(pip?.category == .yourBenefits)
//
//        let jsa = sut.benefits.first { $0.title == "Jobseeker's Allowance" }
//        #expect(jsa?.frequency == "Paid every 2 weeks")
//        #expect(jsa?.amount == "£500.00")
//        #expect(jsa?.category == .yourBenefits)
//    }
//
//}

