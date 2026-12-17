import Foundation
import UIKit
import Testing

@testable import govuk_ios

@Suite
struct BannerBuilderTests {

    @Test
    func buildBannerGroups_withOnlyInformationBanners_returnsEmptyPriorityGroup() {
        let mockConfigService = MockAppConfigService()
        mockConfigService._stubbedEmergencyBanners = [
            .init(
                id: "info1",
                title: "Info 1",
                body: "Information banner 1",
                link: nil,
                type: "information",
                allowsDismissal: true
            ),
            .init(
                id: "info2",
                title: "Info 2",
                body: "Information banner 2",
                link: nil,
                type: "information",
                allowsDismissal: true
            )
        ]

        let subject = BannerBuilder(
            userDefaultsService: MockUserDefaultsService(),
            configService: mockConfigService,
            analyticsService: MockAnalyticsService(),
            urlOpener: MockURLOpener(),
            chatEnabled: false,
            openURLAction: { _ in },
            updateWidgetsAction: { }
        )

        let groups = subject.buildBannerGroups()

        #expect(groups.priorityBanners.isEmpty)
        #expect(groups.informationBanners.count == 2)
    }

    @Test
    func buildBannerGroups_withOnlyPriorityBanners_returnsEmptyInformationGroup() {
        let mockConfigService = MockAppConfigService()
        mockConfigService._stubbedEmergencyBanners = [
            .init(
                id: "emergency",
                title: "Emergency",
                body: "National emergency",
                link: nil,
                type: "national-emergency",
                allowsDismissal: true
            ),
            .init(
                id: "death",
                title: "Death",
                body: "Notable death",
                link: nil,
                type: "notable-death",
                allowsDismissal: true
            )
        ]

        let subject = BannerBuilder(
            userDefaultsService: MockUserDefaultsService(),
            configService: mockConfigService,
            analyticsService: MockAnalyticsService(),
            urlOpener: MockURLOpener(),
            chatEnabled: false,
            openURLAction: { _ in },
            updateWidgetsAction: { }
        )

        let groups = subject.buildBannerGroups()

        #expect(groups.priorityBanners.count == 2)
        #expect(groups.informationBanners.isEmpty)
    }

    @Test
    func buildBannerGroups_withMixedBanners_splitsBothGroups() {
        let mockConfigService = MockAppConfigService()
        mockConfigService._stubbedEmergencyBanners = [
            .init(
                id: "emergency",
                title: "Emergency",
                body: "National emergency",
                link: nil,
                type: "national-emergency",
                allowsDismissal: true
            ),
            .init(
                id: "info",
                title: "Info",
                body: "Information",
                link: nil,
                type: "information",
                allowsDismissal: true
            ),
            .init(
                id: "local",
                title: "Local",
                body: "Local emergency",
                link: nil,
                type: "local-emergency",
                allowsDismissal: true
            )
        ]

        let subject = BannerBuilder(
            userDefaultsService: MockUserDefaultsService(),
            configService: mockConfigService,
            analyticsService: MockAnalyticsService(),
            urlOpener: MockURLOpener(),
            chatEnabled: false,
            openURLAction: { _ in },
            updateWidgetsAction: { }
        )

        let groups = subject.buildBannerGroups()

        #expect(groups.priorityBanners.count == 2)
        #expect(groups.informationBanners.count == 1)
    }

    @Test
    func buildBannerGroups_populatesBannersEcommerceItemsWithAllBanners() {
        let mockConfigService = MockAppConfigService()
        mockConfigService._stubbedEmergencyBanners = [
            .init(
                id: "emergency",
                title: "Emergency",
                body: "National emergency",
                link: nil,
                type: "national-emergency",
                allowsDismissal: true
            ),
            .init(
                id: "info",
                title: "Info",
                body: "Information",
                link: nil,
                type: "information",
                allowsDismissal: true
            )
        ]

        let subject = BannerBuilder(
            userDefaultsService: MockUserDefaultsService(),
            configService: mockConfigService,
            analyticsService: MockAnalyticsService(),
            urlOpener: MockURLOpener(),
            chatEnabled: false,
            openURLAction: { _ in },
            updateWidgetsAction: { }
        )

        _ = subject.buildBannerGroups()

        #expect(subject.bannersECommerceItems.count == 2)
    }
}
