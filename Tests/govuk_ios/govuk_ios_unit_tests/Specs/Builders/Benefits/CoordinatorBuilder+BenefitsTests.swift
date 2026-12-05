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
    
    @Test
        func topicDetail_whenBenefitsTopicAndAccountLinked_returnsBenefitsContainerCoordinator() async {
            let coreData = await CoreDataRepository.arrangeAndLoad
            let container = Container()
            container.analyticsService.register(factory: { MockAnalyticsService() })
            let topic = Topic.arrange(
                context: coreData.viewContext,
                ref: "benefits"
            )
            BenefitsLinkingState.shared.isAccountLinked = true
            defer { BenefitsLinkingState.shared.isAccountLinked = false }

            let subject = CoordinatorBuilder(container: container)
            let coordinator = subject.topicDetail(
                topic,
                navigationController: UINavigationController()
            )

            #expect(coordinator is BenefitsContainerCoordinator)
        }
}
