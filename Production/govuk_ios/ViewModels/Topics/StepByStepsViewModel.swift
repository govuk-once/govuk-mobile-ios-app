import Foundation
import GovKit

class StepByStepsViewModel: TopicDetailViewModelInterface {
    var errorViewModel: AppErrorViewModel?
    var commerceItems = [TopicCommerceItem]()
    private let content: [TopicDetailResponse.Content]
    private let analyticsService: AnalyticsServiceInterface
    private let activityService: ActivityServiceInterface
    private let selectedAction: (TopicDetailResponse.Content) -> Void

    init(content: [TopicDetailResponse.Content],
         analyticsService: AnalyticsServiceInterface,
         activityService: ActivityServiceInterface,
         selectedAction: @escaping (TopicDetailResponse.Content) -> Void) {
        self.content = content
        self.activityService = activityService
        self.analyticsService = analyticsService
        self.selectedAction = selectedAction
    }

    var isLoaded: Bool = true

    var title: String {
        String(localized: .Topics.topicDetailStepByStepHeader)
    }

    var description: String? {
        nil
    }

    lazy var sections: [GroupedListSection] = {
        [
            GroupedListSection(
                heading: nil,
                rows: content.map { createContentRow($0) },
                footer: nil
            )
        ]
    }()

    func trackScreen(screen: TrackableScreen) {
        analyticsService.track(screen: screen)
    }

    func trackEcommerce() {
        let eCommerceEvent = AppEvent.viewItemList(
            name: "Topics",
            id: String(localized: .Topics.topicDetailStepByStepHeader),
            items: commerceItems
        )
        analyticsService.track(event: eCommerceEvent)
    }

    private func createContentRow(_ content: TopicDetailResponse.Content) -> LinkRow {
        createCommerceItem(
            content,
            category: String(localized: .Topics.topicDetailStepByStepHeader)
        )
        return LinkRow(
            id: UUID().uuidString,
            title: content.title,
            body: nil,
            showLinkImage: false,
            action: { [weak self] in
                self?.openContent(content: content)
            }
        )
    }

    private func openContent(content: TopicDetailResponse.Content) {
        selectedAction(content)
        activityService.save(topicContent: content)
        trackLinkEvent(content)
    }

    private func trackLinkEvent(_ content: TopicDetailResponse.Content) {
        let event = AppEvent.topicLinkNavigation(
            content: content,
            sectionTitle: String(localized: .Topics.topicDetailStepByStepHeader)
        )
        analyticsService.track(event: event)
        guard let commerceEvent = createCommerceEvent(content.title) else { return }
        analyticsService.track(event: commerceEvent)
    }
}
