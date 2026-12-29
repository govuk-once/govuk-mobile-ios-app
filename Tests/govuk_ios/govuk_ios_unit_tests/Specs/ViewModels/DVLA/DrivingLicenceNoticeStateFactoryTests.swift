import Foundation
import Testing

@testable import govuk_ios
@testable import GovKit

@Suite
struct DrivingLicenceNoticeStateFactoryTests {

    private func makeSUT(
        dvlaURLs: DvlaURLs? = nil,
        openURLAction: @escaping (URL, String, Bool) -> Void = { _, _, _ in }
    ) -> DrivingLicenceNoticeStateFactory {
        DrivingLicenceNoticeStateFactory(
            dvlaURLs: dvlaURLs,
            openURLAction: openURLAction
        )
    }

    @Test
    func notFound_returnsNotFoundNoticeWithExpectedCopy() throws {
        let sut = makeSUT()

        let state = sut.notFound

        var noticeViewModel: NotFoundNoticeViewModel?
        if case .notFound(let vm) = state {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.title == String(localized: .DVLA.licenceNotFoundTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceNotFoundBody))
    }

    @Test
    func notAvailable_withNilURLs_usesDefaultDriverDetailsURL() throws {
        var openedURL: URL?
        var openedTitle: String?
        var openedExternal: Bool?
        let sut = makeSUT(
            dvlaURLs: nil,
            openURLAction: { url, title, external in
                openedURL = url
                openedTitle = title
                openedExternal = external
            }
        )

        let state = sut.notAvailable

        var noticeViewModel: NotAvailableNoticeViewModel?
        if case .notAvailable(let vm) = state {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        let expectedButtonTitle = String(localized: .DVLA.licenceNotAvailableButtonTitle)
        #expect(unwrapped.title == String(localized: .DVLA.licenceNotAvailableTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceNotAvailableBody))
        #expect(unwrapped.buttonTitle == expectedButtonTitle)

        unwrapped.action()

        #expect(openedURL == Constants.API.defaultDvlaDriverDetailsUrl)
        #expect(openedTitle == expectedButtonTitle)
        #expect(openedExternal == false)
    }

    @Test
    func revokedMedical_withNilURLs_joinsBodyAndUsesDefaultHealthConditionURL() throws {
        var openedURL: URL?
        var openedTitle: String?
        var openedExternal: Bool?
        let sut = makeSUT(
            dvlaURLs: nil,
            openURLAction: { url, title, external in
                openedURL = url
                openedTitle = title
                openedExternal = external
            }
        )

        let state = sut.revokedMedical

        var noticeViewModel: RevokedForMedicalReasonsNoticeViewModel?
        if case .revokedForMedicalReasons(let vm) = state {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        let expectedBody = [
            String(localized: .DVLA.licenceHasBeenCancelledByDVLA),
            String(localized: .DVLA.licenceCheckWebsiteIfYouCanReapply)
        ].joined(separator: "\n\n")
        let expectedButtonTitle = String(localized: .DVLA.licenceCheckIfYouCanReapplyButtonTitle)

        #expect(unwrapped.title == String(localized: .DVLA.revokedTitle))
        #expect(unwrapped.body == expectedBody)
        #expect(unwrapped.buttonTitle == expectedButtonTitle)

        unwrapped.action()

        #expect(openedURL == Constants.API.defaultLicenceHealthConditionURL)
        #expect(openedTitle == expectedButtonTitle)
        #expect(openedExternal == false)
    }

    @Test
    func disqualified_fixedTerm_createsNoticeWithDateAndDisqualificationsLinkFooter() throws {
        var openedURL: URL?
        var openedTitle: String?
        var openedExternal: Bool?
        let until = Date.arrange(daysFromNow: 30)
        let sut = makeSUT(
            dvlaURLs: nil,
            openURLAction: { url, title, external in
                openedURL = url
                openedTitle = title
                openedExternal = external
            }
        )

        let state = sut.disqualified(for: .fixedTerm(until: until))

        var noticeViewModel: DisqualifiedNoticeViewModel?
        if case .disqualified(let vm) = state {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        let expectedButtonTitle = String(localized: .DVLA.licenceDisqualifiedButtonTitle)
        #expect(unwrapped.title == String(localized: .DVLA.licenceDisqualifiedTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceDisqualifiedBodyFixedTerm))
        #expect(unwrapped.dateRow?.label == String(localized: .DVLA.licenceDisqualifiedDateLabel))
        #expect(unwrapped.dateRow?.formattedDate == DateFormatter.dvlaAccount.string(from: until))

        guard case .link(let buttonTitle, let action) = unwrapped.footer else {
            Issue.record("Expected footer to be .link, got \(unwrapped.footer)")
            return
        }
        #expect(buttonTitle == expectedButtonTitle)

        action()

        #expect(openedURL == Constants.API.defaultDvlaDisqualificationsUrl)
        #expect(openedTitle == expectedButtonTitle)
        #expect(openedExternal == false)
    }

    @Test(arguments: [
        DisqualificationKind.untilExtendedTestPassedNoDate,
        .untilTestPassedNoDate,
        .forLife,
        .pendingSentence
    ])
    func disqualified_noDateVariants_omitsDateRow(kind: DisqualificationKind) throws {
        let sut = makeSUT()

        let state = sut.disqualified(for: kind)

        var noticeViewModel: DisqualifiedNoticeViewModel?
        if case .disqualified(let vm) = state {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.dateRow == nil)
    }

    @Test
    func disqualified_untilTestPassed_usesUntilTestFallbackURL() throws {
        var openedURL: URL?
        let until = Date.arrange(daysFromNow: 60)
        let sut = makeSUT(
            dvlaURLs: nil,
            openURLAction: { url, _, _ in
                openedURL = url
            }
        )

        let state = sut.disqualified(for: .untilTestPassed(until: until))

        var noticeViewModel: DisqualifiedNoticeViewModel?
        if case .disqualified(let vm) = state {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.body == String(localized: .DVLA.licenceDisqualifiedBodyUTPWithDate))
        #expect(unwrapped.dateRow?.formattedDate == DateFormatter.dvlaAccount.string(from: until))

        guard case .link(_, let action) = unwrapped.footer else {
            Issue.record("Expected footer to be .link, got \(unwrapped.footer)")
            return
        }
        action()

        #expect(openedURL == Constants.API.defaultDvlaDisqualificationUntilTestUrl)
    }

    @Test
    func disqualified_shortPeriod_usesStatusTextFooter() throws {
        var openedURL: URL?
        let until = Date.arrange(daysFromNow: 14)
        let sut = makeSUT(
            dvlaURLs: nil,
            openURLAction: { url, _, _ in
                openedURL = url
            }
        )

        let state = sut.disqualified(for: .shortPeriod(until: until, daysRemaining: 14))

        var noticeViewModel: DisqualifiedNoticeViewModel?
        if case .disqualified(let vm) = state {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.body == String(localized: .DVLA.licenceDisqualifiedBodyShortPeriod))
        #expect(unwrapped.dateRow?.formattedDate == DateFormatter.dvlaAccount.string(from: until))

        var statusText: String?
        if case .statusText(let text) = unwrapped.footer {
            statusText = text
        }
        #expect(statusText == String(localized: .DVLA.licenceDisqualifiedDaysRemaining(14)))
        #expect(openedURL == nil)
    }
}
