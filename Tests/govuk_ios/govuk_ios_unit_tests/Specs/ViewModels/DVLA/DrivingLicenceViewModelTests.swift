import Foundation
import Testing

@testable import govuk_ios
@testable import GovKit

@Suite
struct DrivingLicenceViewModelTests {

    var mockAnalyticsService: MockAnalyticsService!
    var mockDvlaService: MockDVLAService!
    var mockConfigService: MockAppConfigService!

    init() {
        mockAnalyticsService = MockAnalyticsService()
        mockDvlaService = MockDVLAService()
        mockConfigService = MockAppConfigService()
    }

    private func makeSUT() -> DrivingLicenceViewModel {
        DrivingLicenceViewModel(
            analyticsService: mockAnalyticsService,
            dvlaService: mockDvlaService,
            configService: mockConfigService,
            categoriesAction: { _ in },
            openURLAction: { _ in }
        )
    }

    @Test
    func viewDidAppear_fetchesLicence() async {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(.arrange)
        let sut = makeSUT()
        await sut.viewDidAppear()
        #expect(mockDvlaService._fetchDrivingLicenceCallCount == 1)
    }

    @Test
    func viewDidAppear_fetchLicenceSuccess_createsDrivingLicenceSummaryViewModel() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceNumber: "ABC123DE")
        )
        let sut = makeSUT()
        await sut.viewDidAppear()
        var licenceSummaryViewModel: DrivingLicenceSummaryViewModel?
        if case .loaded(let loadedState) = sut.viewState {
            licenceSummaryViewModel = loadedState.licenceSummary
        }
        let unwrappedLicenceSummaryViewModel = try #require(licenceSummaryViewModel)
        #expect(unwrappedLicenceSummaryViewModel.licenceNumber == "ABC123DE")
    }

    @Test
    func viewDidAppear_fetchLicenceSuccess_createsDrivingRecordViewModel() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(.arrange)
        let sut = makeSUT()
        await sut.viewDidAppear()
        var drivingRecordViewModel: DrivingRecordViewModel?
        if case .loaded(let loadedState) = sut.viewState {
            drivingRecordViewModel = loadedState.drivingRecord
        }
        let unwrappedDrivingRecordViewModel = try #require(drivingRecordViewModel)
        let drivingRecordRow = try #require(unwrappedDrivingRecordViewModel.listContent.first?.rows.first)
        #expect(drivingRecordRow.title == String(localized: .DVLA.drivingRecordButtonTitle))
    }

    @Test
    func viewDidAppear_fetchLicenceSuccess_createsCategoriesViewModel() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(.arrange)
        let sut = makeSUT()
        await sut.viewDidAppear()
        var categoriesViewModel: LicenceCategoriesSectionViewModel?
        if case .loaded(let loadedState) = sut.viewState {
            categoriesViewModel = loadedState.categories
        }
        let unwrappedCategoriesViewModel = try #require(categoriesViewModel)
        let categoriesRow = try #require(unwrappedCategoriesViewModel.listContent.first?.rows.first)
        #expect(categoriesRow.title == String(localized: .DVLA.licenceVehicleTypesButtonTitle))
    }

    @Test(arguments: [
        DrivingLicenceStatus.surrendered,
        .surrenderedVoluntarily,
        .surrenderedForMedicalReasons,
        .exchanged
    ])
    func viewDidAppear_fetchLicenceSuccess_licenceStatusSurrenderedOrExchanged_createsNoticeViewModel(status: DrivingLicenceStatus) async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: status)
        )
        let sut = makeSUT()
        await sut.viewDidAppear()
        var noticeViewModel: NotFoundNoticeViewModel?
        if case .notice(.notFound(let vm)) = sut.viewState {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.title == String(localized: .DVLA.licenceNotFoundTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceNotFoundBody))
    }

    @Test
    func viewDidAppear_fetchLicenceSuccess_licenceStatusUnknown_createsNoticeViewModel() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: .unknown)
        )
        let sut = makeSUT()
        await sut.viewDidAppear()
        var noticeViewModel: NotAvailableNoticeViewModel?
        if case .notice(.notAvailable(let vm)) = sut.viewState {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.title == String(localized: .DVLA.licenceNotAvailableTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceNotAvailableBody))
    }

    @Test
    func viewDidAppear_fetchLicenceFailure_createsErrorViewModel() async throws {
        let mockDriverDetailsURLString = "https://dvla.gov.uk/driver-details"
        mockDvlaService._stubbedFetchDrivingLicenceResult = .failure(.serviceUnavailable(statusCode: nil))
        mockConfigService._dvlaUrls = .arrange(driverDetails: mockDriverDetailsURLString)
        let sut = makeSUT()
        await sut.viewDidAppear()
        var errorViewModel: InlineActionErrorViewModel?
        if case .error(let error) = sut.viewState {
            errorViewModel = error
        }
        #expect(errorViewModel?.title == String(localized: .DVLA.licenceSummaryErrorTitle))
        let expectedButtonTitle = String(localized: .DVLA.licenceSummaryErrorButtonTitle)
        let expectedMarkdownBody = String(localized: .DVLA.licenceSummaryErrorBody(
            buttonTitle: expectedButtonTitle,
            url: mockDriverDetailsURLString)
        )
        #expect(errorViewModel?.markdownBody == expectedMarkdownBody)
        errorViewModel?.openURLAction(URL(string: mockDriverDetailsURLString)!)
        let trackedEvent = try #require(mockAnalyticsService._trackedEvents.first)
        #expect(trackedEvent.name == "Navigation")
        #expect(trackedEvent.params?["text"] as? String == expectedButtonTitle)
        #expect(trackedEvent.params?["url"] as? String == mockDriverDetailsURLString)
        #expect(trackedEvent.params?["external"] as? Bool == true)
        #expect(trackedEvent.params?["section"] as? String == "Driving")
        #expect(trackedEvent.params?["type"] as? String == "Button")
    }

    @Test
    func viewDidAppear_fetchLicenceFailure_licenceNotAvailable_createsNoticeViewModel() async throws {
        let mockDriverDetailsURLString = "https://driver-and-vehicles-account.service.gov.uk/"
        mockDvlaService._stubbedFetchDrivingLicenceResult = .failure(.notAvailable())
        mockConfigService._dvlaUrls = .arrange(account: mockDriverDetailsURLString)
        let sut = makeSUT()
        await sut.viewDidAppear()
        var noticeViewModel: NotAvailableNoticeViewModel?
        if case .notice(.notAvailable(let vm)) = sut.viewState {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.title == String(localized: .DVLA.licenceNotAvailableTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceNotAvailableBody))

        unwrapped.action()
        let trackedEvent = try #require(mockAnalyticsService._trackedEvents.first)
        #expect(trackedEvent.name == "Navigation")
        #expect(trackedEvent.params?["text"] as? String == String(localized: .DVLA.licenceNotAvailableButtonTitle))
        #expect(trackedEvent.params?["url"] as? String == mockDriverDetailsURLString)
        #expect(trackedEvent.params?["external"] as? Bool == false)
        #expect(trackedEvent.params?["section"] as? String == "Driving")
        #expect(trackedEvent.params?["type"] as? String == "Button")
    }

    @Test(arguments: [
        LicenceStatusQualifier.photoLicenceInvitationSent,
        LicenceStatusQualifier.forReassessmentOnly
        ])
        func viewDidAppear_fetchLicenceSuccess_unavailableStatusQualifier_createsNotAvailableNoticeViewModel(
            statusQualifier: LicenceStatusQualifier
        ) async throws {
            let mockDriverDetailsURLString = "https://driver-and-vehicles-account.service.gov.uk/"
            mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
                .arrange(licenceStatus: .valid, statusQualifier: statusQualifier)
            )
            mockConfigService._dvlaUrls = .arrange(account: mockDriverDetailsURLString)
            let sut = makeSUT()

            await sut.viewDidAppear()

            var noticeViewModel: NotAvailableNoticeViewModel?
            if case .notice(.notAvailable(let vm)) = sut.viewState {
                noticeViewModel = vm
            }
            let unwrapped = try #require(noticeViewModel)
            #expect(unwrapped.title == String(localized: .DVLA.licenceNotAvailableTitle))
            #expect(unwrapped.body == String(localized: .DVLA.licenceNotAvailableBody))

            unwrapped.action()
            let trackedEvent = try #require(mockAnalyticsService._trackedEvents.first)
            #expect(trackedEvent.name == "Navigation")
            #expect(trackedEvent.params?["text"] as? String == String(localized: .DVLA.licenceNotAvailableButtonTitle))
            #expect(trackedEvent.params?["url"] as? String == mockDriverDetailsURLString)
            #expect(trackedEvent.params?["external"] as? Bool == false)
            #expect(trackedEvent.params?["section"] as? String == "Driving")
            #expect(trackedEvent.params?["type"] as? String == "Button")
        }

    // MARK: - Available / Non-Unavailable Status Qualifier Tests
    @Test
    func viewDidAppear_fetchLicenceSuccess_nilStatusQualifier_loadsLicence() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: .valid, statusQualifier: nil)
        )
        let sut = makeSUT()

        await sut.viewDidAppear()

        var loadedState: DrivingLicenceViewModel.LoadedState?
        if case .loaded(let state) = sut.viewState {
            loadedState = state
        }
        #expect(loadedState != nil)
    }

    @Test(arguments: [
        LicenceStatusQualifier.shortPeriodDisqualification,
        .untilTestPassed,
        .untilExtendedTestPassed,
        .pendingSentence,
        .forLife,
        .unknown
    ])
    func viewDidAppear_fetchLicenceSuccess_nonUnavailableStatusQualifier_loadsLicence(
        statusQualifier: LicenceStatusQualifier
    ) async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: .valid, statusQualifier: statusQualifier)
        )
        let sut = makeSUT()

        await sut.viewDidAppear()

        var loadedState: DrivingLicenceViewModel.LoadedState?
        if case .loaded(let state) = sut.viewState {
            loadedState = state
        }
        #expect(loadedState != nil)
    }

    @Test
    func viewDidAppear_fetchLicenceFailure_licenceNotFound_createsNoticeViewModel() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .failure(.notFound())
        let sut = makeSUT()
        await sut.viewDidAppear()
        var noticeViewModel: NotFoundNoticeViewModel?
        if case .notice(.notFound(let vm)) = sut.viewState {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.title == String(localized: .DVLA.licenceNotFoundTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceNotFoundBody))
    }

    @Test
    func licenceStatusViewModelAction_tracksOpenURLEvent() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: .expired)
        )
        mockConfigService._dvlaUrls = .arrange(renewLicence: "https://renewLicence.com")

        let sut = makeSUT()
        await sut.viewDidAppear()
        var licenceSummaryViewModel: DrivingLicenceSummaryViewModel?
        if case .loaded(let loadedState) = sut.viewState {
            licenceSummaryViewModel = loadedState.licenceSummary
        }
        let unwrappedLicenceSummaryViewModel = try #require(licenceSummaryViewModel)
        unwrappedLicenceSummaryViewModel.licenceStatusViewModel.buttonAction?()
        let trackedEvent = try #require(mockAnalyticsService._trackedEvents.first)
        #expect(trackedEvent.name == "Navigation")
        #expect(trackedEvent.params?["text"] as? String == String(localized: .DVLA.renewLicenceButtonTitle))
        #expect(trackedEvent.params?["url"] as? String == "https://renewLicence.com")
        #expect(trackedEvent.params?["section"] as? String == "Driving")
        #expect(trackedEvent.params?["type"] as? String == "Button")
    }

    @Test
    func licenceCategoriesSectionViewModelAction_tracksNavigationEvent() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(.arrange)
        let sut = makeSUT()
        await sut.viewDidAppear()
        var categoriesViewModel: LicenceCategoriesSectionViewModel?
        if case .loaded(let loadedState) = sut.viewState {
            categoriesViewModel = loadedState.categories
        }
        let unwrappedCategoriesViewModel = try #require(categoriesViewModel)
        let categoriesRow = try #require(unwrappedCategoriesViewModel.listContent.first?.rows.first as? NavigationRow)
        categoriesRow.action()

        let trackedEvent = try #require(mockAnalyticsService._trackedEvents.first)
        #expect(trackedEvent.name == "Navigation")
        #expect(trackedEvent.params?["text"] as? String == String(localized: .DVLA.licenceVehicleTypesButtonTitle))
        #expect(trackedEvent.params?["section"] as? String == "Driving")
        #expect(trackedEvent.params?["type"] as? String == "Button")
    }
}

