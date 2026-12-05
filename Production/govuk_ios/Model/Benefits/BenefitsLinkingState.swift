import Foundation

@MainActor
final class BenefitsLinkingState: ObservableObject {
    static let shared = BenefitsLinkingState()
    @Published var isAccountLinked: Bool = false

    private init() {}
}
