import GovKit
import Foundation

extension Constants.API {
    public static let defaultSearchUrl: URL = URL(string: "https://search.service.gov.uk")!
    public static var searchPath: String = "/v0_1/search.json"

    public static let defaultLocalAuthorityURL: URL = URL(string: "https://www.gov.uk")!

    public static let manageAccountURL: URL = URL(string: "https://home.account.gov.uk/")!

    public static let defaultChatPrivacyNoticeUrl: URL = {
        var components = govukBaseComponents
        components.path = """
            /government/publications/govuk-chat-privacy-notice
            """
        return components.url!
    }()

    public static let defaultChatTermsUrl: URL = {
        var components = govukBaseComponents
        components.path = """
            /guidance/govuk-chat-terms-and-conditions
            """
        return components.url!
    }()

    public static let defaultChatAboutUrl: URL = {
        var components = govukBaseComponents
        components.path = """
            /guidance/about-govuk-chat
            """
        return components.url!
    }()

    public static let defaultDvlaNoResultsUrl: URL = {
        var components = govukBaseComponents
        components.path = "/historic-vehicles"
        return components.url!
    }()


    public static let defaultDvlaNoDetailsBaseUrlString = "https://www.check-mot.service.gov.uk/results"

    public static let defaultChatFeedbackUrl: URL = URL(
        string: "https://surveys.publishing.service.gov.uk/s/SUIEH2/"
    )!

    public static let defaultDvlaAddVehicleUrl: URL = URL(
        string: "https://driver-and-vehicles-account.service.gov.uk/add_vehicle"
    )!

    public static let defaultDvlaChangeAddressUrl: URL = {
        var components = govukBaseComponents
        components.path = """
            /change-address-driving-licence
            """
        return components.url!
    }()

    public static let defaultDvlaChangeNameAndGenderLicence: URL = {
        var components = govukBaseComponents
        components.path = """
            /change-name-driving-licence
            """
        return components.url!
    }()

    public static let defaultDvlaReplaceDrivingLicence: URL = {
        var components = govukBaseComponents
        components.path = """
            /replace-a-driving-licence
            """
        return components.url!
    }()

    public static let defaultDvlaDisqualificationsUrl: URL = URL(
        string: "https://www.gov.uk/driving-disqualifications"
    )!

    public static let defaultDvlaDisqualificationUntilTestUrl: URL = URL(
        string: "https://www.gov.uk/driving-disqualifications/disqualification-until-test-pass-or-extended-test-pass"
    )!

    public static let defaultDvlaSoldVehicleUrl: URL = URL(
        string: "https://www.gov.uk/sold-bought-vehicle"
    )!

    public static let defaultDvlaSornRulesUrl: URL = URL(
        string: "https://www.gov.uk/sorn-statutory-off-road-notification"
    )!

    public static let defaultDvlaMakeSornUrl: URL = URL(
        string: "https://www.gov.uk/make-a-sorn"
    )!

    public static let defaultDvlaGetLogbookUrl: URL = URL(
        string: "https://www.gov.uk/vehicle-log-book"
    )!

    public static let defaultDvlaChangeLogbookAddressUrl: URL = URL(
        string: "https://www.gov.uk/change-address-v5c"
    )!

    public static let defaultDvlaCancelTaxUrl: URL = URL(
        string: "https://www.gov.uk/vehicle-tax-refund"
    )!

    public static let defaultDvlaTaxVehicleUrl: URL = URL(
        string: "https://www.gov.uk/vehicle-tax"
    )!

    public static let defaultDvlaManageTaxPaymentUrl: URL = URL(
        string: "https://www.gov.uk/vehicle-tax-direct-debit/renewing"
    )!

    public static let defaultDvlaDriverDetailsUrl: URL = URL(
        string: "http://driver-and-vehicles-account.service.gov.uk/driver_details"
    )!

    public static let defaultDvlaAccountUrl: URL = URL(
        string: "http://driver-and-vehicles-account.service.gov.uk"
    )!

    public static let defaultDvlaDrivingRecordUrl: URL = URL(
        string: "https://driver-and-vehicles-account.service.gov.uk/driver_details?locale=en#Entitlements"
    )!

    public static let defaultEndorsementsUrl: URL = URL(
        string: "https://driver-and-vehicles-account.service.gov.uk/driver_details?locale=en#Endorsements"
    )!

    public static let defaultDvlaContactUrl: URL = URL(
        string: "https://www.gov.uk/contact-the-dvla"
    )!

    public static let defaultLicenceHealthConditionURL: URL = URL(
        string: "https://www.gov.uk/reapply-driving-licence-health-condition"
    )!

    public static let defaultDvlaCategoriesCompareOldAndNewUrl: URL = URL(
        string: "https://www.gov.uk/old-driving-licence-categories"
    )!

    public static let defaultDvlaCategoriesVehicleWeightsUrl: URL = URL(
        string: "https://www.gov.uk/vehicle-weights-explained"
    )!

    public static let defaultDvlaCategoriesAddingCategoriesUrl: URL = URL(
        string: "https://www.gov.uk/adding-higher-categories-to-your-driving-licence"
    )!

    public static let defaultBuyingUsedCarChecksUrl: URL = URL(
        string: "https://www.gov.uk/checks-when-buying-a-used-car"
    )!

    public static let defaultReportAbandonedVehicleUrl: URL = URL(
        string: "https://www.gov.uk/report-abandoned-vehicle"
    )!

    public static let defaultReportUntaxedVehicleUrl: URL = URL(
        string: "https://www.gov.uk/report-untaxed-vehicle"
    )!

    public static let defaultReportNoMotUrl: URL = URL(
        string: "https://www.gov.uk/report-no-mot"
    )!

    public static let betaPrivacyPolicyURL: URL = {
        var components = govukBaseComponents
        components.path = """
            /government/publications/govuk-test-app-privacy-notice
            """
        return components.url!
    }()

    public static let defaultTravelAdviceBaseUrlString: String = "https://www.gov.uk/foreign-travel-advice/"
}

extension Constants {
    public struct Timers {
        public struct Thresholds {
            public static let inactivityTimeout: TimeInterval = 15 * 60
            public static let inactivityWarning: TimeInterval = 13 * 60
        }

        public struct Animation {
            public static let chatAnimationDuration: TimeInterval = 0.20
        }
    }
}
