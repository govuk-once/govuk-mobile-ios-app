import UIKit
import Foundation

extension UITabBarItem {
    static var home: UITabBarItem {
        .init(
            title: String(localized: .Home.pageTitle),
            image: UIImage(systemName: "house.fill"),
            selectedImage: nil
        )
    }

    static var settings: UITabBarItem {
        .init(
            title: String(localized: .Settings.pageTitle),
            image: UIImage(systemName: "gearshape.fill"),
            selectedImage: nil
        )
    }

    static var chat: UITabBarItem {
        .init(
            title: String(localized: .Chat.tabTitle),
            image: UIImage(named: "chat_tabbar_unselected"),
            selectedImage: UIImage(named: "chat_tabbar_selected")
        )
    }
}