// MARK: - Tests for Revoked Licence...
extension DrivingLicenceViewModelTests {

    private func makeSUT(
        openURLAction: @escaping (URL) -> Void
    ) -> DrivingLicenceViewModel {
        DrivingLicenceViewModel(
            analyticsService: mockAnalyticsService,
            dvlaService: mockDvlaService,
            configService: mockConfigService,
            categoriesAction: { _ in },
            openURLAction: openURLAction
        )
    }

    @Test
    func viewDidAppear_calledMultipleTimesAfterSuccess_fetchesLicenceOnlyOnce() async {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(.arrange)
        let sut = makeSUT(openURLAction: { _ in })

        await sut.viewDidAppear()
        await sut.viewDidAppear()

        #expect(mockDvlaService._fetchDrivingLicenceCallCount == 1)
    }

    @Test
    func viewDidAppear_fetchLicenceSuccess_licenceStatusRevokedForMedicalReasons_createsNoticeViewModel() async throws {
        var openedURL: URL?
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: .revokedForMedicalReasons)
        )
        let sut = makeSUT(openURLAction: { openedURL = $0 })

        await sut.viewDidAppear()

        var noticeViewModel: RevokedForMedicalReasonsNoticeViewModel?
        if case .notice(.revokedForMedicalReasons(let vm)) = sut.viewState {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        let expectedBody = [
            String(localized: .DVLA.licenceHasBeenCancelledByDVLA),
            String(localized: .DVLA.licenceCheckWebsiteIfYouCanReapply)
        ].joined(separator: "\n\n")
        let expectedButtonTitle = String(localized: .DVLA.licenceCheckIfYouCanReapplyButtonTitle)
        let expectedURL = Constants.API.defaultLicenceHealthConditionURL

        #expect(unwrapped.title == String(localized: .DVLA.revokedTitle))
        #expect(unwrapped.body == expectedBody)
        #expect(unwrapped.buttonTitle == expectedButtonTitle)

        unwrapped.action()

        #expect(openedURL == expectedURL)
        let trackedEvent = try #require(mockAnalyticsService._trackedEvents.first)
        #expect(trackedEvent.name == "Navigation")
        #expect(trackedEvent.params?["text"] as? String == expectedButtonTitle)
        #expect(trackedEvent.params?["url"] as? String == expectedURL.absoluteString)
        #expect(trackedEvent.params?["external"] as? Bool == false)
        #expect(trackedEvent.params?["section"] as? String == "Driving")
        #expect(trackedEvent.params?["type"] as? String == "Button")
    }

    @Test
    func viewDidAppear_fetchLicenceSuccess_licenceStatusDisqualified_withDate_createsDisqualifiedNoticeWithDate() async throws {
        let daysUntilExpiry = 30
        let disqualifiedUntilDate = Date.arrange(daysFromNow: daysUntilExpiry)
        let mockDriverDetailsURLString = "https://dvla.gov.uk/driver-details"
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: .disqualified,
                     statusQualifier: .untilTestPassed,
                     disqualifiedUntil: disqualifiedUntilDate)
        )
        mockConfigService._dvlaUrls = .arrange(driverDetails: mockDriverDetailsURLString)
        let sut = makeSUT(openURLAction: { _ in })

        await sut.viewDidAppear()

        var noticeViewModel: DisqualifiedNoticeViewModel?
        if case .notice(.disqualified(let vm)) = sut.viewState {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.title == String(localized: .DVLA.licenceDisqualifiedTitle))
        #expect(unwrapped.body == String(localized: .DVLA.licenceDisqualifiedBodyUTPWithDate))
        #expect(unwrapped.dateRow?.label == String(localized: .DVLA.licenceDisqualifiedDateLabel))
        #expect(unwrapped.dateRow?.formattedDate == DateFormatter.dvlaAccount.string(from: disqualifiedUntilDate))

        guard case .link(let buttonTitle, _) = unwrapped.footer else {
            Issue.record("Expected footer to be .link, got \(unwrapped.footer)")
            return
        }
        #expect(buttonTitle == String(localized: .DVLA.licenceDisqualifiedButtonTitle))
    }

    @Test
    func viewDidAppear_fetchLicenceSuccess_licenceStatusDisqualified_withoutDate_createsDisqualifiedNoticeWithoutDate() async throws {
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: .disqualified,
                     statusQualifier: .untilExtendedTestPassed,
                     disqualifiedUntil: nil)
        )
        let sut = makeSUT(openURLAction: { _ in })

        await sut.viewDidAppear()

        var noticeViewModel: DisqualifiedNoticeViewModel?
        if case .notice(.disqualified(let vm)) = sut.viewState {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)
        #expect(unwrapped.title == String(localized: .DVLA.licenceDisqualifiedTitle))
        #expect(unwrapped.dateRow == nil)
    }

    @Test
    func viewDidAppear_fetchLicenceSuccess_licenceStatusDisqualified_buttonAction_tracksNavigationEvent() async throws {
        var openedURL: URL?
        let linkURLString = "https://www.gov.uk/driving-disqualifications/disqualification-until-test-pass-or-extended-test-pass"
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(
            .arrange(licenceStatus: .disqualified,
                     statusQualifier: .untilTestPassed)
        )
        mockConfigService._dvlaUrls = .arrange()
        let sut = makeSUT(openURLAction: { openedURL = $0 })

        await sut.viewDidAppear()

        var noticeViewModel: DisqualifiedNoticeViewModel?
        if case .notice(.disqualified(let vm)) = sut.viewState {
            noticeViewModel = vm
        }
        let unwrapped = try #require(noticeViewModel)

        guard case .link(_, let action) = unwrapped.footer else {
            Issue.record("Expected footer to be .link, got \(unwrapped.footer)")
            return
        }
        action()

        #expect(openedURL?.absoluteString == linkURLString)
        let trackedEvent = try #require(mockAnalyticsService._trackedEvents.first)
        #expect(trackedEvent.name == "Navigation")
        #expect(trackedEvent.params?["text"] as? String == String(localized: .DVLA.licenceDisqualifiedButtonTitle))
        #expect(trackedEvent.params?["url"] as? String == linkURLString)
        #expect(trackedEvent.params?["external"] as? Bool == false)
        #expect(trackedEvent.params?["section"] as? String == "Driving")
        #expect(trackedEvent.params?["type"] as? String == "Button")
    }

    @Test
    func licenceSummaryViewModelMenuSelectionAction_opensURL() async throws {
        var openedURL: URL?
        let expectedURL = try #require(URL(string: "https://dvla.gov.uk/menu-action"))
        mockDvlaService._stubbedFetchDrivingLicenceResult = .success(.arrange)
        let sut = makeSUT(openURLAction: { openedURL = $0 })

        await sut.viewDidAppear()

        var licenceSummaryViewModel: DrivingLicenceSummaryViewModel?
        if case .loaded(let loadedState) = sut.viewState {
            licenceSummaryViewModel = loadedState.licenceSummary
        }
        let unwrappedLicenceSummaryViewModel = try #require(licenceSummaryViewModel)
        unwrappedLicenceSummaryViewModel.menuSelectionAction(expectedURL)

        #expect(openedURL == expectedURL)
    }
}
