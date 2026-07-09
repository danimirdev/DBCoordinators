//
//  AnyCoordinator.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

import Combine

/// Non-PAT base protocol for all coordinators.
///
/// `AnyCoordinator` carries the parent/children edges, the optional
/// `NavigationContext`, and the presentation identity used by
/// `findTop()`. The typed-result `Coordinator` protocol refines this
/// one.
///
/// Isolation: coordinators are `@MainActor`-bound because they mutate
/// navigation state (which is always main-thread-isolated). Downstream
/// subclasses inherit the isolation automatically.
@MainActor
public protocol AnyCoordinator: AnyObject {

    /// Owning parent, or `nil` when the coordinator is the root (or not
    /// yet added to a parent). Must be `weak` in conforming types.
    var parent: AnyCoordinator? { get }

    /// Active children in insertion order.
    var children: [AnyCoordinator] { get }

    /// Optional navigation context. UIKit-backed coordinators expose the
    /// UIKit context; SwiftUI coordinators with a typed navigation API
    /// may leave this `nil` and implement navigation via their own
    /// state.
    var navigationContext: NavigationContext? { get }

    /// Identity of this coordinator's root screen when presented modally
    /// by its parent. `findTop()` matches this against
    /// `parent.navigationContext?.presentedChild` to pick the visually
    /// top-most branch. Coordinators that can be presented modally MUST
    /// override; pushed-only coordinators can leave the default `nil`.
    var presentationIdentity: AnyObject? { get }

    /// Combine subscription bag cancelled on cleanup.
    var cancellables: Set<AnyCancellable> { get set }

    /// Begin the coordinator's flow. Override in subclasses.
    func start()
}

public extension AnyCoordinator {
    var navigationContext: NavigationContext? { nil }
    var presentationIdentity: AnyObject? { nil }
}
