//
//  UIKitNavigationContext.swift
//  CoordinatorsUIKit
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

#if canImport(UIKit)
import UIKit
import Coordinators

/// Concrete `NavigationContext` implementation backed by a `UINavigationController`.
public final class UIKitNavigationContext: NavigationContext {

    private let navigationController: UINavigationController

    public init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    public func push(_ screen: AnyObject, animated: Bool) {
        guard let viewController = screen as? UIViewController else {
            assertionFailure("Expected UIViewController, got \(type(of: screen))")
            return
        }
        navigationController.pushViewController(viewController, animated: animated)
    }

    public func pop(animated: Bool) {
        navigationController.popViewController(animated: animated)
    }

    public func popToRoot(animated: Bool) {
        navigationController.popToRootViewController(animated: animated)
    }

    public func present(_ screen: AnyObject, animated: Bool) {
        guard let viewController = screen as? UIViewController else {
            assertionFailure("Expected UIViewController, got \(type(of: screen))")
            return
        }
        navigationController.present(viewController, animated: animated)
    }

    public func dismiss(animated: Bool, completion: (() -> Void)?) {
        navigationController.dismiss(animated: animated, completion: completion)
    }

    /// Overrides the default implementation to use
    /// `UINavigationController.setViewControllers(_:animated:)`, which
    /// performs the stack replacement in a single animated transition.
    public func replacePath(_ screens: [AnyObject], animated: Bool) {
        var viewControllers: [UIViewController] = []
        viewControllers.reserveCapacity(screens.count)
        for screen in screens {
            guard let viewController = screen as? UIViewController else {
                assertionFailure("Expected UIViewController, got \(type(of: screen))")
                return
            }
            viewControllers.append(viewController)
        }
        navigationController.setViewControllers(viewControllers, animated: animated)
    }

    public var presentedChild: AnyObject? {
        navigationController.presentedViewController
    }
}
#endif
