import Foundation

extension DvlaURLs {
    static var arrange: DvlaURLs {
        .arrange()
    }

    static func arrange(
        addVehicle: String = "https://dvla.gov.uk/addVehicle",
        renewLicence: String = "https://dvla.gov.uk/renewLicence",
        soldVehicle: String = "https://www.gov.uk/sold-bought-vehicle",
        sornRules: String = "https://www.gov.uk/sorn-statutory-off-road-notification",
        makeSorn: String = "https://www.gov.uk/make-a-sorn",
        getLogbook: String = "https://www.gov.uk/vehicle-log-book",
        changeLogbookAddress: String = "https://www.gov.uk/change-address-v5c",
        cancelTax: String = "https://www.gov.uk/vehicle-tax-refund",
        taxVehicle: String = "https://www.gov.uk/vehicle-tax",
        manageTaxPayment: String = "https://www.gov.uk/vehicle-tax-direct-debit/renewing",
        driverDetails: String = "https://www.gov.uk/driver-details",
        account: String = "https://www.gov.uk/account",
        drivingRecord: String = "https://www.gov.uk/driving-record",
        changeNameGenderLicence: String = "https://www.gov.uk/change-name-driving-licence",
        replaceLicence: String = "https://www.gov.uk/replace-a-driving-licence",
        changeLicenceAddress: String = "https://www.gov.uk/change-address-driving-licence",
        contact: String = "https://www.gov.uk/contact-the-dvla",
        buyingUsedCarChecks: String = "https://www.gov.uk/buying-used-car-checks",
        reportAbandonedVehicle: String = "https://www.gov.uk/report-an-abandoned-vehicle",
        reportUntaxedVehicle: String = "https://www.gov.uk/report-an-untaxed-vehicle",
        reportNoMot: String = "https://www.gov.uk/report-no-mot",
        compareOldNewLicence: String = "https://www.gov.uk/old-driving-licence-categories",
        vehicleWeightExplained: String = "https://www.gov.uk/vehicle-weights-explained",
        addCategoriesToLicence: String = "https://www.gov.uk/adding-higher-categories-to-your-driving-licence",
        reapplyForLicenceHealthCondition: String = "https://www.gov.uk/reapply-driving-licence-health-condition",
        endorsements: String =
            "https://driver-and-vehicles-account.service.gov.uk/driver_details?locale=en#Endorsements",
        disqualifications: String = "https://www.gov.uk/driving-disqualifications",
        disqualificationUntilTest: String =
                "https://www.gov.uk/driving-disqualifications/disqualification-until-test-pass-or-extended-test-pass"
    ) -> DvlaURLs {
        DvlaURLs(
            addVehicle: URL(string: addVehicle)!,
            renewLicence: URL(string: renewLicence)!,
            soldVehicle: URL(string: soldVehicle)!,
            sornRules: URL(string: sornRules)!,
            makeSorn: URL(string: makeSorn)!,
            getLogbook: URL(string: getLogbook)!,
            changeLogbookAddress: URL(string: changeLogbookAddress)!,
            cancelTax: URL(string: cancelTax)!,
            taxVehicle: URL(string: taxVehicle)!,
            manageTaxPayment: URL(string: manageTaxPayment)!,
            driverDetails: URL(string: driverDetails)!,
            account: URL(string: account)!,
            drivingRecord: URL(string: drivingRecord)!,
            changeNameGenderLicence: URL(string: changeNameGenderLicence)!,
            replaceLicence: URL(string: replaceLicence)!,
            changeLicenceAddress: URL(string: changeLicenceAddress)!,
            contact: URL(string: contact)!,
            buyingUsedCarChecks: URL(string: buyingUsedCarChecks)!,
            reportAbandonedVehicle: URL(string: reportAbandonedVehicle)!,
            reportUntaxedVehicle: URL(string: reportUntaxedVehicle)!,
            reportNoMot: URL(string: reportNoMot)!,
            compareOldNewLicenceCategories: URL(string: compareOldNewLicence)!,
            vehicleWeightExplained: URL(string: vehicleWeightExplained)!,
            addCategoriesToLicence: URL(string: addCategoriesToLicence)!,
            reapplyForLicenceHealthCondition: URL(string: reapplyForLicenceHealthCondition)!,
            endorsements: URL(string: endorsements)!,
            disqualifications: URL(string: disqualifications)!,
            disqualificationUntilTest: URL(string: disqualificationUntilTest)!
        )
    }
}
