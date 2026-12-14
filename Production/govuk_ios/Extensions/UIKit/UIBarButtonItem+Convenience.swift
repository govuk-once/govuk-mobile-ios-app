import Foundation
import UIKit
import GovKit

extension UIBarButtonItem {
    static func selectAll(action: @escaping (UIAction) -> Void) -> UIBarButtonItem {
        CenterAlignedBarButtonItem(
            title: String(localized: .RecentActivity.selectAllButtonTitle),
            tint: UIColor.govUK.text.link,
            action: action
        )
    }

    static func deselectAll(action: @escaping (UIAction) -> Void) -> UIBarButtonItem {
        CenterAlignedBarButtonItem(
            title: String(localized: .RecentActivity.deselectAllButtonTitle),
            tint: UIColor.govUK.text.link,
            action: action
        )
    }

    static func remove(action: @escaping (UIAction) -> Void) -> UIBarButtonItem {
        CenterAlignedBarButtonItem(
            title: String(localized: .RecentActivity.removeActivitiesButtonTitle),
            tint: UIColor.govUK.text.buttonDestructive,
            action: action
        )
    }
}
