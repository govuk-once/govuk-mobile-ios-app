import Foundation

 struct LocalAuthorityWidgetViewModel {
    let title: String = String(localized: .LocalAuthority.localServicesTitle)
    let description: String = String(localized: .LocalAuthority.localAuthorityWidgetViewDescription)
    let tapAction: () -> Void
}
