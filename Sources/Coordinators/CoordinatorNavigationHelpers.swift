//
//  CoordinatorNavigationHelpers.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

/// Ergonomic navigation helpers on any coordinator. All helpers forward to
/// `navigationContext`; when `navigationContext` is `nil` they are no-ops in
/// release builds and trigger `assertionFailure` in DEBUG.
public extension AnyCoordinator {

    func push(_ screen: AnyObject, animated: Bool = true) {
        guard let context = navigationContext else {
            assertionFailure("push called on coordinator with nil navigationContext")
            return
        }
        context.push(screen, animated: animated)
    }

    func pop(animated: Bool = true) {
        guard let context = navigationContext else {
            assertionFailure("pop called on coordinator with nil navigationContext")
            return
        }
        context.pop(animated: animated)
    }

    func popToRoot(animated: Bool = true) {
        guard let context = navigationContext else {
            assertionFailure("popToRoot called on coordinator with nil navigationContext")
            return
        }
        context.popToRoot(animated: animated)
    }

    func present(_ screen: AnyObject, animated: Bool = true) {
        guard let context = navigationContext else {
            assertionFailure("present called on coordinator with nil navigationContext")
            return
        }
        context.present(screen, animated: animated)
    }

    func dismiss(animated: Bool = true, completion: (() -> Void)? = nil) {
        guard let context = navigationContext else {
            assertionFailure("dismiss called on coordinator with nil navigationContext")
            completion?()
            return
        }
        context.dismiss(animated: animated, completion: completion)
    }
}
