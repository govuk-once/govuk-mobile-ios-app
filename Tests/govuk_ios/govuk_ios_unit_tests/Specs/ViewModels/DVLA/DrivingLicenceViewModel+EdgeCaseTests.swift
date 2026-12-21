//
//  DrivingLicenceViewModel+EdgeCaseTests.swift
//
//  Edge-case, disqualification-kind, retry, clipboard, and fallback tests
//  for DrivingLicenceViewModel.
//

import Foundation
import Testing
import UIKit

@testable import govuk_ios
@testable import GovKit

// MARK: - 1. Disqualification Notice States

@Suite("DrivingLicenceViewModel - Disqualification Notice")
struct DrivingLicenceDisqualificationTests {

    @Test(arguments: [
        DisqualificationCase(
            statusQualifier: .untilTestPassed,
            disqualifiedUntil: .arrange(daysFromNow: 30),
            expectedBody: String(localized: .DVLA.licenceDisqualifiedBodyUTPWithDate),
            expectsDateRow: true,
            expectsLinkFooter: true
        ),
        DisqualificationCase(
            statusQualifier: .untilExtendedTestPassed,
            disqualifiedUntil: nil,
            expectedBody: String(localized: .DVLA.licenceDisqualifiedBodyUETPNoDate),
            expectsDateRow: false,
            expectsLinkFooter: true
        ),
        DisqualificationCase(
            statusQualifier: .forLife,
            disqualifiedUntil: nil,
            expectedBody: String(localized: .DVLA.licenceDisqualifiedBodyForLife),
            expectsDateRow: false,
            expectsLinkFooter: true
        ),
        DisqualificationCase(
            statusQualifier: .pendingSentence,
            disqualifiedUntil: nil,
            expectedBody: String(localized: .DVLA.licenceDisqualifiedBodyPendingSentence),
            expectsDateRow: false,
            expectsLinkFooter: true
        )
    ])
    fileprivate func viewDidAppear_disqualifiedKindsWithLinkFooter_createsExpectedNotice(
        testCase: DisqualificationCase
    ) async throws {
        let harness = DrivingLicenceTestHarness()
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(
                licenceStatus: .disqualified,
                statusQualifier: testCase.statusQualifier,
                disqualifiedUntil: testCase.disqualifiedUntil
            )
        )
        let sut = harness.makeSUT()

        await sut.viewDidAppear()

        let notice = try extractDisqualifiedNotice(from: sut.viewState)
        #expect(notice.title == String(localized: .DVLA.licenceDisqualifiedTitle))
        #expect(notice.body == testCase.expectedBody)

        if let expectedDate = testCase.disqualifiedUntil, testCase.expectsDateRow {
            #expect(notice.dateRow?.label == String(localized: .DVLA.licenceDisqualifiedDateLabel))
            #expect(notice.dateRow?.formattedDate == DateFormatter.dvlaAccount.string(from: expectedDate))
        } else {
            #expect(notice.dateRow == nil)
        }

        if testCase.expectsLinkFooter {
            guard case .link(let buttonTitle, _) = notice.footer else {
                Issue.record("Expected .link footer, got \(notice.footer)")
                return
            }
            #expect(buttonTitle == String(localized: .DVLA.licenceDisqualifiedButtonTitle))
        }
    }

    @Test
    func viewDidAppear_disqualifiedFixedTerm_createsDateRowAndLinkFooter() async throws {
        let harness = DrivingLicenceTestHarness()
        let untilDate = Date.arrange(daysFromNow: 55)
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(
                licenceStatus: .disqualified,
                statusQualifier: nil,
                disqualifiedUntil: untilDate
            )
        )
        let sut = harness.makeSUT()

        await sut.viewDidAppear()

        let notice = try extractDisqualifiedNotice(from: sut.viewState)
        #expect(notice.body == String(localized: .DVLA.licenceDisqualifiedBodyFixedTerm))
        #expect(notice.dateRow?.formattedDate == DateFormatter.dvlaAccount.string(from: untilDate))
    }

    @Test
    func viewDidAppear_disqualifiedShortPeriod_createsStatusTextFooter() async throws {
        let harness = DrivingLicenceTestHarness()
        let untilDate = Date.arrange(daysFromNow: 10)
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(
                licenceStatus: .disqualified,
                statusQualifier: .shortPeriodDisqualification,
                disqualifiedUntil: untilDate
            )
        )
        let sut = harness.makeSUT()

        await sut.viewDidAppear()

        let notice = try extractDisqualifiedNotice(from: sut.viewState)
        guard case .statusText(let text) = notice.footer else {
            Issue.record("Expected .statusText footer, got \(notice.footer)")
            return
        }
        #expect(!text.isEmpty)
    }

    @Test
    func viewDidAppear_disqualifiedWithNilKind_fallsBackToNotAvailableNotice() async throws {
        let harness = DrivingLicenceTestHarness()
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(
                licenceStatus: .disqualified,
                statusQualifier: nil,
                disqualifiedUntil: nil
            )
        )
        let sut = harness.makeSUT()

        await sut.viewDidAppear()

        var notice: NotAvailableNoticeViewModel?
        if case .notice(.notAvailable(let vm)) = sut.viewState {
            notice = vm
        }
        let unwrapped = try #require(notice)
        #expect(unwrapped.title == String(localized: .DVLA.licenceNotAvailableTitle))
    }
}

fileprivate extension DrivingLicenceDisqualificationTests {
    struct DisqualificationCase: Sendable {
        let statusQualifier: LicenceStatusQualifier
        let disqualifiedUntil: Date?
        let expectedBody: String
        let expectsDateRow: Bool
        let expectsLinkFooter: Bool
    }

    func extractDisqualifiedNotice(
        from viewState: DrivingLicenceViewModel.ViewState
    ) throws -> DisqualifiedNoticeViewModel {
        guard case .notice(.disqualified(let vm)) = viewState else {
            Issue.record("Expected .notice(.disqualified), got \(viewState)")
            throw CancellationError()
        }
        return vm
    }
}

