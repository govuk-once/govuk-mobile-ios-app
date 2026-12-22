import Foundation

enum DrivingLicenceNoticeState {
    case notFound(NotFoundNoticeViewModel)
    case notAvailable(NotAvailableNoticeViewModel)
    case revokedForMedicalReasons(RevokedForMedicalReasonsNoticeViewModel)
    case disqualified(DisqualifiedNoticeViewModel)
}

struct NotFoundNoticeViewModel {
    let title: String
    let body: String
}

struct NotAvailableNoticeViewModel {
    let title: String
    let body: String
    let buttonTitle: String
    let action: () -> Void
}

struct RevokedForMedicalReasonsNoticeViewModel {
    let title: String
    let body: String
    let buttonTitle: String
    let action: () -> Void
}

struct DisqualifiedNoticeViewModel {
    struct DateRow {
        let label: String
        let formattedDate: String
    }

    enum Footer {
        case link(title: String, action: () -> Void)
        case statusText(String)
    }

    let title: String
    let dateRow: DateRow?
    let body: String
    let footer: Footer
}
