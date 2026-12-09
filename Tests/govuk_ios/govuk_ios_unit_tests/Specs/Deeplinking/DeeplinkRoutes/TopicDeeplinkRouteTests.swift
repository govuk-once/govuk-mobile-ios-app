import Foundation
import Testing
import UIKit

@testable import govuk_ios

@Suite
@MainActor
struct TopicDeeplinkRouteTests {
    @Test
    func pattern_returnsExpectedValue() {
        let subject = TopicDeeplinkRoute(coordinatorBuilder: MockCoordinatorBuilder.mock)

        #expect(subject.pattern == "/topics/:ref")
    }

    @Test
    func action_knownRef_showsTopic() async throws {
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let subject = TopicDeeplinkRoute(coordinatorBuilder: mockCoordinatorBuilder)
        let parentCoordinator = await mockCoordinatorBuilder._mockHomeCoordinator

        try subject.action(
            parent: parentCoordinator,
            params: ["ref": "driving-transport"]
        )

        #expect(parentCoordinator._receivedShowTopicRef == "driving-transport")
    }

    @Test
    func action_unknownRef_throwsError() async {
        let mockCoordinatorBuilder = MockCoordinatorBuilder.mock
        let subject = TopicDeeplinkRoute(coordinatorBuilder: mockCoordinatorBuilder)
        let parentCoordinator = await mockCoordinatorBuilder._mockHomeCoordinator
        parentCoordinator._stubbedShowTopicResult = false

        #expect(throws: TopicDeeplinkRoute.TopicDeeplinkError.topicNotFound("universal-credit")) {
            try subject.action(
                parent: parentCoordinator,
                params: ["ref": "universal-credit"]
            )
        }
        #expect(parentCoordinator._receivedShowTopicRef == "universal-credit")
    }

    @Test
    func action_nonHomeParent_doesNothing() {
        let subject = TopicDeeplinkRoute(coordinatorBuilder: MockCoordinatorBuilder.mock)

        #expect(throws: Never.self) {
            try subject.action(
                parent: MockBaseCoordinator(),
                params: ["ref": "driving-transport"]
            )
        }
    }
}
