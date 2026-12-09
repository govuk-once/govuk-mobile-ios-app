import Foundation

struct TopicDeeplinkRoute: DeeplinkRoute {
    private let coordinatorBuilder: CoordinatorBuilder

    init(coordinatorBuilder: CoordinatorBuilder) {
        self.coordinatorBuilder = coordinatorBuilder
    }

    var pattern: URLPattern {
        "/topics/:ref"
    }

    @MainActor
    func action(parent: BaseCoordinator, params: [String: String]) throws {
        guard let homeCoordinator = parent as? HomeCoordinator else { return }
        let ref = params["ref"] ?? ""
        guard homeCoordinator.showTopic(ref: ref) else {
            throw TopicDeeplinkError.topicNotFound(ref)
        }
    }

    enum TopicDeeplinkError: LocalizedError, Equatable {
        case topicNotFound(String)

        var errorDescription: String? {
            switch self {
            case .topicNotFound(let ref):
                return "Topic deeplink: no top-level topic with ref '\(ref)'"
            }
        }
    }
}
