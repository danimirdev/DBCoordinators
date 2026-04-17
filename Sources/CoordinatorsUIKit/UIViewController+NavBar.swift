//
//  UIViewController+NavBar.swift
//  CoordinatorsUIKit
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

#if canImport(UIKit)
import UIKit
import Coordinators

extension UIViewController {

    /// Applies a `NavigationBarConfiguration` to this view controller's navigation item.
    ///
    /// The `layoutDirection` parameter is injected to avoid accessing `UIApplication.shared`,
    /// enabling testability and respecting dependency injection principles.
    ///
    /// - Parameters:
    ///   - config: The navigation bar configuration to apply.
    ///   - layoutDirection: The current user interface layout direction.
    public func applyNavigationBarConfiguration(
        _ config: NavigationBarConfiguration,
        layoutDirection: UIUserInterfaceLayoutDirection
    ) {
        let leading = config.leadingItems.compactMap { $0 as? UIBarButtonItem }
        let trailing = config.trailingItems.compactMap { $0 as? UIBarButtonItem }

        let isRTL = layoutDirection == .rightToLeft

        navigationItem.leftBarButtonItems = isRTL ? trailing : leading
        navigationItem.rightBarButtonItems = isRTL ? leading : trailing

        if let titleView = config.titleView as? UIView {
            navigationItem.titleView = titleView
        }
    }
}
#endif
