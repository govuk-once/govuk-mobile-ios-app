import Foundation

/// Represents the notice state for a driving licence lookup.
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

/// View model backing a licence disqualification notice card.
struct DisqualifiedNoticeViewModel {
    /// Formatted end-date row displayed above the notice body when applicable.
    struct DateRow {
        let label: String
        let formattedDate: String
    }

    /// Bottom action or status area for the notice.
    enum Footer {
        /// Interactive link footer that invokes a URL-handling action.
        case link(title: String, action: () -> Void)
        /// Non-interactive status copy (for example: remaining disqualification days).
        case statusText(String)
    }

    let title: String
    let dateRow: DateRow?
    let body: String
    let footer: Footer
}