// MARK: - 2. Licence Status Routing

@Suite("DrivingLicenceViewModel - Licence Status Routing")
struct DrivingLicenceStatusRoutingTests {

    @Test(arguments: [
        DrivingLicenceStatus.revoked,
        .refused,
        .refusedForMedicalReasons
    ])
    func viewDidAppear_nonDisqualifiedUnavailableStatuses_createsNotAvailableNotice(
        status: DrivingLicenceStatus
    ) async throws {
        let harness = DrivingLicenceTestHarness()
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: status)
        )
        let sut = harness.makeSUT()

        await sut.viewDidAppear()

        var notice: NotAvailableNoticeViewModel?
        if case .notice(.notAvailable(let vm)) = sut.viewState {
            notice = vm
        }
        let unwrapped = try #require(notice)
        #expect(unwrapped.title == String(localized: .DVLA.licenceNotAvailableTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceNotAvailableBody))
    }
}

// MARK: - 3. Transient Errors & Retry Behaviour

@Suite("DrivingLicenceViewModel - Transient Errors")
struct DrivingLicenceTransientErrorTests {

    @Test(arguments: [
        DVLADomainError.networkUnavailable,
        .unrecognisedAPIError(.init(code: "RGOV-404-404",
                                    message: "unknown error",
                                    statusCode: 404)),
        .decodingError
    ])
    func viewDidAppear_transientErrors_setsErrorStateWithoutLatchingLoaded(
        error: DVLADomainError
    ) async throws {
        let harness = DrivingLicenceTestHarness()
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .failure(error)
        let sut = harness.makeSUT()

        await sut.viewDidAppear()

        guard case .error(let errorViewModel) = sut.viewState else {
            Issue.record("Expected .error state, got \(sut.viewState)")
            return
        }
        #expect(errorViewModel.title == String(localized: .DVLA.licenceSummaryErrorTitle))

        // Transient errors should not set hasLoadedLicence, so a subsequent appear retries.
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .success(.arrange)
        await sut.viewDidAppear()

        #expect(harness.mockDvlaService._fetchDrivingLicenceCallCount == 2)
        guard case .loaded = sut.viewState else {
            Issue.record("Expected .loaded after retry, got \(sut.viewState)")
            return
        }
    }
}


// MARK: - 4. State Wiring & Config Fallbacks

@Suite("DrivingLicenceViewModel - State Wiring & Fallbacks")
struct DrivingLicenceWiringAndFallbackTests {

    @Test
    func viewDidAppear_loadedState_forwardsEntitlementsToCategoriesAction() async throws {
        let harness = DrivingLicenceTestHarness()
        let expectedEntitlements: [Entitlement] = [.arrange]
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(entitlements: expectedEntitlements)
        )

        var receivedEntitlements: [Entitlement]?
        let sut = harness.makeSUT(
            categoriesAction: { receivedEntitlements = $0 }
        )

        await sut.viewDidAppear()

        guard case .loaded(let loadedState) = sut.viewState else {
            Issue.record("Expected .loaded state, got \(sut.viewState)")
            return
        }
        let categoriesRow = try #require(
            loadedState.categories.listContent.first?.rows.first as? NavigationRow
        )
        categoriesRow.action()

        #expect(receivedEntitlements?.count == expectedEntitlements.count)

        let trackedEvent = try #require(harness.mockAnalyticsService._trackedEvents.first)
        #expect(trackedEvent.name == "Navigation")
        #expect(trackedEvent.params?["text"] as? String == String(localized: .DVLA.licenceVehicleTypesButtonTitle))
        #expect(trackedEvent.params?["section"] as? String == "Driving")
    }

    @Test
    func viewDidAppear_nilDvlaUrls_usesDefaultDriverDetailsURLOnError() async throws {
        let harness = DrivingLicenceTestHarness()
        harness.mockConfigService._dvlaUrls = nil
        harness.mockDvlaService._stubbedFetchDrivingLicenceResult = .failure(.networkUnavailable)

        var openedURL: URL?
        let sut = harness.makeSUT(openURLAction: { openedURL = $0 })

        await sut.viewDidAppear()

        guard case .error(let errorViewModel) = sut.viewState else {
            Issue.record("Expected .error state, got \(sut.viewState)")
            return
        }
        let defaultURL = Constants.API.defaultDvlaDriverDetailsUrl
        let expectedButtonTitle = String(localized: .DVLA.licenceSummaryErrorButtonTitle)
        let expectedBody = String(
            localized: .DVLA.licenceSummaryErrorBody(
                buttonTitle: expectedButtonTitle,
                url: defaultURL.absoluteString
            )
        )
        #expect(errorViewModel.markdownBody == expectedBody)

        errorViewModel.openURLAction(defaultURL)
        #expect(openedURL == defaultURL)
    }
}

// MARK: - Shared Test Support

private struct DrivingLicenceTestHarness {
    let mockAnalyticsService = MockAnalyticsService()
    let mockDvlaService = MockDVLAService()
    let mockConfigService = MockAppConfigService()

    func makeSUT(
        categoriesAction: @escaping ([Entitlement]) -> Void = { _ in },
        openURLAction: @escaping (URL) -> Void = { _ in }
    ) -> DrivingLicenceViewModel {
        DrivingLicenceViewModel(
            analyticsService: mockAnalyticsService,
            dvlaService: mockDvlaService,
            configService: mockConfigService,
            categoriesAction: categoriesAction,
            openURLAction: openURLAction
        )
    }
}
