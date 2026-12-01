import FactoryKit
import Testing
import UIKit

@testable import govuk_ios

@Suite
@MainActor
struct CoordinatorBuilderBenefitsTests {

    @Test
    func benefitsContainer_returnsExpectedResult() {
        let container = Container()
        container.analyticsService.register(factory: { MockAnalyticsService() })
        let subject = CoordinatorBuilder(container: container)

        let coordinator = subject.benefitsContainer(
            navigationController: UINavigationController(),
            viewControllerBuilder: ViewControllerBuilder(),
            topic: StubDisplayableTopic()
        )

        #expect(coordinator is BenefitsContainerCoordinator)
    }
}

//private struct StubDisplayableTopic: DisplayableTopic {
//    let ref: String = "benefits"
//    let title: String = "Benefits"
//    let topicDescription: String? = "Benefits description"
//}

