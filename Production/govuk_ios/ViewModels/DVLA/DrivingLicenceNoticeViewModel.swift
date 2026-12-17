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
    let title: String
    let body: String
    let dateLabel: String
    let formattedDate: String?
    let buttonTitle: String
    let action: () -> Void
}
