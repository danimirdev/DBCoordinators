//
//  NavigationContext.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

/// Protocol abstracting navigation stack operations.
///
/// Concrete implementations (e.g., `UIKitNavigationContext`) wrap platform-specific
/// navigation controllers. Using `AnyObject` for the screen type keeps this protocol
/// free of UIKit dependencies.
///
/// Isolation: navigation APIs are `@MainActor`-bound because both UIKit and
/// SwiftUI require main-thread updates. This isolation is inherent to the
/// domain, not a library policy.
@MainActor
public protocol NavigationContext: AnyObject {

    func push(_ screen: AnyObject, animated: Bool)

    func pop(animated: Bool)

    func popToRoot(animated: Bool)

    func present(_ screen: AnyObject, animated: Bool)

    /// Required dismiss entry-point. Conformers implement this one; the
    /// completion-less variant below is provided as a default extension.
    func dismiss(animated: Bool, completion: (() -> Void)?)

    /// Atomically replaces the stack contents. Adapters that back a
    /// batched-update API (e.g. `UINavigationController.setViewControllers`)
    /// SHOULD override for a single animated transition; the default
    /// implementation falls back to `popToRoot` + sequential `push`.
    func replacePath(_ screens: [AnyObject], animated: Bool)

    /// Screen object currently being presented modally by this context, or
    /// `nil`. Used by `AnyCoordinator.findTop()` to cross modal boundaries.
    /// Default implementation returns `nil` — conformers that back a
    /// UIKit-style presentation MUST override.
    var presentedChild: AnyObject? { get }
}

public extension NavigationContext {
    var presentedChild: AnyObject? { nil }

    /// Convenience overload forwarding to `dismiss(animated:completion:)`.
    /// Never implement the forward-direction (would recurse).
    func dismiss(animated: Bool) {
        dismiss(animated: animated, completion: nil)
    }

    /// Default `replacePath` implementation. Resets to root without
    /// animation, then pushes each screen; only the final push is animated
    /// when `animated == true`. Adapters with batched APIs should override.
    func replacePath(_ screens: [AnyObject], animated: Bool) {
        popToRoot(animated: false)
        for (index, screen) in screens.enumerated() {
            let isLast = index == screens.count - 1
            push(screen, animated: animated && isLast)
        }
    }
}
