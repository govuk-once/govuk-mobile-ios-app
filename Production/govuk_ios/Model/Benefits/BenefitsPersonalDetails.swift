import Foundation

struct BenefitsPersonalDetails: Equatable {
    let fullName: String
    let dateOfBirth: String
    let nationalInsuranceNumber: String
    let homeAddress: [String]
    let mobilePhone: String
    let emailAddress: String
}

extension BenefitsPersonalDetails {
    init(coreBio: BenefitsCoreBioResponse,
         nino: BenefitsNINOResponse,
         residency: BenefitsResidencyResponse,
         citizenPreference: BenefitsCitizenPreferenceResponse) {
        self.init(
            fullName: [coreBio.firstName, coreBio.middleName, coreBio.lastName]
                .filter { !$0.isEmpty }
                .joined(separator: " "),
            dateOfBirth: DateFormatter.dwpDisplayDate(fromISODate: coreBio.dob),
            nationalInsuranceNumber: nino.identifier,
            homeAddress: [
                residency.addressLine1,
                residency.addressLine2,
                residency.postTown,
                residency.postcode
            ].filter { !$0.isEmpty },
            mobilePhone: citizenPreference.mobileNumbers.first ?? "",
            emailAddress: citizenPreference.emailAddresses.first ?? ""
        )
    }
}
