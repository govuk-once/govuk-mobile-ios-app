import Foundation
import GovKit
import SwiftUI
import Testing
import UIKit

@testable import govuk_ios

@Suite
@MainActor
struct ViewControllerBuilderBenefitsTests {

    @Test
    func makeBenefitsContainer_returnsExpectedResult() async {
        let coreData = await CoreDataRepository.arrangeAndLoad
        let subject = ViewControllerBuilder()
        let result = subject.makeBenefitsContainerView(
            topic: StubDisplayableTopic(),
            topicsService: MockTopicsService(),
            analyticsService: MockAnalyticsService(),
            activityService: MockActivityService(context: coreData.viewContext),
            subtopicAction: { _ in },
            stepByStepAction: { _ in },
            openAction: { _ in },
            benefitsService: MockBenefitsService(),
            paymentHistoryAction: { _ in }
        )

        let hostingController = result as? HostingViewController<
            BenefitsContainerView<TopicDetailView<TopicDetailViewModel>>
        >
        #expect(hostingController?.rootView != nil)
        #expect(result.title == "Benefits")
        #expect(result.view.backgroundColor == .clear)
        #expect(result.navigationItem.largeTitleDisplayMode == .always)
    }

    @Test
    func makeBenefitsPaymentHistoryView_returnsExpectedResult() {
        let subject = ViewControllerBuilder()
        let result = subject.makeBenefitsPaymentHistoryView(
            paymentHistory: BenefitPaymentHistory(
                benefitName: "State Pension",
                benefitShortName: "SP",
                frequency: "Usually every 4 weeks",
                guidanceURL: nil,
                payments: [.arrange]
            ),
            openURLAction: { _ in },
            dismissAction: { }
        )

        let hostingController = result as? HostingViewController<BenefitsPaymentHistoryView>
        #expect(hostingController?.rootView != nil)
        #expect(result.navigationItem.largeTitleDisplayMode == .never)
    }

    @Test
    func makeBenefitsLinkingAccountView_returnsExpectedResult() {
        let subject = ViewControllerBuilder()
        let result = subject.makeBenefitsLinkingAccountView(
            linkAction: { },
            dismissAction: { }
        )

        let hostingController = result as? HostingViewController<BenefitsLinkingAccountView>
        #expect(hostingController?.rootView != nil)
        #expect(result.view.backgroundColor == .clear)
        #expect(result.navigationItem.largeTitleDisplayMode == .always)
    }

    @Test
    func makeBenefitsLinkingConfirmationView_returnsExpectedResult() {
        let subject = ViewControllerBuilder()
        let result = subject.makeBenefitsLinkingConfirmationView(
            continueAction: { }
        )

        let hostingController = result as? HostingViewController<BenefitsAccountConfirmationView>
        #expect(hostingController?.rootView != nil)
        #expect(result.view.backgroundColor == .clear)
        #expect(result.navigationItem.largeTitleDisplayMode == .always)
    }
}

struct StubDisplayableTopic: DisplayableTopic {
    let ref: String = "benefits"
    let title: String = "Benefits"
    let topicDescription: String? = "Benefits description"
}

