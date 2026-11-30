import Foundation
import UIKit
import GovKit

struct DrivingLicenceSummaryViewModel {
    let licenceType: String
    let licenceNumber: String
    let fullName: String
    let address: String
    let licenceStatusViewModel: ValidityStatusViewModel
    private let pasteboard: PasteboardInterface

    let copyToClipboardButtonTitle = String(localized: .Chat.copyToClipboardTitle)
    let moreOptionsButtonAccessibilityLabel = String(
        localized: .DVLA.moreOptionsButtonAccessibilityLabel
    )
    let licenceNumberAccessibilityLabelPrefix = String(
        localized: .DVLA.licenceNumberAccessibilityLabel
    )
    let fullNameAccessibilityLabel: String
    let licenceTypeAccessibilityLabel: String
    let addressAccessibilityLabel: String
    var copyToClipboardAction: ((String) -> Void)
    let menuSelectionAction: (URL) -> Void
    let analyticsService: AnalyticsServiceInterface
    let copyLicenceButtonTitle = String(localized: .DVLA.copyLicenceButtonTitle)
    let changeAddressAccessibilityLabel = String(localized: .DVLA.changeAddressAccessibilityLabel)
    let changeNameOrGenderAccessibilityLabel = String(
        localized: .DVLA.changeNameOrGenderAccessibilityLabel
    )
    let changeAddressMenuTitle: String =  String(localized: .DVLA.changeAddressMenuTitle)
    let changeNameAndGender: String = String(localized: .DVLA.changeNameAndGenderMenuTitle)
    let replaceLicenceMenuTitle: String = String(localized: .DVLA.replaceLicenceMenuTitle)

    let configService: AppConfigServiceInterface

    func openUrl(options: URLOptions) {
        let urlAndTrackingTitle = options.urlAndTitle(using: configService)
        menuSelectionAction(
            urlAndTrackingTitle.0
        )
        trackNavigation(
            url: urlAndTrackingTitle.0,
            text: urlAndTrackingTitle.1
        )
    }

    func copyToClipboard() {
        pasteboard.string = licenceNumber
        trackCopyToClipboard()
    }

    private func trackCopyToClipboard() {
        let event = AppEvent.function(
            text: "Copy to clipboard",
            type: "Menu",
            section: "Driver account",
            action: "Copy"
        )
        analyticsService.track(event: event)
    }

    private func trackNavigation(url: URL, text: String) {
        let event = AppEvent.navigation(
            text: text,
            type: "Menu",
            external: true,
            additionalParams: ["url": url.absoluteString]
        )
        analyticsService.track(event: event)
    }

    enum URLOptions {
        case changeAddress
        case replaceLicence
        case changeNameAndGender

        func urlAndTitle(using configService: AppConfigServiceInterface)
        -> (URL, String) {
            switch self {
            case .changeAddress:
                return (configService.dvlaUrls?.changeLicenceAddress ??
                        Constants.API.defaultDvlaChangeAddressUrl,
                        String(localized: .DVLA.changeAddressMenuTitle)
                )
            case .replaceLicence:
                return (configService.dvlaUrls?.replaceLicence ??
                        Constants.API.defaultDvlaReplaceDrivingLicence,
                        String(localized: .DVLA.replaceLicenceMenuTitle)
                )
            case .changeNameAndGender:
                return (configService.dvlaUrls?.changeNameGenderLicence ??
                        Constants.API.defaultDvlaChangeNameAndGenderLicence,
                        String(localized: .DVLA.changeNameAndGenderMenuTitle)
                )
            }
        }
    }
}

extension DrivingLicenceSummaryViewModel {
    init(
        drivingLicence: DrivingLicence,
        statusBuilder: LicenceStatusViewModelBuilderInterface,
        openURLAction: @escaping (URL, String) -> Void,
        menuSelectionAction: @escaping (URL) -> Void,
        copyToClipboardAction: @escaping (String) -> Void,
        analyticsService: AnalyticsServiceInterface,
        pasteboard: PasteboardInterface = UIPasteboard.general,
        configService: AppConfigServiceInterface
    ) {
        let licenceType = String.localizedStringWithFormat(
            String(localized: .DVLA.licenceType),
            drivingLicence.licenceType
        )
        self.licenceType = licenceType
        self.analyticsService = analyticsService
        self.menuSelectionAction = menuSelectionAction
        self.copyToClipboardAction = copyToClipboardAction
        self.pasteboard = pasteboard
        self.configService = configService

        self.licenceNumber = drivingLicence.licenceNumber
        let fullName = [
            drivingLicence.driverTitle,
            drivingLicence.driverFirstNames,
            drivingLicence.driverLastName
        ]
        .compactMap { $0 }
        .joined(separator: " ")
        self.fullName = fullName
        let driverAddress = drivingLicence.driverFullAddress ?? ""
        self.address = driverAddress
        self.licenceStatusViewModel = statusBuilder.makeViewModel(
            status: drivingLicence.licenceStatus,
            validToDate: drivingLicence.tokenValidToDate,
            openURLAction: openURLAction
        )
        self.fullNameAccessibilityLabel = .localizedStringWithFormat(
            String(localized: .DVLA.licenceFullNameAccessibilityLabel),
            fullName
        )
        self.licenceTypeAccessibilityLabel = .localizedStringWithFormat(
            String(localized: .DVLA.licenceTypeAccessibilityLabel),
            licenceType
        )
        self.addressAccessibilityLabel = .localizedStringWithFormat(
            String(localized: .DVLA.licenceAddressAccessibilityLabel),
            driverAddress.replacingOccurrences(of: "\n", with: ", ")
        )
    }
}
