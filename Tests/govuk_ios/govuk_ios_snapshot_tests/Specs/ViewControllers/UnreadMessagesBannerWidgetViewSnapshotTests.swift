import Foundation
import XCTest
import SwiftUI
import UIKit
import GovKit

@testable import govuk_ios

@MainActor
class UnreadMessagesBannerWidgetViewSnapshotTests: SnapshotTestCase {

    func test_singleUnreadMessage_light_rendersCorrectly() {
        VerifySnapshotInNavigationController(
            view: singleMessageView,
            mode: .light
        )
    }

    func test_singleUnreadMessage_dark_rendersCorrectly() {
        VerifySnapshotInNavigationController(
            view: singleMessageView,
            mode: .dark
        )
    }

    func test_twoUnreadMessages_light_rendersCorrectly() {
        VerifySnapshotInNavigationController(
            view: twoMessagesView,
            mode: .light
        )
    }

    func test_twoUnreadMessages_dark_rendersCorrectly() {
        VerifySnapshotInNavigationController(
            view: twoMessagesView,
            mode: .dark
        )
    }

    func test_multipleUnreadMessages_light_rendersCorrectly() {
        VerifySnapshotInNavigationController(
            view: multipleMessagesView,
            mode: .light
        )
    }

    func test_multipleUnreadMessages_dark_rendersCorrectly() {
        VerifySnapshotInNavigationController(
            view: multipleMessagesView,
            mode: .dark
        )
    }

    private var singleMessageView: some View {
        let viewModel = UnreadMessagesBannerWidgetViewModel(
            messageCount: 1,
            multipleMessagesAction: {}
        )
        return UnreadMessagesBannerWidgetView(viewModel: viewModel)
            .padding(24)
    }

    private var twoMessagesView: some View {
        let viewModel = UnreadMessagesBannerWidgetViewModel(
            messageCount: 2,
            multipleMessagesAction: {}
        )
        return UnreadMessagesBannerWidgetView(viewModel: viewModel)
            .padding(24)
    }

    private var multipleMessagesView: some View {
        let viewModel = UnreadMessagesBannerWidgetViewModel(
            messageCount: 5,
            multipleMessagesAction: {}
        )
        return UnreadMessagesBannerWidgetView(viewModel: viewModel)
            .padding(24)
    }
}
