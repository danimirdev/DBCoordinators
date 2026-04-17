//
//  UIKitTabBarCoordinator.swift
//  CoordinatorsUIKit
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

#if canImport(UIKit)
import UIKit
import Coordinators

/// `BaseCoordinator<Void>` specialization that owns a `UITabBarController`
/// and exposes tab selection through `TabContainerCoordinator`.
///
/// Children MUST be added in the same order as the controller's
/// `viewControllers`; mismatches surface as `CoordinatorError.invalidChildCount`
/// from `selectedChild()`.
open class UIKitTabBarCoordinator: BaseCoordinator<Void>, TabContainerCoordinator {

    public let tabBarController: UITabBarController

    public init(tabBarController: UITabBarController = UITabBarController()) {
        self.tabBarController = tabBarController
        super.init(navigationContext: nil)
    }

    public var selectedIndex: Int {
        tabBarController.selectedIndex
    }

    public func selectedChild() throws -> AnyCoordinator {
        let tabCount = tabBarController.viewControllers?.count ?? 0
        guard children.count == tabCount else {
            throw CoordinatorError.invalidChildCount
        }
        let index = selectedIndex
        guard index >= 0, index < children.count else {
            throw CoordinatorError.selectedChildOutOfRange
        }
        return children[index]
    }

    open override var presentationIdentity: AnyObject? {
        tabBarController
    }
}
#endif
