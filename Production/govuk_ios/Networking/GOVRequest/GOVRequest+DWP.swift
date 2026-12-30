import Foundation

extension GOVRequest {
    private static let dwpPaymentPath = "/app/dwp/v1/payment-data-aggregator"
    private static let dwpPersonalPath = "/app/dwp/v1/personal-data-aggregator"
    private static let dwpReferenceDataPath = "/app/dwp/v1/reference-data"
    private static var dwpHeaders: [String: String] {
        ["Content-Type": "application/json"]
    }

    static var dwpAwardAggregator: GOVRequest {
        dwpGet("\(dwpPaymentPath)/award-aggregator")
    }

    static var dwpAwardDetails: GOVRequest {
        dwpGet("\(dwpPaymentPath)/award-details")
    }

    static func dwpPaymentsQuery(scenario: String?) -> GOVRequest {
        let path = "\(dwpPaymentPath)/payments-query"
        return dwpGet(scenario.map { "\(path)/\($0)" } ?? path)
    }

    static func dwpBankValidation(_ body: DWPBankValidationRequest,
                                  correlationId: String,
                                  instigatingSystem: String) -> GOVRequest {
        var headers = dwpHeaders
        headers["correlation-id"] = correlationId
        headers["instigating-system"] = instigatingSystem
        return GOVRequest(
            urlPath: "\(dwpPaymentPath)/bank-validation",
            method: .post,
            body: body,
            queryParameters: nil,
            additionalHeaders: headers,
            requiresAuthentication: true
        )
    }

    static var dwpCAPIClaims: GOVRequest {
        dwpGet("\(dwpPaymentPath)/capi-claims")
    }

    static var dwpCoreBio: GOVRequest {
        dwpGet("\(dwpPersonalPath)/core-bio")
    }

    static var dwpGUID: GOVRequest {
        dwpGet("\(dwpPersonalPath)/guid")
    }

    static var dwpNINO: GOVRequest {
        dwpGet("\(dwpPersonalPath)/nino")
    }

    static var dwpResidency: GOVRequest {
        dwpGet("\(dwpPersonalPath)/residency")
    }

    static var dwpRelationship: GOVRequest {
        dwpGet("\(dwpPersonalPath)/relationship")
    }

    static var dwpNationality: GOVRequest {
        dwpGet("\(dwpPersonalPath)/nationality")
    }

    static var dwpCitizenPreference: GOVRequest {
        dwpGet("\(dwpPersonalPath)/citizen-preference")
    }

    static var dwpJSAPSNotes: GOVRequest {
        dwpGet("\(dwpPersonalPath)/jsaps-notes")
    }

    static var dwpBenefitTypes: GOVRequest {
        dwpGet("\(dwpReferenceDataPath)/benefit-types")
    }

    static func dwpBenefitType(code: String) -> GOVRequest {
        dwpGet("\(dwpReferenceDataPath)/benefit-types/\(code)")
    }

    private static func dwpGet(_ urlPath: String) -> GOVRequest {
        GOVRequest(
            urlPath: urlPath,
            method: .get,
            body: nil,
            queryParameters: nil,
            additionalHeaders: dwpHeaders,
            requiresAuthentication: true
        )
    }
}
