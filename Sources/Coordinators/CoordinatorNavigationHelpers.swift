//
//  CoordinatorNavigationHelpers.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

import os

private let coordinatorLogger = Logger(subsystem: "DBCoordinators", category: "navigation")

/// Logs a misuse (navigation helper called with `nil` context) and fires an
/// `assertionFailure` in DEBUG so tests catch it. In release builds the log
/// remains so field diagnostics are possible.
private func reportMissingContext(_ api: String) {
    coordinatorLogger.error("\(api, privacy: .public) called on coordinator with nil navigationContext")
    assertionFailure("\(api) called on coordinator with nil navigationContext")
}

/// Ergonomic navigation helpers on any coordinator. All helpers forward to
/// `navigationContext`; when `navigationContext` is `nil` they log an error
/// through `os.Logger` and (in DEBUG) fire `assertionFailure`.
public extension AnyCoordinator {

    func push(_ screen: AnyObject, animated: Bool = true) {
        guard let context = navigationContext else {
            reportMissingContext("push")
            return
        }
        context.push(screen, animated: animated)
    }

    func pop(animated: Bool = true) {
        guard let context = navigationContext else {
            reportMissingContext("pop")
            return
        }
        context.pop(animated: animated)
    }

    func popToRoot(animated: Bool = true) {
        guard let context = navigationContext else {
            reportMissingContext("popToRoot")
            return
        }
        context.popToRoot(animated: animated)
    }

    func present(_ screen: AnyObject, animated: Bool = true) {
        guard let context = navigationContext else {
            reportMissingContext("present")
            return
        }
        context.present(screen, animated: animated)
    }

    func dismiss(animated: Bool = true, completion: (() -> Void)? = nil) {
        guard let context = navigationContext else {
            reportMissingContext("dismiss")
            completion?()
            return
        }
        context.dismiss(animated: animated, completion: completion)
    }
}
