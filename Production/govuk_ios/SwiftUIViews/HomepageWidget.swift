import SwiftUI

struct HomepageWidget: View {
    let content: any View
    let scrollTrackingIdentifier: String

    init(
        content: any View,
        scrollTrackingIdentifier: String
    ) {
        self.content = content
        self.scrollTrackingIdentifier = scrollTrackingIdentifier
    }

    var body: some View {
        AnyView(content)
    }
}
